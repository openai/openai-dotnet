using System;
using System.ClientModel.Primitives;
using System.Linq;

namespace OpenAI;

// Preserve each operation's error classification and the caller's retry policy.
internal sealed class OpenAIRetryClassifier : PipelineMessageClassifier
{
    private readonly PipelineMessageClassifier _inner;
    private readonly PipelineResponse _previousResponse;

    public OpenAIRetryClassifier(PipelineMessage message)
    {
        _inner = message.ResponseClassifier is OpenAIRetryClassifier previous
            ? previous._inner
            : message.ResponseClassifier;
        _previousResponse = message.Response;
    }

    public override bool TryClassify(PipelineMessage message, out bool isError)
        => _inner.TryClassify(message, out isError);

    public override bool TryClassify(PipelineMessage message, Exception exception, out bool isRetriable)
    {
        // A failed body read leaves the current headers available. A failure before
        // the transport runs can leave the previous attempt's response instead.
        if (message.Request.Method == "POST"
            && message.Response is { Status: 429 } response
            && (exception is null || !ReferenceEquals(response, _previousResponse))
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
