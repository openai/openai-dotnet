using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace OpenAI;

// The SSE reader can discard a reconnect's 429 and retry it independently.
// Surface the HTTP policy's final denial, including any failure to read it.
internal sealed class StreamReconnectPolicy : PipelinePolicy
{
    public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
    {
        if (StreamState.IsReconnect(message))
        {
            Reconnect(message, pipeline, currentIndex, isAsync: false).GetAwaiter().GetResult();
        }
        else
        {
            ProcessNext(message, pipeline, currentIndex);
            // Remember the HttpClient response for the terminal error reader.
            // A custom transport may require synchronous reads.
            if (!message.BufferResponse && message.CancellationToken.CanBeCanceled && message.Response?.Status == 429
                && pipeline[pipeline.Count - 1] is HttpClientPipelineTransport && StreamState.Get(message) is StreamState stream)
            {
                stream.CancellableResponse = message.Response;
            }
        }
    }

    public override ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        => StreamState.IsReconnect(message)
            ? Reconnect(message, pipeline, currentIndex, isAsync: true)
            : ProcessNextAsync(message, pipeline, currentIndex);

    private async ValueTask Reconnect(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int index, bool isAsync)
    {
        Exception failure = null;
        bool readingDenial = false;
        try
        {
            if (isAsync)
            {
                await ProcessNextAsync(message, pipeline, index).ConfigureAwait(false);
            }
            else
            {
                ProcessNext(message, pipeline, index);
            }

            if (message.Response?.Status != 429)
            {
                return;
            }

            // Even a previous 429 is current here if the budget restored it.
            // Ignore stale responses only when the pipeline itself threw.
            readingDenial = true;
            // HttpClient requires an asynchronous read to interrupt a stalled body.
            if (isAsync || (message.CancellationToken.CanBeCanceled && pipeline[pipeline.Count - 1] is HttpClientPipelineTransport))
            {
                await message.Response.BufferContentAsync(message.CancellationToken).ConfigureAwait(false);
            }
            else
            {
                message.Response.BufferContent(message.CancellationToken);
            }
        }
        catch (Exception error) when (readingDenial ||
            (message.Response?.Status == 429 && !OpenAIRetryPolicy.IsPreviousResponse(message)))
        {
            failure = error;
        }

        OpenAIRetryPolicy.ThrowIfCanceled(message.CancellationToken);
        failure ??= RetryBudget.GetTerminalReadFailure(message);
        string details = failure is null ? ClientPipelineExtensions.TryCreateErrorMessageFromResponse(message.Response) : null;
        throw new ClientResultException(details ?? "HTTP 429 while reconnecting the stream.", message.Response, failure);
    }
}
