using NUnit.Framework;
using OpenAI.Chat;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Miscellaneous;

[TestFixture(false)]
[TestFixture(true)]
public class RetryContractTests
{
    private readonly bool _async;
    public RetryContractTests(bool async) => _async = async;

    [Test]
    public async Task CancellationBeforeDispatchSendsNothing()
    {
        using var cancellation = new CancellationTokenSource();
        cancellation.Cancel();
        using var handler = new Handler(_ => Failure());
        using var http = new HttpClient(handler);
        await ExpectCancellation(Client(http), cancellation.Token);
        Assert.That(handler.Sends, Is.Zero);
    }

    [Test]
    public async Task CancellationAtWaitUsesTheDefaultCancellableWaitAndSendsOnce()
    {
        using var cancellation = new CancellationTokenSource();
        using var handler = new Handler(_ => Failure());
        using var http = new HttpClient(handler);
        var retry = new InspectRetry(3, cancellation);
        await ExpectCancellation(Client(http, retry), cancellation.Token);
        Assert.That(handler.Sends, Is.EqualTo(1));
        Assert.That(retry.Delays.Count, Is.EqualTo(1));
        Assert.That(retry.Waits, Is.EqualTo(1));
    }

    [TestCase(0)]
    [TestCase(1)]
    [TestCase(2)]
    public async Task TrueNeverExpandsTheConfiguredAttemptBudget(int maxRetries)
    {
        using var handler = new Handler(_ => Failure("true"));
        using var http = new HttpClient(handler);
        var retry = new InspectRetry(maxRetries);
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var error = await FailureFrom(() => Send(Client(http, retry), body));
        Assert.That(error.Status, Is.EqualTo(429));
        Assert.That(handler.Sends, Is.EqualTo(maxRetries + 1));
        Assert.That(retry.Delays.Count, Is.EqualTo(maxRetries));
    }

    [Test]
    public void NonseekableBodyIsRejectedBeforeAnyDispatch()
    {
        using var stream = new NonseekableStream();
        Assert.Throws<ArgumentException>(() =>
        {
            using var body = BinaryContent.Create(stream);
        });
    }

    [Test]
    public async Task SeekableBodyReplaysTheOriginalSliceOnEveryAttempt()
    {
        var payloads = new List<string>();
        using var handler = new Handler(request =>
        {
            payloads.Add(request.Content.ReadAsStringAsync().GetAwaiter().GetResult());
            return payloads.Count == 1 ? Failure() : new HttpResponseMessage(HttpStatusCode.OK)
            { Content = new StringContent("{}") };
        });
        using var http = new HttpClient(handler);
        var retry = new InspectRetry(1);
        using var stream = new MemoryStream(System.Text.Encoding.UTF8.GetBytes("prefix{}"));
        stream.Position = 6;
        using var body = BinaryContent.Create(stream);
        await Send(Client(http, retry), body);
        Assert.That(payloads, Is.EqualTo(new[] { "{}", "{}" }));
    }

    [TestCase("2", null, 2000)]
    [TestCase("0", null, 800)]
    [TestCase("invalid", null, 800)]
    [TestCase(null, "5000", 800)]
    [TestCase("2", "5000", 2000)]
    public async Task RecordsTheExistingDependencyDelaySemantics(string seconds, string milliseconds, int expected)
    {
        using var handler = new Handler(_ => Failure(null, seconds, milliseconds));
        using var http = new HttpClient(handler);
        var retry = new InspectRetry(1);
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        await FailureFrom(() => Send(Client(http, retry), body));
        Assert.That(retry.Delays, Is.EqualTo(new[] { TimeSpan.FromMilliseconds(expected) }));
    }

    [Test]
    public async Task HttpDateDelayIsParsedByTheRealDependency()
    {
        var before = DateTimeOffset.UtcNow;
        var target = DateTimeOffset.FromUnixTimeSeconds(before.ToUnixTimeSeconds() + 3600);
        using var handler = new Handler(_ => Failure(null, target.ToString("r")));
        using var http = new HttpClient(handler);
        var retry = new InspectRetry(1);
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        await FailureFrom(() => Send(Client(http, retry), body));
        var after = DateTimeOffset.UtcNow;
        Assert.That(retry.Delays.Count, Is.EqualTo(1));
        Assert.That(retry.Delays[0], Is.InRange(target - after, target - before));
    }

    [Test]
    public async Task FalseWinsOverBothDelayHeadersWithoutSelectingAWait()
    {
        using var handler = new Handler(_ => Failure("false", "300", "300000"));
        using var http = new HttpClient(handler);
        var retry = new InspectRetry(3);
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var error = await FailureFrom(() => Send(Client(http, retry), body));
        Assert.That(error.Status, Is.EqualTo(429));
        Assert.That(handler.Sends, Is.EqualTo(1));
        Assert.That(retry.Delays, Is.Empty);
        Assert.That(retry.Waits, Is.Zero);
        Assert.That(error.GetRawResponse().Headers.TryGetValue("x-request-id", out var id), Is.True);
        Assert.That(id, Is.EqualTo("contract-final"));
    }

    private async Task ExpectCancellation(ChatClient client, CancellationToken token)
    {
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        try
        {
            await Send(client, body, new RequestOptions { CancellationToken = token });
            Assert.Fail("Expected cancellation.");
        }
        catch (OperationCanceledException)
        {
            Assert.That(token.IsCancellationRequested, Is.True);
        }
    }

    private async Task Send(ChatClient client, BinaryContent body, RequestOptions options = null)
    {
        if (_async) await client.CompleteChatAsync(body, options);
        else client.CompleteChat(body, options);
    }

    private static async Task<ClientResultException> FailureFrom(Func<Task> call)
    {
        try { await call(); }
        catch (ClientResultException error) { return error; }
        Assert.Fail("Expected final HTTP failure.");
        return null;
    }

    private static ChatClient Client(HttpClient http, ClientRetryPolicy retry = null)
        => new("synthetic", new ApiKeyCredential("synthetic"), new OpenAIClientOptions
        {
            Endpoint = new Uri("https://synthetic.invalid/v1"),
            Transport = new HttpClientPipelineTransport(http),
            RetryPolicy = retry ?? new ClientRetryPolicy(),
        });

    private static HttpResponseMessage Failure(string directive = null, string seconds = null, string milliseconds = null)
    {
        var response = new HttpResponseMessage(HttpStatusCode.TooManyRequests)
        { Content = new StringContent("{\"error\":{\"code\":\"rate_limit_exceeded\",\"message\":\"synthetic denial\"}}") };
        response.Headers.Add("x-request-id", "contract-final");
        if (directive != null) response.Headers.Add("x-should-retry", directive);
        if (seconds != null) response.Headers.TryAddWithoutValidation("Retry-After", seconds);
        if (milliseconds != null) response.Headers.Add("Retry-After-Ms", milliseconds);
        return response;
    }

    private sealed class InspectRetry : ClientRetryPolicy
    {
        private readonly CancellationTokenSource _cancel;
        public List<TimeSpan> Delays { get; } = new();
        public int Waits { get; private set; }
        public InspectRetry(int retries, CancellationTokenSource cancel = null) : base(retries) => _cancel = cancel;
        protected override TimeSpan GetNextDelay(PipelineMessage message, int tryCount)
        {
            TimeSpan delay = base.GetNextDelay(message, tryCount);
            Delays.Add(delay);
            return delay;
        }
        protected override void Wait(TimeSpan delay, CancellationToken token)
        {
            Waits++;
            if (_cancel != null) { _cancel.Cancel(); base.Wait(delay, token); }
        }
        protected override async Task WaitAsync(TimeSpan delay, CancellationToken token)
        {
            Waits++;
            if (_cancel != null) { _cancel.Cancel(); await base.WaitAsync(delay, token); }
        }
    }

    private sealed class Handler : HttpMessageHandler
    {
        private readonly Func<HttpRequestMessage, HttpResponseMessage> _response;
        public int Sends { get; private set; }
        public Handler(Func<HttpRequestMessage, HttpResponseMessage> response) => _response = response;
        protected override HttpResponseMessage Send(HttpRequestMessage request, CancellationToken token)
        { token.ThrowIfCancellationRequested(); Sends++; return _response(request); }
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken token)
        { token.ThrowIfCancellationRequested(); Sends++; return Task.FromResult(_response(request)); }
    }

    private sealed class NonseekableStream : MemoryStream
    {
        public override bool CanSeek => false;
    }
}
