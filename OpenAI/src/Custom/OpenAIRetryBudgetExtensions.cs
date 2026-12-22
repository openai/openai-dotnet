using System;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Threading.Tasks;

namespace OpenAI;

/// <summary> Configures how much time <see cref="OpenAIRetryPolicy"/> allows for HTTP 429 retries. </summary>
public static class OpenAIRetryBudgetExtensions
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
            => ProcessNext(message, Start(message, pipeline), currentIndex);

        public override ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
            => ProcessNextAsync(message, Start(message, pipeline), currentIndex);

        private IReadOnlyList<PipelinePolicy> Start(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline)
        {
            var budget = new RetryBudget(duration());
            message.SetProperty(typeof(RetryBudget), budget);
            return OpenAIRetryPolicy.BeforeDispatch(pipeline, budget);
        }
    }
}

internal sealed class RetryBudget(TimeSpan duration) : PipelinePolicy
{
    private readonly Stopwatch _elapsed = Stopwatch.StartNew();
    private PipelineResponse _denial;
    private Stream _body;

    internal TimeSpan Remaining => duration - _elapsed.Elapsed;

    // Defer the base policy's stream disposal until the retry actually reaches transport.
    internal void PrepareRetry(PipelineMessage message)
    {
        _denial = message.Response;
        if (!message.BufferResponse)
        {
            _body = _denial.ContentStream;
            _denial.ContentStream = Stream.Null;
        }
    }

    internal void RestoreBody()
    {
        if (_body is not null)
        {
            _denial.ContentStream = _body;
        }
    }

    public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
    {
        if (CanSend(message))
        {
            ProcessNext(message, pipeline, currentIndex);
        }
    }

    public override ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        => CanSend(message) ? ProcessNextAsync(message, pipeline, currentIndex) : default;

    private bool CanSend(PipelineMessage message)
    {
        if (_denial is null)
        {
            return true;
        }
        OpenAIRetryPolicy.ThrowIfCanceled(message.CancellationToken);
        if (Remaining <= TimeSpan.Zero)
        {
            message.SetProperty(typeof(RetryDecision), new RetryDecision { StopReason = "retry_delay_exceeded" });
            return false;
        }
        _body?.Dispose();
        _body = null;
        _denial = null;
        return true;
    }
}
