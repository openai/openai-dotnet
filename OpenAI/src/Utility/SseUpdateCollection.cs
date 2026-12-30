using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Net.ServerSentEvents;
using System.Text.Json;
using System.Threading;

#nullable enable

namespace OpenAI;

/// <summary>
/// Implementation of collection abstraction over streaming updates.
/// </summary>
internal class SseUpdateCollection<T> : CollectionResult<T>
{
    private readonly Func<ClientResult> _sendRequestFunc;
    private readonly Func<SseItem<byte[]>, IEnumerable<T>> _eventDeserializerFunc;
    private readonly CancellationToken _cancellationToken;

    public SseUpdateCollection(
        Func<ClientResult> sendRequestFunc,
        Func<JsonElement, ModelReaderWriterOptions, IEnumerable<T>> jsonMultiDeserializerFunc,
        CancellationToken cancellationToken)
            : this(
                  sendRequestFunc,
                  AsyncSseUpdateCollection<T>.DeserializeSseToMultipleViaJson(jsonMultiDeserializerFunc),
                  cancellationToken)
    {
        Argument.AssertNotNull(jsonMultiDeserializerFunc, nameof(jsonMultiDeserializerFunc));
    }

    public SseUpdateCollection(
        Func<ClientResult> sendRequestFunc,
        Func<JsonElement, ModelReaderWriterOptions, T> jsonSingleDeserializerFunc,
        CancellationToken cancellationToken)
            : this(
                  sendRequestFunc,
                  AsyncSseUpdateCollection<T>.DeserializeSseToSingleViaJson(jsonSingleDeserializerFunc),
                  cancellationToken)
    {
        Argument.AssertNotNull(jsonSingleDeserializerFunc, nameof(jsonSingleDeserializerFunc));
    }

    public SseUpdateCollection(
        Func<ClientResult> sendRequestFunc,
        Func<JsonElement, BinaryData, ModelReaderWriterOptions, IEnumerable<T>> jsonMultiDeserializerFunc,
        CancellationToken cancellationToken)
            : this(
                  sendRequestFunc,
                  AsyncSseUpdateCollection<T>.DeserializeSseToMultipleViaJson(jsonMultiDeserializerFunc),
                  cancellationToken)
    {
        Argument.AssertNotNull(jsonMultiDeserializerFunc, nameof(jsonMultiDeserializerFunc));
    }

    public SseUpdateCollection(
        Func<ClientResult> sendRequestFunc,
        Func<JsonElement, BinaryData, ModelReaderWriterOptions, T> jsonSingleDeserializerFunc,
        CancellationToken cancellationToken)
            : this(
                  sendRequestFunc,
                  AsyncSseUpdateCollection<T>.DeserializeSseToSingleViaJson(jsonSingleDeserializerFunc),
                  cancellationToken)
    {
        Argument.AssertNotNull(jsonSingleDeserializerFunc, nameof(jsonSingleDeserializerFunc));
    }

    public SseUpdateCollection(
        Func<ClientResult> sendRequestFunc,
        Func<SseItem<byte[]>, IEnumerable<T>> eventDeserializerFunc,
        CancellationToken cancellationToken)
    {
        Argument.AssertNotNull(sendRequestFunc, nameof(sendRequestFunc));
        Argument.AssertNotNull(eventDeserializerFunc, nameof(eventDeserializerFunc));

        _sendRequestFunc = sendRequestFunc;
        _eventDeserializerFunc = eventDeserializerFunc;
        _cancellationToken = cancellationToken;
    }

    // Continuation is not supported for SSE streams.
    public override ContinuationToken? GetContinuationToken(ClientResult page) => null;

    public override IEnumerable<ClientResult> GetRawPages()
    {
        // We don't currently support resuming a dropped connection from the
        // last received event, so the response collection has a single element.
        yield return _sendRequestFunc();
    }

    protected override IEnumerable<T> GetValuesFromPage(ClientResult page)
    {
        using IEnumerator<T> enumerator = new SseUpdateEnumerator<T>(_eventDeserializerFunc, page, _cancellationToken);

        while (enumerator.MoveNext())
        {
            yield return enumerator.Current;
        }
    }

    private sealed class SseUpdateEnumerator<U> : IEnumerator<U>
    {
        private static ReadOnlySpan<byte> TerminalData => "[DONE]"u8;

        private readonly CancellationToken _cancellationToken;
        private readonly PipelineResponse _response;
        private CancellationTokenRegistration _cancellationRegistration;
        private bool _closedOnCancellation;
        private Exception? _closeError;

        // These enumerators represent what is effectively a doubly-nested
        // loop over the outer event collection and the inner update collection,
        // i.e.:
        //   foreach (var sse in _events) {
        //       // get _updates from sse event
        //       foreach (var update in _updates) { ... }
        //   }
        private IEnumerator<SseItem<byte[]>>? _events;
        private IEnumerator<U>? _updates;
        private readonly Func<SseItem<byte[]>, IEnumerable<U>> _eventDeserializerFunc;

        private U? _current;
        private bool _started;
        private bool _disposed;

        public SseUpdateEnumerator(
            Func<SseItem<byte[]>, IEnumerable<U>> eventDeserializerFunc,
            ClientResult page,
            CancellationToken cancellationToken)
        {
            Argument.AssertNotNull(eventDeserializerFunc, nameof(eventDeserializerFunc));
            Argument.AssertNotNull(page, nameof(page));

            _eventDeserializerFunc = eventDeserializerFunc;
            _response = page.GetRawResponse();
            _cancellationToken = cancellationToken;
        }

        U IEnumerator<U>.Current => _current!;

        object IEnumerator.Current => _current!;

        public bool MoveNext()
        {
            if ((_events is null) && (_started))
            {
                throw new ObjectDisposedException(typeof(U).Name);
            }

            _cancellationToken.ThrowIfCancellationRequested();
            _events ??= CreateEventEnumerator();
            _started = true;

            if ((_updates is not null) && (_updates.MoveNext()))
            {
                _current = _updates.Current;

                return true;
            }

            // Keep advancing the outer event enumerator instead of stopping at the first
            // event. An event can legitimately deserialize to zero updates, for example an
            // unmodeled event that the deserializer maps to an empty sequence. Such an event
            // must be skipped so that later events still surface, otherwise a single
            // unrecognized event in the middle of a stream would end the whole stream and
            // look like a clean, early completion.
            while (true)
            {
                // A single call can skip several events. Check before starting each read.
                _cancellationToken.ThrowIfCancellationRequested();

                bool hasEvent;
                try
                {
                    // Disposing a chunked response can start a drain. SslStream throws
                    // NotSupportedException if the parser's next read overlaps that drain.
                    hasEvent = _events.MoveNext();
                }
                catch (Exception ex) when (_cancellationToken.IsCancellationRequested &&
                    (ex is IOException or ObjectDisposedException or NotSupportedException ||
                     (ex is OperationCanceledException canceled && canceled.CancellationToken != _cancellationToken)))
                {
                    throw new OperationCanceledException("The stream was canceled.", ex, _cancellationToken);
                }

                // Closing an in-flight read can still yield an event, including [DONE].
                _cancellationToken.ThrowIfCancellationRequested();
                if (!hasEvent)
                {
                    break;
                }

                if (_events.Current.Data.AsSpan().SequenceEqual(TerminalData))
                {
                    _current = default;

                    return false;
                }

                _updates = _eventDeserializerFunc.Invoke(_events.Current).GetEnumerator();

                if (_updates.MoveNext())
                {
                    _current = _updates.Current;

                    return true;
                }
            }

            _current = default;

            return false;
        }

        private IEnumerator<SseItem<byte[]>> CreateEventEnumerator()
        {
            if (_response.ContentStream is null)
            {
                throw new InvalidOperationException("Unable to create result from response with null ContentStream");
            }

            IEnumerable<SseItem<byte[]>> enumerable = SseParser.Create(_response.ContentStream, (_, bytes) => bytes.ToArray()).Enumerate();

            // A synchronous read has no cancellation token. Close the owned response to interrupt it.
            if (_cancellationToken.CanBeCanceled)
            {
                _cancellationRegistration = _cancellationToken.Register(CloseOnCancellation);
            }

            return enumerable.GetEnumerator();
        }

        private void CloseOnCancellation()
        {
            _closedOnCancellation = true;
            try
            {
                _response.Dispose();
            }
            catch (Exception ex) when (ex is not (OutOfMemoryException or StackOverflowException or AccessViolationException
                or AppDomainUnloadedException or CannotUnloadAppDomainException or ThreadAbortException
                or BadImageFormatException or InvalidProgramException))
            {
                // Report cleanup failures to the reader, not the thread calling Cancel().
                _closeError = ex;
            }
        }

        public void Reset()
        {
            throw new NotSupportedException("Cannot seek back in an SSE stream.");
        }

        public void Dispose()
        {
            Dispose(true);
            GC.SuppressFinalize(this);
        }

        private void Dispose(bool disposing)
        {
            if ((!disposing) || (_disposed))
            {
                return;
            }

            _disposed = true;

            try
            {
                // Wait for any running callback before deciding who owns disposal.
                using (_cancellationRegistration)
                {
                    _updates?.Dispose();
                    _events?.Dispose();
                }
            }
            finally
            {
                _events = null;
                if (!_closedOnCancellation)
                {
                    _response.Dispose();
                }
                else if (_closeError is not null)
                {
                    throw new OperationCanceledException("Failed to close the canceled stream.", _closeError, _cancellationToken);
                }
            }
        }
    }
}
