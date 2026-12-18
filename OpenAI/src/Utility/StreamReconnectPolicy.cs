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
            message.Response.BufferContent(message.CancellationToken);
        }
        catch (Exception error) when (IsStoppedReconnect(message, error) && CanRetry(message, error))
        {
            throw CreateError(message.Response, error);
        }
        throw CreateError(message.Response);
    }

    public override async ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
    {
        try
        {
            await ProcessNextAsync(message, pipeline, currentIndex).ConfigureAwait(false);
            if (!IsStoppedReconnect(message)) return;
            await message.Response.BufferContentAsync(message.CancellationToken).ConfigureAwait(false);
        }
        catch (Exception error) when (IsStoppedReconnect(message, error) && CanRetry(message, error))
        {
            throw CreateError(message.Response, error);
        }
        throw CreateError(message.Response);
    }

    private static bool IsStoppedReconnect(PipelineMessage message, Exception error = null)
    {
        if (!message.TryGetProperty(typeof(StreamState), out var value)
            || value is not StreamState stream || message.Response is not { } response)
            return false;

        if (error is null && response.Status == 200)
            stream.Established = true;

        return stream.Established && response.IsError && !message.CancellationToken.IsCancellationRequested
            && CanRetry(message, null)
            && message.ResponseClassifier is OpenAIRetryClassifier classifier && classifier.ShouldStop(message, error);
    }

    private static bool CanRetry(PipelineMessage message, Exception error)
    {
        // The SSE reader retries an aggregate only when it can retry every failure.
        if (error is AggregateException aggregate)
            return aggregate.InnerExceptions.Count > 0 && aggregate.InnerExceptions.All(inner => CanRetry(message, inner));

        return PipelineMessageClassifier.Default.TryClassify(message, error, out bool retriable) && retriable;
    }

    private static ClientResultException CreateError(PipelineResponse response, Exception readError = null)
    {
        // Keep any read failures together in the original exception.
        string details = readError is null ? ClientPipelineExtensions.TryCreateErrorMessageFromResponse(response) : null;
        return new ClientResultException(details ?? $"HTTP {response.Status} while reconnecting the stream.", response, readError);
    }
}
