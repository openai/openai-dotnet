using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Net.WebSockets;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Realtime;

public partial class RealtimeSessionClient
{
    private readonly SemaphoreSlim _clientSendSemaphore = new(initialCount: 1, maxCount: 1);
    private readonly object _singleReceiveLock = new();
    private AsyncWebsocketMessageCollectionResult _receiveCollectionResult;

    /// <summary>
    /// Initializes an underlying <see cref="WebSocket"/> instance for communication with the /realtime endpoint and
    /// then connects to the service using this socket.
    /// </summary>
    protected internal virtual async Task ConnectAsync(string queryString = null, IDictionary<string, string> headers = null, CancellationToken cancellationToken = default)
    {
        WebSocket?.Dispose();

        ClientWebSocket clientWebSocket = new();
        clientWebSocket.Options.AddSubProtocol("realtime");

        if (!PlatformTelemetry.IsTelemetryDisabled())
        {
            PlatformTelemetry.ApplyTo(clientWebSocket.Options);
        }

        // Note: If we do not have a key credential here, it means that we do not have either an
        // OpenAI API key or an ephemeral client secret. At that point, auth is expected to be
        // handled manually by the user via custom headers or some other mechanism.
        if (_keyCredential != null)
        {
            _keyCredential.Deconstruct(out string dangerousCredential);
            clientWebSocket.Options.SetRequestHeader("Authorization", $"Bearer {dangerousCredential}");
        }

        if (headers is not null)
        {
            foreach (KeyValuePair<string, string> header in headers)
            {
                clientWebSocket.Options.SetRequestHeader(header.Key, header.Value);
            }
        }

        Uri webSocketUri;

        if (string.IsNullOrEmpty(queryString))
        {
            webSocketUri = BuildSessionUri(_endpoint, _model, _intent);
        }
        else
        {
            UriBuilder uriBuilder = new(_endpoint);
            uriBuilder.Query = queryString;
            webSocketUri = uriBuilder.Uri;
        }

        await clientWebSocket.ConnectAsync(webSocketUri, cancellationToken).ConfigureAwait(false);

        WebSocket = clientWebSocket;
    }

    /// <summary> Sends a serialized command to the session. </summary>
    /// <param name="data"> The serialized command. Its backing memory must remain valid and unchanged until the returned task completes. </param>
    /// <param name="options"> The options for this request. </param>
    public virtual async Task SendCommandAsync(BinaryData data, RequestOptions options)
    {
        Argument.AssertNotNull(data, nameof(data));

        _parentClient?.RaiseOnSendingCommand(this, data);

        ReadOnlyMemory<byte> messageMemory = data.ToMemory();
#if NETSTANDARD2_0
        if (!MemoryMarshal.TryGetArray(messageMemory, out ArraySegment<byte> messageBytes))
        {
            messageBytes = new ArraySegment<byte>(messageMemory.ToArray());
        }
#endif

        CancellationToken cancellationToken = options?.CancellationToken ?? default;

        await _clientSendSemaphore.WaitAsync(cancellationToken).ConfigureAwait(false);
        try
        {
            await WebSocket.SendAsync(
#if NETSTANDARD2_0
                messageBytes,
#else
                messageMemory,
#endif
                WebSocketMessageType.Text, // TODO: extensibility for binary messages -- via "content"?
                endOfMessage: true,
                cancellationToken)
                    .ConfigureAwait(false);
        }
        finally
        {
            _clientSendSemaphore.Release();
        }
    }

    public virtual async IAsyncEnumerable<ClientResult> ReceiveUpdatesAsync(RequestOptions options)
    {
        lock (_singleReceiveLock)
        {
            _receiveCollectionResult ??= new(WebSocket, options?.CancellationToken ?? default);
        }
        await foreach (ClientResult result in _receiveCollectionResult)
        {
            BinaryData incomingMessage = result?.GetRawResponse()?.Content;
            if (incomingMessage is not null)
            {
                _parentClient?.RaiseOnReceivingCommand(this, incomingMessage);
            }
            yield return result;
        }
    }

    private static Uri BuildSessionUri(Uri endpoint, string model, string intent)
    {
        Argument.AssertNotNull(endpoint, nameof(endpoint));

        ClientUriBuilder builder = new();

        builder.Reset(endpoint);

        if (!string.IsNullOrEmpty(model))
        {
            builder.AppendQuery("model", model, escape: true);
        }
        if (!string.IsNullOrEmpty(intent))
        {
            builder.AppendQuery("intent", intent, escape: true);
        }

        return builder.ToUri();
    }
}