using OpenAI.Diagnostics;
using System;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Diagnostics;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI;

internal sealed partial class StreamState
{
    internal RetryObserverPolicy.Observer Redirect { get; set; }

    partial void FinishRedirect(PipelineMessage message)
    {
        // No further send took ownership, for example if Location was invalid.
        Redirect?.Finish(message, _handedOff);
        Redirect = null;
    }
}

// ClientRetryPolicy owns the retry loop. Its wait hooks don't receive a message,
// so only subscribed calls get a separate policy to measure their own waits.
internal sealed class RetryObserverPolicy(OpenAIRetryPolicy policy, ClientLoggingOptions logging) : PipelinePolicy
{
    private readonly ClientRetryPolicy _unobserved = policy ?? (OpenAIRetryPolicy.UsesCachedPolicy(logging)
        ? ClientRetryPolicy.Default
        : new OpenAIRetryPolicy(OpenAIRetryPolicy.DefaultMaxRetries, logging));

    internal static ClientPipelineOptions UseObservers(ClientPipelineOptions options)
    {
        if (options.RetryPolicy is null || options.RetryPolicy.GetType() == typeof(OpenAIRetryPolicy))
        {
            options.RetryPolicy = new RetryObserverPolicy((OpenAIRetryPolicy)options.RetryPolicy, options.ClientLoggingOptions);
        }
        return options;
    }

    public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
    {
        if (CreateObserver(message) is Observer observer)
        {
            observer.Run(message, pipeline, currentIndex, isAsync: false).GetAwaiter().GetResult();
        }
        else
        {
            _unobserved.Process(message, pipeline, currentIndex);
        }
    }

    public override ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        => CreateObserver(message) is Observer observer
            ? observer.Run(message, pipeline, currentIndex, isAsync: true)
            : _unobserved.ProcessAsync(message, pipeline, currentIndex);

    private Observer CreateObserver(PipelineMessage message)
    {
        message.TryGetProperty(typeof(RetryEvent), out object retry);
        message.TryGetProperty(typeof(CallFinishedEvent), out object finished);
        if ((retry is null && finished is null) || StreamState.IsReconnect(message))
        {
            return null;
        }

        message.SetProperty(typeof(RetryEvent), null);
        message.SetProperty(typeof(CallFinishedEvent), null);
        if (StreamState.Get(message) is { Redirect: Observer observer } stream)
        {
            stream.Redirect = null;
            return observer;
        }
        return new Observer(policy, logging, retry as Action<RetryEvent>, finished as Action<CallFinishedEvent>);
    }

    internal sealed class Observer(OpenAIRetryPolicy policy, ClientLoggingOptions logging,
        Action<RetryEvent> onRetry, Action<CallFinishedEvent> onFinished)
        : OpenAIRetryPolicy(policy?.MaxRetries ?? DefaultMaxRetries, logging, policy?.IsImplicitPolicy ?? true)
    {
        private readonly Guid _callId = Guid.NewGuid();
        private readonly Stopwatch _elapsed = Stopwatch.StartNew();
        private readonly Stopwatch _wait = new();
        private int _attemptsSent;
        private int _retriesSent;
        private int _lastRetry;
        private bool _exhausted;
        private PipelineResponse _previous;
        private PipelineResponse _redirect;
        private PipelineResponse _lastScheduledResponse;
        private string _reason;

        internal async ValueTask Run(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int index, bool isAsync)
        {
            var observed = BeforeDispatch(pipeline, new GenericActionPipelinePolicy(m =>
            {
                ThrowIfCanceled(m.CancellationToken);
                _previous = m.Response;
                if (_attemptsSent > 0 && _redirect is null) _retriesSent++;
                _redirect = null;
                _attemptsSent++;
            }));
            _previous = message.Response;
            _lastScheduledResponse = null;
            _lastRetry = 0;
            _exhausted = false;

            bool completed = false;
            try
            {
                ThrowIfCanceled(message.CancellationToken);
                if (isAsync)
                {
                    await ProcessAsync(message, observed, index).ConfigureAwait(false);
                }
                else
                {
                    Process(message, observed, index);
                }
                completed = true;
            }
            finally
            {
                Finish(message, completed, mayRedirect: true);
            }
        }

        protected override bool ShouldRetry(PipelineMessage message, Exception exception)
        {
            bool retry = base.ShouldRetry(message, exception);
            _reason = exception switch
            {
                null => "http",
                OperationCanceledException or TimeoutException => "timeout",
                _ => "connection",
            };

            // At the attempt limit, ClientRetryPolicy stops before classifying the
            // failure. Report exhaustion only for an otherwise retryable failure.
            if (!retry && onFinished is not null && _lastRetry >= MaxRetries
                && RetryDecision.Get(message)?.StopReason is null && (exception is not null || message.Response is not null))
            {
                _exhausted = IsTransient(message, exception);
            }
            return retry;
        }

        private static bool IsTransient(PipelineMessage message, Exception exception)
        {
            try
            {
                if (message.ResponseClassifier.TryClassify(message, exception, out bool retry))
                {
                    return retry;
                }
            }
            catch (Exception error) when (IsObserverError(error))
            {
                // A classifier invoked only for observation must not replace the original error.
            }
            PipelineMessageClassifier.Default.TryClassify(message, exception, out bool fallback);
            return fallback;
        }

        protected override TimeSpan GetNextDelay(PipelineMessage message, int tryCount)
        {
            DateTimeOffset now = DateTimeOffset.UtcNow;
            TimeSpan delay = policy is null && ImmediateBackoff
                ? PipelineRetryAfter(message.Response, now, out _) ?? TimeSpan.Zero
                : base.GetNextDelay(message, tryCount);
            RetryDecision decision = RetryDecision.Get(message);
            _lastRetry = tryCount;
            if (onRetry is not null && decision?.StopReason is null && !message.CancellationToken.IsCancellationRequested)
            {
                try
                {
                    // A failed preparation can schedule another retry without a new response.
                    PipelineResponse response = ReferenceEquals(_lastScheduledResponse, message.Response)
                        ? null : CurrentResponse(message);
                    _lastScheduledResponse = message.Response;
                    onRetry(new RetryEvent(_callId, response?.Status, RequestId(response), tryCount, MaxRetries,
                        _reason, decision ?? DescribeDelay(message, response, delay, now)));
                }
                catch (Exception error) when (IsObserverError(error))
                {
                    // Observation must not change the request or expose callback errors.
                }
            }
            return decision?.BeforeWait() ?? delay;
        }

        private static bool IsObserverError(Exception error)
            => error is not (OutOfMemoryException or StackOverflowException or AccessViolationException);

        // System.ClientModel selects the larger of Retry-After and its exponential
        // backoff. Report the wait it selected without making a new retry decision.
        private RetryDecision DescribeDelay(PipelineMessage message, PipelineResponse response, TimeSpan delay, DateTimeOffset now)
        {
            var decision = new RetryDecision { Delay = delay, DelaySource = "backoff" };
            // System.ClientModel can reuse a delay when preparation fails before a send.
            // Report the selected header without reusing the earlier attempt's identity.
            bool inherited = response is null;
            if (inherited)
            {
                response = CurrentResponse(message);
                if (delay == TimeSpan.Zero || (response?.Status == 429
                    && message.TryGetProperty(typeof(OpenAIRetryPolicy), out object previous)
                    && ReferenceEquals(previous, response)))
                {
                    return decision;
                }
            }
            if (PipelineRetryAfter(response, now, out _) is TimeSpan server && (!inherited || delay == server))
            {
                decision.ServerDelay = server;
                if (server >= delay)
                {
                    decision.DelaySource = "retry-after";
                    decision.ServerDelay = delay;
                }
            }
            return decision;
        }

        protected override void Wait(TimeSpan time, CancellationToken cancellationToken)
        {
            _wait.Start();
            try
            {
                base.Wait(time, cancellationToken);
            }
            finally
            {
                _wait.Stop();
            }
        }

        protected override async Task WaitAsync(TimeSpan time, CancellationToken cancellationToken)
        {
            _wait.Start();
            try
            {
                await base.WaitAsync(time, cancellationToken).ConfigureAwait(false);
            }
            finally
            {
                _wait.Stop();
            }
        }

        private PipelineResponse CurrentResponse(PipelineMessage message)
            => ReferenceEquals(_previous, message.Response) ? null : message.Response;

        private static string RequestId(PipelineResponse response)
            => response is not null && response.Headers.TryGetValue("x-request-id", out string id) ? id : null;

        internal void Finish(PipelineMessage message, bool completed, bool mayRedirect = false)
        {
            try
            {
                PipelineResponse response = _redirect ?? CurrentResponse(message);
                if (completed && mayRedirect && response?.Status is >= 300 and < 400
                    && StreamState.Get(message) is StreamState stream)
                {
                    // The SSE handler may send a new message before returning the final response.
                    _redirect = response;
                    stream.Redirect = this;
                    return;
                }
                if (onFinished is null) return;
                string outcome = completed && response is { IsError: false } ? "success"
                    : !completed && message.CancellationToken.IsCancellationRequested ? "cancelled"
                    : "error";
                string stopReason = outcome != "error" ? outcome
                    : RetryDecision.Get(message)?.StopReason
                    ?? (_exhausted ? "retries_exhausted" : completed ? "non_retryable" : "error");
                onFinished(new CallFinishedEvent(_callId, response?.Status, RequestId(response),
                    outcome, stopReason, _attemptsSent, _retriesSent, _wait.Elapsed, _elapsed.Elapsed));
            }
            catch (Exception error) when (IsObserverError(error))
            {
                // Never replace a result or an exception with an observer failure.
            }
        }
    }
}
