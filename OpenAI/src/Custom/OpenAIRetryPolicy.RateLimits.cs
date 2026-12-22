using System;
using System.ClientModel.Primitives;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net.Http.Headers;
using System.Threading.Tasks;

namespace OpenAI;

public partial class OpenAIRetryPolicy
{
    private const int MaxBackoffMilliseconds = 8000;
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
    protected override ValueTask OnSendingRequestAsync(PipelineMessage message)
    {
        OnSendingRequest(message);
        return default;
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

        message.TryGetProperty(typeof(RetryBudget), out object value);
        decision.Budget = value as RetryBudget;
        if (decision.Budget is not null && decision.Delay >= decision.Budget.Remaining)
        {
            decision.StopReason = "retry_delay_exceeded";
            return false;
        }
        if (decision.Budget is null && decision.Delay.TotalMilliseconds > MaxBackoffMilliseconds)
        {
            PreserveUnconfiguredWait(message, decision, attempts + 1);
        }
        decision.Budget?.PrepareRetry(message);
        return true;
    }

    /// <inheritdoc/>
    protected override async ValueTask<bool> ShouldRetryAsync(PipelineMessage message, Exception exception)
    {
        bool retry = await base.ShouldRetryAsync(message, exception).ConfigureAwait(false);
        if (retry && !_isCustomPolicy && RetryDecision.Get(message) is RateLimitDecision { Budget: not null } decision)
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
                return delay;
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
        return RetryDecision.Get(message)?.BeforeWait() ?? base.GetNextDelay(message, tryCount);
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

        internal override TimeSpan BeforeWait()
        {
            TimeSpan delay = RemainingDelay;
            if (Budget is not null && delay >= Budget.Remaining)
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

    // ClientRetryPolicy already honors long whole-second and HTTP-date waits.
    // Without a budget, don't introduce a longer blocking wait for a newly
    // supported millisecond or fractional hint. Preserve the server hint for observers.
    private void PreserveUnconfiguredWait(PipelineMessage message, RateLimitDecision decision, int tryCount)
    {
        message.Response.Headers.TryGetValue("retry-after", out string value);
        RetryConditionHeaderValue.TryParse(value, out var advice);
        TimeSpan? standardDelay = advice?.Delta ?? advice?.Date - DateTimeOffset.UtcNow;
        if (standardDelay >= TimeSpan.Zero && decision.DelaySource == "retry-after")
        {
            return;
        }

        TimeSpan legacy = base.GetNextDelay(message, tryCount);
        if (legacy < decision.Delay)
        {
            decision.Delay = TimeSpan.FromMilliseconds(Math.Max(0, Math.Ceiling(legacy.TotalMilliseconds)));
            // ClientRetryPolicy can prefer backoff to a shorter Retry-After.
            bool fromHeader = legacy <= standardDelay;
            decision.DelaySource = fromHeader ? "retry-after" : "backoff";
            decision.RetryAt = fromHeader ? advice.Date : null;
        }
    }

    private static RateLimitDecision DecideRateLimitRetry(PipelineMessage message, int attempts)
    {
        var decision = new RateLimitDecision();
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
        if (decision.ServerDelay is TimeSpan delay)
        {
            // Both synchronous and asynchronous timers use whole milliseconds.
            // Round up so a fractional delay is never shortened.
            if (delay.TotalMilliseconds > int.MaxValue)
            {
                decision.StopReason = "retry_delay_exceeded";
                return decision;
            }
            decision.Delay = TimeSpan.FromMilliseconds(Math.Ceiling(delay.TotalMilliseconds));
        }
        else
        {
            double milliseconds = Math.Min(800 * (1 << Math.Min(attempts, 4)), MaxBackoffMilliseconds);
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
