using System;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Diagnostics;
using System.Diagnostics.CodeAnalysis;
using System.IO;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI;

/// <summary> Configures how much time <see cref="OpenAIRetryPolicy"/> allows for HTTP 429 retries. </summary>
[Experimental("OPENAI001")]
public static class RetryBudgetExtensions
{
    /// <summary>
    /// Starts a new budget for each HTTP call. If a 429 retry delay would exhaust the budget,
    /// the client returns the error immediately. Use a cancellation token to interrupt an ongoing request.
    /// </summary>
    public static void SetRetryBudget(this ClientPipelineOptions options, TimeSpan budget)
    {
        Argument.AssertNotNull(options, nameof(options));
        if (budget < TimeSpan.Zero)
        {
            throw new ArgumentOutOfRangeException(nameof(budget));
        }

        options.AddPolicy(new BudgetPolicy(() => budget), PipelinePosition.PerCall);
    }

    /// <summary>
    /// Overrides the client retry budget for this call. If a 429 retry would start at or after
    /// this time, the client returns the error immediately. Use a cancellation token to stop an ongoing request.
    /// </summary>
    public static void SetRetryDeadline(this RequestOptions options, DateTimeOffset deadline)
    {
        Argument.AssertNotNull(options, nameof(options));
        options.AddPolicy(new BudgetPolicy(() => deadline - DateTimeOffset.UtcNow), PipelinePosition.PerCall);
    }

    private sealed class BudgetPolicy(Func<TimeSpan> duration) : PipelinePolicy
    {
        public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        {
            using var budget = new RetryBudget(duration());
            message.SetProperty(typeof(RetryBudget), budget);
            ProcessNext(message, OpenAIRetryPolicy.BeforeDispatch(pipeline, RetryBudget.BeforeTransport), currentIndex);
        }

        public override async ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        {
            using var budget = new RetryBudget(duration());
            message.SetProperty(typeof(RetryBudget), budget);
            await ProcessNextAsync(message, OpenAIRetryPolicy.BeforeDispatch(pipeline, RetryBudget.BeforeTransport), currentIndex).ConfigureAwait(false);
        }
    }
}

internal sealed class RetryBudget(TimeSpan duration) : IDisposable
{
    private readonly Stopwatch _elapsed = Stopwatch.StartNew();
    private PipelineResponse _denial;
    private Stream _body;

    // Reject a late wake before authentication. Check again after request preparation.
    internal static PipelinePolicy BeforeAttempt { get; } = new Guard(dispatch: false);
    internal static PipelinePolicy BeforeTransport { get; } = new Guard(dispatch: true);

    internal TimeSpan Remaining => duration - _elapsed.Elapsed;
    internal bool SkipRetry { get; set; }
    internal bool HasPendingRetry => _denial is not null;

    // Keep the original response available until the retry reaches transport.
    internal void PrepareRetry(PipelineMessage message)
    {
        _denial = message.Response;
        if (!message.BufferResponse)
        {
            _body = _denial.ContentStream;
            _denial.ContentStream = Stream.Null;
        }
    }

    internal async ValueTask ReleaseConnectionAsync(TimeSpan delay, CancellationToken cancellationToken)
    {
        if (_body is null || _body.CanSeek)
        {
            return;
        }

        // Keep bytes already available for a late refusal. Limit the time spent
        // copying so a stalled 429 cannot occupy the connection during backoff.
        double slack = (Remaining - delay).TotalMilliseconds;
        if (slack <= 0)
        {
            return;
        }
        using var capture = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
        capture.CancelAfter((int)Math.Min(50, slack / 2));
        using Stream source = _body;
        _body = new MemoryStream();
        try
        {
            await source.CopyToAsync(_body, 81920, capture.Token).ConfigureAwait(false);
        }
        catch (Exception error) when (error is OperationCanceledException or IOException or HttpRequestException)
        {
            // A truncated response must not replace the 429 or prevent a retry.
        }
        finally
        {
            _body.Position = 0;
        }
        OpenAIRetryPolicy.ThrowIfCanceled(cancellationToken);
    }

    // If no further send took ownership, restore the original body for the caller.
    public void Dispose()
    {
        if (_body is not null)
        {
            _denial.ContentStream = _body;
            _body = null;
        }
    }

    private sealed class Guard(bool dispatch) : PipelinePolicy
    {
        public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
            => Run(message, pipeline, currentIndex, isAsync: false).GetAwaiter().GetResult();

        public override ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
            => Run(message, pipeline, currentIndex, isAsync: true);

        private async ValueTask Run(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex, bool isAsync)
        {
            message.TryGetProperty(typeof(RetryBudget), out object value);
            RetryBudget budget = value as RetryBudget;
            if (budget is not null && !budget.CanSend(message, dispatch))
            {
                return;
            }
            try
            {
                if (isAsync)
                {
                    await ProcessNextAsync(message, pipeline, currentIndex).ConfigureAwait(false);
                }
                else
                {
                    ProcessNext(message, pipeline, currentIndex);
                }
            }
            catch (Exception error) when (!dispatch && budget is { HasPendingRetry: true }
                && (error is IOException or HttpRequestException or InvalidOperationException or TimeoutException or OperationCanceledException))
            {
                // Preparation can fail after the deadline, before the transport guard runs.
                // Preserve the failure if another attempt is still allowed.
                if (budget.CanSend(message, dispatch: false))
                {
                    throw;
                }
            }
        }
    }

    private bool CanSend(PipelineMessage message, bool dispatch)
    {
        if (_denial is null)
        {
            return true;
        }
        OpenAIRetryPolicy.ThrowIfCanceled(message.CancellationToken);
        if (SkipRetry || Remaining <= TimeSpan.Zero)
        {
            Dispose();
            message.SetProperty(typeof(RetryDecision), new RetryDecision { StopReason = "retry_delay_exceeded" });
            return false;
        }
        if (dispatch)
        {
            _body?.Dispose();
            _body = null;
            _denial = null;
        }
        return true;
    }
}
