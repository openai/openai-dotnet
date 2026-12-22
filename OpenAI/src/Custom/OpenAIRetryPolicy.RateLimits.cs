using System;
using System.ClientModel.Primitives;
using System.Globalization;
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
        if (message.TryGetProperty(typeof(RetryBudget), out object budget))
        {
            ((RetryBudget)budget).RestoreBody();
        }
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
        => ShouldRetryCore(message, exception, isAsync: false).GetAwaiter().GetResult();

    /// <inheritdoc/>
    protected override ValueTask<bool> ShouldRetryAsync(PipelineMessage message, Exception exception)
        => ShouldRetryCore(message, exception, isAsync: true);

    private async ValueTask<bool> ShouldRetryCore(PipelineMessage message, Exception exception, bool isAsync)
    {
        if (RetryDecision.Get(message)?.StopReason is not null || !base.ShouldRetry(message, exception))
        {
            return false;
        }

        if (message.Response is not { Status: 429 } response ||
            (exception is not null && message.TryGetProperty(typeof(OpenAIRetryPolicy), out object previous)
                && ReferenceEquals(previous, response)))
        {
            return true;
        }

        ThrowIfCanceled(message.CancellationToken);
        int attempts = message.TryGetProperty(typeof(AttemptCount), out object count) ? (int)count : 0;
        RetryDecision decision = DecideRateLimitRetry(message, attempts);
        message.SetProperty(typeof(RetryDecision), decision);
        if (decision.StopReason is not null)
        {
            return false;
        }

        if (!message.TryGetProperty(typeof(RetryBudget), out object value) || value is not RetryBudget budget)
        {
            if (decision.Delay <= TimeSpan.FromMinutes(5))
            {
                return true;
            }
        }
        else if (decision.Delay < budget.Remaining)
        {
            // ClientRetryPolicy disposes the response stream after its wait. Wait here
            // so a late wake can still return the original response, even without buffering.
            TimeSpan delay = GetNextDelay(message, attempts + 1);
            ThrowIfCanceled(message.CancellationToken);
            if (delay < budget.Remaining)
            {
                if (delay > TimeSpan.Zero)
                {
                    if (isAsync)
                    {
                        await WaitAsync(delay, message.CancellationToken).ConfigureAwait(false);
                    }
                    else
                    {
                        Wait(delay, message.CancellationToken);
                    }
                }

                ThrowIfCanceled(message.CancellationToken);
                if (budget.Remaining > TimeSpan.Zero)
                {
                    budget.PrepareRetry(message);
                    decision.Delay = TimeSpan.Zero;
                    return true;
                }
            }
        }

        decision.StopReason = "retry_delay_exceeded";
        return false;
    }

    /// <inheritdoc/>
    protected override TimeSpan GetNextDelay(PipelineMessage message, int tryCount)
    {
        message.SetProperty(typeof(AttemptCount), tryCount);
        return RetryDecision.Get(message)?.Delay ?? base.GetNextDelay(message, tryCount);
    }

    // ClientRetryPolicy supplies the attempt count after ShouldRetry. Keep it for
    // the next decision so even a jittered delay can be compared with the deadline.
    private sealed class AttemptCount { }

    private static RetryDecision DecideRateLimitRetry(PipelineMessage message, int attempts)
    {
        var decision = new RetryDecision();
        PipelineResponseHeaders headers = message.Response.Headers;

        if (HasStopDirective(headers))
        {
            decision.StopReason = "non_retryable";
            return decision;
        }
        if (message.Request.Content is { } content && !content.TryComputeLength(out _))
        {
            decision.StopReason = "streaming_body";
            return decision;
        }

        DateTimeOffset now = DateTimeOffset.UtcNow;
        decision.ServerDelay = GetServerDelay(headers, now, out string source);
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

    private static TimeSpan? GetServerDelay(PipelineResponseHeaders headers, DateTimeOffset now, out string source)
    {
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
