using NUnit.Framework;
using OpenAI;
using OpenAI.Chat;
using OpenAI.Responses;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Miscellaneous;

[TestFixture(false)]
[TestFixture(true)]
public partial class DefaultTransportTests
{
    private readonly bool _async;
    public DefaultTransportTests(bool async) => _async = async;

    [TestCase("stop", 1)]
    [TestCase("stop-both-delays", 1)]
    [TestCase("temporary-stop", 2)]
    [TestCase("temporary", 2)]
    [TestCase("duplicate", 2)]
    [TestCase("conflict", 2)]
    [TestCase("invalid", 2)]
    [TestCase("uppercase", 2)]
    public async Task DefaultHttpHonorsTheDirectiveAndFinalIdentity(string scenario, int expected)
    {
        using var server = new Server((n, stream) =>
        {
            bool stop = scenario.StartsWith("stop") || scenario == "temporary-stop" && n > 1;
            if (!stop && n > 1) { Reply(stream, 200); return; }
            string headers = scenario switch
            {
                "stop-both-delays" => Stop + "Retry-After: 30\r\nRetry-After-Ms: 30000\r\n",
                "duplicate" => Stop + Stop,
                "conflict" => Stop + "X-Should-Retry: true\r\n",
                "invalid" => "X-Should-Retry: false, true\r\n",
                "uppercase" => "X-Should-Retry: FALSE\r\n",
                _ => stop ? Stop : "",
            };
            Reply(stream, 429, "wire-" + n, headers);
        });
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var client = Client(server, scenario == "temporary-stop" ? 2 : 1);
        if (scenario.StartsWith("stop") || scenario == "temporary-stop")
        {
            var error = await ErrorFrom(() => Send(client, body));
            Assert.That(error.Status, Is.EqualTo(429));
            Assert.That(error.GetRawResponse().Content.ToString(), Does.Contain("synthetic denial"));
            Assert.That(error.GetRawResponse().Headers.TryGetValue("x-request-id", out var id), Is.True);
            Assert.That(id, Is.EqualTo("wire-" + expected));
        }
        else await Send(client, body);
        Assert.That(server.Sends, Is.EqualTo(expected));
    }

    [TestCase(true)]
    [TestCase(false)]
    public async Task TruncatedBodyHonorsRetryStop(bool stop)
    {
        using var server = new Server((n, stream) =>
        {
            if (n > 1) { Reply(stream, 200); return; }

            ReplyWithTruncatedBody(stream, stop);
        });
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        IOException failure = null;
        try { await Send(Client(server), body); }
        catch (IOException error) { failure = error; }

        Assert.That(server.Sends, Is.EqualTo(stop ? 1 : 2));
        Assert.That(failure is not null, Is.EqualTo(stop));
    }

    [TestCase(true, "complete")]
    [TestCase(false, "complete")]
    [TestCase(true, "truncated")]
    [TestCase(false, "truncated")]
    [TestCase(true, "timeout")]
    [TestCase(false, "timeout")]
    public async Task DroppedResponsesStreamHonorsStopOnReconnect(bool stop, string body)
    {
        var (sends, failure, reads) = await ReadDroppedStream(stop, body);
        Assert.That(sends, Is.EqualTo(stop ? 2 : 3));
        if (body == "timeout") Assert.That(reads, Has.One.InstanceOf<OperationCanceledException>());
        if (!stop) Assert.That(failure, Is.Null);
        else if (body == "timeout") Assert.That(failure, Is.SameAs(reads[0]));
        else
        {
            Assert.That(failure?.Message, Does.Contain("429"));
            if (body == "truncated") Assert.That(failure?.InnerException, Is.InstanceOf<IOException>());
        }
    }

    [TestCase(200, "timeout", null, 3, "text/event-stream")]
    [TestCase(200, "truncated", null, 3, "Text/Event-Stream ; charset=utf-8")]
    [TestCase(200, "truncated", null, 2, "application/json")]
    [TestCase(200, "truncated", null, 2, "text/event-streaming")]
    [TestCase(200, "truncated", null, 2)]
    [TestCase(302, "timeout", "/resume", 3)]
    [TestCase(302, "truncated", null, 2)]
    [TestCase(302, "truncated", "http://[bad", 2)]
    [TestCase(206, "truncated", null, 2)]
    public async Task OnlyRejectedReconnectsHonorStop(int status, string body, string location, int expectedSends, string contentType = null)
    {
        var (sends, failure, _) = await ReadDroppedStream(true, body, status, location, contentType);
        Assert.That(sends, Is.EqualTo(expectedSends));
        if (expectedSends == 3) Assert.That(failure, Is.Null);
        else Assert.That(failure?.Message, Does.Contain(status.ToString()));
    }

    [TestCase("truncated")]
    [TestCase("timeout")]
    public async Task StoppedReconnectPreservesEarlierReadFailures(string body)
    {
        var (sends, failure, reads) = await ReadDroppedStream(true, body, failFirst: true);
        Assert.That(sends, Is.EqualTo(3));
        Assert.That(reads, Has.Count.EqualTo(2));
        var aggregate = failure as AggregateException;
        Assert.That(aggregate?.Message, Does.Contain("429"));
        Assert.That(aggregate?.InnerExceptions, Has.Count.EqualTo(2));
        Assert.That(aggregate?.InnerExceptions[0], Is.SameAs(reads[0]));
        Assert.That(aggregate?.InnerExceptions[1], Is.SameAs(reads[1]));
    }

    [Test]
    public async Task CallerAggregateKeepsItsIdentityOnReconnect()
    {
        var error = new AggregateException(new IOException(), new IOException());
        var policy = new TestPipelinePolicy(message =>
        {
            if (message.Response?.Status == 429) throw error;
        });
        var (sends, failure, _) = await ReadDroppedStream(true, "complete", policy: policy);
        Assert.That(sends, Is.EqualTo(2));
        Assert.That(failure, Is.SameAs(error));
    }

    private async Task<(int Sends, Exception Failure, IReadOnlyList<Exception> Reads)> ReadDroppedStream(
        bool stop, string body, int status = 429, string location = null, string contentType = null,
        bool failFirst = false, PipelinePolicy policy = null)
    {
        var buffer = new BufferReconnectPolicy();
        using var server = new Server((n, stream) =>
        {
            if (n == 1)
            {
                // Deliver one event and close before the advertised body ends.
                stream.Write(Encoding.ASCII.GetBytes(
                    $"HTTP/1.1 200 OK\r\n{Stop}Content-Type: text/event-stream\r\nContent-Length: 100\r\nConnection: close\r\n\r\n" +
                    "id: unit\nretry: 0\ndata: {}\n\n"));
            }
            else if (n == 2 && failFirst) ReplyWithTruncatedBody(stream, false, 503);
            else if (n == (failFirst ? 3 : 2))
            {
                if (body == "complete") Reply(stream, status, headers: stop ? Stop : "");
                else ReplyWithTruncatedBody(stream, stop, status, location, contentType);
                // Keep the partial response open until the client's network timeout.
                if (body == "timeout") return buffer.TimedOut.Task;
            }
            else stream.Write("HTTP/1.1 204 No Content\r\nConnection: close\r\n\r\n"u8);
            return Task.CompletedTask;
        });
        var clientOptions = new ResponsesClientOptions
        {
            Endpoint = server.Uri,
            RetryPolicy = new ClientRetryPolicy(failFirst ? 1 : 0),
        };
        if (body == "timeout") clientOptions.NetworkTimeout = TimeSpan.FromSeconds(1);
        if (body != "complete") clientOptions.AddPolicy(buffer, PipelinePosition.PerTry);
        if (policy != null) clientOptions.AddPolicy(policy, PipelinePosition.PerTry);
        var client = new ResponsesClient(new ApiKeyCredential("synthetic"), clientOptions);
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(15));
        var options = new RequestOptions { BufferResponse = false, CancellationToken = timeout.Token };
        var result = _async
            ? await client.GetResponseAsync("resp_unit", null, true, null, null, options)
            : client.GetResponse("resp_unit", null, true, null, null, options);
        using var response = result.GetRawResponse();
        using var data = new MemoryStream();
        buffer.Enabled = true;
        Exception failure = null;
        try
        {
            if (_async) await response.ContentStream.CopyToAsync(data, timeout.Token);
            else response.ContentStream.CopyTo(data);
        }
        catch (Exception error) when (error is InvalidOperationException or OperationCanceledException or AggregateException)
        {
            failure = error;
        }

        Assert.That(timeout.IsCancellationRequested, Is.False);
        Assert.That(Encoding.ASCII.GetString(data.ToArray()), Does.Contain("data: {}"));
        return (server.Sends, failure, buffer.Failures);
    }

    private sealed class BufferReconnectPolicy : PipelinePolicy
    {
        public bool Enabled { get; set; }
        public List<Exception> Failures { get; } = new();
        public TaskCompletionSource TimedOut { get; } = new(TaskCreationOptions.RunContinuationsAsynchronously);

        public override void Process(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        {
            ProcessNext(message, pipeline, currentIndex);
            if (!Enabled || message.Response.Status == 204) return;
            try { message.Response.BufferContent(message.CancellationToken); }
            catch (Exception error) { Record(error); throw; }
        }

        public override async ValueTask ProcessAsync(PipelineMessage message, IReadOnlyList<PipelinePolicy> pipeline, int currentIndex)
        {
            await ProcessNextAsync(message, pipeline, currentIndex);
            if (!Enabled || message.Response.Status == 204) return;
            try { await message.Response.BufferContentAsync(message.CancellationToken); }
            catch (Exception error) { Record(error); throw; }
        }

        private void Record(Exception error)
        {
            Failures.Add(error);
            if (error is OperationCanceledException) TimedOut.TrySetResult();
        }
    }

    [Test]
    public async Task PreviousResponseDoesNotSuppressAnUnrelatedPreTransportRetry()
    {
        using var server = new Server((n, stream) =>
            Reply(stream, n == 1 ? 429 : 200, headers: n == 1 ? Stop : ""));
        var policy = new OverrideFirstRetry();
        var options = new OpenAIClientOptions { Endpoint = server.Uri, RetryPolicy = policy };
        options.AddPolicy(new TestPipelinePolicy(_ =>
        {
            if (policy.Retries == 1) throw new IOException("Failure before the second send");
        }), PipelinePosition.PerTry);

        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        await Send(new ChatClient("synthetic", new ApiKeyCredential("synthetic"), options), body);
        Assert.That(server.Sends, Is.EqualTo(2));
        Assert.That(policy.Retries, Is.EqualTo(2));
    }

    // A caller can deliberately override the first stop, then use the default policy.
    private sealed class OverrideFirstRetry : ClientRetryPolicy
    {
        public int Retries { get; private set; }

        protected override bool ShouldRetry(PipelineMessage message, Exception exception)
            => Retries == 0 || base.ShouldRetry(message, exception);

        protected override TimeSpan GetNextDelay(PipelineMessage message, int tryCount)
        {
            Retries++;
            return TimeSpan.Zero;
        }
    }

    [Test]
    public async Task PreCancelledCallNeverReachesTheLoopbackServer()
    {
        using var server = new Server((_, stream) => Reply(stream, 200));
        using var cancellation = new CancellationTokenSource();
        cancellation.Cancel();
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        await Cancelled(() => Send(Client(server), body, cancellation.Token));
        Assert.That(server.Sends, Is.Zero);
    }

    [Test]
    public async Task CallerCancellationInterruptsTheDefaultThirtySecondBackoff()
    {
        using var cancellation = new CancellationTokenSource();
        using var server = new Server((_, stream) =>
        {
            Reply(stream, 429, headers: "Retry-After: 30\r\n");
            cancellation.CancelAfter(100);
        });
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var elapsed = System.Diagnostics.Stopwatch.StartNew();
        await Cancelled(() => Send(Client(server), body, cancellation.Token));
        Assert.That(elapsed.Elapsed, Is.LessThan(TimeSpan.FromSeconds(5)));
        Assert.That(server.Sends, Is.EqualTo(1));
    }

    [TestCase(0)]
    [TestCase(1)]
    public async Task TrueRespectsTheDefaultTransportRetryBudget(int retries)
    {
        using var server = new Server((n, stream) =>
            Reply(stream, 429, "budget-" + n, "X-Should-Retry: true\r\n"));
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var error = await ErrorFrom(() => Send(Client(server, retries), body));
        Assert.That(error.Status, Is.EqualTo(429));
        Assert.That(server.Sends, Is.EqualTo(retries + 1));
        Assert.That(error.GetRawResponse().Headers.TryGetValue("x-request-id", out var id), Is.True);
        Assert.That(id, Is.EqualTo("budget-" + (retries + 1)));
    }

    [Test]
    public async Task DefaultHttpReplaysOnlyTheOriginalSeekableBodySlice()
    {
        using var server = new Server((n, stream) => Reply(stream, n == 1 ? 429 : 200));
        using var stream = new MemoryStream(Encoding.UTF8.GetBytes("prefix{}"));
        stream.Position = 6;
        using var body = BinaryContent.Create(stream);
        await Send(Client(server), body);
        Assert.That(server.Bodies.ToArray(), Is.EqualTo(new[] { "{}", "{}" }));
    }

    [Test]
    public async Task TrueDoesNotCurrentlyAuthorizeAnOtherwiseNonretryable404()
    {
        using var server = new Server((_, stream) => Reply(stream, 404, headers: "X-Should-Retry: true\r\n"));
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var error = await ErrorFrom(() => Send(Client(server), body));
        Assert.That(error.Status, Is.EqualTo(404));
        Assert.That(server.Sends, Is.EqualTo(1), "True-on-safe-404 is not implemented by this stop-only patch.");
    }

    [Test]
    public void DefaultTransportCannotReceiveANonseekableBinaryContentStream()
    {
        using var server = new Server((_, stream) => Reply(stream, 200));
        using var stream = new NonseekableStream();
        Assert.Throws<ArgumentException>(() =>
        {
            using var body = BinaryContent.Create(stream);
        });
        Assert.That(server.Sends, Is.Zero);
    }

    private static ChatClient Client(Server server, int? retries = null)
    {
        var options = new OpenAIClientOptions { Endpoint = server.Uri };
        if (retries.HasValue) options.RetryPolicy = new ClientRetryPolicy(retries.Value);
        return new ChatClient("synthetic", new ApiKeyCredential("synthetic"), options);
    }

    private async Task Send(ChatClient client, BinaryContent body, CancellationToken token = default)
    {
        var options = new RequestOptions { CancellationToken = token };
        if (_async) await client.CompleteChatAsync(body, options);
        else client.CompleteChat(body, options);
    }

    private static async Task<ClientResultException> ErrorFrom(Func<Task> call)
    {
        try { await call(); }
        catch (ClientResultException error) { return error; }
        Assert.Fail("Expected final HTTP failure.");
        return null;
    }

    private static async Task Cancelled(Func<Task> call)
    {
        try { await call(); }
        catch (OperationCanceledException) { return; }
        Assert.Fail("Expected caller cancellation.");
    }

    private const string Stop = "X-Should-Retry: false\r\n";

    private static void ReplyWithTruncatedBody(Stream stream, bool stop, int status = 429, string location = null, string contentType = null)
    {
        string headers = stop ? Stop : "";
        if (contentType != null) headers += $"Content-Type: {contentType}\r\n";
        if (location != null) headers += $"Location: {location}\r\n";
        stream.Write(Encoding.ASCII.GetBytes($"HTTP/1.1 {status} Test\r\n{headers}Connection: close\r\nContent-Length: 16\r\n\r\n{{"));
    }

    private static void Reply(Stream stream, int status, string id = "wire-final", string headers = "")
    {
        string body = status == 200 ? "{}" :
            "{\"error\":{\"code\":\"rate_limit_exceeded\",\"message\":\"synthetic denial\"}}";
        stream.Write(Encoding.ASCII.GetBytes(
            $"HTTP/1.1 {status} Test\r\nX-Request-ID: {id}\r\n{headers}Content-Type: application/json\r\n" +
            $"Connection: close\r\nContent-Length: {body.Length}\r\n\r\n{body}"));
    }

    // Keep the original port and allow tests to close an intentionally short response.
    private sealed class Server : IDisposable
    {
        private readonly TcpListener _listener = new(IPAddress.Loopback, 0);
        private readonly CancellationTokenSource _shutdown = new();
        private readonly Task _worker;
        private int _sends;
        public Uri Uri { get; }
        public int Sends => Volatile.Read(ref _sends);
        public ConcurrentQueue<string> Bodies { get; } = new();

        public Server(Action<int, Stream> respond)
            : this((n, stream) => { respond(n, stream); return Task.CompletedTask; })
        {
        }

        public Server(Func<int, Stream, Task> respond)
        {
            _listener.Start();
            Uri = new Uri($"http://{_listener.LocalEndpoint}/");
            _worker = Task.Run(async () =>
            {
                var token = _shutdown.Token;
                try
                {
                    while (!token.IsCancellationRequested)
                    {
                        using var client = await _listener.AcceptTcpClientAsync(token);
                        using var stream = client.GetStream();
                        using var reader = new StreamReader(stream, Encoding.ASCII);
                        // The fixture sends either a GET or a POST containing two ASCII bytes.
                        int length = 0;
                        const string prefix = "Content-Length:";
                        while (await reader.ReadLineAsync(token) is { Length: > 0 } line)
                        {
                            if (line.StartsWith(prefix, StringComparison.OrdinalIgnoreCase))
                                length = int.Parse(line.AsSpan(prefix.Length));
                        }
                        var body = new char[2];
                        if (length != 0 && (length != body.Length || await reader.ReadBlockAsync(body, token) != length))
                            throw new InvalidDataException("Unexpected request body.");
                        Bodies.Enqueue(new string(body, 0, length));
                        await respond(Interlocked.Increment(ref _sends), stream).WaitAsync(token);
                    }
                }
                catch (OperationCanceledException) when (token.IsCancellationRequested) { return; }
                finally { _listener.Stop(); }
            });
        }

        public void Dispose()
        {
            using (_shutdown)
            using (_listener)
            {
                _shutdown.Cancel();
                _worker.WaitAsync(TimeSpan.FromSeconds(5)).GetAwaiter().GetResult();
            }
        }
    }

    private sealed class NonseekableStream : MemoryStream
    {
        public override bool CanSeek => false;
    }
}
