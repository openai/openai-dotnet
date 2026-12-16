using NUnit.Framework;
using OpenAI;
using OpenAI.Chat;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Concurrent;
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
        using var server = new Server((n, context) =>
        {
            bool stop = scenario.StartsWith("stop") || scenario == "temporary-stop" && n > 1;
            if (!stop && n > 1) { Reply(context, 200); return; }
            if (stop) context.Response.Headers.Add("X-Should-Retry", "false");
            if (scenario == "stop-both-delays")
            {
                context.Response.Headers.Add("Retry-After", "30");
                context.Response.Headers.Add("Retry-After-Ms", "30000");
            }
            if (scenario == "duplicate")
            {
                context.Response.Headers.Add("X-Should-Retry", "false");
                context.Response.Headers.Add("X-Should-Retry", "false");
            }
            if (scenario == "conflict")
            {
                context.Response.Headers.Add("X-Should-Retry", "false");
                context.Response.Headers.Add("X-Should-Retry", "true");
            }
            if (scenario == "invalid") context.Response.Headers.Add("X-Should-Retry", "false, true");
            if (scenario == "uppercase") context.Response.Headers.Add("X-Should-Retry", "FALSE");
            Reply(context, 429, "wire-" + n);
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
        using var server = new Server((n, context) =>
        {
            if (n > 1) { Reply(context, 200); return; }

            var response = context.Response;
            response.StatusCode = 429;
            if (stop) response.Headers.Add("X-Should-Retry", "false");
            response.KeepAlive = false;
            response.ContentLength64 = 16;
            response.OutputStream.WriteByte((byte)'{');
            response.Close();
        });
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        IOException failure = null;
        try { await Send(Client(server), body); }
        catch (IOException error) { failure = error; }

        Assert.That(server.Sends, Is.EqualTo(stop ? 1 : 2));
        Assert.That(failure is not null, Is.EqualTo(stop));
    }

    [Test]
    public async Task PreviousResponseDoesNotSuppressAnUnrelatedPreTransportRetry()
    {
        using var server = new Server((n, context) =>
        {
            if (n == 1) context.Response.Headers.Add("X-Should-Retry", "false");
            Reply(context, n == 1 ? 429 : 200);
        });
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
        using var server = new Server((_, context) => Reply(context, 200));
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
        using var server = new Server((_, context) =>
        {
            context.Response.Headers.Add("Retry-After", "30");
            Reply(context, 429);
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
        using var server = new Server((n, context) =>
        {
            context.Response.Headers.Add("X-Should-Retry", "true");
            Reply(context, 429, "budget-" + n);
        });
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
        using var server = new Server((n, context) => Reply(context, n == 1 ? 429 : 200));
        using var stream = new MemoryStream(Encoding.UTF8.GetBytes("prefix{}"));
        stream.Position = 6;
        using var body = BinaryContent.Create(stream);
        await Send(Client(server), body);
        Assert.That(server.Bodies.ToArray(), Is.EqualTo(new[] { "{}", "{}" }));
    }

    [Test]
    public async Task TrueDoesNotCurrentlyAuthorizeAnOtherwiseNonretryable404()
    {
        using var server = new Server((_, context) =>
        {
            context.Response.Headers.Add("X-Should-Retry", "true");
            Reply(context, 404);
        });
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var error = await ErrorFrom(() => Send(Client(server), body));
        Assert.That(error.Status, Is.EqualTo(404));
        Assert.That(server.Sends, Is.EqualTo(1), "True-on-safe-404 is not implemented by this stop-only patch.");
    }

    [Test]
    public void DefaultTransportCannotReceiveANonseekableBinaryContentStream()
    {
        using var server = new Server((_, context) => Reply(context, 200));
        using var stream = new NonseekableStream();
        Assert.Throws<ArgumentException>(() => BinaryContent.Create(stream));
        Assert.That(server.Sends, Is.Zero);
    }

    private static ChatClient Client(Server server, int retries = 1)
        => new("synthetic", new ApiKeyCredential("synthetic"), new OpenAIClientOptions
        { Endpoint = server.Uri, RetryPolicy = new ClientRetryPolicy(retries) });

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

    private static void Reply(HttpListenerContext context, int status, string id = "wire-final")
    {
        context.Response.StatusCode = status;
        context.Response.Headers.Add("X-Request-ID", id);
        context.Response.ContentType = "application/json";
        byte[] bytes = Encoding.UTF8.GetBytes(status == 200 ? "{}" :
            "{\"error\":{\"code\":\"rate_limit_exceeded\",\"message\":\"synthetic denial\"}}");
        context.Response.ContentLength64 = bytes.Length;
        context.Response.OutputStream.Write(bytes);
        context.Response.Close();
    }

    private sealed class Server : IDisposable
    {
        private readonly HttpListener _listener = new();
        private readonly Task _worker;
        private int _sends;
        private int _stopping;
        public Uri Uri { get; }
        public int Sends => Volatile.Read(ref _sends);
        public ConcurrentQueue<string> Bodies { get; } = new();
        public Server(Action<int, HttpListenerContext> respond)
        {
            var port = new TcpListener(IPAddress.Loopback, 0);
            port.Start();
            int number = ((IPEndPoint)port.LocalEndpoint).Port;
            port.Stop();
            Uri = new Uri($"http://127.0.0.1:{number}/");
            _listener.Prefixes.Add(Uri.ToString());
            _listener.Start();
            _worker = Task.Run(async () =>
            {
                try
                {
                    while (Volatile.Read(ref _stopping) == 0)
                    {
                        var context = await _listener.GetContextAsync();
                        using var reader = new StreamReader(context.Request.InputStream);
                        Bodies.Enqueue(await reader.ReadToEndAsync());
                        respond(Interlocked.Increment(ref _sends), context);
                    }
                }
                catch (HttpListenerException) when (Volatile.Read(ref _stopping) != 0) { }
                catch (ObjectDisposedException) when (Volatile.Read(ref _stopping) != 0) { }
            });
        }
        public void Dispose()
        {
            Interlocked.Exchange(ref _stopping, 1);
            _listener.Close();
            Assert.That(_worker.Wait(TimeSpan.FromSeconds(5)), Is.True);
        }
    }

    private sealed class NonseekableStream : MemoryStream
    {
        public override bool CanSeek => false;
    }
}
