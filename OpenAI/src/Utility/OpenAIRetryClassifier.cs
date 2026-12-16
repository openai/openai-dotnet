using System;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;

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
        {
            message.ResponseClassifier = new OpenAIRetryClassifier(message, classifyReadFailures: false);
            // System.ClientModel copies message properties into each reconnect.
            message.SetProperty(typeof(StreamState), new StreamState());
        }
    }

    public override bool TryClassify(PipelineMessage message, out bool isError)
        => _inner.TryClassify(message, out isError);

    public override bool TryClassify(PipelineMessage message, Exception exception, out bool isRetriable)
    {
        // A failed body read leaves the current headers available. A failure before
        // the transport runs can leave the previous attempt's response instead.
        if (message.Response is { } response
            && (exception is null || IsCurrentResponse(message, response))
            && HasSingleStop(response.Headers))
        {
            isRetriable = false;
            return true;
        }

        return _inner.TryClassify(message, exception, out isRetriable);
    }

    // The SSE handler also asks the saved classifier about failures. In both
    // cases the classifier on this attempt knows which response preceded it.
    private static bool IsCurrentResponse(PipelineMessage message, PipelineResponse response)
        => message.ResponseClassifier is OpenAIRetryClassifier attempt
            && attempt._classifyReadFailures && !ReferenceEquals(response, attempt._previousResponse);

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

    private sealed class StreamState
    {
        public bool Established;
    }

    // The SSE reader reconnects on any IOException, even after the HTTP retry
    // policy stops. Translate only a failed read of a new reconnect error.
    internal sealed class ReconnectPolicy : PipelinePolicy
    {
        public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        {
            try
            {
                ProcessNext(message, pipeline, currentIndex);
            }
            catch (IOException error) when (ShouldStop(message))
            {
                throw ReconnectFailure(message, error);
            }

            MarkEstablished(message);
        }

        public override async ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        {
            try
            {
                await ProcessNextAsync(message, pipeline, currentIndex).ConfigureAwait(false);
            }
            catch (IOException error) when (ShouldStop(message))
            {
                throw ReconnectFailure(message, error);
            }

            MarkEstablished(message);
        }

        private static void MarkEstablished(PipelineMessage message)
        {
            if (!message.BufferResponse && message.Response?.Status == 200
                && message.TryGetProperty(typeof(StreamState), out var state) && state is StreamState stream)
            {
                stream.Established = true;
            }
        }

        private static bool ShouldStop(PipelineMessage message)
            => !message.CancellationToken.IsCancellationRequested
                && message.TryGetProperty(typeof(StreamState), out var state) && state is StreamState { Established: true }
                && message.Response is { Status: >= 400 } response
                && IsCurrentResponse(message, response)
                && HasSingleStop(response.Headers);

        private static InvalidOperationException ReconnectFailure(PipelineMessage message, IOException error)
            => new($"Failed to read HTTP {message.Response.Status} while reconnecting the stream.", error);
    }
}
