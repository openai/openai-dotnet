#nullable enable

using System;
using System.Diagnostics.CodeAnalysis;

namespace OpenAI.Diagnostics;

/// <summary> Summarizes one HTTP pipeline call, ending before response decoding or stream consumption. </summary>
[Experimental("OPENAI001")]
public sealed class CallFinishedEvent
{
    internal CallFinishedEvent(Guid callId, int? statusCode, string? requestId, string outcome, string stopReason,
        int attemptsSent, int retriesSent, TimeSpan totalWait, TimeSpan elapsed)
    {
        CallId = callId;
        StatusCode = statusCode;
        RequestId = requestId;
        Outcome = outcome;
        StopReason = stopReason;
        AttemptsSent = attemptsSent;
        RetriesSent = retriesSent;
        TotalWait = totalWait;
        Elapsed = elapsed;
    }

    /// <summary> The same local identifier as in any <see cref="RetryEvent"/> for this call. </summary>
    public Guid CallId { get; }
    /// <summary> The last attempt's HTTP status, or null if no response was received. </summary>
    public int? StatusCode { get; }
    /// <summary> The last attempt's server request ID, if available. </summary>
    public string? RequestId { get; }
    /// <summary> The outcome of the HTTP call, either "success", "error", or "cancelled". </summary>
    public string Outcome { get; }
    /// <summary> Why the SDK stopped, for example "non_retryable", "retries_exhausted", or "cancelled". </summary>
    public string StopReason { get; }
    /// <summary> The number of sends to the pipeline transport, including initial stream redirects. </summary>
    public int AttemptsSent { get; }
    /// <summary> The number of retries sent. Redirects and interrupted waits do not count as retries. </summary>
    public int RetriesSent { get; }
    /// <summary> The time spent waiting between attempts, including any interrupted wait. </summary>
    public TimeSpan TotalWait { get; }
    /// <summary> The elapsed time in the retry policy, including attempts, waits, and retry callbacks. </summary>
    public TimeSpan Elapsed { get; }
}
