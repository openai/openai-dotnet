using System;
using System.ClientModel;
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
    private const int DefaultMaxSavedErrorBytes = 4 * 1024 * 1024;

    /// <summary>
    /// Starts a new budget for each HTTP call. If a 429 retry delay would exhaust the budget,
    /// the client returns the error immediately. Use a cancellation token to interrupt an ongoing request.
    /// </summary>
    /// <param name="options"> The client options. </param>
    /// <param name="budget"> How long each call can retry 429 responses. </param>
    /// <param name="maxSavedErrorBytes"> Maximum bytes to copy from an unbuffered 429 before retrying. Defaults to 4 MiB. Zero skips the copy. </param>
    public static void SetRetryBudget(this ClientPipelineOptions options, TimeSpan budget, int maxSavedErrorBytes = DefaultMaxSavedErrorBytes)
    {
        Argument.AssertNotNull(options, nameof(options));
        if (budget < TimeSpan.Zero)
        {
            throw new ArgumentOutOfRangeException(nameof(budget));
        }

        options.AddPolicy(new BudgetPolicy(budget, maxSavedErrorBytes), PipelinePosition.PerCall);
    }

    /// <summary>
    /// Overrides the client retry budget for this call. If a 429 retry would start at or after
    /// this time, the client returns the error immediately. Use a cancellation token to stop an ongoing request.
    /// </summary>
    /// <param name="options"> The request options. </param>
    /// <param name="deadline"> The time by which a retry must start. </param>
    /// <param name="maxSavedErrorBytes"> Overrides the client limit for copying an unbuffered 429. Omit to keep the client limit or the 4 MiB default. Zero skips the copy. </param>
    public static void SetRetryDeadline(this RequestOptions options, DateTimeOffset deadline, int? maxSavedErrorBytes = null)
    {
        Argument.AssertNotNull(options, nameof(options));
        options.AddPolicy(new BudgetPolicy(default, maxSavedErrorBytes, deadline), PipelinePosition.PerCall);
    }

    private sealed class BudgetPolicy(TimeSpan duration, int? maxSavedErrorBytes, DateTimeOffset? deadline = null) : PipelinePolicy
    {
        private readonly int? _maxSavedErrorBytes = maxSavedErrorBytes < 0
            ? throw new ArgumentOutOfRangeException(nameof(maxSavedErrorBytes)) : maxSavedErrorBytes;

        public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
            => Run(message, pipeline, currentIndex, isAsync: false).GetAwaiter().GetResult();

        public override ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
            => Run(message, pipeline, currentIndex, isAsync: true);

        private async ValueTask Run(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex, bool isAsync)
        {
            message.TryGetProperty(typeof(RetryBudget), out object previous);
            int limit = _maxSavedErrorBytes ?? (previous as RetryBudget)?.MaxSavedErrorBytes ?? DefaultMaxSavedErrorBytes;
            StreamState stream = StreamState.Get(message);
            using var budget = deadline is DateTimeOffset end
                ? new RetryBudget(end - DateTimeOffset.UtcNow, limit)
                : new RetryBudget(duration, limit, stream?.InitialClock);
            message.SetProperty(typeof(RetryBudget), budget);
            var guarded = OpenAIRetryPolicy.BeforeDispatch(pipeline, RetryBudget.BeforeTransport);
            try
            {
                if (isAsync)
                {
                    await ProcessNextAsync(message, guarded, currentIndex).ConfigureAwait(false);
                }
                else
                {
                    ProcessNext(message, guarded, currentIndex);
                }
            }
            catch (Exception error) when (budget.IsTerminalReadFailure(message, error) && !StreamState.IsReconnect(message))
            {
                // The base retry loop rethrows a failed read even when the response
                // rules out retrying. StreamReconnectPolicy handles this for a resumed stream.
                budget.KeepReadFailure(message, error);
            }
            // System.ClientModel returns only the response from an initial SSE redirect.
            if (stream is not null && !StreamState.IsReconnect(message) && RetryBudget.ForDenial(message) == budget)
            {
                stream.Denial = (message.Response, budget);
            }
        }
    }
}

internal sealed partial class StreamState
{
    private Stopwatch _clock;
    internal Stopwatch InitialClock => _handedOff ? null : _clock ??= Stopwatch.StartNew();
    internal (PipelineResponse Response, RetryBudget Budget) Denial { get; set; }
    internal PipelineResponse CancellableResponse { get; set; }

    internal RetryBudget DenialFor(PipelineResponse response)
        => ReferenceEquals(Denial.Response, response) ? Denial.Budget : null;
}

internal sealed class RetryBudget(TimeSpan duration, int maxSavedErrorBytes, Stopwatch elapsed = null) : IDisposable
{
    private readonly Stopwatch _elapsed = elapsed ?? Stopwatch.StartNew();
    private PipelineResponse _denial;
    private Stream _body;
    private bool _copiedBody;

    // Reject a late wake before authentication. Check again after request preparation.
    internal static PipelinePolicy BeforeAttempt { get; } = new Guard(dispatch: false);
    internal static PipelinePolicy BeforeTransport { get; } = new Guard(dispatch: true);

    internal TimeSpan Remaining => duration - _elapsed.Elapsed;
    internal int MaxSavedErrorBytes { get; } = maxSavedErrorBytes;
    internal bool SkipRetry { get; set; }
    internal bool HasPendingRetry => _denial is not null;
    private Exception ReadFailure { get; set; }

    internal static RetryBudget ForDenial(PipelineMessage message)
        => message.Response?.Status == 429
            && RetryDecision.Get(message)?.StopReason is not null
            && message.TryGetProperty(typeof(RetryBudget), out object budget) ? budget as RetryBudget : null;

    private static bool IsReadError(Exception error)
        => error is IOException or HttpRequestException or OperationCanceledException;

    internal static Exception GetTerminalReadFailure(PipelineMessage message) => ForDenial(message)?.ReadFailure;

    internal bool IsTerminalReadFailure(PipelineMessage message, Exception error)
        => ReadFailure is not null && ForDenial(message) == this &&
            (error == ReadFailure || (error is AggregateException aggregate
                && aggregate.InnerExceptions.Count > 0 && aggregate.InnerExceptions[aggregate.InnerExceptions.Count - 1] == ReadFailure));

    internal void KeepReadFailure(PipelineMessage message, Exception error)
    {
        OpenAIRetryPolicy.ThrowIfCanceled(message.CancellationToken);
        ReadFailure = error;
        // A failed BufferContent does not expose the bytes it already consumed.
        // Keep a readable response without attempting to read the broken stream again.
        message.Response.ContentStream?.Dispose();
        message.Response.ContentStream = Stream.Null;
        message.Response.BufferContent();
    }

    internal static async ValueTask BufferErrorAsync(PipelineMessage message, bool isAsync)
    {
        StreamState stream = StreamState.Get(message);
        RetryBudget budget = stream is null ? ForDenial(message) : stream.DenialFor(message.Response);
        if (budget?.ReadFailure is null)
        {
            CancellationToken token = message.Response.Status == 429 ? message.CancellationToken : default;
            try
            {
                // A cancellable HttpClient read must be asynchronous.
                if (isAsync || (token.CanBeCanceled && ReferenceEquals(stream?.CancellableResponse, message.Response)))
                {
                    await message.Response.BufferContentAsync(token).ConfigureAwait(false);
                }
                else
                {
                    message.Response.BufferContent(token);
                }
            }
            catch (Exception error) when (budget is not null && IsReadError(error))
            {
                budget.KeepReadFailure(message, error);
            }
        }
        if (budget?.ReadFailure is Exception failure)
        {
            throw new ClientResultException("HTTP 429. Could not read the complete error response.", message.Response, failure);
        }
    }

    // Keep the original response available until the retry reaches transport.
    internal void PrepareRetry(PipelineMessage message)
    {
        _denial = message.Response;
        _copiedBody = false;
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

        // Keep a complete body for a late refusal. Limit the time spent
        // copying so a stalled 429 cannot occupy the connection during backoff.
        double slack = (Remaining - delay).TotalMilliseconds;
        if (slack <= 0)
        {
            return;
        }
        if (MaxSavedErrorBytes == 0)
        {
            _body.Dispose();
            _body = Stream.Null;
            return;
        }
        int milliseconds = (int)Math.Min(50, slack / 2);
        TimeSpan until = _elapsed.Elapsed + TimeSpan.FromMilliseconds(milliseconds);
        using var capture = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
        var stopped = new TaskCompletionSource<bool>(TaskCreationOptions.RunContinuationsAsynchronously);
        using var registration = capture.Token.Register(() => stopped.TrySetResult(true));
        capture.CancelAfter(milliseconds);
        using Stream source = _body;
        byte[] chunk = new byte[Math.Min(16 * 1024, MaxSavedErrorBytes)];
        var saved = new MemoryStream(chunk.Length);
        _body = Stream.Null;
        try
        {
            while (_elapsed.Elapsed < until && !capture.IsCancellationRequested)
            {
                // At the limit, probe for EOF without storing another byte.
                int remaining = MaxSavedErrorBytes - (int)saved.Length;
                int size = remaining == 0 ? 1 : Math.Min(chunk.Length, remaining);
                Task<int> read = source.ReadAsync(chunk, 0, size, capture.Token);
                if (!read.IsCompleted && await Task.WhenAny(read, stopped.Task).ConfigureAwait(false) != read)
                {
                    // A stream can ignore cancellation. Dispose it and leave only
                    // this read with its own scratch buffer, never the retained body.
                    _ = read.ContinueWith(t => { _ = t.Exception; }, CancellationToken.None,
                        TaskContinuationOptions.OnlyOnFaulted | TaskContinuationOptions.ExecuteSynchronously, TaskScheduler.Default);
                    break;
                }
                int count = await read.ConfigureAwait(false);
                if (count == 0)
                {
                    saved.Position = 0;
                    _body = saved;
                    _copiedBody = true;
                    break;
                }
                if (count > remaining) break;
                // MemoryStream normally doubles its capacity when it grows.
                if (saved.Length + count > saved.Capacity && saved.Capacity > MaxSavedErrorBytes / 2)
                {
                    saved.Capacity = MaxSavedErrorBytes;
                }
                saved.Write(chunk, 0, count);
            }
        }
        catch (Exception error) when (IsReadError(error))
        {
            // A truncated response must not replace the 429 or prevent a retry.
        }
        finally
        {
            // Even a valid JSON prefix can misrepresent the server's error.
            if (_body != saved) saved.Dispose();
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
            if (_copiedBody)
            {
                // Cache our complete copy before a raw reader advances it.
                // System.ClientModel otherwise buffers a MemoryStream on disposal.
                _denial.BufferContent();
            }
        }
    }

    private static RetryBudget Current(PipelineMessage message)
        => message.TryGetProperty(typeof(RetryBudget), out object value) ? value as RetryBudget : null;

    // A subclass can veto after base.ShouldRetry detaches an unbuffered 429.
    // Restore it as soon as the retry loop ends, before outer response policies run.
    internal sealed class CustomRetry(OpenAIRetryPolicy policy) : PipelinePolicy
    {
        public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        {
            using var budget = Current(message);
            policy.Process(message, pipeline, currentIndex);
        }

        public override async ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        {
            using var budget = Current(message);
            await policy.ProcessAsync(message, pipeline, currentIndex).ConfigureAwait(false);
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
            RetryBudget budget = Current(message);
            if (budget is not null && !budget.CanSend(message, dispatch))
            {
                return;
            }
            PipelineResponse previous = message.Response;
            if (dispatch && budget is not null)
            {
                budget.ReadFailure = null;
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
                && ReferenceEquals(message.Response, budget._denial)
                && error is not (OutOfMemoryException or StackOverflowException or AccessViolationException))
            {
                // Preparation can fail after the deadline, before the transport guard runs.
                // Preserve the failure if another attempt is still allowed.
                if (budget.CanSend(message, dispatch: false))
                {
                    throw;
                }
            }
            catch (Exception error) when (dispatch && budget is not null && message.BufferResponse
                && message.Response is { Status: 429, IsError: true } && !ReferenceEquals(previous, message.Response)
                && pipeline[pipeline.Count - 1] is HttpClientPipelineTransport && IsReadError(error))
            {
                // Track only failures from this transport, not caller policies that
                // throw after the response arrives. Let the retry loop classify them.
                budget.ReadFailure = error;
                throw;
            }
        }
    }

    private bool CanSend(PipelineMessage message, bool dispatch)
    {
        if (_denial is null)
        {
            return true;
        }
        if (SkipRetry || Remaining <= TimeSpan.Zero)
        {
            Dispose();
            message.SetProperty(typeof(RetryDecision), new RetryDecision { StopReason = "retry_delay_exceeded" });
            OpenAIRetryPolicy.ThrowIfCanceled(message.CancellationToken);
            // This attempt returns normally. Restore readable content before
            // outer policies see a buffered denial whose earlier read failed.
            if (ReadFailure is not null && ReferenceEquals(message.Response, _denial))
            {
                KeepReadFailure(message, ReadFailure);
            }
            return false;
        }
        OpenAIRetryPolicy.ThrowIfCanceled(message.CancellationToken);
        if (dispatch)
        {
            _body?.Dispose();
            _body = null;
            _denial = null;
        }
        return true;
    }
}
