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
        // The HTTP retry policy keeps earlier exceptions in attempt order.
        // Remember the first one without extending its lifetime past this retry.
        if (_classifyReadFailures && exception != null && IsReconnecting(message)
            && !message.TryGetProperty(typeof(OpenAIRetryClassifier), out _))
        {
            message.SetProperty(typeof(OpenAIRetryClassifier), new WeakReference<Exception>(exception));
        }

        // A failed body read leaves the current headers available. A failure before
        // the transport runs can leave the previous attempt's response instead.
        if (message.Response is { } response
            && (exception is null || IsCurrentResponse(message, response))
            && HasSingleStop(response.Headers)
            && (_classifyReadFailures || IsRejectedReconnect(message, response)))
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

    private static bool IsReconnecting(PipelineMessage message)
        => message.TryGetProperty(typeof(StreamState), out var state) && state is StreamState { Established: true };

    private static bool IsRejectedReconnect(PipelineMessage message, PipelineResponse response)
    {
        if (!IsReconnecting(message) || response.Status == 204)
        {
            return false;
        }

        if (response.Status == 200)
        {
            // System.ClientModel checks the media type without its parameters.
            if (!response.Headers.TryGetValue("Content-Type", out string contentType) || string.IsNullOrEmpty(contentType))
                return true;

            int separator = contentType.IndexOf(';');
            string mediaType = separator < 0 ? contentType : contentType.Substring(0, separator);
            return !mediaType.Trim().Equals("text/event-stream", StringComparison.OrdinalIgnoreCase);
        }

        // System.ClientModel accepts these redirects only when it can resolve
        // the target on the same authority. It still handles the redirect itself.
        Uri source = message.Request.Uri;
        return response.Status is not (300 or 301 or 302 or 303 or 307 or 308)
            || !response.Headers.TryGetValue("Location", out string location)
            || !Uri.TryCreate(source, location, out Uri target)
            || Uri.Compare(source, target, UriComponents.SchemeAndServer, UriFormat.SafeUnescaped, StringComparison.OrdinalIgnoreCase) != 0;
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
            catch (Exception error) when (ShouldStop(message, error, pipeline[currentIndex + 1]))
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
            catch (Exception error) when (ShouldStop(message, error, pipeline[currentIndex + 1]))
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

        private static bool ShouldStop(PipelineMessage message, Exception error, PipelinePolicy next)
            => !message.CancellationToken.IsCancellationRequested
                && (error is IOException || IsRetryAggregate(message, error, next))
                && message.Response is { } response
                && IsCurrentResponse(message, response)
                && HasSingleStop(response.Headers)
                && IsRejectedReconnect(message, response);

        // Only annotate an aggregate from the built-in retry policy. An
        // intervening caller policy can wrap the same errors in its own exception.
        private static bool IsRetryAggregate(PipelineMessage message, Exception error, PipelinePolicy next)
            => next.GetType() == typeof(ClientRetryPolicy)
                && error is AggregateException aggregate && aggregate.GetType() == typeof(AggregateException)
                && aggregate.InnerExceptions.Count > 1
                && aggregate.InnerExceptions.Last() is IOException or OperationCanceledException
                && message.TryGetProperty(typeof(OpenAIRetryClassifier), out var value)
                && value is WeakReference<Exception> first && first.TryGetTarget(out var original)
                && ReferenceEquals(aggregate.InnerExceptions[0], original);

        private static Exception ReconnectFailure(PipelineMessage message, Exception error)
        {
            string detail = $"Failed to read HTTP {message.Response.Status} while reconnecting the stream.";
            // Preserve the retry policy's original exceptions in attempt order.
            return error is AggregateException aggregate
                ? new AggregateException(detail, aggregate.InnerExceptions)
                : new InvalidOperationException(detail, error);
        }
    }
}
