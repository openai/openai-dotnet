using NUnit.Framework;
using OpenAI.Chat;
using OpenAI.Telemetry;
using System;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Diagnostics;
using System.Diagnostics.Metrics;
using System.Linq;
using System.Net.Sockets;
using System.Reflection;
using System.Threading;
using System.Threading.Tasks;
using static OpenAI.Tests.Telemetry.TestActivityListener;
using static OpenAI.Tests.Telemetry.TestMeterListener;

namespace OpenAI.Tests.Telemetry;

#pragma warning disable OPENAI001

[TestFixture]
[NonParallelizable]
[Category("Telemetry")]
[Category("Smoke")]
public class ChatTelemetryTests
{
    private const string RequestModel = "requestModel";
    private const string Host = "host";
    private const int Port = 42;
    private static readonly string Endpoint = $"https://{Host}:{Port}/path";
    private const string CompletionId = "chatcmpl-9fG9OILMJnKZARXDwxoCnLcvDsDDX";
    private const string CompletionContent = "hello world";
    private const string ResponseModel = "responseModel";
    private const string FinishReason = "stop";
    private const int PromptTokens = 2;
    private const int CompletionTokens = 42;

    [Test]
    public void AllTelemetryOff()
    {
        var telemetry = new OpenTelemetrySource(RequestModel, new Uri(Endpoint));
        Assert.That(telemetry.StartChatScope(new ChatCompletionOptions()), Is.Null);
        Assert.That(Activity.Current, Is.Null);
    }

    [Test]
    public void SwitchOffAllTelemetryOn()
    {
        using var activityListener = new TestActivityListener("OpenAI.ChatClient");
        using var meterListener = new TestMeterListener("OpenAI.ChatClient");
        var telemetry = new OpenTelemetrySource(RequestModel, new Uri(Endpoint));
        Assert.That(telemetry.StartChatScope(new ChatCompletionOptions()), Is.Null);
        Assert.That(Activity.Current, Is.Null);
    }

    [TestCase(false)]
    [TestCase(true)]
    public void MetricsOnTracingOff(bool useLatestSemconv)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(useLatestSemconv);

        var telemetry = new OpenTelemetrySource(RequestModel, new Uri(Endpoint));

        using var meterListener = new TestMeterListener("OpenAI.ChatClient");

        var elapsedMax = Stopwatch.StartNew();
        using var scope = telemetry.StartChatScope(new ChatCompletionOptions());
        var elapsedMin = Stopwatch.StartNew();

        Assert.That(Activity.Current, Is.Null);
        Assert.That(scope, Is.Not.Null);

        // so we have some duration to measure
        Thread.Sleep(20);

        elapsedMin.Stop();

        var response = CreateChatCompletion();
        scope.RecordChatCompletion(response);
        scope.Dispose();

        ValidateDuration(meterListener, response, elapsedMin.Elapsed, elapsedMax.Elapsed, useLatestSemconv);
        ValidateUsage(meterListener, response, PromptTokens, CompletionTokens, useLatestSemconv);
    }

    [TestCase(false)]
    [TestCase(true)]
    public void MetricsOnTracingOffException(bool useLatestSemconv)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(useLatestSemconv);

        var telemetry = new OpenTelemetrySource(RequestModel, new Uri(Endpoint));
        using var meterListener = new TestMeterListener("OpenAI.ChatClient");

        using (var scope = telemetry.StartChatScope(new ChatCompletionOptions()))
        {
            scope.RecordException(new TaskCanceledException());
        }

        ValidateDuration(meterListener, null, TimeSpan.MinValue, TimeSpan.MaxValue, useLatestSemconv);
        Assert.That(meterListener.GetMeasurements("gen_ai.client.token.usage"), Is.Null);
    }

    [TestCase(false)]
    [TestCase(true)]
    public void TracingOnMetricsOff(bool useLatestSemconv)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(useLatestSemconv);

        var telemetry = new OpenTelemetrySource(RequestModel, new Uri(Endpoint));
        using var listener = new TestActivityListener("OpenAI.ChatClient");

        var chatCompletion = CreateChatCompletion();

        Activity activity = null;

        using (var scope = telemetry.StartChatScope(new ChatCompletionOptions()))
        {
            activity = Activity.Current;
            Assert.That(activity.GetTagItem("gen_ai.request.temperature"), Is.Null);
            Assert.That(activity.GetTagItem("gen_ai.request.top_p"), Is.Null);
            Assert.That(activity.GetTagItem("gen_ai.request.max_tokens"), Is.Null);

            Assert.That(scope, Is.Not.Null);

            scope.RecordChatCompletion(chatCompletion);
        }

        Assert.That(Activity.Current, Is.Null);
        Assert.That(listener.Activities.Count, Is.EqualTo(1));

        ValidateChatActivity(listener.Activities.Single(), chatCompletion, RequestModel, Host, Port, useLatestSemconv: useLatestSemconv);
    }

    [Test]
    public void ChatTracingAllAttributes()
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(false);
        var telemetry = new OpenTelemetrySource(RequestModel, new Uri(Endpoint));
        using var listener = new TestActivityListener("OpenAI.ChatClient");
        var options = new ChatCompletionOptions()
        {
            Temperature = 0.42f,
            MaxOutputTokenCount = 200,
            TopP = 0.9f
        };
        SetMessages(options, new UserChatMessage("hello"));

        var chatCompletion = CreateChatCompletion();

        using (var scope = telemetry.StartChatScope(options))
        {
            Assert.That((float)Activity.Current.GetTagItem("gen_ai.request.temperature"), Is.EqualTo(options.Temperature.Value).Within(0.01));
            Assert.That((float)Activity.Current.GetTagItem("gen_ai.request.top_p"), Is.EqualTo(options.TopP.Value).Within(0.01));
            Assert.That(Activity.Current.GetTagItem("gen_ai.request.max_tokens"), Is.EqualTo(options.MaxOutputTokenCount.Value));
            scope.RecordChatCompletion(chatCompletion);
        }

        Assert.That(Activity.Current, Is.Null);

        ValidateChatActivity(listener.Activities.Single(), chatCompletion, RequestModel, Host, Port, useLatestSemconv: false);
    }

    [TestCase(false)]
    [TestCase(true)]
    public void ChatTracingException(bool useLatestSemconv)
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        using var _semanticConvention = TestSemanticConventionOptIn.SetLatestGenAiSemanticConvention(useLatestSemconv);

        var telemetry = new OpenTelemetrySource(RequestModel, new Uri(Endpoint));
        using var listener = new TestActivityListener("OpenAI.ChatClient");

        var error = new SocketException(42, "test error");

        using (var scope = telemetry.StartChatScope(new ChatCompletionOptions()))
        {
            scope.RecordException(error);
        }

        Assert.That(Activity.Current, Is.Null);

        ValidateChatActivity(listener.Activities.Single(), error, RequestModel, Host, Port, useLatestSemconv: useLatestSemconv);
    }

    [TestCase("gen_ai_latest_experimental", true)]
    [TestCase("http/dup, gen_ai_latest_experimental", true)]
    [TestCase("http/dup", false)]
    [TestCase("", false)]
    public void SemanticConventionStabilityOptInParsing(string value, bool expected)
    {
        using var _ = TestSemanticConventionOptIn.SetSemanticConventionOptIn(value);

        Assert.That(OpenTelemetrySemanticConventionStabilityOptIn.IsLatestGenAiSemanticConventionEnabled, Is.EqualTo(expected));
    }

    [Test]
    [Ignore("Temporarily disabling for reliability.")]
    public async Task ChatTracingAndMetricsMultiple()
    {
        using var _ = TestAppContextSwitchHelper.EnableOpenTelemetry();
        var source = new OpenTelemetrySource(RequestModel, new Uri(Endpoint));

        using var activityListener = new TestActivityListener("OpenAI.ChatClient");
        using var meterListener = new TestMeterListener("OpenAI.ChatClient");

        var options = new ChatCompletionOptions();

        var tasks = new Task[5];
        int numberOfSuccessfulResponses = 3;
        int totalPromptTokens = 0, totalCompletionTokens = 0;

        for (int i = 0; i < tasks.Length; i++)
        {
            int t = i;
            // don't let Activity.Current escape the scope
            tasks[i] = Task.Run(async () =>
            {
                using var scope = source.StartChatScope(options);
                await Task.Delay(10);

                if (t < numberOfSuccessfulResponses)
                {
                    var promptTokens = Random.Shared.Next(100);
                    var completionTokens = Random.Shared.Next(100);

                    var completion = CreateChatCompletion(promptTokens, completionTokens);
                    totalPromptTokens += promptTokens;
                    totalCompletionTokens += completionTokens;
                    scope.RecordChatCompletion(completion);
                }
                else
                {
                    scope.RecordException(new TaskCanceledException());
                }
            });
        }

        await Task.WhenAll(tasks);

        Assert.That(activityListener.Activities.Count, Is.EqualTo(tasks.Length));

        var durations = meterListener.GetMeasurements("gen_ai.client.operation.duration");
        Assert.That(durations.Count, Is.EqualTo(tasks.Length));
        Assert.That(durations.Count(d => !d.tags.ContainsKey("error.type")), Is.EqualTo(numberOfSuccessfulResponses));

        var usages = meterListener.GetMeasurements("gen_ai.client.token.usage");
        // we don't report usage if there was no response
        Assert.That(usages.Count, Is.EqualTo(numberOfSuccessfulResponses * 2));
        Assert.That(usages.Where(u => u.tags.ContainsKey("error.type")), Is.Empty);

        Assert.That(usages
            .Where(u => u.tags.Contains(new KeyValuePair<string, object>("gen_ai.token.type", "input")))
            .Sum(u => (long)u.value), Is.EqualTo(totalPromptTokens));
        Assert.That(usages
            .Where(u => u.tags.Contains(new KeyValuePair<string, object>("gen_ai.token.type", "output")))
            .Sum(u => (long)u.value), Is.EqualTo(totalCompletionTokens));
    }

    [Test]
    public void ModelFactoryTotalsRemainAvailableWithoutInventingOptionalDetails()
    {
        var usage = OpenTelemetryTokenUsage.FromChat(OpenAIChatModelFactory.ChatTokenUsage(
            inputTokenCount: 12, outputTokenCount: 34,
            inputTokenDetails: OpenAIChatModelFactory.ChatInputTokenUsageDetails(),
            outputTokenDetails: OpenAIChatModelFactory.ChatOutputTokenUsageDetails()));
        Assert.That(usage.InputTokens, Is.EqualTo(12L));
        Assert.That(usage.OutputTokens, Is.EqualTo(34L));
        Assert.That(usage.InputAudioTokens, Is.Null);
        Assert.That(usage.OutputAudioTokens, Is.Null);
        Assert.That(usage.CacheReadInputTokens, Is.Null);
        Assert.That(usage.CacheWriteInputTokens, Is.Null);
        Assert.That(usage.ReasoningOutputTokens, Is.Null);
    }

    [Test]
    public void ModelFactoryDefaultCountsDoNotInventAvailability()
    {
        var usage = OpenTelemetryTokenUsage.FromChat(OpenAIChatModelFactory.ChatTokenUsage());
        Assert.That(usage.InputTokens, Is.Null);
        Assert.That(usage.OutputTokens, Is.Null);
    }

    private void SetMessages(ChatCompletionOptions options, params ChatMessage[] messages)
    {
        var messagesProperty = typeof(ChatCompletionOptions).GetProperty("Messages", BindingFlags.Instance | BindingFlags.NonPublic);
        messagesProperty.SetValue(options, messages.ToList());
    }

    private void ValidateDuration(TestMeterListener listener, ChatCompletion response, TimeSpan durationMin, TimeSpan durationMax, bool useLatestSemconv = false)
    {
        var duration = listener.GetInstrument("gen_ai.client.operation.duration");
        Assert.That(duration, Is.Not.Null);
        Assert.That(duration, Is.InstanceOf<Histogram<double>>());
        Assert.That(
            ((Histogram<double>)duration).Advice.HistogramBucketBoundaries,
            Is.EqualTo(new double[] { 0.01, 0.02, 0.04, 0.08, 0.16, 0.32, 0.64, 1.28, 2.56, 5.12, 10.24, 20.48, 40.96, 81.92 }));

        var measurements = listener.GetMeasurements("gen_ai.client.operation.duration");
        Assert.That(measurements, Is.Not.Null);
        Assert.That(measurements.Count, Is.EqualTo(1));

        var measurement = measurements[0];
        Assert.That(measurement.value, Is.InstanceOf<double>());
        Assert.That((double)measurement.value, Is.GreaterThanOrEqualTo(durationMin.TotalSeconds));
        Assert.That((double)measurement.value, Is.LessThanOrEqualTo(durationMax.TotalSeconds));

        ValidateChatMetricTags(measurement, response, RequestModel, Host, Port, useLatestSemconv: useLatestSemconv);
    }

    private void ValidateUsage(TestMeterListener listener, ChatCompletion response, int inputTokens, int outputTokens, bool useLatestSemconv = false)
    {
        if (useLatestSemconv)
        {
            Assert.That(listener.GetMeasurements("gen_ai.client.token.usage"), Is.Null);

            foreach (var direction in new[] { "input", "output" })
            {
                var expected = direction == "input" ? inputTokens : outputTokens;
                var counter = listener.GetMeasurements($"gen_ai.client.inference.usage.{direction}_tokens").Single();
                var histogram = listener.GetMeasurements($"gen_ai.client.inference.operation.{direction}_tokens").Single();
                Assert.That(counter.value, Is.EqualTo(expected));
                Assert.That(counter.tags["gen_ai.token.modality"], Is.EqualTo("unknown"));
                Assert.That(histogram.value, Is.EqualTo(expected));
                Assert.That(histogram.tags.ContainsKey("gen_ai.token.modality"), Is.False);
                ValidateChatMetricTags(counter, response, RequestModel, Host, Port, useLatestSemconv: true);
                ValidateChatMetricTags(histogram, response, RequestModel, Host, Port, useLatestSemconv: true);
            }

            return;
        }

        var usage = listener.GetInstrument("gen_ai.client.token.usage");
        Assert.That(usage, Is.Not.Null);
        Assert.That(usage, Is.InstanceOf<Histogram<long>>());
        Assert.That(
            ((Histogram<long>)usage).Advice.HistogramBucketBoundaries,
            Is.EqualTo(new long[] { 1, 4, 16, 64, 256, 1024, 4096, 16384, 65536, 262144, 1048576, 4194304, 16777216, 67108864 }));

        var measurements = listener.GetMeasurements("gen_ai.client.token.usage");
        Assert.That(measurements, Is.Not.Null);
        Assert.That(measurements.Count, Is.EqualTo(2));

        foreach (var measurement in measurements)
        {
            Assert.That(measurement.value, Is.InstanceOf<long>());
            ValidateChatMetricTags(measurement, response, RequestModel, Host, Port, useLatestSemconv: useLatestSemconv);
        }

        Assert.That(measurements[0].tags.TryGetValue("gen_ai.token.type", out var type));
        Assert.That(type, Is.InstanceOf<string>());

        TestMeasurement input = (type is "input") ? measurements[0] : measurements[1];
        TestMeasurement output = (type is "input") ? measurements[1] : measurements[0];

        Assert.That(input.value, Is.EqualTo(inputTokens));
        Assert.That(output.value, Is.EqualTo(outputTokens));
    }

    private static ChatCompletion CreateChatCompletion(int promptTokens = PromptTokens, int completionTokens = CompletionTokens)
    {
        var completion = BinaryData.FromString(
            $$"""
            {
              "id": "{{CompletionId}}",
              "created": 1719621282,
              "choices": [
                {
                  "message": {
                    "role": "assistant",
                    "content": "{{CompletionContent}}"
                  },
                  "logprobs": null,
                  "index": 0,
                  "finish_reason": "{{FinishReason}}"
                }
              ],
              "model": "{{ResponseModel}}",
              "system_fingerprint": "fp_7ec89fabc6",
              "usage": {
                "completion_tokens": {{completionTokens}},
                "prompt_tokens": {{promptTokens}},
                "total_tokens": 42
              }
            }
            """);

        return ModelReaderWriter.Read<ChatCompletion>(completion);
    }
}

#pragma warning restore OPENAI001
