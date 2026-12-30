using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;
using OpenAI.Responses;
using OpenAI.Telemetry;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Diagnostics;
using System.Diagnostics.Metrics;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Telemetry;

#pragma warning disable OPENAI001

[TestFixture]
[NonParallelizable]
[Category("Telemetry")]
[Category("Smoke")]
public class ResponsesTelemetryTests
{
    private const string ActivitySourceName = "OpenAI.ResponsesClient";
    private const string RequestModel = "request-model";
    private const string ResponseModel = "response-model";
    private const string ResponseId = "resp_synthetic";
    private const string PreviousResponseId = "resp_previous";
    private const string ConversationId = "conv_synthetic";
    private const string Host = "example.invalid";
    private const string SensitiveInput = "sensitive input";
    private const int Port = 443;
    private const int InputTokens = 12;
    private const int OutputTokens = 34;
    private static readonly Uri s_endpoint = new($"https://{Host}");

    [Test]
    public void AllTelemetryOff()
    {
        var telemetry = new OpenTelemetrySource(s_endpoint);

        Assert.That(telemetry.StartResponsesScope(CreateOptions()), Is.Null);
        Assert.That(Activity.Current, Is.Null);
    }

    [Test]
    public void SwitchOffAllTelemetryOn()
    {
        using var activityListener = new TestActivityListener(ActivitySourceName);
        using var meterListener = new TestMeterListener(ActivitySourceName);
        var telemetry = new OpenTelemetrySource(s_endpoint);

        Assert.That(telemetry.StartResponsesScope(CreateOptions()), Is.Null);
        Assert.That(Activity.Current, Is.Null);
    }

    [TestCase(false)]
    [TestCase(true)]
    public void MetricsEnabledWithoutTracingEmitsMeasurements(bool useLatestSemanticConventions)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(useLatestSemanticConventions);
        using var meterListener = new TestMeterListener(ActivitySourceName);
        var telemetry = new OpenTelemetrySource(s_endpoint);

        using (var scope = telemetry.StartResponsesScope(CreateOptions()))
        {
            Assert.That(scope, Is.Not.Null);
            Assert.That(Activity.Current, Is.Null);
            scope.RecordResponseResult(CreateResponseResult("completed", null));
        }

        AssertMetrics(meterListener, useLatestSemanticConventions);
    }

    [TestCase(false)]
    [TestCase(true)]
    public void TracingEnabledWithoutMetricsEmitsActivity(bool useLatestSemanticConventions)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(useLatestSemanticConventions);
        using var activityListener = new TestActivityListener(ActivitySourceName);
        var telemetry = new OpenTelemetrySource(s_endpoint);

        using (var scope = telemetry.StartResponsesScope(CreateOptions()))
        {
            Assert.That(scope, Is.Not.Null);
            Assert.That(Activity.Current, Is.Not.Null);
            scope.RecordResponseResult(CreateResponseResult("completed", null));
        }

        Assert.That(Activity.Current, Is.Null);
        var activity = activityListener.Activities.Single();
        Assert.That(activity.DisplayName, Is.EqualTo($"chat {RequestModel}"));
        Assert.That(activity.GetTagItem("gen_ai.operation.name"), Is.EqualTo("chat"));
        Assert.That(activity.GetTagItem("gen_ai.request.model"), Is.EqualTo(RequestModel));
        Assert.That(activity.GetTagItem("gen_ai.request.max_tokens"), Is.EqualTo(100));
        Assert.That(activity.GetTagItem("gen_ai.response.id"), Is.EqualTo(ResponseId));
        Assert.That(activity.GetTagItem("gen_ai.response.model"), Is.EqualTo(ResponseModel));
        Assert.That(activity.GetTagItem("gen_ai.response.finish_reasons"), Is.EqualTo(new[] { "stop" }));
        Assert.That(activity.GetTagItem("gen_ai.usage.input_tokens"), Is.EqualTo(InputTokens));
        Assert.That(activity.GetTagItem("gen_ai.usage.output_tokens"), Is.EqualTo(OutputTokens));
        AssertProviderAttribute(activity, useLatestSemanticConventions);
    }

    [Test]
    public void ManuallyPopulatedResponseCountsAreAvailableWithoutInventingZeros()
    {
        var usage = ModelReaderWriter.Read<ResponseTokenUsage>(BinaryData.FromString("{}"));
        usage.InputTokenCount = 12;
        usage.OutputTokenCount = 34;
        usage.InputTokenDetails = ModelReaderWriter.Read<ResponseInputTokenUsageDetails>(BinaryData.FromString("{}"));
        usage.InputTokenDetails.CachedTokenCount = 5;
        usage.OutputTokenDetails = ModelReaderWriter.Read<ResponseOutputTokenUsageDetails>(BinaryData.FromString("{}"));
        usage.OutputTokenDetails.ReasoningTokenCount = 7;

        var normalized = OpenTelemetryTokenUsage.FromResponse(usage);
        Assert.That(normalized.InputTokens, Is.EqualTo(12L));
        Assert.That(normalized.OutputTokens, Is.EqualTo(34L));
        Assert.That(normalized.CacheReadInputTokens, Is.EqualTo(5L));
        Assert.That(normalized.ReasoningOutputTokens, Is.EqualTo(7L));
        Assert.That(normalized.CacheWriteInputTokens, Is.Null);
    }

    [TestCase(false, false)]
    [TestCase(false, true)]
    [TestCase(true, false)]
    [TestCase(true, true)]
    public async Task CreateResponseEmitsTelemetry(bool useAsync, bool useLatestSemanticConventions)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(useLatestSemanticConventions);
        using var activityListener = new TestActivityListener(ActivitySourceName);
        using var meterListener = new TestMeterListener(ActivitySourceName);
        var client = CreateClient(CompletedResponseBody, useAsync: useAsync);
        var options = CreateOptions();

        var result = useAsync
            ? await client.CreateResponseAsync(options)
            : client.CreateResponse(options);

        Assert.That(result.Value.Id, Is.EqualTo(ResponseId));
        Assert.That(activityListener.Activities, Has.Count.EqualTo(1));

        var activity = activityListener.Activities.Single();
        Assert.That(activity.DisplayName, Is.EqualTo($"chat {RequestModel}"));
        Assert.That(activity.GetTagItem("gen_ai.operation.name"), Is.EqualTo("chat"));
        Assert.That(activity.GetTagItem("gen_ai.request.model"), Is.EqualTo(RequestModel));
        Assert.That(activity.GetTagItem("server.address"), Is.EqualTo(Host));
        Assert.That(activity.GetTagItem("server.port"), Is.EqualTo(Port));
        Assert.That(activity.GetTagItem("gen_ai.request.max_tokens"), Is.EqualTo(100));
        Assert.That(activity.GetTagItem("gen_ai.request.temperature"), Is.EqualTo(0.4f));
        Assert.That(activity.GetTagItem("gen_ai.request.top_p"), Is.EqualTo(0.8f));
        Assert.That(activity.GetTagItem("gen_ai.response.id"), Is.EqualTo(ResponseId));
        Assert.That(activity.GetTagItem("gen_ai.response.model"), Is.EqualTo(ResponseModel));
        Assert.That(activity.GetTagItem("gen_ai.response.finish_reasons"), Is.EqualTo(new[] { "stop" }));
        Assert.That(activity.GetTagItem("gen_ai.usage.input_tokens"), Is.EqualTo(InputTokens));
        Assert.That(activity.GetTagItem("gen_ai.usage.output_tokens"), Is.EqualTo(OutputTokens));
        Assert.That(activity.Status, Is.EqualTo(ActivityStatusCode.Unset));
        AssertProviderAttribute(activity, useLatestSemanticConventions);

        if (useLatestSemanticConventions)
        {
            Assert.That(activity.GetTagItem("openai.api.type"), Is.EqualTo("responses"));
            Assert.That(activity.GetTagItem("gen_ai.request.previous_response.id"), Is.EqualTo(PreviousResponseId));
            Assert.That(activity.GetTagItem("gen_ai.conversation.id"), Is.EqualTo(ConversationId));
            Assert.That(activity.GetTagItem("gen_ai.request.reasoning.level"), Is.EqualTo("high"));
            Assert.That(activity.GetTagItem("gen_ai.output.type"), Is.EqualTo("json"));
            Assert.That(activity.GetTagItem("openai.request.service_tier"), Is.EqualTo("flex"));
            Assert.That(activity.GetTagItem("openai.response.service_tier"), Is.EqualTo("default"));
            Assert.That(activity.GetTagItem("gen_ai.usage.cache_read.input_tokens"), Is.EqualTo(5));
            Assert.That(activity.GetTagItem("gen_ai.usage.reasoning.output_tokens"), Is.EqualTo(7));
            Assert.That(activity.GetTagItem("gen_ai.conversation.compacted"), Is.EqualTo(true));
        }
        else
        {
            Assert.That(activity.GetTagItem("openai.api.type"), Is.Null);
            Assert.That(activity.GetTagItem("gen_ai.request.previous_response.id"), Is.Null);
            Assert.That(activity.GetTagItem("gen_ai.conversation.id"), Is.Null);
            Assert.That(activity.GetTagItem("gen_ai.request.reasoning.level"), Is.Null);
            Assert.That(activity.GetTagItem("gen_ai.output.type"), Is.Null);
            Assert.That(activity.GetTagItem("openai.request.service_tier"), Is.Null);
            Assert.That(activity.GetTagItem("openai.response.service_tier"), Is.Null);
            Assert.That(activity.GetTagItem("gen_ai.conversation.compacted"), Is.Null);
        }

        AssertSensitiveDataNotCaptured(activity);
        AssertMetrics(meterListener, useLatestSemanticConventions);
    }

    [TestCase(false)]
    [TestCase(true)]
    public void CreateResponseRecordsHttpErrors(bool useLatestSemanticConventions)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(useLatestSemanticConventions);
        using var activityListener = new TestActivityListener(ActivitySourceName);
        using var meterListener = new TestMeterListener(ActivitySourceName);
        var client = CreateClient(ErrorResponseBody, 400);

        var exception = Assert.Throws<ClientResultException>(() => client.CreateResponse(CreateOptions()));

        Assert.That(exception.Status, Is.EqualTo(400));
        var activity = activityListener.Activities.Single();
        Assert.That(activity.Status, Is.EqualTo(ActivityStatusCode.Error));
        Assert.That(activity.GetTagItem("error.type"), Is.EqualTo("400"));
        Assert.That(activity.StatusDescription, Is.Null);
        Assert.That(activity.TagObjects.Select(tag => tag.Value?.ToString()).Append(activity.StatusDescription), Does.Not.Contain("sensitive request failure"));
        AssertProviderAttribute(activity, useLatestSemanticConventions);

        var duration = meterListener.GetMeasurements("gen_ai.client.operation.duration").Single();
        Assert.That(duration.tags["error.type"], Is.EqualTo("400"));
        Assert.That(meterListener.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
    }

    [TestCase("incomplete", "max_output_tokens", "length", null)]
    [TestCase("incomplete", "content_filter", "content_filter", null)]
    [TestCase("failed", null, "error", "server_error")]
    [TestCase("cancelled", null, "error", "cancelled")]
    [TestCase("incomplete", "future_reason", "incomplete", null)]
    public void ResponseStatusIsMapped(string status, string incompleteReason, string finishReason, string errorType)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var activityListener = new TestActivityListener(ActivitySourceName);
        using var meterListener = new TestMeterListener(ActivitySourceName);
        var telemetry = new OpenTelemetrySource(s_endpoint);
        var response = CreateResponseResult(status, incompleteReason);

        using (var scope = telemetry.StartResponsesScope(CreateOptions()))
        {
            scope.RecordResponseResult(response);
        }

        var activity = activityListener.Activities.Single();
        Assert.That(activity.GetTagItem("gen_ai.response.finish_reasons"), Is.EqualTo(new[] { finishReason }));
        Assert.That(activity.GetTagItem("error.type"), Is.EqualTo(errorType));
        Assert.That(activity.Status, Is.EqualTo(errorType is null ? ActivityStatusCode.Unset : ActivityStatusCode.Error));

        var duration = meterListener.GetMeasurements("gen_ai.client.operation.duration").Single();
        Assert.That(duration.tags.TryGetValue("error.type", out var actualErrorType), Is.EqualTo(errorType is not null));
        Assert.That(actualErrorType, Is.EqualTo(errorType));
    }

    [Test]
    public void RequiredAttributesAreAvailableToSampler()
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        IEnumerable<KeyValuePair<string, object>> creationTags = null;
        using var listener = new ActivityListener
        {
            ShouldListenTo = source => source.Name == ActivitySourceName,
            Sample = (ref ActivityCreationOptions<ActivityContext> options) =>
            {
                creationTags = options.Tags.ToArray();

                return ActivitySamplingResult.AllDataAndRecorded;
            },
        };
        ActivitySource.AddActivityListener(listener);
        var telemetry = new OpenTelemetrySource(s_endpoint);

        using (telemetry.StartResponsesScope(CreateOptions()))
        {
        }

        var tags = creationTags.ToDictionary(tag => tag.Key, tag => tag.Value);
        Assert.That(tags["gen_ai.provider.name"], Is.EqualTo("openai"));
        Assert.That(tags["gen_ai.operation.name"], Is.EqualTo("chat"));
        Assert.That(tags["gen_ai.request.model"], Is.EqualTo(RequestModel));
        Assert.That(tags["openai.api.type"], Is.EqualTo("responses"));
    }

    [TestCase(ActivityIdFormat.W3C)]
    [TestCase(ActivityIdFormat.Hierarchical)]
    public void ActivityPreservesAmbientParent(ActivityIdFormat parentIdFormat)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var activityListener = new TestActivityListener(ActivitySourceName);
        using var parent = new Activity("parent")
            .SetIdFormat(parentIdFormat)
            .AddBaggage("baggage-key", "baggage-value")
            .Start();
        var telemetry = new OpenTelemetrySource(s_endpoint);

        using (var scope = telemetry.StartResponsesScope(CreateOptions()))
        {
            Assert.That(scope, Is.Not.Null);
            Assert.That(Activity.Current?.Parent, Is.SameAs(parent));
        }

        Assert.That(Activity.Current, Is.SameAs(parent));
        var activity = activityListener.Activities.Single();
        Assert.That(activity.Parent, Is.SameAs(parent));
        Assert.That(activity.GetBaggageItem("baggage-key"), Is.EqualTo("baggage-value"));
    }

    [TestCase(false)]
    [TestCase(true)]
    public void MissingRequestModelEmitsTelemetry(bool useLatestSemanticConventions)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(useLatestSemanticConventions);
        using var activityListener = new TestActivityListener(ActivitySourceName);
        using var meterListener = new TestMeterListener(ActivitySourceName);
        var client = CreateClient(CompletedResponseBody);

        client.CreateResponse(new CreateResponseOptions());

        var activity = activityListener.Activities.Single();
        Assert.That(activity.DisplayName, Is.EqualTo("chat"));
        Assert.That(activity.GetTagItem("gen_ai.request.model"), Is.Null);
        Assert.That(activity.GetTagItem("gen_ai.response.model"), Is.EqualTo(ResponseModel));
        AssertProviderAttribute(activity, useLatestSemanticConventions);

        var duration = meterListener.GetMeasurements("gen_ai.client.operation.duration").Single();
        Assert.That(duration.tags.ContainsKey("gen_ai.request.model"), Is.False);
        Assert.That(duration.tags["gen_ai.response.model"], Is.EqualTo(ResponseModel));

        var usage = GetTotalUsageMeasurements(meterListener, useLatestSemanticConventions);
        Assert.That(usage, Has.Count.EqualTo(2));
        Assert.That(usage.All(measurement => !measurement.tags.ContainsKey("gen_ai.request.model")), Is.True);
        Assert.That(usage.All(measurement => measurement.tags["gen_ai.response.model"].Equals(ResponseModel)), Is.True);
    }

    [Test]
    public void UnknownResponseErrorCodeUsesStableFallback()
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var activityListener = new TestActivityListener(ActivitySourceName);
        using var meterListener = new TestMeterListener(ActivitySourceName);
        var telemetry = new OpenTelemetrySource(s_endpoint);
        var response = CreateResponseResult("failed", null, "request-specific-error");

        using (var scope = telemetry.StartResponsesScope(CreateOptions()))
        {
            scope.RecordResponseResult(response);
        }

        var activity = activityListener.Activities.Single();
        Assert.That(activity.GetTagItem("error.type"), Is.EqualTo("failed"));
        var duration = meterListener.GetMeasurements("gen_ai.client.operation.duration").Single();
        Assert.That(duration.tags["error.type"], Is.EqualTo("failed"));
    }

    [Test]
    public void ProtocolMethodIsNotInstrumented()
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var activityListener = new TestActivityListener(ActivitySourceName);
        using var meterListener = new TestMeterListener(ActivitySourceName);
        var client = CreateClient(CompletedResponseBody);

        client.CreateResponse(BinaryContent.Create(BinaryData.FromString("""{"model":"request-model","input":"hello"}""")));

        Assert.That(activityListener.Activities, Is.Empty);
        Assert.That(meterListener.GetMeasurements("gen_ai.client.operation.duration"), Is.Null);
        Assert.That(meterListener.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
    }

    [Test]
    public void ConvenienceMethodEmitsSingleOperation()
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var activityListener = new TestActivityListener(ActivitySourceName);
        using var meterListener = new TestMeterListener(ActivitySourceName);
        var client = CreateClient(CompletedResponseBody);

        client.CreateResponse(RequestModel, SensitiveInput);

        Assert.That(activityListener.Activities, Has.Count.EqualTo(1));
        Assert.That(meterListener.GetMeasurements("gen_ai.client.operation.duration"), Has.Count.EqualTo(1));
        Assert.That(meterListener.GetMeasurements("gen_ai.client.token.usage"), Has.Count.EqualTo(2));
    }

    [TestCase(false)]
    [TestCase(true)]
    public async Task StreamingSpanCoversTheRequestAndPreservesAmbientActivity(bool latest)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(latest);
        using var activities = new TestActivityListener(ActivitySourceName);
        using var metrics = new TestMeterListener(ActivitySourceName);
        var children = new List<Activity>();
        var client = CreateStreamingClient(
            SseEvent("""{"type":"response.future_event","sequence_number":0}""")
            + SseEvent("""{"type":"response.output_text.delta","sequence_number":1,"output_index":0,"content_index":0,"item_id":"message","delta":"sensitive output","logprobs":[]}""")
            + SseEvent("""{"type":"response.output_text.delta","sequence_number":2,"output_index":0,"content_index":0,"item_id":"message","delta":"sensitive output","logprobs":[]}""")
            + TerminalEvent(), () =>
            {
                using var child = new Activity("synthetic HTTP").Start();
                children.Add(child);
                Assert.That(child.GetBaggageItem("caller-baggage"), Is.EqualTo("retained"));
            });
        var options = CreateOptions();
        options.StreamingEnabled = true;
        using var parent = new Activity("parent").AddBaggage("caller-baggage", "retained").Start();

        await using AsyncStreamingResult<StreamingResponseUpdate> result = await client.CreateResponseStreamingAsync(options);

        Assert.That(Activity.Current, Is.SameAs(parent));
        Assert.That(children, Has.Count.EqualTo(1));
        Assert.That(activities.Activities, Is.Empty);
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Is.Null);

        await using (IAsyncEnumerator<StreamingResponseUpdate> enumerator = ((IAsyncEnumerable<StreamingResponseUpdate>)result).GetAsyncEnumerator())
        {
            while (await enumerator.MoveNextAsync())
            {
                Assert.That(Activity.Current, Is.SameAs(parent));
            }
        }

        Assert.That(Activity.Current, Is.SameAs(parent));
        var activity = activities.Activities.Single();
        Assert.That(activity.ParentId, Is.EqualTo(parent.Id));
        Assert.That(activity.GetBaggageItem("caller-baggage"), Is.EqualTo("retained"));
        Assert.That(activity.GetTagItem("gen_ai.request.stream"), Is.EqualTo(latest ? true : null));
        Assert.That(activity.GetTagItem("gen_ai.response.id"), Is.EqualTo(ResponseId));
        Assert.That(activity.GetTagItem("gen_ai.response.finish_reasons"), Is.EqualTo(new[] { "stop" }));
        Assert.That(children.Single().ParentId, Is.EqualTo(activity.Id));
        AssertProviderAttribute(activity, latest);
        AssertSensitiveDataNotCaptured(activity);
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Has.Count.EqualTo(1));
        Assert.That(GetTotalUsageMeasurements(metrics, latest), Has.Count.EqualTo(2));
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.time_to_first_chunk")?.Count ?? 0, Is.EqualTo(latest ? 1 : 0));
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.time_per_output_chunk")?.Count ?? 0, Is.EqualTo(latest ? 1 : 0));
    }

    [TestCase(false)]
    [TestCase(true)]
    public async Task StreamingResultDisposedBeforeEnumerationEndsTheSpanAsCancelled(bool latest)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(latest);
        using var activities = new TestActivityListener(ActivitySourceName);
        using var metrics = new TestMeterListener(ActivitySourceName);
        using var parent = new Activity("parent").Start();
        var client = CreateStreamingClient(TerminalEvent());
        var options = CreateOptions();
        options.StreamingEnabled = true;

        AsyncStreamingResult<StreamingResponseUpdate> result = await client.CreateResponseStreamingAsync(options);
        Assert.That(activities.Activities, Is.Empty);

        await result.DisposeAsync();
        await result.DisposeAsync();

        Assert.That(Activity.Current, Is.SameAs(parent));
        var activity = activities.Activities.Single();
        Assert.That(activity.ParentId, Is.EqualTo(parent.Id));
        Assert.That(activity.GetTagItem("error.type"), Is.EqualTo("cancelled"));
        Assert.That(activity.Status, Is.EqualTo(ActivityStatusCode.Error));
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Has.Count.EqualTo(1));
        Assert.That(metrics.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
    }

    [TestCase("completed", null, "stop", null)]
    [TestCase("failed", null, "error", "server_error")]
    [TestCase("incomplete", "max_output_tokens", "length", null)]
    [TestCase("incomplete", "content_filter", "content_filter", null)]
    public async Task StreamingTerminalUpdatesAreRecordedExactlyOnce(string status, string reason, string finish, string error)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var activities = new TestActivityListener(ActivitySourceName);
        using var metrics = new TestMeterListener(ActivitySourceName);
        var body = CreateResponseBody(status, reason);
        var terminal = SseEvent($$"""{"type":"response.{{status}}","sequence_number":1,"response":{{body}}}""");
        var client = CreateStreamingClient(terminal + terminal);
        await ConsumeStream(client);

        var activity = activities.Activities.Single();
        Assert.That(activity.GetTagItem("gen_ai.response.finish_reasons"), Is.EqualTo(new[] { finish }));
        Assert.That(activity.GetTagItem("error.type"), Is.EqualTo(error));
        Assert.That(activity.GetTagItem("gen_ai.usage.input_tokens"), Is.EqualTo(InputTokens));
        Assert.That(activity.GetTagItem("gen_ai.usage.output_tokens"), Is.EqualTo(OutputTokens));
        Assert.That(activity.GetTagItem("gen_ai.usage.cache_read.input_tokens"), Is.EqualTo(5));
        Assert.That(activity.GetTagItem("gen_ai.usage.reasoning.output_tokens"), Is.EqualTo(7));
        AssertMetrics(metrics, true);
    }

    [TestCase("eof", "incomplete_stream")]
    [TestCase("done", "incomplete_stream")]
    [TestCase("error", "stream_error")]
    [TestCase("malformed", "System.Text.Json.JsonReaderException")]
    public async Task StreamingMissingTerminalDoesNotInventUsage(string ending, string errorType)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var activities = new TestActivityListener(ActivitySourceName);
        using var metrics = new TestMeterListener(ActivitySourceName);
        var content = ending switch
        {
            "done" => "data: [DONE]\n\n",
            "error" => SseEvent("""{"type":"error","sequence_number":1,"code":"sensitive code","message":"sensitive output","param":"sensitive input"}"""),
            "malformed" => "data: {invalid\n\n",
            _ => SseEvent("""{"type":"response.future_event","sequence_number":1}"""),
        };
        var client = CreateStreamingClient(content);

        if (ending == "malformed")
        {
            Assert.That(async () => await ConsumeStream(client), Throws.InstanceOf<JsonException>());
        }
        else
        {
            await ConsumeStream(client);
        }

        var activity = activities.Activities.Single();
        Assert.That(activity.GetTagItem("error.type"), Is.EqualTo(errorType));
        Assert.That(activity.Status, Is.EqualTo(ActivityStatusCode.Error));
        Assert.That(activity.StatusDescription, Is.Null);
        Assert.That(activity.GetTagItem("gen_ai.response.finish_reasons"), Is.EqualTo(new[] { "error" }));
        Assert.That(activity.GetTagItem("gen_ai.response.time_to_first_chunk"), Is.Null);
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.time_to_first_chunk"), Is.Null);
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Has.Count.EqualTo(1));
        Assert.That(metrics.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
        AssertSensitiveDataNotCaptured(activity);
    }

    [TestCase(false)]
    [TestCase(true)]
    public async Task StreamingDisposalAndCancellationPreserveParent(bool cancel)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var activities = new TestActivityListener(ActivitySourceName);
        using var metrics = new TestMeterListener(ActivitySourceName);
        using var cancellation = new CancellationTokenSource();
        using var parent = new Activity("parent").Start();
        var content = SseEvent("""{"type":"response.future_event","sequence_number":1}""") + TerminalEvent();
        var client = CreateStreamingClient(content);
        var options = CreateOptions();
        options.StreamingEnabled = true;

        AsyncStreamingResult<StreamingResponseUpdate> result = await client.CreateResponseStreamingAsync(options, cancellation.Token);
        var enumerator = ((IAsyncEnumerable<StreamingResponseUpdate>)result).GetAsyncEnumerator();
        Assert.That(await enumerator.MoveNextAsync(), Is.True);

        if (cancel)
        {
            cancellation.Cancel();
            await Assert.ThrowsAsync<OperationCanceledException>(async () => await enumerator.MoveNextAsync());
        }

        await enumerator.DisposeAsync();
        await enumerator.DisposeAsync();

        Assert.That(Activity.Current, Is.SameAs(parent));
        Assert.That(activities.Activities.Single().GetTagItem("error.type"),
            Is.EqualTo(cancel ? typeof(OperationCanceledException).FullName : "cancelled"));
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Has.Count.EqualTo(1));
        Assert.That(metrics.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
    }

    [TestCase(false, false)]
    [TestCase(false, true)]
    [TestCase(true, false)]
    [TestCase(true, true)]
    public async Task StreamingSignalsAreIndependent(bool trace, bool measure)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var activities = trace ? new TestActivityListener(ActivitySourceName) : null;
        using var metrics = measure ? new TestMeterListener(ActivitySourceName) : null;
        await ConsumeStream(CreateStreamingClient(TerminalEvent()));

        if (trace)
        {
            Assert.That(activities.Activities, Has.Count.EqualTo(1));
        }

        if (measure)
        {
            AssertMetrics(metrics, true);
        }

        Assert.That(Activity.Current, Is.Null);
    }

    [Test]
    public async Task StreamingFeatureSwitchOffSuppressesAllSignals()
    {
        using var activities = new TestActivityListener(ActivitySourceName);
        using var metrics = new TestMeterListener(ActivitySourceName);
        await ConsumeStream(CreateStreamingClient(TerminalEvent()));
        Assert.That(activities.Activities, Is.Empty);
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Is.Null);
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.time_to_first_chunk"), Is.Null);
        Assert.That(metrics.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
    }

    [TestCase(ActivityIdFormat.W3C)]
    [TestCase(ActivityIdFormat.Hierarchical)]
    public async Task StreamingWithoutModelPreservesParentAndSamplerTags(ActivityIdFormat format)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var metrics = new TestMeterListener(ActivitySourceName);
        var sampledTags = new List<KeyValuePair<string, object>>();
        Activity activity = null;
        using var listener = new ActivityListener
        {
            ShouldListenTo = source => source.Name == ActivitySourceName,
            Sample = (ref ActivityCreationOptions<ActivityContext> creation) =>
            {
                sampledTags.AddRange(creation.Tags);

                return ActivitySamplingResult.AllDataAndRecorded;
            },
            SampleUsingParentId = (ref ActivityCreationOptions<string> creation) =>
            {
                sampledTags.AddRange(creation.Tags);

                return ActivitySamplingResult.AllDataAndRecorded;
            },
            ActivityStopped = stopped => activity = stopped,
        };
        ActivitySource.AddActivityListener(listener);
        using var parent = new Activity("parent").SetIdFormat(format).Start();
        var client = CreateStreamingClient(TerminalEvent());
        var options = CreateOptions();
        options.Model = null;
        options.StreamingEnabled = true;

        await foreach (var update in await client.CreateResponseStreamingAsync(options))
        {
        }

        Assert.That(Activity.Current, Is.SameAs(parent));
        Assert.That(activity.ParentId, Is.EqualTo(parent.Id));
        Assert.That(activity.DisplayName, Is.EqualTo("chat"));
        Assert.That(activity.GetTagItem("gen_ai.request.model"), Is.Null);
        var tags = sampledTags.ToDictionary(tag => tag.Key, tag => tag.Value);
        Assert.That(tags["gen_ai.request.stream"], Is.EqualTo(true));
        Assert.That(tags["gen_ai.provider.name"], Is.EqualTo("openai"));
        Assert.That(tags["gen_ai.operation.name"], Is.EqualTo("chat"));
        Assert.That(tags["openai.api.type"], Is.EqualTo("responses"));
        Assert.That(tags["server.address"], Is.EqualTo(Host));
        Assert.That(tags["server.port"], Is.EqualTo(Port));
        Assert.That(tags.ContainsKey("gen_ai.request.model"), Is.False);
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration").Single().tags.ContainsKey("gen_ai.request.model"), Is.False);
    }

    [TestCase("send")]
    [TestCase("read")]
    [TestCase("cancel")]
    public void StreamingTransportFailuresAndPreCancellationEndTelemetry(string phase)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var activities = new TestActivityListener(ActivitySourceName);
        using var metrics = new TestMeterListener(ActivitySourceName);
        using var parent = new Activity("parent").Start();
        using var cancellation = new CancellationTokenSource();

        if (phase == "cancel")
        {
            cancellation.Cancel();
        }

        var client = CreateStreamingClient(TerminalEvent(),
            onSend: () =>
            {
                if (phase == "send")
                {
                    throw new InvalidOperationException("sensitive transport failure");
                }
            },
            streamFactory: phase == "read" ? () => new ThrowingReadStream() : null);
        Assert.That(async () => await ConsumeStream(client, cancellation.Token), Throws.Exception);
        Assert.That(Activity.Current, Is.SameAs(parent));
        var activity = activities.Activities.Single();
        Assert.That(activity.Status, Is.EqualTo(ActivityStatusCode.Error));
        Assert.That(activity.StatusDescription, Is.Null);
        Assert.That(activity.GetTagItem("error.type"), Is.Not.Null);
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Has.Count.EqualTo(1));
        Assert.That(metrics.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
    }

    [Test]
    public async Task TerminalWithoutUsageDoesNotManufactureTokenCounts()
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var activities = new TestActivityListener(ActivitySourceName);
        using var metrics = new TestMeterListener(ActivitySourceName);
        var body = System.Text.Json.Nodes.JsonNode.Parse(CompletedResponseBody);
        body["usage"] = null;
        var content = SseEvent($$"""{"type":"response.completed","sequence_number":1,"response":{{body.ToJsonString()}}}""");
        var client = CreateStreamingClient(content);
        await ConsumeStream(client);
        Assert.That(activities.Activities.Single().GetTagItem("gen_ai.usage.input_tokens"), Is.Null);
        Assert.That(activities.Activities.Single().GetTagItem("gen_ai.usage.output_tokens"), Is.Null);
        Assert.That(metrics.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Has.Count.EqualTo(1));
    }

    [Test]
    public async Task CancellationDuringAsyncReadRestoresCallerActivity()
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var activities = new TestActivityListener(ActivitySourceName);
        using var metrics = new TestMeterListener(ActivitySourceName);
        using var cancellation = new CancellationTokenSource();
        using var parent = new Activity("parent").Start();
        using var stream = new CancellableReadStream();
        var client = CreateStreamingClient("", streamFactory: () => stream);
        var options = CreateOptions();
        options.StreamingEnabled = true;
        AsyncStreamingResult<StreamingResponseUpdate> result = await client.CreateResponseStreamingAsync(options, cancellation.Token);
        await using var enumerator = ((IAsyncEnumerable<StreamingResponseUpdate>)result).GetAsyncEnumerator();
        var pendingMove = enumerator.MoveNextAsync().AsTask();
        await stream.Started.Task.WaitAsync(TimeSpan.FromSeconds(5));
        Assert.That(Activity.Current, Is.SameAs(parent));
        cancellation.Cancel();
        await Assert.ThrowsAsync<TaskCanceledException>(async () => await pendingMove);
        await enumerator.DisposeAsync();
        Assert.That(Activity.Current, Is.SameAs(parent));
        Assert.That(activities.Activities.Single().Status, Is.EqualTo(ActivityStatusCode.Error));
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Has.Count.EqualTo(1));
        Assert.That(metrics.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
    }

    [Test]
    public async Task TimingOnlyListenerEnablesStreamingScope()
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        var measurements = new List<double>();
        using var listener = new MeterListener
        {
            InstrumentPublished = (instrument, meterListener) =>
            {
                if ((instrument.Meter.Name == ActivitySourceName)
                    && (instrument.Name == "gen_ai.client.operation.time_to_first_chunk"))
                {
                    meterListener.EnableMeasurementEvents(instrument);
                }
            },
        };
        listener.SetMeasurementEventCallback<double>((_, value, _, _) => measurements.Add(value));
        listener.Start();
        await ConsumeStream(CreateStreamingClient(
            SseEvent("""{"type":"response.output_text.delta","sequence_number":1,"output_index":0,"content_index":0,"item_id":"message","delta":"sensitive output","logprobs":[]}""")
            + TerminalEvent()));
        Assert.That(measurements, Has.Count.EqualTo(1));
        Assert.That(measurements.Single(), Is.GreaterThanOrEqualTo(0));
    }

    [TestCase("response.audio_transcript.delta")]
    [TestCase("response.audio.transcript.delta")]
    public void OutputChunkTimingUsesProtocolArrivalTimesWithoutContent(string transcriptKind)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var metrics = new TestMeterListener(ActivitySourceName);
        var telemetry = new OpenTelemetrySource(s_endpoint);
        using var scope = telemetry.StartResponsesScope(CreateOptions());
        var now = 1.0;
        var lifecycle = scope.CreateStreamingLifecycle(() => now);
        lifecycle.OnEvent();

        foreach (var kind in new[]
        {
            "response.output_text.delta", "response.refusal.delta", "response.reasoning_text.delta",
            "response.reasoning_summary_text.delta", "response.function_call_arguments.delta",
            "response.custom_tool_call_input.delta", "response.mcp_call_arguments.delta",
            "response.code_interpreter_call_code.delta", "response.image_generation_call.partial_image",
            "response.audio.delta", transcriptKind,
        })
        {
            now += 2;
            lifecycle.OnEvent();
            var update = ModelReaderWriter.Read<StreamingResponseUpdate>(BinaryData.FromString(
                $$"""{"type":"{{kind}}","sequence_number":1,"output_index":0,"delta":"c2Vuc2l0aXZlIG91dHB1dA==","partial_image_b64":"c2Vuc2l0aXZlIG91dHB1dA=="}"""));

            if (kind == "response.audio_transcript.delta")
            {
                Assert.That(update.Kind, Is.EqualTo(StreamingResponseUpdateKind.ResponseAudioTranscriptDelta));
            }

            Assert.That(update.Kind.ToString(), Is.EqualTo(kind));
            lifecycle.OnUpdate(update);
        }
        now += 2;
        lifecycle.OnEvent();
        lifecycle.OnUpdate(ModelReaderWriter.Read<StreamingResponseUpdate>(BinaryData.FromString(
            """{"type":"response.output_item.done","sequence_number":2,"output_index":0,"item":{"type":"function_call","id":"f","call_id":"c","name":"sensitive tool","arguments":"sensitive arguments"}}""")));
        lifecycle.Complete(SseCompletionKind.EndOfStream);
        lifecycle.Complete(SseCompletionKind.Disposed);

        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.time_to_first_chunk").Single().value, Is.EqualTo(3.0));
        var intervals = metrics.GetMeasurements("gen_ai.client.operation.time_per_output_chunk");
        Assert.That(intervals, Has.Count.EqualTo(10));
        Assert.That(intervals.All(measurement => (double)measurement.value == 2.0), Is.True);
        Assert.That(intervals.SelectMany(measurement => measurement.tags.Values), Does.Not.Contain("sensitive output"));
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration"), Has.Count.EqualTo(1));
        Assert.That(metrics.GetInstrument("gen_ai.client.operation.time_to_first_chunk").Unit, Is.EqualTo("s"));
        Assert.That(((Histogram<double>)metrics.GetInstrument("gen_ai.client.operation.time_per_output_chunk"))
            .Advice.HistogramBucketBoundaries, Is.EqualTo(new[] { 0.01, 0.02, 0.04, 0.08, 0.16, 0.32, 0.64, 1.28, 2.56, 5.12, 10.24, 20.48, 40.96, 81.92 }));
    }

    [TestCase("response.audio_transcript.delta")]
    [TestCase("response.audio.transcript.delta")]
    public void TranscriptOnlyStreamRecordsOutputChunkIntervals(string kind)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var metrics = new TestMeterListener(ActivitySourceName);
        var telemetry = new OpenTelemetrySource(s_endpoint);
        using var scope = telemetry.StartResponsesScope(CreateOptions());
        var now = 1.0;
        var lifecycle = scope.CreateStreamingLifecycle(() => now);

        for (var sequence = 0; sequence < 3; sequence++)
        {
            lifecycle.OnEvent();
            var update = ModelReaderWriter.Read<StreamingResponseUpdate>(BinaryData.FromString(
                $$"""{"type":"{{kind}}","response_id":"resp_audio","sequence_number":{{sequence}},"delta":"sensitive transcript"}"""));
            Assert.That(update.Kind.ToString(), Is.EqualTo(kind));
            lifecycle.OnUpdate(update);
            now += 2;
        }

        lifecycle.Complete(SseCompletionKind.EndOfStream);

        var intervals = metrics.GetMeasurements("gen_ai.client.operation.time_per_output_chunk");
        Assert.That(intervals, Has.Count.EqualTo(2));
        Assert.That(intervals.All(measurement => (double)measurement.value == 2.0), Is.True);
        Assert.That(intervals.SelectMany(measurement => measurement.tags.Values), Does.Not.Contain("sensitive transcript"));
    }

    [TestCase("text", true)]
    [TestCase("refusal", true)]
    [TestCase("reasoning_summary", true)]
    [TestCase("function_name", true)]
    [TestCase("custom_tool_name", true)]
    [TestCase("mcp_tool_name", true)]
    [TestCase("mcp_approval_request_start", true)]
    [TestCase("completed_message", true)]
    [TestCase("completed_refusal", true)]
    [TestCase("completed_unknown_content", true)]
    [TestCase("completed_opaque_reasoning", true)]
    [TestCase("completed_reasoning_summary", true)]
    [TestCase("completed_reasoning_text", true)]
    [TestCase("completed_later_reasoning_text", true)]
    [TestCase("completed_empty_reasoning_parts", false)]
    [TestCase("completed_shell_call", true)]
    [TestCase("completed_program", true)]
    [TestCase("completed_mcp_approval_request", true)]
    [TestCase("usage", false)]
    [TestCase("unknown", false)]
    [TestCase("message_start", false)]
    [TestCase("reasoning_start", false)]
    [TestCase("unnamed_function_start", false)]
    [TestCase("completed_empty_message", false)]
    [TestCase("completed_empty_reasoning", false)]
    [TestCase("completed_mcp_tool_list", false)]
    [TestCase("completed_tool_result", false)]
    [TestCase("completed_compaction", false)]
    public void OnlyEventsWithOutputAreChunks(string kind, bool isChunk)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        const string created = """{"type":"response.created","response":{"id":"resp_metadata","created_at":1,"output":[],"parallel_tool_calls":false}}""";
        const string text = """{"type":"response.output_text.delta","output_index":1,"delta":"sensitive output"}""";
        var json = kind switch
        {
            "text" => """{"type":"response.output_text.delta","output_index":0,"delta":"sensitive output"}""",
            "refusal" => """{"type":"response.refusal.delta","output_index":0,"delta":"sensitive output"}""",
            "reasoning_summary" => """{"type":"response.reasoning_summary_text.delta","output_index":0,"delta":"sensitive output"}""",
            "function_name" => """{"type":"response.output_item.added","output_index":0,"item":{"type":"function_call","call_id":"c","name":"sensitive tool","arguments":""}}""",
            "custom_tool_name" => """{"type":"response.output_item.added","output_index":0,"item":{"type":"custom_tool_call","call_id":"c","name":"sensitive tool","input":""}}""",
            "mcp_tool_name" => """{"type":"response.output_item.added","output_index":0,"item":{"type":"mcp_call","id":"m","server_label":"s","name":"sensitive tool","arguments":""}}""",
            "mcp_approval_request_start" => """{"type":"response.output_item.added","output_index":0,"item":{"type":"mcp_approval_request","id":"a","server_label":"s","name":"sensitive tool","arguments":"{}"}}""",
            "completed_message" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"message","id":"m","role":"assistant","content":[{"type":"output_text","text":"sensitive output","annotations":[]}]}}""",
            "completed_refusal" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"message","id":"m","role":"assistant","content":[{"type":"refusal","refusal":"sensitive output"}]}}""",
            "completed_unknown_content" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"message","id":"m","role":"assistant","content":[{"type":"future_content","data":"sensitive output"}]}}""",
            "completed_opaque_reasoning" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"reasoning","id":"r","summary":[],"encrypted_content":"opaque"}}""",
            "completed_reasoning_summary" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"reasoning","id":"r","summary":[{"type":"summary_text","text":"sensitive output"}]}}""",
            "completed_reasoning_text" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"reasoning","id":"r","summary":[],"content":[{"type":"reasoning_text","text":"sensitive output"}]}}""",
            "completed_later_reasoning_text" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"reasoning","id":"r","summary":[],"content":[{"type":"reasoning_text","text":""},{"type":"reasoning_text","text":"sensitive output"}]}}""",
            "completed_empty_reasoning_parts" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"reasoning","id":"r","summary":[],"content":[{"type":"reasoning_text","text":""},{"type":"reasoning_text","text":""}]}}""",
            "completed_shell_call" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"shell_call","id":"s","call_id":"c","status":"completed","action":{"commands":["sensitive command"]}}}""",
            "completed_program" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"program","id":"p","call_id":"c","code":"sensitive code","fingerprint":"opaque"}}""",
            "completed_mcp_approval_request" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"mcp_approval_request","id":"a","server_label":"s","name":"sensitive tool","arguments":"{}"}}""",
            "usage" => """{"type":"response.in_progress","response":{"id":"resp_metadata","created_at":1,"output":[],"parallel_tool_calls":false,"usage":{"input_tokens":12,"output_tokens":34,"total_tokens":46}}}""",
            "message_start" => """{"type":"response.output_item.added","output_index":0,"item":{"type":"message","id":"m","role":"assistant","content":[]}}""",
            "reasoning_start" => """{"type":"response.output_item.added","output_index":0,"item":{"type":"reasoning","id":"r","summary":[],"encrypted_content":"opaque"}}""",
            "unnamed_function_start" => """{"type":"response.output_item.added","output_index":0,"item":{"type":"function_call","call_id":"c","name":"","arguments":""}}""",
            "completed_empty_message" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"message","id":"m","role":"assistant","content":[{"type":"output_text","text":"","annotations":[]}]}}""",
            "completed_empty_reasoning" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"reasoning","id":"r","summary":[],"content":[]}}""",
            "completed_mcp_tool_list" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"mcp_list_tools","id":"l","server_label":"s","tools":[{"name":"sensitive tool","input_schema":{}}]}}""",
            "completed_tool_result" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"shell_call_output","id":"o","call_id":"c","output":[]}}""",
            "completed_compaction" => """{"type":"response.output_item.done","output_index":0,"item":{"type":"compaction","id":"cmp","encrypted_content":"opaque"}}""",
            _ => """{"type":"response.future_event"}""",
        };

        // Events arrive one second apart. Each result is the time to the first chunk, then the intervals between chunks.
        Assert.That(MeasureChunks(created, json, text), Is.EqualTo(isChunk ? new[] { 2.0, 1.0 } : new[] { 3.0 }));
        Assert.That(MeasureChunks(text, json, text), Is.EqualTo(isChunk ? new[] { 1.0, 1.0, 1.0 } : new[] { 1.0, 2.0 }));
        Assert.That(MeasureChunks(created, json), Is.EqualTo(isChunk ? new[] { 2.0 } : []));
    }

    [Test]
    public void CompletedToolCallIsNotAnotherChunkAfterItsName()
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        const string item = """{"type":"custom_tool_call","call_id":"c","name":"sensitive tool","input":""}""";

        Assert.That(MeasureChunks(
            $$$"""{"type":"response.output_item.added","output_index":0,"item":{{{item}}}}""",
            $$$"""{"type":"response.output_item.done","output_index":0,"item":{{{item}}}}"""), Is.EqualTo(new[] { 1.0 }));
    }

    [TestCase("response.output_text.delta")]
    [TestCase("response.refusal.delta")]
    [TestCase("response.reasoning_text.delta")]
    [TestCase("response.reasoning_summary_text.delta")]
    [TestCase("response.function_call_arguments.delta")]
    [TestCase("response.custom_tool_call_input.delta")]
    [TestCase("response.mcp_call_arguments.delta")]
    [TestCase("response.code_interpreter_call_code.delta")]
    [TestCase("response.image_generation_call.partial_image")]
    public void EmptyDeltasAreNotChunks(string kind)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        var empty = $$"""{"type":"{{kind}}","output_index":0,"delta":"","partial_image_b64":""}""";
        const string text = """{"type":"response.output_text.delta","output_index":1,"delta":"sensitive output"}""";

        Assert.That(MeasureChunks(empty, text, empty, text), Is.EqualTo(new[] { 2.0, 2.0 }));
    }

    [TestCase("response.created")]
    [TestCase("response.in_progress")]
    [TestCase("response.queued")]
    public void StreamingTimingsIncludeModelReportedByFirstEvent(string kind)
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var metrics = new TestMeterListener(ActivitySourceName);
        using var scope = new OpenTelemetrySource(s_endpoint).StartResponsesScope(CreateOptions());
        var now = 1.0;
        var lifecycle = scope.CreateStreamingLifecycle(() => now);
        lifecycle.OnEvent();
        lifecycle.OnUpdate(ModelReaderWriter.Read<StreamingResponseUpdate>(BinaryData.FromString(
            $$$"""{"type":"{{{kind}}}","sequence_number":0,"response":{"id":"resp_metadata","created_at":1,"model":"{{{ResponseModel}}}","service_tier":"default","output":[],"parallel_tool_calls":false}}""")));

        for (var sequence = 1; sequence <= 2; sequence++)
        {
            now += 2;
            lifecycle.OnEvent();
            lifecycle.OnUpdate(ModelReaderWriter.Read<StreamingResponseUpdate>(BinaryData.FromString(
                $$"""{"type":"response.output_text.delta","sequence_number":{{sequence}},"output_index":0,"content_index":0,"item_id":"message","delta":"sensitive output","logprobs":[]}""")));
        }

        lifecycle.Complete(SseCompletionKind.Disposed);

        var first = metrics.GetMeasurements("gen_ai.client.operation.time_to_first_chunk").Single();
        var output = metrics.GetMeasurements("gen_ai.client.operation.time_per_output_chunk").Single();
        Assert.That(first.value, Is.EqualTo(3.0));
        Assert.That(output.value, Is.EqualTo(2.0));

        foreach (var measurement in new[] { first, output })
        {
            Assert.That(measurement.tags["gen_ai.response.model"], Is.EqualTo(ResponseModel));
            Assert.That(measurement.tags.ContainsKey("openai.response.service_tier"), Is.False);
            Assert.That(measurement.tags.ContainsKey("openai.response.system_fingerprint"), Is.False);
        }

        var duration = metrics.GetMeasurements("gen_ai.client.operation.duration").Single();
        Assert.That(duration.tags["gen_ai.response.model"], Is.EqualTo(ResponseModel));
        Assert.That(duration.tags["openai.response.service_tier"], Is.EqualTo("default"));
    }

    [Test]
    public void StreamingTimingsDoNotApplyFutureResponseModelToEarlierMeasurements()
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var metrics = new TestMeterListener(ActivitySourceName);
        using var scope = new OpenTelemetrySource(s_endpoint).StartResponsesScope(CreateOptions());
        var now = 1.0;
        var lifecycle = scope.CreateStreamingLifecycle(() => now);
        var events = new[]
        {
            """{"type":"response.output_text.delta","sequence_number":0,"output_index":0,"delta":"first"}""",
            """{"type":"response.output_text.delta","sequence_number":1,"output_index":0,"delta":"second"}""",
            """{"type":"response.in_progress","sequence_number":2,"response":{"id":"resp_metadata","created_at":1,"model":"model-known-later","output":[],"parallel_tool_calls":false}}""",
            """{"type":"response.output_text.delta","sequence_number":3,"output_index":0,"delta":"third"}""",
            """{"type":"response.completed","sequence_number":4,"response":{"id":"resp_metadata","created_at":1,"model":"terminal-model","status":"completed","output":[],"parallel_tool_calls":false}}""",
        };

        foreach (var json in events)
        {
            lifecycle.OnEvent();
            lifecycle.OnUpdate(ModelReaderWriter.Read<StreamingResponseUpdate>(BinaryData.FromString(json)));
            now++;
        }

        lifecycle.Complete(SseCompletionKind.EndOfStream);

        var first = metrics.GetMeasurements("gen_ai.client.operation.time_to_first_chunk").Single();
        Assert.That(first.tags.ContainsKey("gen_ai.response.model"), Is.False);
        var intervals = metrics.GetMeasurements("gen_ai.client.operation.time_per_output_chunk");
        Assert.That(intervals, Has.Count.EqualTo(2));
        Assert.That(intervals[0].tags.ContainsKey("gen_ai.response.model"), Is.False);
        Assert.That(intervals[1].tags["gen_ai.response.model"], Is.EqualTo("model-known-later"));
        Assert.That(metrics.GetMeasurements("gen_ai.client.operation.duration").Single().tags["gen_ai.response.model"], Is.EqualTo("terminal-model"));
    }

    [Test]
    public void StreamingExceptionDurationRetainsPreviouslyReportedResponseMetadata()
    {
        using var enabled = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var convention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(true);
        using var metrics = new TestMeterListener(ActivitySourceName);
        using var scope = new OpenTelemetrySource(s_endpoint).StartResponsesScope(CreateOptions());
        var lifecycle = scope.CreateStreamingLifecycle(() => 1.0);
        lifecycle.OnEvent();
        lifecycle.OnUpdate(ModelReaderWriter.Read<StreamingResponseUpdate>(BinaryData.FromString(
            $$$"""{"type":"response.created","sequence_number":0,"response":{"id":"resp_metadata","created_at":1,"model":"{{{ResponseModel}}}","service_tier":"default","output":[],"parallel_tool_calls":false}}""")));
        lifecycle.OnException(new IOException("sensitive read failure"));
        lifecycle.Complete(SseCompletionKind.Disposed);

        var duration = metrics.GetMeasurements("gen_ai.client.operation.duration").Single();
        Assert.That(duration.tags["gen_ai.response.model"], Is.EqualTo(ResponseModel));
        Assert.That(duration.tags["openai.response.service_tier"], Is.EqualTo("default"));
        Assert.That(duration.tags["error.type"], Is.EqualTo(typeof(IOException).FullName));
        Assert.That(duration.tags.Values, Does.Not.Contain("sensitive read failure"));
        Assert.That(metrics.GetMeasurements("gen_ai.client.inference.usage.input_tokens"), Is.Null);
    }

    private static double[] MeasureChunks(params string[] updates)
    {
        using var metrics = new TestMeterListener(ActivitySourceName);
        using var scope = new OpenTelemetrySource(s_endpoint).StartResponsesScope(CreateOptions());
        var now = 0.0;
        var lifecycle = scope.CreateStreamingLifecycle(() => now);

        foreach (var json in updates)
        {
            now++;
            lifecycle.OnEvent();
            lifecycle.OnUpdate(ModelReaderWriter.Read<StreamingResponseUpdate>(BinaryData.FromString(json)));
        }

        lifecycle.Complete(SseCompletionKind.EndOfStream);

        return new[] { "gen_ai.client.operation.time_to_first_chunk", "gen_ai.client.operation.time_per_output_chunk" }
            .SelectMany(name => metrics.GetMeasurements(name) ?? [])
            .Select(measurement => (double)measurement.value)
            .ToArray();
    }

    private static string SseEvent(string json)
    {
        using var document = JsonDocument.Parse(json);

        return $"data: {JsonSerializer.Serialize(document.RootElement)}\n\n";
    }

    private static string TerminalEvent()
        => SseEvent($$"""{"type":"response.completed","sequence_number":3,"response":{{CompletedResponseBody}}}""");

    private static ResponsesClient CreateStreamingClient(string content, Action onSend = null,
        Func<Stream> streamFactory = null, int? maxRetries = null)
    {
        var transport = new MockPipelineTransport(_ =>
        {
            onSend?.Invoke();

            return new MockPipelineResponse(200)
            {
                ContentStream = streamFactory?.Invoke() ?? new MemoryStream(Encoding.UTF8.GetBytes(content)),
            };
        })
        {
            ExpectSyncPipeline = false,
        };
        var options = new ResponsesClientOptions
        {
            Endpoint = s_endpoint,
            Transport = transport,
        };

        if (maxRetries.HasValue)
        {
            options.RetryPolicy = new ClientRetryPolicy(maxRetries.Value);
        }

        return new ResponsesClient(new ApiKeyCredential("not-a-real-key"), options);
    }

    private sealed class ThrowingReadStream : MemoryStream
    {
        public override int Read(byte[] buffer, int offset, int count) => throw new IOException("sensitive read failure");

        public override int Read(Span<byte> buffer) => throw new IOException("sensitive read failure");

        public override Task<int> ReadAsync(byte[] buffer, int offset, int count, CancellationToken cancellationToken)
            => ReadAsync(buffer.AsMemory(offset, count), cancellationToken).AsTask();

        public override async ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default)
        {
            await Task.Yield();

            throw new IOException("sensitive read failure");
        }
    }

    private sealed class CancellableReadStream : Stream
    {
        public TaskCompletionSource<bool> Started { get; } = new(TaskCreationOptions.RunContinuationsAsynchronously);

        public override Task<int> ReadAsync(byte[] buffer, int offset, int count, CancellationToken cancellationToken)
            => ReadAsync(buffer.AsMemory(offset, count), cancellationToken).AsTask();

        public override async ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default)
        {
            Started.TrySetResult(true);
            await Task.Delay(Timeout.Infinite, cancellationToken);

            return 0;
        }

        public override int Read(byte[] buffer, int offset, int count) => throw new NotSupportedException();

        public override bool CanRead => true;

        public override bool CanSeek => false;

        public override bool CanWrite => false;

        public override long Length => throw new NotSupportedException();

        public override long Position
        {
            get => throw new NotSupportedException();
            set => throw new NotSupportedException();
        }

        public override void Flush() => throw new NotSupportedException();

        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();

        public override void SetLength(long value) => throw new NotSupportedException();

        public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();
    }

    private static async Task ConsumeStream(ResponsesClient client, CancellationToken cancellationToken = default)
    {
        var options = CreateOptions();
        options.StreamingEnabled = true;

        await foreach (var update in await client.CreateResponseStreamingAsync(options, cancellationToken))
        {
        }
    }

    private static ResponsesClient CreateClient(string responseBody, int status = 200, bool useAsync = false)
    {
        var transport = new MockPipelineTransport(_ => new MockPipelineResponse(status).WithContent(responseBody))
        {
            ExpectSyncPipeline = !useAsync,
        };
        var options = new ResponsesClientOptions
        {
            Endpoint = s_endpoint,
            Transport = transport,
        };

        return new ResponsesClient(new ApiKeyCredential("not-a-real-key"), options);
    }

    private static CreateResponseOptions CreateOptions()
    {
        var options = new CreateResponseOptions(RequestModel, [ResponseItem.CreateUserMessageItem(SensitiveInput)])
        {
            ConversationOptions = new ResponseConversationOptions
            {
                ConversationId = ConversationId,
            },
#pragma warning disable CS0618
            EndUserId = "sensitive-user",
#pragma warning restore CS0618
            Instructions = "sensitive instructions",
            MaxOutputTokenCount = 100,
            PreviousResponseId = PreviousResponseId,
            ReasoningOptions = new ResponseReasoningOptions
            {
                ReasoningEffortLevel = ResponseReasoningEffortLevel.High,
            },
            SafetyIdentifier = "sensitive-safety-id",
            ServiceTier = ResponseServiceTier.Flex,
            Temperature = 0.4f,
            TextOptions = new ResponseTextOptions
            {
                TextFormat = ResponseTextFormat.CreateJsonObjectFormat(),
            },
            TopP = 0.8f,
        };
        options.Metadata["sensitive-key"] = "sensitive-value";

        return options;
    }

    private static ResponseResult CreateResponseResult(string status, string incompleteReason, string errorCode = "server_error")
        => ModelReaderWriter.Read<ResponseResult>(BinaryData.FromString(CreateResponseBody(status, incompleteReason, errorCode)));

    private static string CreateResponseBody(string status, string incompleteReason, string errorCode = "server_error")
    {
        var error = status == "failed"
            ? $"\"error\":{{\"code\":\"{errorCode}\",\"message\":\"synthetic failure\",\"param\":null,\"type\":\"server_error\"}},"
            : "\"error\":null,";
        var incompleteDetails = incompleteReason is null
            ? "\"incomplete_details\":null,"
            : $"\"incomplete_details\":{{\"reason\":\"{incompleteReason}\"}},";

        return $$"""
            {
              "id": "{{ResponseId}}",
              "object": "response",
              "created_at": 1,
              "status": "{{status}}",
              {{error}}
              {{incompleteDetails}}
              "model": "{{ResponseModel}}",
              "output": [],
              "parallel_tool_calls": false,
              "service_tier": "default",
              "tools": [],
              "usage": {
                "input_tokens": {{InputTokens}},
                "input_tokens_details": {"cached_tokens": 5},
                "output_tokens": {{OutputTokens}},
                "output_tokens_details": {"reasoning_tokens": 7},
                "total_tokens": 46
              }
            }
            """;
    }

    private static void AssertProviderAttribute(Activity activity, bool useLatestSemanticConventions)
    {
        if (useLatestSemanticConventions)
        {
            Assert.That(activity.GetTagItem("gen_ai.provider.name"), Is.EqualTo("openai"));
            Assert.That(activity.GetTagItem("gen_ai.system"), Is.Null);
        }
        else
        {
            Assert.That(activity.GetTagItem("gen_ai.system"), Is.EqualTo("openai"));
            Assert.That(activity.GetTagItem("gen_ai.provider.name"), Is.Null);
        }
    }

    private static void AssertSensitiveDataNotCaptured(Activity activity)
    {
        Assert.That(activity.GetTagItem("gen_ai.input.messages"), Is.Null);
        Assert.That(activity.GetTagItem("gen_ai.output.messages"), Is.Null);
        Assert.That(activity.GetTagItem("gen_ai.system_instructions"), Is.Null);
        Assert.That(activity.GetTagItem("gen_ai.tool.definitions"), Is.Null);
        Assert.That(activity.GetTagItem("user.id"), Is.Null);
        var telemetryValues = activity.TagObjects.Select(tag => tag.Value?.ToString()).Append(activity.StatusDescription);
        Assert.That(telemetryValues, Does.Not.Contain(SensitiveInput));
        Assert.That(telemetryValues, Does.Not.Contain("sensitive output"));
        Assert.That(telemetryValues, Does.Not.Contain("sensitive instructions"));
        Assert.That(telemetryValues, Does.Not.Contain("sensitive-user"));
        Assert.That(telemetryValues, Does.Not.Contain("sensitive-safety-id"));
        Assert.That(telemetryValues, Does.Not.Contain("sensitive-value"));
    }

    private static void AssertMetrics(TestMeterListener meterListener, bool useLatestSemanticConventions)
    {
        var durations = meterListener.GetMeasurements("gen_ai.client.operation.duration");
        Assert.That(durations, Has.Count.EqualTo(1));
        Assert.That(durations[0].tags["gen_ai.operation.name"], Is.EqualTo("chat"));
        Assert.That(durations[0].tags["gen_ai.request.model"], Is.EqualTo(RequestModel));
        Assert.That(durations[0].tags["gen_ai.response.model"], Is.EqualTo(ResponseModel));

        var usage = GetTotalUsageMeasurements(meterListener, useLatestSemanticConventions);
        Assert.That(usage, Has.Count.EqualTo(2));

        if (useLatestSemanticConventions)
        {
            Assert.That(meterListener.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
            Assert.That(usage[0].value, Is.EqualTo(InputTokens));
            Assert.That(usage[1].value, Is.EqualTo(OutputTokens));
            Assert.That(usage.All(measurement => measurement.tags["gen_ai.token.modality"].Equals("unknown")), Is.True);
            Assert.That(meterListener.GetMeasurements("gen_ai.client.inference.operation.input_tokens").Single().value, Is.EqualTo(InputTokens));
            Assert.That(meterListener.GetMeasurements("gen_ai.client.inference.operation.output_tokens").Single().value, Is.EqualTo(OutputTokens));
            Assert.That(meterListener.GetMeasurements("gen_ai.client.inference.usage.cache_read.input_tokens").Single().value, Is.EqualTo(5L));
            Assert.That(meterListener.GetMeasurements("gen_ai.client.inference.usage.reasoning.output_tokens").Single().value, Is.EqualTo(7L));
            Assert.That(meterListener.GetMeasurements("gen_ai.client.inference.usage.cache_write.input_tokens"), Is.Null);
        }
        else
        {
            Assert.That(usage.Single(measurement => measurement.tags["gen_ai.token.type"].Equals("input")).value, Is.EqualTo(InputTokens));
            Assert.That(usage.Single(measurement => measurement.tags["gen_ai.token.type"].Equals("output")).value, Is.EqualTo(OutputTokens));
        }

        foreach (var measurement in durations.Concat(usage))
        {
            if (useLatestSemanticConventions)
            {
                Assert.That(measurement.tags["gen_ai.provider.name"], Is.EqualTo("openai"));
                Assert.That(measurement.tags.ContainsKey("openai.api.type"), Is.False);
                Assert.That(measurement.tags["openai.response.service_tier"], Is.EqualTo("default"));
            }
            else
            {
                Assert.That(measurement.tags["gen_ai.system"], Is.EqualTo("openai"));
                Assert.That(measurement.tags.ContainsKey("openai.api.type"), Is.False);
                Assert.That(measurement.tags.ContainsKey("openai.response.service_tier"), Is.False);
            }
        }
    }

    private static List<TestMeterListener.TestMeasurement> GetTotalUsageMeasurements(TestMeterListener listener, bool latest)
        => latest
            ? listener.GetMeasurements("gen_ai.client.inference.usage.input_tokens")
                .Concat(listener.GetMeasurements("gen_ai.client.inference.usage.output_tokens")).ToList()
            : listener.GetMeasurements("gen_ai.client.token.usage");

    private const string CompletedResponseBody =
        """
        {
          "id": "resp_synthetic",
          "object": "response",
          "created_at": 1,
          "status": "completed",
          "error": null,
          "incomplete_details": null,
          "model": "response-model",
          "output": [
            {
              "id": "msg_synthetic",
              "type": "message",
              "status": "completed",
              "content": [
                {
                  "type": "output_text",
                  "annotations": [],
                  "logprobs": [],
                  "text": "sensitive output"
                }
              ],
              "role": "assistant"
            },
            null,
            {
              "id": "cmp_synthetic",
              "type": "COMPACTION",
              "encrypted_content": "sensitive compaction content"
            }
          ],
          "parallel_tool_calls": false,
          "service_tier": "default",
          "tools": [],
          "usage": {
            "input_tokens": 12,
            "input_tokens_details": {"cached_tokens": 5},
            "output_tokens": 34,
            "output_tokens_details": {"reasoning_tokens": 7},
            "total_tokens": 46
          }
        }
        """;

    private const string ErrorResponseBody =
        """
        {
          "error": {
            "message": "sensitive request failure",
            "type": "invalid_request_error",
            "param": null,
            "code": "invalid_request"
          }
        }
        """;
}
