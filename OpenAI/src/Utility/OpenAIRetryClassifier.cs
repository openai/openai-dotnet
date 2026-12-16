using System;
using System.ClientModel.Primitives;
using System.Linq;

namespace OpenAI;

// Preserve each operation's error classification and the caller's retry policy.
internal sealed class OpenAIRetryClassifier : PipelineMessageClassifier
{
    private readonly PipelineMessageClassifier _inner;
    private readonly PipelineResponse _previousResponse;
    private readonly bool _classifyReadFailures;

    public OpenAIRetryClassifier(PipelineMessage message, bool classifyReadFailures = true)
    {
        _inner = message.ResponseClassifier is OpenAIRetryClassifier previous
            ? previous._inner
            : message.ResponseClassifier;
        _previousResponse = message.Response;
        _classifyReadFailures = classifyReadFailures;
    }

    // System.ClientModel saves the classifier for SSE reconnects before running
    // pipeline policies. Only the per-attempt classifier can identify a new response.
    public static void PrepareForStreaming(PipelineMessage message)
    {
        if (!message.BufferResponse)
            message.ResponseClassifier = new OpenAIRetryClassifier(message, classifyReadFailures: false);
    }

    public override bool TryClassify(PipelineMessage message, out bool isError)
        => _inner.TryClassify(message, out isError);

    public override bool TryClassify(PipelineMessage message, Exception exception, out bool isRetriable)
    {
        // A failed body read leaves the current headers available. A failure before
        // the transport runs can leave the previous attempt's response instead.
        if (message.Response is { } response
            && (exception is null || (_classifyReadFailures && !ReferenceEquals(response, _previousResponse)))
            && HasSingleStop(response.Headers))
        {
            isRetriable = false;
            return true;
        }

        return _inner.TryClassify(message, exception, out isRetriable);
    }

    private static bool HasSingleStop(PipelineResponseHeaders headers)
    {
        const string name = "x-should-retry";
        if (!headers.TryGetValues(name, out var values))
            return false;

        // HttpClient looks in response headers first, then content headers.
        // Enumeration includes both, even when the lookup found only the first.
        using var iterator = values.GetEnumerator();
        return iterator.MoveNext() && iterator.Current == "false" && !iterator.MoveNext()
            && headers.Count(header => string.Equals(header.Key, name, StringComparison.OrdinalIgnoreCase)) == 1;
    }
}
