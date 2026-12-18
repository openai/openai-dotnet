using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace OpenAI;

// System.ClientModel can reconnect an established SSE stream even after the
// HTTP retry policy stops. Surface a rejected reconnect before it drops the error.
internal sealed class StreamReconnectPolicy : PipelinePolicy
{
    private sealed class StreamState
    {
        public bool Established;
    }

    internal static void Track(PipelineMessage message)
    {
        // The SSE handler copies message properties before running any policies.
        if (!message.BufferResponse && message.Request.Method == "POST")
            message.SetProperty(typeof(StreamState), new StreamState());
    }

    public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
    {
        try
        {
            ProcessNext(message, pipeline, currentIndex);
            if (!IsStoppedReconnect(message)) return;
            message.CancellationToken.ThrowIfCancellationRequested();
            // HttpClient's synchronous read cannot observe cancellation while waiting
            // for bytes. Pass the token to the pending read of the denial itself.
            if (message.CancellationToken.CanBeCanceled && pipeline[pipeline.Count - 1] is HttpClientPipelineTransport)
                message.Response.BufferContentAsync(message.CancellationToken).AsTask().GetAwaiter().GetResult();
            else
                message.Response.BufferContent(message.CancellationToken);
        }
        catch (Exception error) when (IsStoppedReconnect(message, error))
        {
            throw CreateError(message, error);
        }
        throw CreateError(message);
    }

    public override async ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
    {
        try
        {
            await ProcessNextAsync(message, pipeline, currentIndex).ConfigureAwait(false);
            if (!IsStoppedReconnect(message)) return;
            message.CancellationToken.ThrowIfCancellationRequested();
            await message.Response.BufferContentAsync(message.CancellationToken).ConfigureAwait(false);
        }
        catch (Exception error) when (IsStoppedReconnect(message, error))
        {
            throw CreateError(message, error);
        }
        throw CreateError(message);
    }

    private static bool IsStoppedReconnect(PipelineMessage message, Exception error = null)
    {
        if (!message.TryGetProperty(typeof(StreamState), out var value)
            || value is not StreamState stream || message.Response is not { } response)
            return false;

        if (error is null && response.Status == 200)
            stream.Established = true;

        // A failed read can trigger a reconnect even when the status alone cannot.
        return stream.Established && CanRetry(message, error)
            && message.ResponseClassifier is OpenAIRetryClassifier classifier && classifier.ShouldStop(message, error)
            && (error is null ? response.IsError : IsRejectedReconnect(message));
    }

    private static bool IsRejectedReconnect(PipelineMessage message)
    {
        PipelineResponse response = message.Response;
        if (response.Status == 204) return false;
        if (response.Status == 200)
        {
            return !response.Headers.TryGetValue("Content-Type", out string contentType)
                || !string.Equals(contentType?.Split(';')[0].Trim(), "text/event-stream", StringComparison.OrdinalIgnoreCase);
        }

        // Leave redirects the SSE handler can follow on the same authority to it.
        Uri source = message.Request.Uri;
        return response.Status is not (300 or 301 or 302 or 303 or 307 or 308)
            || !response.Headers.TryGetValue("Location", out string location)
            || !Uri.TryCreate(source, location, out Uri target)
            || Uri.Compare(source, target, UriComponents.SchemeAndServer, UriFormat.SafeUnescaped, StringComparison.OrdinalIgnoreCase) != 0;
    }

    private static bool CanRetry(PipelineMessage message, Exception error)
    {
        // The SSE reader retries an aggregate only when it can retry every failure.
        if (error is AggregateException aggregate)
            return aggregate.InnerExceptions.Count > 0 && aggregate.InnerExceptions.All(inner => CanRetry(message, inner));

        return PipelineMessageClassifier.Default.TryClassify(message, error, out bool retriable) && retriable;
    }

    private static ClientResultException CreateError(PipelineMessage message, Exception readError = null)
    {
        message.CancellationToken.ThrowIfCancellationRequested();
        PipelineResponse response = message.Response;
        // Keep any read failures together in the original exception.
        string details = readError is null ? ClientPipelineExtensions.TryCreateErrorMessageFromResponse(response) : null;
        return new ClientResultException(details ?? $"HTTP {response.Status} while reconnecting the stream.", response, readError);
    }
}
