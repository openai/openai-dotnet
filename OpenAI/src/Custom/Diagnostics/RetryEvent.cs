#nullable enable

using System;
using System.Diagnostics.CodeAnalysis;

namespace OpenAI.Diagnostics;

/// <summary> Describes an HTTP retry just before the SDK waits. Cancellation can still prevent the next attempt. </summary>
[Experimental("OPENAI001")]
public sealed class RetryEvent
{
    internal RetryEvent(Guid callId, int? statusCode, string? requestId, int attempt, int maxRetries,
        string reason, RetryDecision decision)
    {
        CallId = callId;
        StatusCode = statusCode;
        RequestId = requestId;
        Attempt = attempt;
        MaxAttempts = (long)maxRetries + 1;
        Reason = reason;
        ServerDelay = decision.ServerDelay;
        PlannedDelay = decision.Delay;
        DelaySource = decision.DelaySource;
    }

    /// <summary> A local identifier shared by notifications for this call. The SDK never sends it to the API. </summary>
    public Guid CallId { get; }
    /// <summary> The HTTP status of this attempt, or null if no response was received. </summary>
    public int? StatusCode { get; }
    /// <summary> The server request ID for this attempt, if available. </summary>
    public string? RequestId { get; }
    /// <summary> The position of this attempt in the retry budget, starting at one. </summary>
    public int Attempt { get; }
    /// <summary> The position of the next attempt in the retry budget. </summary>
    public long NextAttempt => (long)Attempt + 1;
    /// <summary> The maximum number of attempts, including the initial attempt. </summary>
    public long MaxAttempts { get; }
    /// <summary> The reason for the retry, such as "http", "connection", or "timeout". </summary>
    public string Reason { get; }
    /// <summary> The delay requested by the server, if available. </summary>
    public TimeSpan? ServerDelay { get; }
    /// <summary> The wait selected by the SDK. A zero delay means an immediate retry. </summary>
    public TimeSpan PlannedDelay { get; }
    /// <summary> The header used to select the delay or "backoff" for the SDK's own delay. </summary>
    public string DelaySource { get; }
}
