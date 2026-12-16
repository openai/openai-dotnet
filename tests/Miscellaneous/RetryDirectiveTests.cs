using NUnit.Framework;
using OpenAI.Chat;
using OpenAI.Audio;
using OpenAI.Responses;
using System.IO;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Miscellaneous;

[TestFixture(false)]
[TestFixture(true)]
public class RetryDirectiveTests
{
    private readonly bool _isAsync;

    public RetryDirectiveTests(bool isAsync) => _isAsync = isAsync;

    [TestCase(false)]
    [TestCase(true)]
    public async Task FalseStopsBeforeSelectingAnyDelayAndPreservesError(bool includeDelay)
    {
        using var handler = new SyntheticHandler(_ => Denied("false", includeDelay, "final"));
        using var httpClient = new HttpClient(handler);
        var retry = new ObservedRetryPolicy();
        var client = CreateClient(httpClient, retry);
        ClientResultException error = await CaptureError(client);
        Assert.That(handler.Sends, Is.EqualTo(1));
        Assert.That(retry.DelaysSelected, Is.Zero);
        AssertError(error, "final");
    }

    [Test]
    public async Task TemporaryThenFalseReturnsSecondError()
    {
        using var handler = new SyntheticHandler(attempt =>
            Denied(attempt == 1 ? null : "false", true, attempt == 1 ? "first" : "final"));
        using var httpClient = new HttpClient(handler);
        var retry = new ObservedRetryPolicy();
        ClientResultException error = await CaptureError(CreateClient(httpClient, retry));
        Assert.That(handler.Sends, Is.EqualTo(2));
        Assert.That(retry.DelaysSelected, Is.EqualTo(1));
        AssertError(error, "final");
    }

    [TestCase(null)]
    [TestCase("invalid")]
    [TestCase("FALSE")]
    public async Task MissingOrInvalidDirectiveKeepsTemporaryRetries(string directive)
    {
        using var handler = new SyntheticHandler(attempt => attempt == 1
            ? Denied(directive, false, "first")
            : new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent("{}") });
        using var httpClient = new HttpClient(handler);
        var retry = new ObservedRetryPolicy();
        ChatClient client = CreateClient(httpClient, retry);
        using BinaryContent body = BinaryContent.Create(BinaryData.FromString("{}"));
        ClientResult result = _isAsync
            ? await client.CompleteChatAsync(body)
            : client.CompleteChat(body);
        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(handler.Sends, Is.EqualTo(2));
        Assert.That(retry.DelaysSelected, Is.EqualTo(1));
    }

    [TestCase("true")]
    [TestCase("false")]
    public async Task SplitDirectivesDoNotStopTheFirstRetry(string contentDirective)
    {
        using var handler = new SyntheticHandler(attempt =>
        {
            var response = Denied("false", false, attempt == 1 ? "first" : "final");
            if (attempt == 1)
                response.Content.Headers.Add("X-Should-Retry", contentDirective);
            return response;
        });
        using var httpClient = new HttpClient(handler);
        var retry = new ObservedRetryPolicy();
        var error = await CaptureError(CreateClient(httpClient, retry));
        Assert.That(handler.Sends, Is.EqualTo(2));
        Assert.That(retry.DelaysSelected, Is.EqualTo(1));
        AssertError(error, "final");
    }

    [Test]
    public async Task DisabledRetriesRemainDisabled()
    {
        using var handler = new SyntheticHandler(_ => Denied("true", false, "final"));
        using var httpClient = new HttpClient(handler);
        var retry = new ObservedRetryPolicy(0);
        await CaptureError(CreateClient(httpClient, retry));
        Assert.That(handler.Sends, Is.EqualTo(1));
        Assert.That(retry.DelaysSelected, Is.Zero);
    }

    [Test]
    public async Task MultipartFalsePreservesTheFinalError()
    {
        using var handler = new SyntheticHandler(_ => Denied("false", true, "multipart"));
        using var httpClient = new HttpClient(handler);
        var retry = new ObservedRetryPolicy();
        var client = new AudioClient("synthetic-model", new ApiKeyCredential("synthetic-key"), CreateOptions(httpClient, retry));
        using var audio = new MemoryStream(new byte[] { 1, 2, 3 });
        ClientResultException error = await CaptureFailure(async () =>
        {
            if (_isAsync)
                await client.TranscribeAudioAsync(audio, "synthetic.wav");
            else
                client.TranscribeAudio(audio, "synthetic.wav");
        });
        Assert.That(handler.Sends, Is.EqualTo(1));
        Assert.That(retry.DelaysSelected, Is.Zero);
        AssertError(error, "multipart");
    }

    [Test]
    public async Task PreStreamFalsePreservesTheFinalError()
    {
        using var handler = new SyntheticHandler(_ => Denied("false", true, "prestream"));
        using var httpClient = new HttpClient(handler);
        var retry = new ObservedRetryPolicy();
        ChatClient client = CreateClient(httpClient, retry);
        ClientResultException error = await CaptureFailure(async () =>
        {
            if (_isAsync)
            {
                await foreach (var update in client.CompleteChatStreamingAsync(new UserChatMessage("synthetic")))
                    Assert.Fail("No stream content should start.");
            }
            else
            {
                foreach (var update in client.CompleteChatStreaming(new UserChatMessage("synthetic")))
                    Assert.Fail("No stream content should start.");
            }
        });
        Assert.That(handler.Sends, Is.EqualTo(1));
        Assert.That(retry.DelaysSelected, Is.Zero);
        AssertError(error, "prestream");
    }

    [TestCase(false)]
    [TestCase(true)]
    public async Task OperationClassifierKeepsItsErrorDecision(bool treats429AsSuccess)
    {
        using var handler = new SyntheticHandler(_ => Denied("false", true, "classifier"));
        using var httpClient = new HttpClient(handler);
        var retry = new ObservedRetryPolicy();
        ChatClient client = CreateClient(httpClient, retry);
        ushort[] successCodes = treats429AsSuccess ? new ushort[] { 429 } : new ushort[] { 202 };
        var classifier = PipelineMessageClassifier.Create(successCodes);
        using PipelineMessage message = client.Pipeline.CreateMessage(new Uri("https://synthetic.invalid/v1"), "POST", classifier);
        if (_isAsync)
            await client.Pipeline.SendAsync(message);
        else
            client.Pipeline.Send(message);
        Assert.That(handler.Sends, Is.EqualTo(1));
        Assert.That(message.Response.IsError, Is.EqualTo(!treats429AsSuccess));
        Assert.That(retry.DelaysSelected, Is.Zero);
    }

    [Test]
    public async Task ResponsesPreStreamFalsePreservesTheFinalError()
    {
        using var handler = new SyntheticHandler(_ => Denied("false", true, "responses"));
        using var httpClient = new HttpClient(handler);
        var retry = new ObservedRetryPolicy();
        var client = new ResponsesClient(new ApiKeyCredential("synthetic-key"), new ResponsesClientOptions
        {
            Endpoint = new Uri("https://synthetic.invalid/v1"),
            Transport = new HttpClientPipelineTransport(httpClient),
            RetryPolicy = retry,
        });
        ClientResultException error = await CaptureFailure(async () =>
        {
            if (_isAsync)
                await client.CreateResponseStreamingAsync("synthetic-model", "synthetic");
            else
            {
                using BinaryContent body = BinaryContent.Create(BinaryData.FromString("{\"model\":\"synthetic-model\",\"input\":\"synthetic\",\"stream\":true}"));
                client.CreateResponse(body, new RequestOptions { BufferResponse = false });
            }
        });
        Assert.That(handler.Sends, Is.EqualTo(1));
        Assert.That(retry.DelaysSelected, Is.Zero);
        AssertError(error, "responses");
    }

    private static ChatClient CreateClient(HttpClient httpClient, ClientRetryPolicy retry)
        => new ChatClient("synthetic-model", new ApiKeyCredential("synthetic-key"), CreateOptions(httpClient, retry));

    private static OpenAIClientOptions CreateOptions(HttpClient httpClient, ClientRetryPolicy retry)
        => new OpenAIClientOptions
        {
            Endpoint = new Uri("https://synthetic.invalid/v1"),
            Transport = new HttpClientPipelineTransport(httpClient),
            RetryPolicy = retry,
        };

    private async Task<ClientResultException> CaptureError(ChatClient client)
    {
        using BinaryContent body = BinaryContent.Create(BinaryData.FromString("{}"));
        return await CaptureFailure(async () =>
        {
            if (_isAsync)
                await client.CompleteChatAsync(body);
            else
                client.CompleteChat(body);
        });
    }

    private static async Task<ClientResultException> CaptureFailure(Func<Task> call)
    {
        try
        {
            await call();
        }
        catch (ClientResultException error)
        {
            return error;
        }
        Assert.Fail("Expected the final synthetic HTTP error.");
        return null;
    }

    private static void AssertError(ClientResultException error, string requestId)
    {
        Assert.That(error.Status, Is.EqualTo(429));
        Assert.That(error.Message, Does.Contain("rate_limit_exceeded").And.Contain("synthetic denial"));
        Assert.That(error.GetRawResponse().Content.ToString(), Does.Contain("synthetic denial"));
        Assert.That(error.GetRawResponse().Headers.TryGetValue("x-request-id", out string actualId), Is.True);
        Assert.That(actualId, Is.EqualTo(requestId));
    }

    private static HttpResponseMessage Denied(string directive, bool delay, string requestId)
    {
        var response = new HttpResponseMessage(HttpStatusCode.TooManyRequests)
        {
            Content = new StringContent("{\"error\":{\"type\":\"rate_limit_error\",\"code\":\"rate_limit_exceeded\",\"message\":\"synthetic denial\"}}"),
        };
        response.Headers.Add("x-request-id", requestId);
        if (directive is not null)
            response.Headers.Add("x-should-retry", directive);
        if (delay)
            response.Headers.Add("Retry-After-Ms", "1");
        return response;
    }

    private sealed class ObservedRetryPolicy : ClientRetryPolicy
    {
        public int DelaysSelected { get; private set; }
        public ObservedRetryPolicy(int maxRetries = 3) : base(maxRetries) { }
        protected override TimeSpan GetNextDelay(PipelineMessage message, int tryCount)
        {
            DelaysSelected++;
            return TimeSpan.Zero;
        }
    }

    private sealed class SyntheticHandler : HttpMessageHandler
    {
        private readonly Func<int, HttpResponseMessage> _response;
        public int Sends { get; private set; }
        public SyntheticHandler(Func<int, HttpResponseMessage> response) => _response = response;
        protected override HttpResponseMessage Send(HttpRequestMessage request, CancellationToken token)
        {
            token.ThrowIfCancellationRequested();
            return _response(++Sends);
        }
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken token)
            => Task.FromResult(Send(request, token));
    }
}
