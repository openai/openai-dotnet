using NUnit.Framework;
using OpenAI.Chat;
using OpenAI.Responses;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Miscellaneous;

[TestFixture(false)]
[TestFixture(true)]
public class DefaultTransportRetryContractTests
{
    private readonly bool _async;
    public DefaultTransportRetryContractTests(bool async) => _async = async;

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
            string headers = stop ? Stop : "";
            stream.Write(Encoding.ASCII.GetBytes(
                $"HTTP/1.1 429 Test\r\n{headers}Connection: close\r\nContent-Length: 16\r\n\r\n{{"));
        });
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        IOException failure = null;
        try { await Send(Client(server), body); }
        catch (IOException error) { failure = error; }

        Assert.That(server.Sends, Is.EqualTo(stop ? 1 : 2));
        Assert.That(failure is not null, Is.EqualTo(stop));
    }

    [TestCase("stop")]
    [TestCase("truncated")]
    [TestCase("earlier-failure")]
    [TestCase("transient")]
    public async Task ResumedPostHonorsOnlyTheCurrentDenial(string scenario)
    {
        bool stop = scenario != "transient";
        bool truncated = scenario is "truncated" or "earlier-failure";
        using var server = new Server((n, stream) =>
        {
            if (n == 1) StartStream(stream);
            else if (n == 2)
            {
                Reply(stream, 429, "resumed", stop ? Stop : "", truncated);
            }
            else FinishStream(stream);
        });
        var clientOptions = new ResponsesClientOptions { Endpoint = server.Uri };
        IOException earlierFailure = null;
        if (scenario == "earlier-failure")
        {
            // Fail once before dispatch, then read the short error body inside
            // the retry policy. It reports both failures in an aggregate.
            clientOptions.AddPolicy(new TestPipelinePolicy(message =>
            {
                if (earlierFailure is null && message.Request.Headers.TryGetValue("Last-Event-ID", out _))
                {
                    earlierFailure = new IOException("Failure before reconnect");
                    throw earlierFailure;
                }
                if (message.Response?.Status == 429)
                    message.Response.BufferContent(message.CancellationToken);
            }), PipelinePosition.PerTry);
        }
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        using var events = new MemoryStream();
        ClientResultException denial = null;
        try { await CopyEvents(clientOptions, events, timeout.Token); }
        catch (ClientResultException error) { denial = error; }

        string delivered = Encoding.ASCII.GetString(events.ToArray());
        Assert.That(delivered, Does.Contain("data: first"));
        Assert.That(server.Sends, Is.EqualTo(stop ? 2 : 3));
        if (stop)
        {
            Assert.That(denial?.Status, Is.EqualTo(429));
            Assert.That(denial.GetRawResponse().Headers.TryGetValue("x-request-id", out var id), Is.True);
            Assert.That(id, Is.EqualTo("resumed"));
            if (scenario == "earlier-failure")
            {
                var history = (AggregateException)denial.InnerException;
                Assert.That(history.InnerExceptions, Has.Count.EqualTo(2));
                Assert.That(history.InnerExceptions[0], Is.SameAs(earlierFailure));
                Assert.That(history.InnerExceptions[1], Is.InstanceOf<IOException>());
            }
            else if (truncated) Assert.That(denial.InnerException, Is.InstanceOf<IOException>());
            else Assert.That(denial.GetRawResponse().Content.ToString(), Does.Contain("synthetic denial"));
        }
        else
        {
            Assert.That(denial, Is.Null);
            Assert.That(delivered, Does.Contain("data: last"));
        }
    }

    [TestCase(true)]
    [TestCase(false)]
    public async Task CallerCanCancelAStalledReconnectDenial(bool beforeRead)
    {
        using var finished = new ManualResetEventSlim();
        using var server = new Server((n, stream) =>
        {
            if (n == 1) StartStream(stream);
            else
            {
                Reply(stream, 429, headers: Stop, truncated: true);
                if (!finished.Wait(TimeSpan.FromSeconds(5)))
                    throw new TimeoutException("Cancellation did not interrupt the stalled denial.");
            }
        });
        using var caller = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var options = new ResponsesClientOptions { Endpoint = server.Uri };
        options.AddPolicy(new TestPipelinePolicy(message =>
        {
            if (message.Response?.Status != 429) return;
            if (beforeRead) caller.Cancel();
            else caller.CancelAfter(TimeSpan.FromMilliseconds(150));
        }), PipelinePosition.PerTry);

        using var events = new MemoryStream();
        try { await Assert.CatchAsync<OperationCanceledException>(() => CopyEvents(options, events, caller.Token)); }
        finally { finished.Set(); }
        Assert.That(caller.IsCancellationRequested, Is.True);
        Assert.That(Encoding.ASCII.GetString(events.ToArray()), Does.Contain("data: first"));
        Assert.That(server.Sends, Is.EqualTo(2));
    }

    [TestCase(200, "application/json", true)]
    [TestCase(302, "application/json", true)]
    [TestCase(200, "Text/Event-Stream; charset=utf-8", false)]
    public async Task EarlyBodyReadFailureStopsOnlyRejectedReconnects(int status, string contentType, bool rejected)
    {
        using var server = new Server((n, stream) =>
        {
            if (n == 1) StartStream(stream);
            else if (n == 2) stream.Write(Encoding.ASCII.GetBytes(
                $"HTTP/1.1 {status} Test\r\n{Stop}Content-Type: {contentType}\r\n" +
                "X-Request-ID: short\r\nConnection: close\r\nContent-Length: 16\r\n\r\n{"));
            else FinishStream(stream);
        });
        var options = new ResponsesClientOptions { Endpoint = server.Uri };
        options.AddPolicy(new TestPipelinePolicy(message =>
        {
            if (message.Request.Headers.TryGetValue("Last-Event-ID", out _))
                message.BufferResponse = true;
        }), PipelinePosition.PerTry);
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        using var events = new MemoryStream();
        ClientResultException failure = null;
        try { await CopyEvents(options, events, timeout.Token); }
        catch (ClientResultException error) { failure = error; }

        Assert.That(server.Sends, Is.EqualTo(rejected ? 2 : 3));
        string delivered = Encoding.ASCII.GetString(events.ToArray());
        Assert.That(delivered, Does.Contain("data: first"));
        if (rejected)
        {
            Assert.That(failure, Is.Not.Null);
            Assert.That(failure.Status, Is.EqualTo(status));
            Assert.That(failure.GetRawResponse().Headers.TryGetValue("x-request-id", out var id), Is.True);
            Assert.That(id, Is.EqualTo("short"));
            Assert.That(failure.InnerException, Is.InstanceOf<IOException>());
        }
        else
        {
            Assert.That(failure, Is.Null);
            Assert.That(delivered, Does.Contain("data: last"));
        }
    }

    private async Task CopyEvents(ResponsesClientOptions clientOptions, Stream events, CancellationToken token)
    {
        var client = new ResponsesClient(new ApiKeyCredential("synthetic"), clientOptions);
        var options = new RequestOptions { BufferResponse = false, CancellationToken = token };
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var result = _async ? await client.CreateResponseAsync(body, options) : client.CreateResponse(body, options);
        using var response = result.GetRawResponse();
        if (_async) await response.ContentStream.CopyToAsync(events, token);
        else response.ContentStream.CopyTo(events);
    }

    // The successful response's directive must not prevent resumption.
    private static void StartStream(Stream stream) => stream.Write(Encoding.ASCII.GetBytes(
        $"HTTP/1.1 200 OK\r\n{Stop}Content-Type: text/event-stream\r\n" +
        "Content-Length: 100\r\nConnection: close\r\n\r\nid: cursor\nretry: 0\ndata: first\n\n"));

    private static void FinishStream(Stream stream) => stream.Write(
        "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nConnection: close\r\n\r\ndata: last\n\n"u8);

    [Test]
    public async Task IndependentPostWithACallerSuppliedCursorPreservesNoThrow()
    {
        using var server = new Server((n, stream) => Reply(stream, n == 1 ? 200 : 429, headers: Stop));
        var client = new ResponsesClient(new ApiKeyCredential("synthetic"), new ResponsesClientOptions { Endpoint = server.Uri });
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var options = new RequestOptions { BufferResponse = false, ErrorOptions = ClientErrorBehaviors.NoThrow, CancellationToken = timeout.Token };
        options.SetHeader("Last-Event-ID", "cursor");

        foreach (int status in new[] { 200, 429 })
        {
            using var body = BinaryContent.Create(BinaryData.FromString("{}"));
            var result = _async ? await client.CreateResponseAsync(body, options) : client.CreateResponse(body, options);
            using var response = result.GetRawResponse();
            Assert.That(response.Status, Is.EqualTo(status));
        }
        Assert.That(server.Sends, Is.EqualTo(2));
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

    private static ChatClient Client(Server server, int? retries = null)
    {
        var options = new OpenAIClientOptions { Endpoint = server.Uri };
        if (retries.HasValue) options.RetryPolicy = new ClientRetryPolicy(retries.Value);
        return new ChatClient("synthetic", new ApiKeyCredential("synthetic"), options);
    }

    private async Task Send(ChatClient client, BinaryContent body)
    {
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var options = new RequestOptions { CancellationToken = timeout.Token };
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

    private const string Stop = "X-Should-Retry: false\r\n";

    private static void Reply(Stream stream, int status, string id = "wire-final", string headers = "", bool truncated = false)
    {
        string body = status == 200 ? "{}" :
            "{\"error\":{\"code\":\"rate_limit_exceeded\",\"message\":\"synthetic denial\"}}";
        stream.Write(Encoding.ASCII.GetBytes(
            $"HTTP/1.1 {status} Test\r\nX-Request-ID: {id}\r\n{headers}Content-Type: application/json\r\n" +
            $"Connection: close\r\nContent-Length: {body.Length}\r\n\r\n{(truncated ? "{" : body)}"));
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

        public Server(Action<int, Stream> respond)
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
                        string request = await reader.ReadLineAsync(token);
                        if (request is null || !request.StartsWith("POST ", StringComparison.Ordinal))
                            throw new InvalidDataException("Expected a POST.");
                        while (await reader.ReadLineAsync(token) is { Length: > 0 })
                        {
                            // Skip the remaining request headers.
                        }

                        // All requests in this fixture contain the same two ASCII bytes.
                        var body = new char[2];
                        if (await reader.ReadBlockAsync(body, token) != body.Length || new string(body) != "{}")
                            throw new InvalidDataException("Unexpected request body.");
                        respond(Interlocked.Increment(ref _sends), stream);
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
}
