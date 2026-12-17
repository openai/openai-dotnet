using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Sockets;
using System.Net.WebSockets;
using System.Security.Cryptography;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;

namespace OpenAI.Tests.Miscellaneous;

/// <summary>
/// Verifies that the platform metadata headers are applied to the Realtime WebSocket handshake.
/// </summary>
[Category("Smoke")]
public class PlatformTelemetryWebSocketTests
{
    private static readonly string[] s_headerNames =
    [
        PlatformTelemetry.LangHeaderName,
        PlatformTelemetry.PackageVersionHeaderName,
        PlatformTelemetry.RuntimeHeaderName,
        PlatformTelemetry.RuntimeVersionHeaderName,
        PlatformTelemetry.OSHeaderName,
        PlatformTelemetry.ArchHeaderName,
    ];

    [Test]
    public async Task HandshakeIncludesPlatformHeaders()
    {
        Dictionary<string, string> headers = await CaptureHandshakeHeadersAsync(
            configure: options => PlatformTelemetry.ApplyTo(options));

        Assert.That(Get(headers, PlatformTelemetry.LangHeaderName), Is.EqualTo("csharp"));
        Assert.That(Get(headers, PlatformTelemetry.RuntimeHeaderName), Is.EqualTo("dotnet"));
        Assert.That(Get(headers, PlatformTelemetry.PackageVersionHeaderName), Is.Not.Null.And.Not.Empty);
        Assert.That(Get(headers, PlatformTelemetry.RuntimeVersionHeaderName), Is.Not.Null.And.Not.Empty);
        Assert.That(Get(headers, PlatformTelemetry.OSHeaderName), Is.Not.Null.And.Not.Empty);
        Assert.That(Get(headers, PlatformTelemetry.ArchHeaderName), Is.Not.Null.And.Not.Empty);
    }

    [Test]
    public async Task HandshakeAppliesTheSameValuesAsTheHttpPipeline()
    {
        // Both entry points read one shared header list. Comparing what each actually emits catches a later
        // edit that updates one path without the other.
        using MockPipelineRequest request = new();
        PlatformTelemetry.ApplyTo(request);

        Dictionary<string, string> headers = await CaptureHandshakeHeadersAsync(
            configure: options => PlatformTelemetry.ApplyTo(options));

        foreach (string name in s_headerNames)
        {
            Assert.That(request.Headers.TryGetValue(name, out string expected), Is.True, $"'{name}' was not applied to the request.");
            Assert.That(Get(headers, name), Is.EqualTo(expected), $"'{name}' differs between the HTTP and WebSocket paths.");
        }
    }

    [Test]
    public async Task CallerSuppliedHeadersOverridePlatformDefaults()
    {
        Dictionary<string, string> headers = await CaptureHandshakeHeadersAsync(
            configure: options =>
            {
                PlatformTelemetry.ApplyTo(options);
                options.SetRequestHeader("x-stainless-lang", "caller-supplied");
            });

        Assert.That(Get(headers, PlatformTelemetry.LangHeaderName), Is.EqualTo("caller-supplied"));
    }

    [Test]
    public async Task EachHandshakeGetsFreshPlatformHeaders()
    {
        Dictionary<string, string> first = await CaptureHandshakeHeadersAsync(
            configure: options => PlatformTelemetry.ApplyTo(options));
        Dictionary<string, string> second = await CaptureHandshakeHeadersAsync(
            configure: options => PlatformTelemetry.ApplyTo(options));

        Assert.That(Get(first, PlatformTelemetry.LangHeaderName), Is.EqualTo("csharp"));
        Assert.That(Get(second, PlatformTelemetry.LangHeaderName), Is.EqualTo("csharp"));
        Assert.That(Get(second, PlatformTelemetry.PackageVersionHeaderName), Is.EqualTo(Get(first, PlatformTelemetry.PackageVersionHeaderName)));
    }

    private static async Task<Dictionary<string, string>> CaptureHandshakeHeadersAsync(Action<ClientWebSocketOptions> configure)
    {
        using TcpListener listener = new(IPAddress.Loopback, 0);
        listener.Start();

        int port = ((IPEndPoint)listener.LocalEndpoint).Port;
        Task<Dictionary<string, string>> serverTask = Task.Run(async () =>
        {
            using TcpClient client = await listener.AcceptTcpClientAsync();
            using NetworkStream stream = client.GetStream();
            using StreamReader reader = new(stream, Encoding.ASCII, detectEncodingFromByteOrderMarks: false, leaveOpen: true);

            string requestLine = await reader.ReadLineAsync();
            Assert.That(requestLine, Is.Not.Null.And.StartWith("GET "));

            Dictionary<string, string> headers = new(StringComparer.OrdinalIgnoreCase);
            string line;
            while (!string.IsNullOrEmpty(line = await reader.ReadLineAsync()))
            {
                int separator = line.IndexOf(':');
                Assert.That(separator, Is.GreaterThan(0), $"Malformed handshake header: {line}");
                headers[line[..separator].Trim()] = line[(separator + 1)..].Trim();
            }

            string key = headers["Sec-WebSocket-Key"];
            string accept = Convert.ToBase64String(
                SHA1.HashData(Encoding.ASCII.GetBytes(key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11")));

            string response =
                "HTTP/1.1 101 Switching Protocols\r\n" +
                "Upgrade: websocket\r\n" +
                "Connection: Upgrade\r\n" +
                $"Sec-WebSocket-Accept: {accept}\r\n" +
                "Sec-WebSocket-Protocol: realtime\r\n" +
                "\r\n";

            await stream.WriteAsync(Encoding.ASCII.GetBytes(response));
            await stream.FlushAsync();
            return headers;
        });

        using ClientWebSocket socket = new();
        socket.Options.AddSubProtocol("realtime");
        configure(socket.Options);

        using CancellationTokenSource timeout = new(TimeSpan.FromSeconds(10));
        await socket.ConnectAsync(new Uri($"ws://127.0.0.1:{port}/"), timeout.Token);
        return await serverTask.WaitAsync(timeout.Token);
    }

    private static string Get(Dictionary<string, string> headers, string name)
    {
        Assert.That(headers.TryGetValue(name, out string value), Is.True, $"'{name}' was not sent.");
        return value;
    }
}
