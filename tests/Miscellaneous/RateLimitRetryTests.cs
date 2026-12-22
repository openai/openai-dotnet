using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;
using OpenAI.Audio;
using OpenAI.Chat;
using OpenAI.Responses;
using OpenAI.Tests.Utility;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Net.Http;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using static OpenAI.Tests.Utility.RetryTestHandler;

namespace OpenAI.Tests.Miscellaneous;

[TestFixture(false)]
[TestFixture(true)]
public class RateLimitRetryTests(bool isAsync)
{
    [TestCase("default")]
    [TestCase("policy")]
    [TestCase("budget")]
    [Repeat(32)]
    public async Task FullServerDelaySurvivesAnEarlyTimerWake(string setting)
    {
        var clock = new System.Diagnostics.Stopwatch();
        using var handler = new RetryTestHandler(n =>
        {
            if (n == 1)
            {
                var denial = Response(n, milliseconds: "1", seconds: setting == "default" ? "1" : null);
                clock.Start();
                return denial;
            }
            return clock.ElapsedMilliseconds >= 1 ? Response(n, 200) : Response(n, directive: "false");
        });
        using var http = new HttpClient(handler);
        var options = Options(http, setting == "policy" ? new OpenAIRetryPolicy(1) : null);
        if (setting == "budget") options.SetRetryBudget(TimeSpan.FromSeconds(10));

        using var response = (await Send(isAsync, options)).GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(200));
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
    }

    [TestCase(1)]
    [TestCase(2)]
    public async Task DefaultPolicyStopsOnTheMarkedAttempt(int stopAt)
    {
        using var handler = new RetryTestHandler(n =>
            n < stopAt ? Response(n, milliseconds: "1") : Response(n, directive: "false", milliseconds: "100", seconds: "1"));
        using var http = new HttpClient(handler);

        AssertDenial(await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, Options(http))), stopAt);
        Assert.That(handler.Requests, Has.Count.EqualTo(stopAt));
    }

    [TestCase("multipart")]
    [TestCase("stream")]
    [TestCase("get")]
    public async Task DefaultPolicyStopsBeforeRetryingOtherOperations(string operation)
    {
        using var handler = new RetryTestHandler(n => Response(n, directive: "false", milliseconds: "1"));
        using var http = new HttpClient(handler);
        var client = new OpenAIClient(new ApiKeyCredential("test"), Options(http));

        var error = await Assert.ThrowsAsync<ClientResultException>(async () =>
        {
            if (operation == "multipart")
            {
                using var audio = new MemoryStream([1, 2, 3]);
                var audioClient = client.GetAudioClient("test-model");
                if (isAsync) await audioClient.TranscribeAudioAsync(audio, "test.wav");
                else audioClient.TranscribeAudio(audio, "test.wav");
            }
            else if (operation == "stream")
            {
                using BinaryContent body = BinaryContent.Create(BinaryData.FromString("""{"model":"test-model","input":"test","stream":true}"""));
                var request = new RequestOptions { BufferResponse = false };
                var responses = client.GetResponsesClient();
                if (isAsync) await responses.CreateResponseAsync(body, request);
                else responses.CreateResponse(body, request);
            }
            else
            {
                var models = client.GetOpenAIModelClient();
                if (isAsync) await models.GetModelAsync("test-model");
                else models.GetModel("test-model");
            }
        });

        AssertDenial(error, 1);
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
    }

    [TestCase("stop")]
    [TestCase("truncated")]
    [TestCase("buffered-truncated")]
    [TestCase("late-buffered")]
    [TestCase("late-raw")]
    [TestCase("derived-policy")]
    [TestCase("veto")]
    [TestCase("transient")]
    public async Task StreamReconnectKeepsTheCurrentDenial(string scenario)
    {
        bool late = scenario is "late-buffered" or "late-raw";
        bool interrupted = late || scenario is "truncated" or "buffered-truncated";
        using var handler = new RetryTestHandler(n =>
        {
            if (n != 2) return EventStream(n);
            var denial = Response(n, directive: late || scenario is "transient" or "veto" ? null : "false", milliseconds: "1");
            if (interrupted)
            {
                denial.Content = new StreamContent(new InterruptedStream("{"u8.ToArray()));
            }
            return denial;
        });
        using var http = new HttpClient(handler);
        var options = Options(http, scenario == "derived-policy" ? new RecordingPolicy() : null);
        if (scenario == "veto")
        {
            options.RetryPolicy = new VetoPolicy(isAsync);
            options.SetRetryBudget(TimeSpan.FromSeconds(60));
        }
        var client = new OpenAIClient(new ApiKeyCredential("test"), options).GetResponsesClient();
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var request = new RequestOptions { BufferResponse = false };
        bool delayed = false;
        if (late || scenario == "buffered-truncated")
        {
            request.SetRetryDeadline(DateTimeOffset.UtcNow.AddSeconds(late ? 1 : 60));
            bool raw = scenario == "late-raw";
            int seen = 0;
            request.AddPolicy(new TestPipelinePolicy(message =>
            {
                message.BufferResponse = !raw && message.Request.Headers.TryGetValue("Last-Event-ID", out _);
                // Only the raw response also returns from transport before
                // the next attempt. The buffered read throws instead.
                if (late && message.Response?.Status == 429 && ++seen == (raw ? 2 : 1))
                {
                    delayed = true;
                    Thread.Sleep(1050);
                }
            }), PipelinePosition.BeforeTransport);
        }
        var result = isAsync ? await client.CreateResponseAsync(body, request) : client.CreateResponse(body, request);
        using var response = result.GetRawResponse();
        using var events = new MemoryStream();
        async Task Read()
        {
            if (isAsync) await response.ContentStream.CopyToAsync(events);
            else response.ContentStream.CopyTo(events);
        }

        if (scenario == "transient")
        {
            await Read();
            Assert.That(handler.Requests, Has.Count.EqualTo(3));
            Assert.That(BinaryData.FromBytes(events.ToArray()).ToString(), Does.Contain("data: last"));
        }
        else
        {
            var error = await Assert.ThrowsAsync<ClientResultException>(Read);
            Assert.That(handler.Requests, Has.Count.EqualTo(2));
            if (interrupted)
            {
                Assert.That(error.Status, Is.EqualTo(429));
                Assert.That(error.GetRawResponse().Headers.TryGetValue("x-request-id", out string id), Is.True);
                Assert.That(id, Is.EqualTo("req_2"));
                Assert.That(error.InnerException, Is.InstanceOf<IOException>());
            }
            else
            {
                AssertDenial(error, 2);
            }
        }
        Assert.That(delayed, Is.EqualTo(late));
        Assert.That(BinaryData.FromBytes(events.ToArray()).ToString(), Does.Contain("data: first"));
    }

    [TestCase("25", "1", 25)]
    [TestCase("0", "1", 0)]
    [TestCase("0.5", "1", 1)]
    [TestCase("not-a-delay", "2", 2000)]
    [TestCase("\u00a01\u00a0", "90", 90000)]
    [TestCase("1\0", "90", 90000)]
    [TestCase("-1", "1.5", 1500)]
    [TestCase(null, "90", 90000)]
    [TestCase(null, "300", 300000)]
    [TestCase(null, "301", 301000)]
    [TestCase("300001", "301", 300001)]
    [TestCase("2147483647", "2147484", int.MaxValue)]
    [TestCase("8000", null, 8000)]
    public async Task UsesServerDelayEvenWithAShorterNetworkTimeout(string ms, string seconds, int expectedMs)
    {
        using var handler = new RetryTestHandler(n => n == 1
            ? Response(n, milliseconds: ms, seconds: seconds, body: seconds == "300"
                ? """{"error":{"type":"resource_unavailable","code":"flex_unavailable","message":"Try again later"}}"""
                : ErrorBody)
            : Response(n, 200));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy();
        var options = Options(http, policy);
        options.NetworkTimeout = TimeSpan.FromSeconds(10);

        var result = await Send(isAsync, options);
        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
        Assert.That(handler.Requests[1], Is.EqualTo(handler.Requests[0]));
        TimeSpan[] expected = expectedMs == 0 ? [] : [TimeSpan.FromMilliseconds(expectedMs)];
        Assert.That(policy.Waits, Is.EqualTo(expected));
    }

    [TestCase(true)]
    [TestCase(false)]
    public async Task BudgetCanExpireDuringRetryPreparation(bool buffered)
    {
        using var body = new TrackingStream(Encoding.UTF8.GetBytes(ErrorBody));
        using var handler = new RetryTestHandler(n => ResponseWithStream(n, body));
        using var http = new HttpClient(handler);
        var options = Options(http);
        options.SetRetryBudget(TimeSpan.FromSeconds(1));
        var request = new RequestOptions { BufferResponse = buffered, ErrorOptions = ClientErrorBehaviors.NoThrow };
        int calls = 0;
        request.AddPolicy(new TestPipelinePolicy(_ =>
        {
            // Called before and after each transport invocation.
            if (++calls == 3)
            {
                if (!buffered) Assert.That(body.IsDisposed, Is.True);
                Thread.Sleep(1050);
            }
        }), PipelinePosition.BeforeTransport);

        using var response = (await Send(isAsync, options, request)).GetRawResponse();
        Assert.That(calls, Is.EqualTo(4));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
        Assert.That(response.Status, Is.EqualTo(429));
        Assert.That(response.Headers.TryGetValue("x-request-id", out string id), Is.True);
        Assert.That(id, Is.EqualTo("req_1"));
        using var bytes = new MemoryStream();
        if (isAsync)
        {
            await response.ContentStream.CopyToAsync(bytes);
        }
        else
        {
            response.ContentStream.CopyTo(bytes);
        }
        Assert.That(bytes.ToArray(), Is.EqualTo(Encoding.UTF8.GetBytes(ErrorBody)));
    }

    [TestCase(false)]
    [TestCase(true)]
    public async Task ReleaseRawDenialBeforeWaiting(bool budgeted)
    {
        using var body = new TrackingStream(Encoding.UTF8.GetBytes(ErrorBody));
        using var handler = new RetryTestHandler(n => n == 1 ? ResponseWithStream(n, body) : Response(n, 200));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy { OnWait = () => Assert.That(body.IsDisposed, Is.True) };
        var options = Options(http, policy);
        if (budgeted) options.SetRetryBudget(TimeSpan.FromSeconds(1));

        using var response = (await Send(isAsync, options, new RequestOptions { BufferResponse = false })).GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(200));
        if (!budgeted) Assert.That(body.BytesRead, Is.Zero);
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
    }

    [Test]
    public async Task LimitTheOptionalCopyWithoutDecliningTheRetry()
    {
        using var body = new TrackingStream(new byte[5 * 1024 * 1024]);
        using var handler = new RetryTestHandler(n => n == 1 ? ResponseWithStream(n, body) : Response(n, 200));
        using var http = new HttpClient(handler);
        var options = Options(http);
        options.SetRetryBudget(TimeSpan.FromSeconds(10));
        using var result = (await Send(isAsync, options, new RequestOptions { BufferResponse = false })).GetRawResponse();
        Assert.That(body.IsDisposed, Is.True);
        Assert.That(body.BytesRead, Is.LessThanOrEqualTo(4 * 1024 * 1024 + 1)); // One byte can establish overflow.
        Assert.That(result.Status, Is.EqualTo(200));
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
    }

    [Test]
    public async Task RequestCanSaveALargerErrorForALateWake()
    {
        var bytes = Encoding.UTF8.GetBytes(new string(' ', 4 * 1024 * 1024) + ErrorBody);
        using var body = new AvailableBody(bytes);
        using var handler = new RetryTestHandler(n => ResponseWithStream(n, body));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy { OnWait = () => Thread.Sleep(550) };
        var options = Options(http, policy);
        options.SetRetryBudget(TimeSpan.FromSeconds(10), maxSavedErrorBytes: 0);
        var request = new RequestOptions { BufferResponse = false };
        request.SetRetryDeadline(DateTimeOffset.UtcNow.AddMilliseconds(500), maxSavedErrorBytes: bytes.Length);

        var error = await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options, request));
        using var response = error.GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(429));
        Assert.That(response.Headers.TryGetValue("x-request-id", out string id), Is.True);
        Assert.That(id, Is.EqualTo("req_1"));
        Assert.That(response.Content.ToMemory().Span.SequenceEqual(bytes), Is.True);
        Assert.That(error.Message, Does.Contain("insufficient_quota"));
        Assert.That(policy.Waits, Has.Count.EqualTo(1));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
    }

    [Test]
    public async Task LateRefusalDoesNotParseAnIncompleteError()
    {
        using var body = new AvailableBody(Encoding.UTF8.GetBytes(ErrorBody + "!"));
        using var handler = new RetryTestHandler(n => ResponseWithStream(n, body));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy { OnWait = () => Thread.Sleep(550) };
        var options = Options(http, policy);
        options.SetRetryBudget(TimeSpan.FromMilliseconds(500), Encoding.UTF8.GetByteCount(ErrorBody));

        var error = await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options, new RequestOptions { BufferResponse = false }));
        using var response = error.GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(429));
        Assert.That(response.Headers.TryGetValue("x-request-id", out string id), Is.True);
        Assert.That(id, Is.EqualTo("req_1"));
        Assert.That(error.Message, Does.Not.Contain("insufficient_quota"));
        Assert.That(response.Content.ToMemory().Length, Is.Zero);
        Assert.That(policy.Waits, Has.Count.EqualTo(1));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
    }

    private sealed class AvailableBody(byte[] bytes) : MemoryStream(bytes)
    {
        public override bool CanSeek => false;
    }

    [Test]
    public async Task RequestDeadlineInheritsZeroByteLimit()
    {
        using var body = new TrackingStream(Encoding.UTF8.GetBytes(ErrorBody));
        using var handler = new RetryTestHandler(n => n == 1 ? ResponseWithStream(n, body) : Response(n, 200));
        using var http = new HttpClient(handler);
        var options = Options(http);
        options.SetRetryBudget(TimeSpan.FromSeconds(10), maxSavedErrorBytes: 0);
        var request = new RequestOptions { BufferResponse = false };
        request.SetRetryDeadline(DateTimeOffset.UtcNow.AddSeconds(5));

        using var response = (await Send(isAsync, options, request)).GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(200));
        Assert.That(body.BytesRead, Is.Zero);
        Assert.That(body.IsDisposed, Is.True);
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
    }

    [Test]
    public void RejectNegativeByteLimits()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => new OpenAIClientOptions().SetRetryBudget(TimeSpan.Zero, -1));
        Assert.Throws<ArgumentOutOfRangeException>(() => new RequestOptions().SetRetryDeadline(DateTimeOffset.UtcNow, -1));
    }

    [Test]
    public async Task PendingReadCannotBlockOrOverwriteTheRetainedError()
    {
        using var body = new PendingRead();
        using var handler = new RetryTestHandler(n => ResponseWithStream(n, body));
        using var http = new HttpClient(handler);
        var options = Options(http, new RecordingPolicy { OnWait = () => Thread.Sleep(1050) });
        options.SetRetryBudget(TimeSpan.FromSeconds(1));
        var request = new RequestOptions { BufferResponse = false, ErrorOptions = ClientErrorBehaviors.NoThrow };

        var call = Task.Run(() => Send(isAsync, options, request));
        try
        {
            using var response = (await call.WaitAsync(TimeSpan.FromSeconds(5))).GetRawResponse();
            Assert.That(body.CanRead, Is.False);
            body.Finish();
            Assert.That(response.Status, Is.EqualTo(429));
            Assert.That(response.Headers.TryGetValue("x-request-id", out string id), Is.True);
            Assert.That(id, Is.EqualTo("req_1"));
            Assert.That((await response.BufferContentAsync()).ToMemory().Length, Is.Zero);
            Assert.That(handler.Requests, Has.Count.EqualTo(1));
        }
        finally
        {
            body.Finish();
        }
    }

    [Test]
    public async Task CancellationInterruptsATerminalStreamingDenialWithoutABudget()
    {
        using var abort = new CancellationTokenSource();
        using var body = new PendingRead(abort.Cancel);
        using var handler = new RetryTestHandler(n =>
        {
            var denial = ResponseWithStream(n, body);
            denial.Headers.Add("x-should-retry", "false");
            return denial;
        });
        using var http = new HttpClient(handler);
        var client = new ChatClient("test-model", new ApiKeyCredential("test"), Options(http));
        ChatMessage[] messages = [new UserChatMessage("test")];

        await Assert.CatchAsync<OperationCanceledException>(async () =>
        {
            if (isAsync)
            {
                await using var events = client.CompleteChatStreamingAsync(messages, cancellationToken: abort.Token).GetAsyncEnumerator();
                await events.MoveNextAsync();
            }
            else
            {
                using var events = client.CompleteChatStreaming(messages, cancellationToken: abort.Token).GetEnumerator();
                events.MoveNext();
            }
        });
        Assert.That(abort.IsCancellationRequested, Is.True);
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
    }

    [Test]
    public async Task CancellationPreservesCustomTransportReadMode()
    {
        using var abort = new CancellationTokenSource();
        var transport = new MockPipelineTransport(_ =>
            new MockPipelineResponse(429) { ContentStream = new MemoryStream(Encoding.UTF8.GetBytes(ErrorBody)) }
                .WithHeader("x-request-id", "req_1")
                .WithHeader("x-should-retry", "false")) { ExpectSyncPipeline = !isAsync };
        var request = new RequestOptions { BufferResponse = false, CancellationToken = abort.Token };
        var options = new OpenAIClientOptions { Transport = transport };

        AssertDenial(await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options, request)), 1);
    }

    private sealed class PendingRead(Action onPending = null) : MemoryStream
    {
        private readonly TaskCompletionSource<int> _pending = new(TaskCreationOptions.RunContinuationsAsynchronously);
        private Memory<byte> _buffer;
        private bool _started;
        public override bool CanSeek => false;

        public override Task<int> ReadAsync(byte[] buffer, int offset, int count, CancellationToken token)
            => ReadAsync(buffer.AsMemory(offset, count), token).AsTask();

        public override ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken token = default)
        {
            if (!_started)
            {
                _started = true;
                return new(Encoding.UTF8.GetBytes(ErrorBody, buffer.Span));
            }
            if (onPending is not null)
            {
                var read = _pending.Task.WaitAsync(TimeSpan.FromSeconds(5), token);
                onPending();
                return new(read);
            }
            _buffer = buffer;
            return new(_pending.Task);
        }

        internal void Finish()
        {
            _buffer.Span.Clear();
            _buffer = default;
            _pending.TrySetResult(0);
        }
    }

    [TestCase(false)]
    [TestCase(true)]
    public async Task CallerVetoLeavesTheRawDenialUntouched(bool readInPolicy)
    {
        using var body = new TrackingStream(Encoding.UTF8.GetBytes(ErrorBody));
        using var handler = new RetryTestHandler(n => ResponseWithStream(n, body));
        using var http = new HttpClient(handler);
        var options = Options(http, new VetoPolicy(isAsync));
        options.SetRetryBudget(TimeSpan.FromSeconds(1));
        var request = new RequestOptions { BufferResponse = false, ErrorOptions = ClientErrorBehaviors.NoThrow };

        string observed = null;
        if (readInPolicy)
        {
            request.AddPolicy(new TestPipelinePolicy(message =>
            {
                if (message.Response is null) return;
                Assert.That(body.BytesRead, Is.Zero);
                observed = message.Response.BufferContent().ToString();
            }), PipelinePosition.PerCall);
        }

        using var response = (await Send(isAsync, options, request)).GetRawResponse();
        if (readInPolicy) Assert.That(observed, Is.EqualTo(ErrorBody));
        else Assert.That(body.BytesRead, Is.Zero);
        Assert.That(response.Status, Is.EqualTo(429));
        Assert.That((await response.BufferContentAsync()).ToString(), Is.EqualTo(ErrorBody));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
    }

    private sealed class VetoPolicy(bool isAsync) : OpenAIRetryPolicy
    {
        protected override bool ShouldRetry(PipelineMessage message, Exception exception)
            => base.ShouldRetry(message, exception) && isAsync;

        protected override async ValueTask<bool> ShouldRetryAsync(PipelineMessage message, Exception exception)
        {
            await base.ShouldRetryAsync(message, exception);
            return false;
        }
    }

    private static HttpResponseMessage ResponseWithStream(int attempt, Stream body, string seconds = null)
    {
        var response = seconds is null ? Response(attempt, milliseconds: "1") : Response(attempt, seconds: seconds);
        response.Content.Dispose();
        response.Content = new StreamContent(body);
        return response;
    }

    [Test]
    public async Task BudgetedRetryCallsAnOverriddenDelayOnlyOnce()
    {
        using var handler = new RetryTestHandler(n => n == 1 ? Response(n, milliseconds: "5") : Response(n, 200));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy { ExtraDelay = TimeSpan.FromMilliseconds(10) };
        var options = Options(http, policy);
        options.SetRetryBudget(TimeSpan.FromSeconds(10));

        var result = await Send(isAsync, options);
        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(policy.Waits, Is.EqualTo(new[] { TimeSpan.FromMilliseconds(15) }));
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
    }

    [TestCase(10, false)]
    [TestCase(2, false)]
    [TestCase(2, true)]
    [TestCase(1, false)]
    [TestCase(1, true)]
    public async Task PreparationFailureDoesNotReuse429HeadersOrLoseTheBudget(int seconds, bool buffered)
    {
        using var handler = new RetryTestHandler(n => n == 1
            ? Response(n, milliseconds: "5", seconds: "90")
            : Response(n, 200));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy();
        var options = Options(http, policy);
        options.SetRetryBudget(TimeSpan.FromSeconds(seconds));
        int calls = 0;
        options.AddPolicy(new TestPipelinePolicy(_ =>
        {
            if (++calls == 3) throw new IOException("Failure before dispatch");
            if (seconds == 2 && calls == 4) Thread.Sleep(2100);
        }), PipelinePosition.BeforeTransport);
        var request = new RequestOptions { BufferResponse = buffered, ErrorOptions = ClientErrorBehaviors.NoThrow };

        using var response = (await Send(isAsync, options, request)).GetRawResponse();
        bool expire = seconds < 10;
        TimeSpan[] expected = seconds == 1
            ? [TimeSpan.FromMilliseconds(5)]
            : [TimeSpan.FromMilliseconds(5), TimeSpan.FromSeconds(1.6)];
        Assert.That(policy.Waits, Is.EqualTo(expected));
        Assert.That(handler.Requests, Has.Count.EqualTo(expire ? 1 : 2));
        Assert.That(response.Status, Is.EqualTo(expire ? 429 : 200));
        Assert.That(response.Headers.TryGetValue("x-request-id", out string id), Is.True);
        Assert.That(id, Is.EqualTo(expire ? "req_1" : "req_2"));
        if (expire) Assert.That(response.BufferContent().ToString(), Is.EqualTo(ErrorBody));
    }

    [TestCase("exhausted")]
    [TestCase("permanent")]
    [TestCase("authentication")]
    [TestCase("cancelled")]
    [TestCase("within-budget")]
    public async Task PreparationFailureAfterDeadlineKeepsTheLastDenial(string scenario)
    {
        using var abort = new CancellationTokenSource();
        // Expire during preparation, without a timer that could resume after the deadline.
        using var handler = new RetryTestHandler(n => Response(n, milliseconds: "0"));
        using var http = new HttpClient(handler);
        var options = Options(http, new OpenAIRetryPolicy(scenario == "permanent" ? 3 : 1));
        options.SetRetryBudget(TimeSpan.FromSeconds(1));
        var error = new IOException("Failed before transport");
        int calls = 0;
        options.AddPolicy(new TestPipelinePolicy(_ =>
        {
            if (++calls != 3) return;
            if (scenario != "within-budget") Thread.Sleep(1050);
            if (scenario == "cancelled") abort.Cancel();
            if (scenario == "permanent") throw new InvalidOperationException();
            if (scenario == "authentication") throw new System.Security.Authentication.AuthenticationException();
            throw error;
        }), PipelinePosition.BeforeTransport);
        var request = new RequestOptions { BufferResponse = false, CancellationToken = abort.Token };
        if (scenario == "cancelled")
        {
            await Assert.CatchAsync<OperationCanceledException>(() => Send(isAsync, options, request));
        }
        else if (scenario == "within-budget")
        {
            Assert.That(await Assert.ThrowsAsync<IOException>(() => Send(isAsync, options, request)), Is.SameAs(error));
        }
        else
        {
            AssertDenial(await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options, request)), 1);
        }
        Assert.That(calls, Is.EqualTo(3)); // Entered preparation for the second attempt.
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
    }

    [Test]
    public async Task ReadingHeadersCountsTowardAnHttpDate()
    {
        var date = DateTimeOffset.FromUnixTimeSeconds(DateTimeOffset.UtcNow.ToUnixTimeSeconds() + 9);
        int sends = 0;
        var transport = new MockPipelineTransport(_ => ++sends == 1
            ? new SlowRetryAfterResponse().WithHeader("Retry-After", date.ToString("R"))
            : new MockPipelineResponse(200)) { ExpectSyncPipeline = !isAsync };
        var policy = new RecordingPolicy();
        var request = new RequestOptions();
        request.SetRetryDeadline(date.AddMilliseconds(50));

        using var response = (await Send(isAsync, new OpenAIClientOptions { Transport = transport, RetryPolicy = policy }, request)).GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(200));
        Assert.That(sends, Is.EqualTo(2));
        Assert.That(policy.Waits, Has.Count.EqualTo(1));
        Assert.That(policy.Waits[0], Is.GreaterThan(TimeSpan.Zero));
    }

    private sealed class SlowRetryAfterResponse() : MockPipelineResponse(429)
    {
        protected override PipelineResponseHeaders HeadersCore => new SlowHeaders(base.HeadersCore);

        private sealed class SlowHeaders(PipelineResponseHeaders headers) : PipelineResponseHeaders
        {
            public override bool TryGetValue(string name, out string value)
            {
                if (name.Equals("Retry-After", StringComparison.OrdinalIgnoreCase)) Thread.Sleep(60);
                return headers.TryGetValue(name, out value);
            }

            public override bool TryGetValues(string name, out IEnumerable<string> values) => headers.TryGetValues(name, out values);
            public override IEnumerator<KeyValuePair<string, string>> GetEnumerator() => headers.GetEnumerator();
        }
    }

    [TestCase(true)]
    [TestCase(false)]
    public async Task SchedulingTimeCountsTowardAnHttpDateOnly(bool useDate)
    {
        using var body = new TrackingStream(Encoding.UTF8.GetBytes(ErrorBody));
        using var handler = new RetryTestHandler(n => n == 1
            ? ResponseWithStream(n, body, useDate ? DateTimeOffset.UtcNow.AddSeconds(9).ToString("R") : "9")
            : Response(n, 200));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy
        {
            OnSchedule = () => Thread.Sleep(TimeSpan.FromSeconds(2)),
            OnWait = () => Assert.That(body.IsDisposed, Is.True)
        };
        var options = Options(http, policy);
        options.SetRetryBudget(TimeSpan.FromSeconds(10));

        int preparations = 0;
        options.AddPolicy(new TestPipelinePolicy(_ => preparations++), PipelinePosition.PerTry);
        if (useDate)
        {
            using var response = (await Send(isAsync, options, new RequestOptions { BufferResponse = false })).GetRawResponse();
            Assert.That(response.Status, Is.EqualTo(200));
            Assert.That(handler.Requests, Has.Count.EqualTo(2));
            Assert.That(policy.Waits, Has.Count.EqualTo(1));
            Assert.That(policy.Waits[0], Is.GreaterThan(TimeSpan.Zero).And.LessThanOrEqualTo(TimeSpan.FromSeconds(7)));
        }
        else
        {
            AssertDenial(await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options)), 1);
            Assert.That(handler.Requests, Has.Count.EqualTo(1));
            Assert.That(policy.Waits, Is.Empty);
            Assert.That(preparations, Is.EqualTo(2)); // Before and after the first send only.
        }
    }

    [TestCase(429)]
    [TestCase(503)]
    public async Task DefaultKeepsDelaysAcceptedByThePipeline(int status)
    {
        var elapsed = new System.Diagnostics.Stopwatch();
        using var handler = new RetryTestHandler(n =>
        {
            if (n == 1) elapsed.Start();
            string hint = status == 429 ? "+1" : DateTimeOffset.UtcNow.AddSeconds(1).ToString("O");
            return elapsed.ElapsedMilliseconds >= 700 ? Response(n, 200) : Response(n, status, seconds: hint);
        });
        using var http = new HttpClient(handler);

        using var response = (await Send(isAsync, Options(http))).GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(200));
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
    }

    [TestCase("1", 4000)]
    [TestCase(null, 5500)]
    public async Task DefaultWithLoggingOptionsKeepsThePipelineBackoff(string seconds, int availableAfterMs)
    {
        var elapsed = new System.Diagnostics.Stopwatch();
        using var handler = new RetryTestHandler(n =>
        {
            if (n == 1) elapsed.Start();
            return n >= 4 && elapsed.ElapsedMilliseconds >= availableAfterMs
                ? Response(n, 200) : Response(n, seconds: seconds);
        });
        using var http = new HttpClient(handler);
        var options = Options(http);
        options.ClientLoggingOptions = new ClientLoggingOptions { EnableLogging = false };

        using var response = (await Send(isAsync, options)).GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(200));
        Assert.That(handler.Requests, Has.Count.EqualTo(4));
    }

    [TestCase(429, null, null)]
    [TestCase(429, "750", null)]
    [TestCase(429, "2147483648", null)]
    [TestCase(429, null, "300.001")]
    [TestCase(429, "5", "90")]
    [TestCase(503, null, null)]
    public async Task DefaultKeepsRecoveryWithLittleTimeLeft(int status, string ms, string seconds)
    {
        using var cancel = new CancellationTokenSource();
        using var handler = new RetryTestHandler(n =>
        {
            if (n != 1) return Response(n, 200);
            cancel.CancelAfter(TimeSpan.FromMilliseconds(500));
            return Response(n, status, milliseconds: ms, seconds: seconds);
        });
        using var http = new HttpClient(handler);
        var request = new RequestOptions { CancellationToken = cancel.Token };
        using var response = (await Send(isAsync, Options(http), request)).GetRawResponse();
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
        Assert.That(response.Status, Is.EqualTo(200));
        response.Headers.TryGetValue("x-request-id", out string id);
        Assert.That(id, Is.EqualTo("req_2"));
    }

    [TestCase("300001", "1")]
    [TestCase("300001", "0")]
    [TestCase("300001", null)]
    [TestCase(null, "300.001")]
    public async Task ExplicitPolicyHonorsLongPreferredDelayIfAffordable(string ms, string seconds)
    {
        foreach (int budget in new[] { 0, 10, 400 })
        {
            using var handler = new RetryTestHandler(n => n == 1 ? Response(n, milliseconds: ms, seconds: seconds) : Response(n, 200));
            using var http = new HttpClient(handler);
            var policy = new RecordingPolicy();
            var options = Options(http, policy);
            if (budget > 0) options.SetRetryBudget(TimeSpan.FromSeconds(budget));
            if (budget == 10)
            {
                AssertDenial(await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options)), 1);
                Assert.That(policy.Waits, Is.Empty);
                Assert.That(handler.Requests, Has.Count.EqualTo(1));
                continue;
            }

            using var response = (await Send(isAsync, options)).GetRawResponse();
            Assert.That(response.Status, Is.EqualTo(200));
            Assert.That(handler.Requests, Has.Count.EqualTo(2));
            Assert.That(policy.Waits, Has.Count.EqualTo(1));
            Assert.That(policy.Waits[0].TotalMilliseconds, Is.EqualTo(300001));
        }
    }

    [TestCase(true)]
    [TestCase(false)]
    public async Task RequestDeadlineOverridesClientBudgetAndAllowsHttpDate(bool configured)
    {
        var date = DateTimeOffset.FromUnixTimeSeconds(DateTimeOffset.UtcNow.ToUnixTimeSeconds() + 3600);
        using var handler = new RetryTestHandler(n => n == 1
            ? Response(n, milliseconds: "NaN", seconds: date.ToString("R", CultureInfo.InvariantCulture))
            : Response(n, 200));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy();
        var options = Options(http, policy);
        var request = new RequestOptions();
        if (configured)
        {
            options.SetRetryBudget(TimeSpan.FromSeconds(10));
            request.SetRetryDeadline(date.AddMinutes(1));
        }

        var before = DateTimeOffset.UtcNow;
        var result = await Send(isAsync, options, request);
        var after = DateTimeOffset.UtcNow;

        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(policy.Waits, Has.Count.EqualTo(1));
        Assert.That(policy.Waits[0], Is.InRange(date - after, date - before + TimeSpan.FromMilliseconds(1)));
    }

    [TestCase("90", true)]
    [TestCase("301", true)]
    [TestCase("2147483.648", false)]
    [TestCase("99999999999999999999999999999999999999", false)]
    [TestCase("99999999999999999999999999999999999999.5", false)]
    public async Task UnaffordableWaitReturnsTheOriginalError(string seconds, bool deadline)
    {
        using var handler = new RetryTestHandler(n => Response(n, seconds: seconds));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy();
        var request = new RequestOptions();
        if (deadline) request.SetRetryDeadline(DateTimeOffset.UtcNow.AddSeconds(10));

        AssertDenial(await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, Options(http, policy), request)), 1);
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
        Assert.That(policy.Waits, Is.Empty);
    }

    [Test]
    public async Task LateWakeLeavesUnbufferedErrorReadable()
    {
        using var handler = new RetryTestHandler(n => Response(n, milliseconds: "1"));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy { OnWait = () => Thread.Sleep(250) };
        var options = Options(http, policy);
        options.SetRetryBudget(TimeSpan.FromMilliseconds(200));
        var request = new RequestOptions { BufferResponse = false, ErrorOptions = ClientErrorBehaviors.NoThrow };

        using PipelineResponse response = (await Send(isAsync, options, request)).GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(429));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
        Assert.That(response.BufferContent().ToString(), Is.EqualTo(ErrorBody));
    }

    [TestCase(null, null, "insufficient_quota")]
    [TestCase("bad", "bad", "unknown_error")]
    [TestCase("-3", "Wed, 10 Jan 2024 10:00:00 GMT", "resource_unavailable")]
    public async Task UnmarkedLimitsCanRecoverWithBoundedBackoff(string ms, string seconds, string code)
    {
        using var handler = new RetryTestHandler(n =>
        {
            if (n == 8) return Response(n, 200);
            var response = Response(n, milliseconds: ms, seconds: seconds,
                body: ErrorBody.Replace("insufficient_quota", code));
            response.Headers.Add("x-ratelimit-reset-requests", "1ms");
            response.Headers.Add("x-ratelimit-reset-tokens", "1h");
            return response;
        });
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy(7);

        var result = await Send(isAsync, Options(http, policy));
        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(policy.Waits, Has.Count.EqualTo(7));
        for (int i = 0; i < policy.Waits.Count; i++)
        {
            double maximum = Math.Min(800 * (1 << i), 8000);
            Assert.That(policy.Waits[i].TotalMilliseconds, Is.InRange(maximum * 0.75, maximum));
        }
    }

    [TestCase(0)]
    [TestCase(2)]
    public async Task RetryLimitWinsOverExplicitTrue(int retries)
    {
        using var handler = new RetryTestHandler(n => Response(n, directive: "true", milliseconds: "6"));
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy(retries);

        AssertDenial(await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, Options(http, policy))), retries + 1);
        Assert.That(handler.Requests, Has.Count.EqualTo(retries + 1));
        Assert.That(policy.Waits, Has.Count.EqualTo(retries));
    }

    [TestCase("chat", true, false, false)]
    [TestCase("chat", true, true, true)]
    [TestCase("chat", false, false, true)]
    [TestCase("responses", false, true, false)]
    [TestCase("responses", true, false, true)]
    [TestCase("responses", false, false, false)]
    [TestCase("redirect", false, false, true)]
    [TestCase("upload", true, true, false)]
    [TestCase("upload", false, false, false)]
    public async Task BudgetedRefusalKeepsTheResponseWhenTheErrorBodyIsInterrupted(string api, bool buffered, bool noThrow, bool marked)
    {
        int attempt = api == "redirect" ? 2 : 1;
        using var handler = new RetryTestHandler(n =>
        {
            if (n < attempt) return Redirect(n);
            var response = ResponseWithStream(n, new InterruptedStream("{"u8.ToArray()), api == "upload" ? null : "90");
            if (marked) response.Headers.Add("x-should-retry", "false");
            return response;
        });
        using var http = new HttpClient(handler);
        var options = Options(http);
        options.SetRetryBudget(TimeSpan.FromSeconds(10));
        var request = new RequestOptions { BufferResponse = buffered };
        async Task<ClientResult> SendRequest()
        {
            if (api == "chat") return await Send(isAsync, options, request);
            if (api == "upload")
            {
                var audio = new AudioClient("test-model", new ApiKeyCredential("test"), options);
                using var file = new TrackingStream([1, 2, 3]);
                using var multipart = new MultiPartFormDataBinaryContent();
                multipart.Add(file, "file", "test.wav");
                multipart.Add("test-model", "model");
                return isAsync ? await audio.TranscribeAudioAsync(multipart, multipart.ContentType, request)
                    : audio.TranscribeAudio(multipart, multipart.ContentType, request);
            }
            var client = new OpenAIClient(new ApiKeyCredential("test"), options).GetResponsesClient();
            using var content = BinaryContent.Create(BinaryData.FromString("{}"));
            return isAsync ? await client.CreateResponseAsync(content, request) : client.CreateResponse(content, request);
        }
        PipelineResponse denial;
        if (noThrow)
        {
            request.ErrorOptions = ClientErrorBehaviors.NoThrow;
            denial = (await SendRequest()).GetRawResponse();
        }
        else
        {
            var error = await Assert.ThrowsAsync<ClientResultException>(() => SendRequest());
            Assert.That(error.InnerException, Is.InstanceOf<IOException>());
            denial = error.GetRawResponse();
        }
        using (denial)
        {
            Assert.That(denial.Status, Is.EqualTo(429));
            Assert.That(denial.Headers.TryGetValue("x-request-id", out string id), Is.True);
            Assert.That(id, Is.EqualTo($"req_{attempt}"));
            if (buffered) Assert.That(denial.Content.ToMemory().Length, Is.Zero);
        }
        Assert.That(handler.Requests, Has.Count.EqualTo(attempt));
    }

    [TestCase(false)]
    [TestCase(true)]
    public async Task InitialStreamRedirectKeepsTheOriginalTimeLimit(bool requestOverride)
    {
        using var handler = new RetryTestHandler(n =>
        {
            if (n != 1) return n == 2 ? Response(n, milliseconds: "950") : EventStream(n);
            Thread.Sleep(100);
            return Redirect(n);
        });
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy();
        var options = Options(http, policy);
        options.SetRetryBudget(TimeSpan.FromSeconds(1));
        var request = new RequestOptions { BufferResponse = false, ErrorOptions = ClientErrorBehaviors.NoThrow };
        if (requestOverride) request.SetRetryDeadline(DateTimeOffset.UtcNow.AddSeconds(10));
        var client = new OpenAIClient(new ApiKeyCredential("test"), options).GetResponsesClient();
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var result = isAsync ? await client.CreateResponseAsync(body, request) : client.CreateResponse(body, request);

        using var response = result.GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(requestOverride ? 200 : 429));
        Assert.That(handler.Requests, Has.Count.EqualTo(requestOverride ? 3 : 2));
        Assert.That(policy.Waits, Has.Count.EqualTo(requestOverride ? 1 : 0));
    }

    [Test]
    public async Task ExpiryDuringPreparationKeepsAnInterruptedBufferedErrorReadable()
    {
        using var handler = new RetryTestHandler(n => ResponseWithStream(n, new InterruptedStream("{"u8.ToArray())));
        using var http = new HttpClient(handler);
        var options = Options(http);
        BinaryData observed = null;
        options.AddPolicy(new TestPipelinePolicy(message =>
        {
            if (message.BufferResponse && message.Response is not null)
            {
                observed = message.Response.Content;
            }
        }), PipelinePosition.PerCall);
        options.SetRetryBudget(TimeSpan.FromMilliseconds(500));
        int calls = 0;
        options.AddPolicy(new TestPipelinePolicy(_ =>
        {
            // The first read failed, so the second invocation prepares the retry.
            if (++calls == 2) Thread.Sleep(550);
        }), PipelinePosition.BeforeTransport);

        var error = await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options));
        using var response = error.GetRawResponse();
        Assert.That(observed, Is.Not.Null);
        Assert.That(observed.ToMemory().Length, Is.Zero);
        Assert.That(error.InnerException, Is.InstanceOf<IOException>());
        Assert.That(response.Status, Is.EqualTo(429));
        Assert.That(response.Headers.TryGetValue("x-request-id", out string id), Is.True);
        Assert.That(id, Is.EqualTo("req_1"));
        Assert.That(calls, Is.EqualTo(3));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
    }

    [Test]
    public async Task InterruptedDenialKeepsEarlierTransportFailures()
    {
        var failed = new IOException("First send failed");
        using var handler = new RetryTestHandler(n => n == 1
            ? throw failed
            : ResponseWithStream(n, new InterruptedStream("{"u8.ToArray()), "90"));
        using var http = new HttpClient(handler);
        var options = Options(http, new RecordingPolicy());
        options.SetRetryBudget(TimeSpan.FromSeconds(10));

        var error = await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options));
        Assert.That(error.Status, Is.EqualTo(429));
        Assert.That(error.GetRawResponse().Headers.TryGetValue("x-request-id", out string id), Is.True);
        Assert.That(id, Is.EqualTo("req_2"));
        var history = (AggregateException)error.InnerException;
        Assert.That(history.InnerExceptions, Has.Count.EqualTo(2));
        Assert.That(history.InnerExceptions[0], Is.SameAs(failed));
        Assert.That(history.InnerExceptions[1], Is.InstanceOf<IOException>());
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
    }

    [TestCase(true)]
    [TestCase(false)]
    public async Task ReadFailureOnAMarkedResponsePreservesTheException(bool budgeted)
    {
        var failure = new IOException("Incomplete response");
        using var handler = new RetryTestHandler(n => Response(n, directive: "false", milliseconds: "1"));
        using var http = new HttpClient(handler);
        var options = Options(http);
        if (budgeted) options.SetRetryBudget(TimeSpan.FromSeconds(10));
        options.AddPolicy(new TestPipelinePolicy(message =>
        {
            if (message.Response?.Status == 429) throw failure;
        }), PipelinePosition.PerTry);

        var thrown = await Assert.ThrowsAsync<IOException>(() => Send(isAsync, options));
        Assert.That(thrown, Is.SameAs(failure));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
    }

    [Test]
    public async Task TransportFailureDoesNotReuseThePreviousResponse()
    {
        using var handler = new RetryTestHandler(n => n switch
        {
            1 => Response(n, milliseconds: "5", seconds: "90"),
            2 => throw new HttpRequestException("Connection closed"),
            _ => Response(n, directive: "false"),
        });
        using var http = new HttpClient(handler);
        var policy = new RecordingPolicy();
        var options = Options(http, policy);
        options.SetRetryBudget(TimeSpan.FromSeconds(10));

        AssertDenial(await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options)), 3);
        Assert.That(handler.Requests, Has.Count.EqualTo(3));
        Assert.That(policy.Waits, Is.EqualTo(new[] { TimeSpan.FromMilliseconds(5), TimeSpan.FromSeconds(1.6) }));
    }

    [Test]
    public async Task CallerPolicyRetainsItsOwnRetryDecision()
    {
        using var handler = new RetryTestHandler(n => n == 1 ? Response(n, directive: "false") : Response(n, 200));
        using var http = new HttpClient(handler);
        var options = Options(http, new ClientRetryPolicy(1));
        options.SetRetryBudget(TimeSpan.Zero);

        var result = await Send(isAsync, options);
        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
    }

    [Test]
    public async Task NonSeekableMultipartIsNotReplayed()
    {
        using var handler = new RetryTestHandler(n => Response(n, directive: "true", milliseconds: "5"));
        using var http = new HttpClient(handler);
        using var audio = new TrackingStream([1, 2, 3]);
        var client = new AudioClient("test-model", new ApiKeyCredential("test"), Options(http));

        AssertDenial(await Assert.ThrowsAsync<ClientResultException>(async () =>
        {
            if (isAsync) await client.TranscribeAudioAsync(audio, "test.wav");
            else client.TranscribeAudio(audio, "test.wav");
        }), 1);
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
    }

    [TestCase(503, "false", 2)]
    [TestCase(404, "true", 1)]
    public async Task OtherStatusesKeepTheirClassification(int status, string directive, int sends)
    {
        using var handler = new RetryTestHandler(n => n == 1 ? Response(n, status, directive) : Response(n, 200));
        using var http = new HttpClient(handler);
        var result = await Send(isAsync, Options(http, new RecordingPolicy()),
            new RequestOptions { ErrorOptions = ClientErrorBehaviors.NoThrow });

        Assert.That(handler.Requests, Has.Count.EqualTo(sends));
        Assert.That(result.GetRawResponse().Status, Is.EqualTo(sends == 1 ? status : 200));
    }

    [TestCase("false")]
    [TestCase("true")]
    public async Task ConflictingOrRepeatedDirectivesAreIgnored(string duplicate)
    {
        using var handler = new RetryTestHandler(n =>
        {
            if (n > 1) return Response(n, 200);
            var response = Response(n, directive: "false", milliseconds: "0");
            response.Content.Headers.Add("X-Should-Retry", duplicate);
            return response;
        });
        using var http = new HttpClient(handler);

        var result = await Send(isAsync, Options(http));
        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(handler.Requests, Has.Count.EqualTo(2));
    }

    private static void AssertDenial(ClientResultException error, int attempt)
    {
        Assert.That(error.Status, Is.EqualTo(429));
        Assert.That(error.Message, Does.Contain("insufficient_quota").And.Contain("Limit reached"));
        Assert.That(error.GetRawResponse().Content.ToString(), Is.EqualTo(ErrorBody));
        Assert.That(error.GetRawResponse().Headers.TryGetValue("x-request-id", out string id), Is.True);
        Assert.That(id, Is.EqualTo($"req_{attempt}"));
    }

    private sealed class RecordingPolicy(int maxRetries = 3) : OpenAIRetryPolicy(maxRetries)
    {
        public List<TimeSpan> Waits { get; } = [];

        public Action OnWait { get; init; }
        public Action OnSchedule { get; init; }
        public TimeSpan ExtraDelay { get; init; }

        protected override TimeSpan GetNextDelay(PipelineMessage message, int tryCount)
        {
            OnSchedule?.Invoke();
            return base.GetNextDelay(message, tryCount) + ExtraDelay;
        }

        protected override void Wait(TimeSpan time, CancellationToken cancellationToken)
        {
            Waits.Add(time);
            OnWait?.Invoke();
        }

        protected override Task WaitAsync(TimeSpan time, CancellationToken cancellationToken)
        {
            Wait(time, cancellationToken);
            return Task.CompletedTask;
        }
    }
}
