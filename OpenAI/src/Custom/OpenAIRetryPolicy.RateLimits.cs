using System;
using System.ClientModel.Primitives;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net.Http.Headers;
using System.Threading.Tasks;

namespace OpenAI;

public partial class OpenAIRetryPolicy
{
    private static readonly Random s_random = new();

    /// <inheritdoc/>
    protected override void OnSendingRequest(PipelineMessage message)
    {
        ThrowIfCanceled(message.CancellationToken);

        // A failed attempt may leave the previous response on the message.
        if (message.Response is not null)
        {
            message.SetProperty(typeof(OpenAIRetryPolicy), message.Response);
        }
        if (RetryDecision.Get(message) is not null)
        {
            message.SetProperty(typeof(RetryDecision), null);
        }
    }

    /// <inheritdoc/>
    protected override async ValueTask OnSendingRequestAsync(PipelineMessage message)
    {
        // An async timer can wake early. Complete a required server wait before
        // starting another attempt, using the same cancellation and wait hooks.
        if (!IsCustomPolicy && RetryDecision.Get(message) is RateLimitDecision { ServerDelay: not null, StopReason: null } decision
            && (!IsImplicitPolicy || decision.Budget is not null || decision.FullNumericWait))
        {
            TimeSpan remaining;
            while ((remaining = decision.WaitShortfall()) > TimeSpan.Zero)
            {
                await WaitAsync(remaining, message.CancellationToken).ConfigureAwait(false);
            }
        }
        OnSendingRequest(message);
    }

    /// <inheritdoc/>
    protected override bool ShouldRetry(PipelineMessage message, Exception exception)
    {
        if (RetryDecision.Get(message)?.StopReason is not null)
        {
            return false;
        }

        bool canRetry = base.ShouldRetry(message, exception);
        if (message.Response is not { Status: 429 } response || IsPreviousResponse(message))
        {
            return canRetry;
        }

        ThrowIfCanceled(message.CancellationToken);
        // A permanent denial also explains why the last allowed attempt stopped.
        if (HasStopDirective(response.Headers))
        {
            message.SetProperty(typeof(RetryDecision), new RetryDecision { StopReason = "non_retryable" });
            return false;
        }
        if (!canRetry)
        {
            return false;
        }

        int attempts = message.TryGetProperty(typeof(AttemptCount), out object count) ? (int)count : 0;
        RateLimitDecision decision = DecideRateLimitRetry(message, attempts);
        message.SetProperty(typeof(RetryDecision), decision);
        if (decision.StopReason is not null)
        {
            return false;
        }

        if (decision.Budget is not null && decision.Budget.Remaining <= decision.RemainingDelay)
        {
            decision.StopReason = "retry_delay_exceeded";
            return false;
        }
        decision.Budget?.PrepareRetry(message);
        return true;
    }

    /// <inheritdoc/>
    protected override async ValueTask<bool> ShouldRetryAsync(PipelineMessage message, Exception exception)
    {
        bool retry = await base.ShouldRetryAsync(message, exception).ConfigureAwait(false);
        if (retry && !IsCustomPolicy && RetryDecision.Get(message) is RateLimitDecision { Budget: not null } decision)
        {
            await decision.Budget.ReleaseConnectionAsync(decision.RemainingDelay, message.CancellationToken).ConfigureAwait(false);
        }
        return retry;
    }

    internal static bool IsPreviousResponse(PipelineMessage message)
        => message.TryGetProperty(typeof(OpenAIRetryPolicy), out object previous) && ReferenceEquals(previous, message.Response);

    /// <inheritdoc/>
    protected override TimeSpan GetNextDelay(PipelineMessage message, int tryCount)
    {
        message.SetProperty(typeof(AttemptCount), tryCount);
        if (message.Response?.Status == 429 && IsPreviousResponse(message))
        {
            // A preparation failure may leave the previous response on the message.
            // Ask the base policy for its transport backoff without those old headers.
            using var empty = HttpClientPipelineTransport.Shared.CreateMessage();
            TimeSpan delay = base.GetNextDelay(empty, tryCount);
            if (!message.TryGetProperty(typeof(RetryBudget), out object value)
                || value is not RetryBudget { HasPendingRetry: true } budget)
            {
                return ImmediateBackoff ? TimeSpan.Zero : delay;
            }

            var decision = new RateLimitDecision { Delay = delay, DelaySource = "backoff", Budget = budget };
            message.SetProperty(typeof(RetryDecision), decision);
        }
        else if (!message.BufferResponse && RetryDecision.Get(message) is RateLimitDecision admitted)
        {
            if (admitted.Budget is null)
            {
                message.Response.ContentStream?.Dispose();
                message.Response.ContentStream = Stream.Null;
            }
            else
            {
                // Subclasses can still veto in ShouldRetryAsync. By GetNextDelay they
                // have admitted the retry. The default async path has already released it.
                admitted.Budget.ReleaseConnectionAsync(admitted.RemainingDelay, message.CancellationToken).GetAwaiter().GetResult();
            }
        }
        return RetryDecision.Get(message)?.BeforeWait() ?? (ImmediateBackoff
            ? PipelineRetryAfter(message.Response, DateTimeOffset.UtcNow, out _) ?? TimeSpan.Zero
            : base.GetNextDelay(message, tryCount));
    }

    private sealed class RateLimitDecision : RetryDecision
    {
        internal DateTimeOffset? RetryAt { get; set; }
        internal RetryBudget Budget { get; set; }

        // Time spent preparing the retry counts toward an HTTP date.
        // Honor a relative delay in full.
        internal TimeSpan RemainingDelay => RetryAt is DateTimeOffset date
            ? TimeSpan.FromMilliseconds(Math.Max(0, Math.Ceiling((date - DateTimeOffset.UtcNow).TotalMilliseconds)))
            : Delay;

        // A default wait can be shorter than the preferred header or use pipeline backoff.
        internal bool FullNumericWait => RetryAt is null && DelaySource != "backoff"
            && ServerDelay > TimeSpan.Zero && Delay >= ServerDelay;

        private long _waitStart;

        internal override TimeSpan BeforeWait()
        {
            _waitStart = Stopwatch.GetTimestamp();
            return CheckBudget();
        }

        internal TimeSpan WaitShortfall()
        {
            if (RetryAt is not null)
            {
                return CheckBudget();
            }
            double elapsed = (Stopwatch.GetTimestamp() - _waitStart) * 1000d / Stopwatch.Frequency;
            double remaining = Math.Max(0, Math.Ceiling(Delay.TotalMilliseconds - elapsed));
            return CheckBudget(TimeSpan.FromMilliseconds(remaining));
        }

        private TimeSpan CheckBudget(TimeSpan? shortfall = null)
        {
            // Refresh the wait for an HTTP date after sampling the time left.
            TimeSpan? remaining = Budget?.Remaining;
            TimeSpan delay = shortfall ?? RemainingDelay;
            if (delay >= remaining)
            {
                StopReason = "retry_delay_exceeded";
                Budget.SkipRetry = true;
                return TimeSpan.Zero;
            }
            return delay;
        }
    }

    // ClientRetryPolicy supplies the attempt count after ShouldRetry. Keep it for
    // the next decision so even a jittered delay can be compared with the deadline.
    private sealed class AttemptCount { }

    // Do not extend an unconfigured wait on a hint the default pipeline
    // didn't recognize. Preserve the preferred server hint for observers.
    private void PreserveUnconfiguredWait(PipelineMessage message, RateLimitDecision decision, int tryCount, DateTimeOffset now)
    {
        TimeSpan? standard = PipelineRetryAfter(message.Response, now, out DateTimeOffset? date);
        TimeSpan legacy = ImmediateBackoff ? standard ?? TimeSpan.Zero : base.GetNextDelay(message, tryCount);
        // Standard hints retain the pipeline's backoff floor. Millisecond
        // and fractional hints can shorten the wait.
        bool conventional = standard == decision.ServerDelay && decision.DelaySource == "retry-after";
        if (decision.ServerDelay is null || (conventional ? legacy > decision.Delay : legacy < decision.Delay))
        {
            decision.ServerDelay ??= standard;
            decision.Delay = legacy;
            bool fromHeader = legacy <= standard;
            decision.DelaySource = fromHeader ? "retry-after" : "backoff";
            decision.RetryAt = fromHeader ? date : null;
        }
    }

    private RateLimitDecision DecideRateLimitRetry(PipelineMessage message, int attempts)
    {
        message.TryGetProperty(typeof(RetryBudget), out object value);
        var decision = new RateLimitDecision { Budget = value as RetryBudget };
        PipelineResponseHeaders headers = message.Response.Headers;

        if (message.Request.Content is { } content && !content.TryComputeLength(out _))
        {
            decision.StopReason = "streaming_body";
            return decision;
        }

        DateTimeOffset now = DateTimeOffset.UtcNow;
        decision.ServerDelay = GetServerDelay(headers, now, out string source, out DateTimeOffset? retryAt);
        decision.RetryAt = retryAt;
        decision.DelaySource = source;
        decision.Delay = decision.ServerDelay.GetValueOrDefault();
        bool unconfigured = IsImplicitPolicy && decision.Budget is null;
        if (unconfigured)
        {
            PreserveUnconfiguredWait(message, decision, attempts + 1, now);
        }

        if (decision.ServerDelay.HasValue)
        {
            // Both synchronous and asynchronous timers use whole milliseconds.
            // Round up so a fractional delay is never shortened.
            if (decision.Delay.TotalMilliseconds > int.MaxValue)
            {
                decision.StopReason = "retry_delay_exceeded";
                return decision;
            }
            decision.Delay = TimeSpan.FromMilliseconds(Math.Ceiling(decision.Delay.TotalMilliseconds));
        }
        else if (!unconfigured)
        {
            double milliseconds = Math.Min(800 * (1 << Math.Min(attempts, 4)), 8000);
            lock (s_random)
            {
                milliseconds *= 1 - 0.25 * s_random.NextDouble();
            }
            decision.Delay = TimeSpan.FromMilliseconds(Math.Ceiling(milliseconds));
        }

        return decision;
    }

    private static bool HasStopDirective(PipelineResponseHeaders headers)
    {
        const string name = "x-should-retry";
        if (!headers.TryGetValues(name, out var values))
        {
            return false;
        }

        // HttpClient looks in response headers first, then content headers.
        // Enumeration includes both, even when the lookup found only the first.
        using var iterator = values.GetEnumerator();
        return iterator.MoveNext() && iterator.Current == "false" && !iterator.MoveNext()
            && headers.Count(header => string.Equals(header.Key, name, StringComparison.OrdinalIgnoreCase)) == 1;
    }

    private static TimeSpan? GetServerDelay(PipelineResponseHeaders headers, DateTimeOffset now, out string source, out DateTimeOffset? retryAt)
    {
        retryAt = null;
        source = "retry-after-ms";
        if (headers.TryGetValue(source, out string milliseconds)
            && ParseDuration(milliseconds, TimeSpan.TicksPerMillisecond) is TimeSpan ms)
        {
            return ms;
        }

        source = "retry-after";
        if (headers.TryGetValue(source, out string value))
        {
            if (ParseDuration(value, TimeSpan.TicksPerSecond) is TimeSpan seconds)
            {
                return seconds;
            }
            if (RetryConditionHeaderValue.TryParse(value, out var retryAfter)
                && retryAfter.Date is DateTimeOffset date && date >= now)
            {
                retryAt = date;
                return date - now;
            }
        }

        source = "backoff";
        return null;
    }

    private static TimeSpan? ParseDuration(string value, long ticksPerUnit)
    {
        value = value.Trim(' ', '\t');
        if (value.Length == 0 || value == "." || value.IndexOf('.') != value.LastIndexOf('.')
            || value.Any(c => c != '.' && (c < '0' || c > '9')))
        {
            return null;
        }

        // A syntactically valid duration can exceed decimal's or TimeSpan's range.
        if (!decimal.TryParse(value, NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out decimal number)
            || number > (decimal)long.MaxValue / ticksPerUnit)
        {
            return TimeSpan.MaxValue;
        }

        return TimeSpan.FromTicks((long)Math.Ceiling(number * ticksPerUnit));
    }
}
