using System;
using System.ClientModel.Primitives;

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
        if (message.Response is { } response
            && (exception is null || !ReferenceEquals(response, _previousResponse))
            && response.Headers.TryGetValue("x-should-retry", out string directive)
            && directive == "false")
        {
            isRetriable = false;
            return true;
        }

        return _inner.TryClassify(message, exception, out isRetriable);
    }
}
