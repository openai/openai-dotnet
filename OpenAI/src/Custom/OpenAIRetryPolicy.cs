using System;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Diagnostics.CodeAnalysis;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI;

/// <summary> The HTTP retry policy used by OpenAI clients. </summary>
[Experimental("OPENAI001")]
public partial class OpenAIRetryPolicy : ClientRetryPolicy
{
    internal const int DefaultMaxRetries = 3;
    internal int MaxRetries { get; }
    private readonly bool _isCustomPolicy;

    /// <summary> Creates the OpenAI retry policy with the specified maximum number of retries. </summary>
    /// <param name="maxRetries"> The number of additional attempts allowed. Set to zero to disable retries. </param>
    public OpenAIRetryPolicy(int maxRetries = DefaultMaxRetries) : this(maxRetries, null)
    {
        // A caller's subclass can still veto a retry after invoking the base policy.
        _isCustomPolicy = GetType() != typeof(OpenAIRetryPolicy);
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

    // ClientPipeline puts the transport last, after client and request policies.
    internal static PipelinePolicy[] BeforeDispatch(IReadOnlyList<PipelinePolicy> pipeline, PipelinePolicy policy)
    {
        var result = new PipelinePolicy[pipeline.Count + 1];
        for (int i = 0; i < pipeline.Count - 1; i++)
        {
            result[i] = pipeline[i];
        }
        result[pipeline.Count - 1] = policy;
        result[pipeline.Count] = pipeline[pipeline.Count - 1];
        return result;
    }

    internal static void ThrowIfCanceled(CancellationToken token)
    {
        if (token.IsCancellationRequested)
        {
            // Match the cancellation exception raised by the pipeline transport.
            throw new TaskCanceledException(Task.FromCanceled(token));
        }
    }
}

// Shared by the retry decision and the subsequent delay selection for one attempt.
internal class RetryDecision
{
    internal TimeSpan Delay { get; set; }
    internal TimeSpan? ServerDelay { get; set; }
    internal string DelaySource { get; set; }
    internal string StopReason { get; set; }

    internal virtual TimeSpan BeforeWait() => Delay;

    internal static RetryDecision Get(PipelineMessage message)
        => message.TryGetProperty(typeof(RetryDecision), out object value) ? value as RetryDecision : null;
}
