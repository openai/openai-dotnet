using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;
using OpenAI.Diagnostics;
using OpenAI.Tests.Utility;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using static OpenAI.Tests.Utility.RetryTestHandler;

namespace OpenAI.Tests.Miscellaneous;

[TestFixture(false)]
[TestFixture(true)]
public class RequestObserverTests(bool isAsync)
{
    [TestCase(429)]
    [TestCase(503)]
    public async Task ObservingKeepsDelaysAcceptedByThePipeline(int status)
    {
        using var cancel = new CancellationTokenSource();
        using var handler = new RetryTestHandler(n => Response(n, status,
            seconds: status == 429 ? DateTimeOffset.UtcNow.AddMinutes(1).ToString("O") : "+60"));
        using var http = new HttpClient(handler);
        var options = Options(http);
        var retries = new List<RetryEvent>();
        options.SetOnRetry(e =>
        {
            retries.Add(e);
            cancel.Cancel();
        });

        await Assert.CatchAsync<OperationCanceledException>(() =>
            Send(isAsync, options, new RequestOptions { CancellationToken = cancel.Token }));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
        Assert.That(retries.Single().PlannedDelay, Is.InRange(TimeSpan.FromSeconds(50), TimeSpan.FromMinutes(1)));
        Assert.That(retries[0].DelaySource, Is.EqualTo("retry-after"));
    }

    [TestCase(429)]
    [TestCase(503)]
    public async Task ObservingDoesNotDelayAnImmediateDefaultRetry(int status)
    {
        foreach (bool observe in new[] { false, true })
        {
            using var cancel = new CancellationTokenSource();
            using var handler = new RetryTestHandler(n =>
            {
                if (n != 1) return Response(n, 200);
                cancel.CancelAfter(TimeSpan.FromMilliseconds(500));
                return Response(n, status);
            });
            using var http = new HttpClient(handler);
            var options = Options(http);
            var retries = new List<RetryEvent>();
            var finished = new List<CallFinishedEvent>();
            if (observe)
            {
                options.SetOnRetry(retries.Add);
                options.SetOnCallFinished(finished.Add);
            }
            var request = new RequestOptions { CancellationToken = cancel.Token };
            using var response = (await Send(isAsync, options, request)).GetRawResponse();
            Assert.That(handler.Requests, Has.Count.EqualTo(2));
            Assert.That(response.Status, Is.EqualTo(200));
            if (observe)
            {
                Assert.That(retries.Single().PlannedDelay, Is.EqualTo(TimeSpan.Zero));
                Assert.That(finished.Single().RequestId, Is.EqualTo("req_2"));
            }
        }
    }

    [Test]
    public async Task ExplicitRetryLoggingKeepsThePipelineBackoff()
    {
        using var handler = new RetryTestHandler(n => Response(n, n == 1 ? 503 : 200));
        using var http = new HttpClient(handler);
        var options = Options(http);
        options.ClientLoggingOptions = new ClientLoggingOptions { EnableLogging = false };
        var retries = new List<RetryEvent>();
        options.SetOnRetry(retries.Add);
        using var response = (await Send(isAsync, options)).GetRawResponse();
        Assert.That(response.Status, Is.EqualTo(200));
        Assert.That(retries.Single().PlannedDelay, Is.EqualTo(TimeSpan.FromMilliseconds(800)));
    }

    [Test]
    public async Task RecoveryNotifiesInOrderAndObserverErrorsCannotChangeTheResult()
    {
        var events = new List<object>();
        using var handler = new RetryTestHandler(n =>
        {
            events.Add(n);
            return n == 1 ? Response(n, seconds: "1") : Response(n, 200);
        });
        using var http = new HttpClient(handler);
        var options = Options(http);
        options.SetOnRetry(e =>
        {
            events.Add(e);
            throw new InvalidOperationException();
        });
        options.SetOnCallFinished(e =>
        {
            events.Add(e);
            throw new OperationCanceledException();
        });

        var result = await Send(isAsync, options);
        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(events, Has.Count.EqualTo(4));
        Assert.That(events[0], Is.EqualTo(1));
        Assert.That(events[2], Is.EqualTo(2));

        var retry = (RetryEvent)events[1];
        var final = (CallFinishedEvent)events[3];
        Assert.That(retry.CallId, Is.Not.EqualTo(Guid.Empty));
        Assert.That(retry.StatusCode, Is.EqualTo(429));
        Assert.That(retry.RequestId, Is.EqualTo("req_1"));
        Assert.That(retry.Attempt, Is.EqualTo(1));
        Assert.That(retry.NextAttempt, Is.EqualTo(2));
        Assert.That(retry.MaxAttempts, Is.EqualTo(4));
        Assert.That(retry.Reason, Is.EqualTo("http"));
        Assert.That(retry.ServerDelay, Is.EqualTo(TimeSpan.FromSeconds(1)));
        Assert.That(retry.PlannedDelay, Is.EqualTo(retry.ServerDelay));
        Assert.That(retry.DelaySource, Is.EqualTo("retry-after"));

        Assert.That(final.CallId, Is.EqualTo(retry.CallId));
        Assert.That(final.StatusCode, Is.EqualTo(200));
        Assert.That(final.RequestId, Is.EqualTo("req_2"));
        Assert.That(final.Outcome, Is.EqualTo("success"));
        Assert.That(final.StopReason, Is.EqualTo("success"));
        Assert.That(final.AttemptsSent, Is.EqualTo(2));
        Assert.That(final.RetriesSent, Is.EqualTo(1));
        Assert.That(final.TotalWait, Is.GreaterThan(TimeSpan.Zero));
        Assert.That(final.Elapsed, Is.GreaterThanOrEqualTo(final.TotalWait));
        Assert.That(typeof(RetryEvent).GetProperties().Any(p => p.CanWrite), Is.False);
        Assert.That(typeof(CallFinishedEvent).GetProperties().Any(p => p.CanWrite), Is.False);
    }

    [TestCase(0, 401)]
    [TestCase(1, 400)]
    public async Task PermanentErrorOnTheLastAttemptIsNotExhaustion(int retries, int status)
    {
        using var handler = new RetryTestHandler(n => Response(n, n <= retries ? 503 : status));
        using var http = new HttpClient(handler);
        var options = Options(http, new OpenAIRetryPolicy(retries));
        var finals = new List<CallFinishedEvent>();
        options.SetOnCallFinished(finals.Add);

        var error = await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options));
        Assert.That(error.Status, Is.EqualTo(status));
        Assert.That(finals.Single().StopReason, Is.EqualTo("non_retryable"));
        Assert.That(finals[0].RequestId, Is.EqualTo($"req_{retries + 1}"));
        Assert.That(finals[0].AttemptsSent, Is.EqualTo(retries + 1));
    }

    [TestCase(400, "retry", "retries_exhausted")]
    [TestCase(503, "permanent", "non_retryable")]
    [TestCase(503, "abstain", "retries_exhausted")]
    [TestCase(400, "throw", "non_retryable")]
    public async Task ExhaustionRespectsTheMessageClassifier(int status, string classification, string reason)
    {
        using var handler = new RetryTestHandler(n => Response(n, status));
        using var http = new HttpClient(handler);
        var options = Options(http, new OpenAIRetryPolicy(0));
        options.AddPolicy(new TestPipelinePolicy(m => m.ResponseClassifier = new TestClassifier(classification)),
            PipelinePosition.PerTry);
        var finals = new List<CallFinishedEvent>();
        options.SetOnCallFinished(finals.Add);

        var failure = await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options));
        Assert.That(failure.Status, Is.EqualTo(status));
        Assert.That(finals.Single().StopReason, Is.EqualTo(reason));
        Assert.That(finals[0].AttemptsSent, Is.EqualTo(1));
    }

    private sealed class TestClassifier(string classification) : PipelineMessageClassifier
    {
        public override bool TryClassify(PipelineMessage message, out bool isError)
            => Default.TryClassify(message, out isError);

        public override bool TryClassify(PipelineMessage message, Exception exception, out bool isRetriable)
        {
            if (classification == "throw") throw new InvalidOperationException();
            isRetriable = classification == "retry";
            return classification != "abstain";
        }
    }

    [Test]
    public async Task RequestOverridesOneCallbackAtATime()
    {
        var clientRetries = new List<RetryEvent>();
        var requestRetries = new List<RetryEvent>();
        var finals = new List<CallFinishedEvent>();
        using var handler = new RetryTestHandler(n => n % 2 == 1 ? Response(n, 503) : Response(n, 200));
        using var http = new HttpClient(handler);
        var options = Options(http);
        options.SetOnRetry(clientRetries.Add);
        options.SetOnCallFinished(finals.Add);

        var first = new RequestOptions();
        first.SetOnRetry(requestRetries.Add);
        await Send(isAsync, options, first);
        Assert.That(clientRetries, Is.Empty);
        Assert.That(finals.Single().CallId, Is.EqualTo(requestRetries.Single().CallId));

        var second = new RequestOptions();
        second.SetOnCallFinished(null);
        await Send(isAsync, options, second);
        Assert.That(finals, Has.Count.EqualTo(1));
        Assert.That(clientRetries.Single().CallId, Is.Not.EqualTo(finals[0].CallId));
        Assert.That(clientRetries.Single().DelaySource, Is.EqualTo("backoff"));
        Assert.That(clientRetries.Single().ServerDelay, Is.Null);
    }

    [TestCase(0)]
    [TestCase(1)]
    public async Task ExhaustionPreservesTheLastError(int maxRetries)
    {
        using var handler = new RetryTestHandler(n => Response(n));
        using var http = new HttpClient(handler);
        var options = Options(http, new OpenAIRetryPolicy(maxRetries));
        var retries = new List<RetryEvent>();
        var finals = new List<CallFinishedEvent>();
        var request = new RequestOptions();
        request.SetOnRetry(retries.Add);
        request.SetOnCallFinished(e =>
        {
            finals.Add(e);
            throw new InvalidOperationException();
        });

        var error = await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options, request));
        Assert.That(error.Status, Is.EqualTo(429));
        Assert.That(error.GetRawResponse().Content.ToString(), Is.EqualTo(ErrorBody));
        Assert.That(retries, Has.Count.EqualTo(maxRetries));
        var final = finals.Single();
        Assert.That(final.StatusCode, Is.EqualTo(429));
        Assert.That(final.RequestId, Is.EqualTo($"req_{maxRetries + 1}"));
        Assert.That(final.Outcome, Is.EqualTo("error"));
        Assert.That(final.StopReason, Is.EqualTo("retries_exhausted"));
        Assert.That(final.AttemptsSent, Is.EqualTo(handler.Requests.Count));
        Assert.That(final.RetriesSent, Is.EqualTo(maxRetries));
    }

    [TestCase(false)]
    [TestCase(true)]
    public async Task CancellationReportsActualSendsAndPartialWait(bool duringWait)
    {
        using var cancellation = new CancellationTokenSource();
        using var handler = new RetryTestHandler(n => Response(n, seconds: "90"));
        using var http = new HttpClient(handler);
        var options = Options(http);
        var retries = new List<RetryEvent>();
        var finals = new List<CallFinishedEvent>();
        options.SetOnRetry(e =>
        {
            retries.Add(e);
            cancellation.CancelAfter(TimeSpan.FromMilliseconds(40));
        });
        options.SetOnCallFinished(finals.Add);
        if (!duringWait) cancellation.Cancel();

        var request = new RequestOptions { CancellationToken = cancellation.Token };
        await Assert.CatchAsync<OperationCanceledException>(() => Send(isAsync, options, request));
        var final = finals.Single();
        Assert.That(final.Outcome, Is.EqualTo("cancelled"));
        Assert.That(final.StopReason, Is.EqualTo("cancelled"));
        Assert.That(final.AttemptsSent, Is.EqualTo(duringWait ? 1 : 0));
        Assert.That(final.AttemptsSent, Is.EqualTo(handler.Requests.Count));
        Assert.That(final.RetriesSent, Is.Zero);
        if (duringWait)
        {
            Assert.That(retries.Single().CallId, Is.EqualTo(final.CallId));
            Assert.That(final.StatusCode, Is.EqualTo(429));
            Assert.That(final.RequestId, Is.EqualTo("req_1"));
            Assert.That(final.TotalWait, Is.GreaterThan(TimeSpan.Zero).And.LessThan(retries[0].PlannedDelay));
        }
        else
        {
            Assert.That(retries, Is.Empty);
            Assert.That(final.TotalWait, Is.EqualTo(TimeSpan.Zero));
            Assert.That(final.StatusCode, Is.Null);
            Assert.That(final.RequestId, Is.Null);
        }
    }

    [TestCase(true)]
    [TestCase(false)]
    public async Task CancellationBeforeResendingKeepsTheLastResponse(bool cancelFromRetry)
    {
        using var cancel = new CancellationTokenSource();
        using var handler = new RetryTestHandler(n => Response(n));
        using var http = new HttpClient(handler);
        var options = Options(http);
        var retries = new List<RetryEvent>();
        var finals = new List<CallFinishedEvent>();
        options.SetOnCallFinished(finals.Add);
        options.SetOnRetry(e =>
        {
            retries.Add(e);
            if (cancelFromRetry) cancel.Cancel();
        });
        var request = new RequestOptions { CancellationToken = cancel.Token };
        request.AddPolicy(new TestPipelinePolicy(_ =>
        {
            if (!cancelFromRetry && retries.Count == 1) cancel.Cancel();
        }), PipelinePosition.BeforeTransport);

        await Assert.CatchAsync<OperationCanceledException>(() => Send(isAsync, options, request));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
        Assert.That(retries.Single().PlannedDelay, Is.EqualTo(TimeSpan.Zero));
        var final = finals.Single();
        Assert.That(final.Outcome, Is.EqualTo("cancelled"));
        Assert.That(final.AttemptsSent, Is.EqualTo(1));
        Assert.That(final.RetriesSent, Is.Zero);
        Assert.That(final.StatusCode, Is.EqualTo(429));
        Assert.That(final.RequestId, Is.EqualTo("req_1"));
    }

    [TestCase(true, 429)]
    [TestCase(false, 429)]
    [TestCase(true, 503)]
    [TestCase(false, 503)]
    public async Task ConnectionRetryDoesNotReuseAnEarlierResponse(bool beforeTransport, int status)
    {
        using var handler = new RetryTestHandler(n =>
        {
            if (!beforeTransport && n == 2) throw new IOException();
            return n == 1 ? Response(n, status, seconds: "1") : Response(n, 200);
        });
        using var http = new HttpClient(handler);
        var options = Options(http);
        var retries = new List<RetryEvent>();
        var finals = new List<CallFinishedEvent>();
        options.SetOnRetry(retries.Add);
        options.SetOnCallFinished(finals.Add);
        if (beforeTransport)
        {
            options.AddPolicy(new TestPipelinePolicy(_ =>
            {
                if (retries.Count == 1) throw new IOException();
            }), PipelinePosition.BeforeTransport);
        }

        await Send(isAsync, options);
        Assert.That(retries, Has.Count.EqualTo(2));
        Assert.That(retries[0].RequestId, Is.EqualTo("req_1"));
        Assert.That(retries[1].Reason, Is.EqualTo("connection"));
        Assert.That(retries[1].StatusCode, Is.Null);
        Assert.That(retries[1].RequestId, Is.Null);
        // A policy that handles 429 may discard the old hint. The event describes the wait it chose.
        bool inheritedDelay = beforeTransport && (status == 503 || retries[1].PlannedDelay > TimeSpan.Zero);
        Assert.That(retries[1].PlannedDelay, Is.EqualTo(inheritedDelay ? TimeSpan.FromSeconds(1) : TimeSpan.Zero));
        Assert.That(retries[1].DelaySource, Is.EqualTo(inheritedDelay ? "retry-after" : "backoff"));
        Assert.That(retries[1].ServerDelay, Is.EqualTo(inheritedDelay ? TimeSpan.FromSeconds(1) : (TimeSpan?)null));
        Assert.That(finals.Single().AttemptsSent, Is.EqualTo(beforeTransport ? 2 : 3));
        Assert.That(finals[0].RequestId, Is.EqualTo($"req_{handler.Requests.Count}"));
    }

    [Test]
    public async Task NetworkTimeoutIsNotCallerCancellation()
    {
        int sends = 0;
        var options = new OpenAIClientOptions
        {
            NetworkTimeout = TimeSpan.FromMilliseconds(50),
            Transport = new MockPipelineTransport(m =>
            {
                if (++sends == 1)
                {
                    m.CancellationToken.WaitHandle.WaitOne(TimeSpan.FromSeconds(5));
                    m.CancellationToken.ThrowIfCancellationRequested();
                    Assert.Fail("The network timeout did not fire.");
                }
                return new MockPipelineResponse(200);
            }) { ExpectSyncPipeline = !isAsync },
        };
        var retries = new List<RetryEvent>();
        var finals = new List<CallFinishedEvent>();
        options.SetOnRetry(retries.Add);
        options.SetOnCallFinished(finals.Add);

        await Send(isAsync, options);
        Assert.That(retries.Single().Reason, Is.EqualTo("timeout"));
        Assert.That(retries[0].StatusCode, Is.Null);
        Assert.That(retries[0].RequestId, Is.Null);
        Assert.That(finals.Single().Outcome, Is.EqualTo("success"));
        Assert.That(finals[0].AttemptsSent, Is.EqualTo(2));
    }

    [TestCase(false)]
    [TestCase(true)]
    public async Task InitialStreamRedirectFinishesOnce(bool recover)
    {
        using var handler = new RetryTestHandler(n => n == 1 ? Redirect(n) : n == 2 ? Response(n) : EventStream(n));
        using var http = new HttpClient(handler);
        var options = Options(http, recover ? null : new OpenAIRetryPolicy(0));
        var retries = new List<RetryEvent>();
        var finals = new List<CallFinishedEvent>();
        options.SetOnRetry(retries.Add);
        options.SetOnCallFinished(finals.Add);
        var client = new OpenAIClient(new ApiKeyCredential("test"), options).GetResponsesClient();
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var request = new RequestOptions { BufferResponse = false, ErrorOptions = ClientErrorBehaviors.NoThrow };
        var result = isAsync ? await client.CreateResponseAsync(body, request) : client.CreateResponse(body, request);
        using var response = result.GetRawResponse();

        Assert.That(response.Status, Is.EqualTo(recover ? 200 : 429));
        Assert.That(handler.Requests, Has.Count.EqualTo(recover ? 3 : 2));
        var finished = finals.Single();
        Assert.That(finished.Outcome, Is.EqualTo(recover ? "success" : "error"));
        Assert.That(finished.RequestId, Is.EqualTo(recover ? "req_3" : "req_2"));
        Assert.That(finished.AttemptsSent, Is.EqualTo(handler.Requests.Count));
        Assert.That(finished.RetriesSent, Is.EqualTo(recover ? 1 : 0));
        Assert.That(retries, Has.Count.EqualTo(finished.RetriesSent));
        if (recover)
        {
            Assert.That(retries[0].CallId, Is.EqualTo(finished.CallId));
            Assert.That(retries[0].RequestId, Is.EqualTo("req_2"));
        }
    }

    [Test]
    public async Task InvalidStreamRedirectFinishesWithAnError()
    {
        using var handler = new RetryTestHandler(n => Response(n, 307));
        using var http = new HttpClient(handler);
        var options = Options(http);
        var finals = new List<CallFinishedEvent>();
        options.SetOnCallFinished(finals.Add);
        var client = new OpenAIClient(new ApiKeyCredential("test"), options).GetResponsesClient();
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var request = new RequestOptions { BufferResponse = false };
        await Assert.ThrowsAsync<InvalidOperationException>(async () =>
        {
            if (isAsync) await client.CreateResponseAsync(body, request);
            else client.CreateResponse(body, request);
        });
        Assert.That(finals.Single().Outcome, Is.EqualTo("error"));
        Assert.That(finals[0].RequestId, Is.EqualTo("req_1"));
        Assert.That(finals[0].AttemptsSent, Is.EqualTo(1));
    }

    [Test]
    public async Task ResumingAStreamDoesNotEmitAnotherCompletion()
    {
        using var handler = new RetryTestHandler(EventStream);
        using var http = new HttpClient(handler);
        var options = Options(http);
        var finals = new List<CallFinishedEvent>();
        options.SetOnCallFinished(finals.Add);
        var client = new OpenAIClient(new ApiKeyCredential("test"), options).GetResponsesClient();
        using var body = BinaryContent.Create(BinaryData.FromString("{}"));
        var request = new RequestOptions { BufferResponse = false };
        var result = isAsync ? await client.CreateResponseAsync(body, request) : client.CreateResponse(body, request);

        Assert.That(finals.Single().RequestId, Is.EqualTo("req_1"));
        using var response = result.GetRawResponse();
        using var events = new MemoryStream();
        if (isAsync) await response.ContentStream.CopyToAsync(events);
        else response.ContentStream.CopyTo(events);

        Assert.That(handler.Requests, Has.Count.EqualTo(2));
        Assert.That(BinaryData.FromBytes(events.ToArray()).ToString(), Does.Contain("data: first").And.Contain("data: last"));
        Assert.That(finals.Single().AttemptsSent, Is.EqualTo(1));
    }

    [Test]
    public async Task UnbufferedResponseFinishesBeforeConsumption()
    {
        using var stream = new TrackingStream([1, 2, 3]);
        var options = new OpenAIClientOptions
        {
            Transport = new MockPipelineTransport(_ => new MockPipelineResponse(200) { ContentStream = stream })
                { ExpectSyncPipeline = !isAsync },
        };
        var finals = new List<CallFinishedEvent>();
        options.SetOnCallFinished(finals.Add);
        using var response = (await Send(isAsync, options, new RequestOptions { BufferResponse = false })).GetRawResponse();

        Assert.That(finals.Single().Outcome, Is.EqualTo("success"));
        Assert.That(stream.BytesRead, Is.Zero);
        byte[] buffer = new byte[1];
        int read = isAsync ? await response.ContentStream.ReadAsync(buffer) : response.ContentStream.Read(buffer);
        Assert.That(read, Is.EqualTo(1));
        Assert.That(buffer[0], Is.EqualTo(1));
        Assert.That(finals, Has.Count.EqualTo(1));
    }

    [Test]
    public async Task CustomRetryPolicyKeepsControl()
    {
        using var handler = new RetryTestHandler(n => Response(n, directive: "true"));
        using var http = new HttpClient(handler);
        var options = Options(http, new ClientRetryPolicy(maxRetries: 0));
        var events = new List<object>();
        options.SetOnRetry(events.Add);
        options.SetOnCallFinished(events.Add);

        var error = await Assert.ThrowsAsync<ClientResultException>(() => Send(isAsync, options));
        Assert.That(error.Status, Is.EqualTo(429));
        Assert.That(handler.Requests, Has.Count.EqualTo(1));
        Assert.That(events, Is.Empty);
    }

    [Test]
    public async Task FailureBeforeTransportIsNotASend()
    {
        using var handler = new RetryTestHandler(n => Response(n));
        using var http = new HttpClient(handler);
        var options = Options(http);
        var request = new RequestOptions();
        var finals = new List<CallFinishedEvent>();
        request.SetOnCallFinished(finals.Add);
        request.AddPolicy(new TestPipelinePolicy(_ => throw new InvalidOperationException()), PipelinePosition.BeforeTransport);

        await Assert.ThrowsAsync<InvalidOperationException>(() => Send(isAsync, options, request));
        Assert.That(finals.Single().AttemptsSent, Is.Zero);
        Assert.That(finals[0].Outcome, Is.EqualTo("error"));
        Assert.That(handler.Requests, Is.Empty);
    }
}
