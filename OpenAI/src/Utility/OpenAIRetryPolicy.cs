using System;
using System.ClientModel.Primitives;

namespace OpenAI;

/// <summary> The HTTP retry policy used by OpenAI clients. </summary>
public partial class OpenAIRetryPolicy : ClientRetryPolicy
{
    internal const int DefaultMaxRetries = 3;
    internal int MaxRetries { get; }

    /// <summary> Creates the OpenAI retry policy with the specified maximum number of retries. </summary>
    /// <param name="maxRetries"> The number of additional attempts allowed. Set to zero to disable retries. </param>
    public OpenAIRetryPolicy(int maxRetries = DefaultMaxRetries) : this(maxRetries, null)
    {
    }

    internal OpenAIRetryPolicy(int maxRetries, ClientLoggingOptions logging)
        : base(maxRetries, logging?.EnableLogging ?? true, logging?.LoggerFactory)
    {
        if (maxRetries < 0)
        {
            throw new ArgumentOutOfRangeException(nameof(maxRetries));
        }
        MaxRetries = maxRetries;
    }
}

// Shared by the retry decision and the subsequent delay selection for one attempt.
internal sealed class RetryDecision
{
    internal TimeSpan Delay { get; set; }
    internal TimeSpan? ServerDelay { get; set; }
    internal string DelaySource { get; set; }
    internal string StopReason { get; set; }

    internal static RetryDecision Get(PipelineMessage message)
        => message.TryGetProperty(typeof(RetryDecision), out object value) ? value as RetryDecision : null;
}
