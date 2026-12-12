using Microsoft.ClientModel.TestFramework;
using NUnit.Framework;
using OpenAI.Responses;
using OpenAI.Tests.Utility;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Linq;
using System.Net.ServerSentEvents;
using System.Text.Json;
using System.Threading.Tasks;

namespace OpenAI.Tests.Responses;

#pragma warning disable OPENAI001

[Category("Responses")]
public partial class ResponsesProtocolTests : OpenAIRecordedTestBase
{
    public ResponsesProtocolTests(bool isAsync) : base(isAsync)
    {
        TestTimeoutInSeconds = 30;
    }

    [RecordedTest]
    public async Task CanCreateResponse()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        using BinaryContent content = BinaryContent.Create(BinaryData.FromString($$"""
            {
                "model": "{{TestModel.Responses}}",
                "input": "Say hello."
            }
            """));

        ClientResult result = await client.CreateResponseAsync(content, requestOptions: null);

        using JsonDocument document = JsonDocument.Parse(result.GetRawResponse().Content);
        JsonElement root = document.RootElement;

        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(root.GetProperty("object").GetString(), Is.EqualTo("response"));
        Assert.That(root.GetProperty("id").GetString(), Is.Not.Null.And.Not.Empty);
        Assert.That(root.GetProperty("status").GetString(), Is.EqualTo("completed"));
        Assert.That(GetOutputText(root), Is.Not.Null.And.Not.Empty);
    }

    [RecordedTest]
    public async Task CanCreateResponseStreaming()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        using BinaryContent content = BinaryContent.Create(BinaryData.FromString($$"""
            {
                "model": "{{TestModel.Responses}}",
                "input": "Say hello.",
                "stream": true
            }
            """));

        ClientResult result = await client.CreateResponseAsync(content, new RequestOptions() { BufferResponse = false });

        List<JsonElement> events = await ReadServerSentEventsAsync(result);

        Assert.That(events, Is.Not.Empty);
        Assert.That(GetEventType(events.First()), Is.EqualTo("response.created"));
        Assert.That(GetEventType(events.Last()), Is.EqualTo("response.completed"));

        List<int> sequenceNumbers = events.Select(e => e.GetProperty("sequence_number").GetInt32()).ToList();
        Assert.That(sequenceNumbers, Is.Ordered.Ascending);
        Assert.That(sequenceNumbers, Is.Unique);

        string streamedText = string.Concat(events
            .Where(e => GetEventType(e) == "response.output_text.delta")
            .Select(e => e.GetProperty("delta").GetString()));
        string completedText = GetOutputText(events.Last().GetProperty("response"));

        Assert.That(streamedText, Is.Not.Null.And.Not.Empty);
        Assert.That(streamedText, Is.EqualTo(completedText));
    }

    [RecordedTest]
    public async Task CanGetResponse()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        string responseId = await CreateResponseAndGetIdAsync(client);

        ClientResult result = await client.GetResponseAsync(responseId, retrievalOptions: null, requestOptions: null);

        using JsonDocument document = JsonDocument.Parse(result.GetRawResponse().Content);
        JsonElement root = document.RootElement;

        Assert.That(result.GetRawResponse().Status, Is.EqualTo(200));
        Assert.That(root.GetProperty("object").GetString(), Is.EqualTo("response"));
        Assert.That(root.GetProperty("id").GetString(), Is.EqualTo(responseId));
        Assert.That(GetOutputText(root), Is.Not.Null.And.Not.Empty);
    }

    [RecordedTest]
    public async Task CanGetResponseStreaming()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        using BinaryContent content = BinaryContent.Create(BinaryData.FromString("""
            {
                "model": "gpt-4.1-mini",
                "input": "Tell me a short bedtime story.",
                "background": true,
                "stream": true
            }
            """));

        ClientResult createResult = await client.CreateResponseAsync(content, new RequestOptions() { BufferResponse = false });

        // Stop reading once the response is queued so that the rest of the stream can be resumed via GetResponse.
        List<JsonElement> createEvents = await ReadServerSentEventsAsync(createResult, stopAfter: e => GetEventType(e) == "response.queued");
        JsonElement queuedEvent = createEvents.Last();

        Assert.That(GetEventType(queuedEvent), Is.EqualTo("response.queued"));

        string responseId = queuedEvent.GetProperty("response").GetProperty("id").GetString();
        int lastSequenceNumber = queuedEvent.GetProperty("sequence_number").GetInt32();

        Assert.That(responseId, Is.Not.Null.And.Not.Empty);

        ResponseRetrievalOptions retrievalOptions = new()
        {
            StreamingEnabled = true,
            StartingAfterSequenceNumber = lastSequenceNumber,
        };

        ClientResult getResult = await client.GetResponseAsync(responseId, retrievalOptions, new RequestOptions() { BufferResponse = false });

        List<JsonElement> resumedEvents = await ReadServerSentEventsAsync(getResult);

        Assert.That(resumedEvents, Is.Not.Empty);
        Assert.That(resumedEvents.First().GetProperty("sequence_number").GetInt32(), Is.EqualTo(lastSequenceNumber + 1));

        JsonElement completedEvent = resumedEvents.Last();
        Assert.That(GetEventType(completedEvent), Is.EqualTo("response.completed"));
        Assert.That(completedEvent.GetProperty("response").GetProperty("id").GetString(), Is.EqualTo(responseId));
    }

    [RecordedTest]
    public async Task CanPaginateResponseInputItems()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        using BinaryContent content = BinaryContent.Create(BinaryData.FromString($$"""
            {
                "model": "{{TestModel.Responses}}",
                "input": [
                    { "role": "user", "content": "Item 1" },
                    { "role": "user", "content": "Item 2" },
                    { "role": "user", "content": "Item 3" },
                    { "role": "user", "content": "Item 4" }
                ]
            }
            """));

        ClientResult createResult = await client.CreateResponseAsync(content, requestOptions: null);
        string responseId = GetId(createResult);

        ResponsesItemCollectionOptions collectionOptions = new() { PageSizeLimit = 2 };

        ClientResult page1Result = await client.GetResponseInputItemCollectionPageAsync(responseId, collectionOptions, requestOptions: null);

        using JsonDocument page1 = JsonDocument.Parse(page1Result.GetRawResponse().Content);
        List<string> page1Ids = GetItemIds(page1.RootElement);
        string page1LastId = page1.RootElement.GetProperty("last_id").GetString();

        Assert.That(page1.RootElement.GetProperty("object").GetString(), Is.EqualTo("list"));
        Assert.That(page1Ids, Has.Count.EqualTo(2));
        Assert.That(page1.RootElement.GetProperty("has_more").GetBoolean(), Is.True);
        Assert.That(page1LastId, Is.EqualTo(page1Ids.Last()));

        collectionOptions.AfterId = page1LastId;

        ClientResult page2Result = await client.GetResponseInputItemCollectionPageAsync(responseId, collectionOptions, requestOptions: null);

        using JsonDocument page2 = JsonDocument.Parse(page2Result.GetRawResponse().Content);
        List<string> page2Ids = GetItemIds(page2.RootElement);

        Assert.That(page2Ids, Has.Count.EqualTo(2));
        Assert.That(page2.RootElement.GetProperty("has_more").GetBoolean(), Is.False);
        Assert.That(page2Ids.Intersect(page1Ids), Is.Empty);
    }

    [RecordedTest]
    public async Task CanDeleteResponse()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        string responseId = await CreateResponseAndGetIdAsync(client);

        ClientResult result = await client.DeleteResponseAsync(responseId, requestOptions: null);

        using JsonDocument document = JsonDocument.Parse(result.GetRawResponse().Content);
        JsonElement root = document.RootElement;

        Assert.That(root.GetProperty("id").GetString(), Is.EqualTo(responseId));
        Assert.That(root.GetProperty("deleted").GetBoolean(), Is.True);
    }

    [RecordedTest]
    public async Task CanCancelResponse()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        using BinaryContent content = BinaryContent.Create(BinaryData.FromString("""
            {
                "model": "gpt-4.1-mini",
                "input": "Hello, model!",
                "background": true
            }
            """));

        ClientResult createResult = await client.CreateResponseAsync(content, requestOptions: null);
        string responseId = GetId(createResult);

        ClientResult result = await client.CancelResponseAsync(responseId, requestOptions: null);

        using JsonDocument document = JsonDocument.Parse(result.GetRawResponse().Content);
        JsonElement root = document.RootElement;

        Assert.That(root.GetProperty("id").GetString(), Is.EqualTo(responseId));
        Assert.That(root.GetProperty("status").GetString(), Is.EqualTo("cancelled"));
    }

    [RecordedTest]
    public async Task ErrorOptionsControlWhetherErrorResponsesThrow()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        // Deleting the response guarantees that retrieving it afterward returns a 404.
        string responseId = await CreateResponseAndGetIdAsync(client);
        await client.DeleteResponseAsync(responseId, requestOptions: null);

        ClientResultException exception = await Assert.ThrowsAsync<ClientResultException>(
            async () => await client.GetResponseAsync(responseId, retrievalOptions: null, requestOptions: null));

        Assert.That(exception.Status, Is.EqualTo(404));
        Assert.That(exception.GetRawResponse(), Is.Not.Null);

        RequestOptions noThrowOptions = new() { ErrorOptions = ClientErrorBehaviors.NoThrow };
        ClientResult result = await client.GetResponseAsync(responseId, retrievalOptions: null, noThrowOptions);
        PipelineResponse response = result.GetRawResponse();

        Assert.That(response.Status, Is.EqualTo(404));
        Assert.That(response.IsError, Is.True);

        using JsonDocument document = JsonDocument.Parse(response.Content);
        Assert.That(document.RootElement.GetProperty("error").GetProperty("message").GetString(), Is.Not.Null.And.Not.Empty);
    }

    [RecordedTest]
    public async Task CanGetInputTokenCounts()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        BinaryData inputTokensRequestBody = BinaryData.FromBytes("""
            {
                "model": "gpt-4o-mini",
                "input": "Tell me a joke."
            }
            """u8.ToArray());

        using BinaryContent requestContent = BinaryContent.Create(inputTokensRequestBody);
        ClientResult result = await client.CountResponseInputTokensAsync(requestContent, requestOptions: null);

        Assert.That(result, Is.Not.Null);

        using JsonDocument responseJson = JsonDocument.Parse(result.GetRawResponse().Content.ToString());
        JsonElement root = responseJson.RootElement;

        Assert.That(root.GetProperty("object").GetString(), Is.EqualTo("response.input_tokens"));
        Assert.That(root.GetProperty("input_tokens").GetInt32(), Is.GreaterThan(0));
    }

    [RecordedTest]
    public async Task CanCompactConversation()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        const string prompt = "Create a simple landing page for a dog petting café.";
        using BinaryContent createContent = BinaryContent.Create(BinaryData.FromString($$"""
            {
                "model": "{{TestModel.Responses}}",
                "input": [
                    {
                        "type": "message",
                        "role": "user",
                        "content": [{ "type": "input_text", "text": {{JsonSerializer.Serialize(prompt)}} }]
                    }
                ]
            }
            """));

        ClientResult createResult = await client.CreateResponseAsync(createContent, requestOptions: null);
        using JsonDocument initialResponse = JsonDocument.Parse(createResult.GetRawResponse().Content);
        JsonElement initial = initialResponse.RootElement;
        string assistantText = GetOutputText(initial);
        Assert.That(assistantText, Is.Not.Empty);

        BinaryData compactRequestBody = BinaryData.FromString($$"""
            {
                "model": {{initial.GetProperty("model").GetRawText()}},
                "input": [
                    {
                        "role": "user",
                        "content": {{JsonSerializer.Serialize(prompt)}}
                    },
                    {
                        "id": {{initial.GetProperty("output")[0].GetProperty("id").GetRawText()}},
                        "type": "message",
                        "status": "completed",
                        "content": [
                            {
                                "type": "output_text",
                                "text": {{JsonSerializer.Serialize(assistantText)}}
                            }
                        ],
                        "role": "assistant"
                    }
                ]
            }
            """);

        using BinaryContent requestContent = BinaryContent.Create(compactRequestBody);
        ClientResult result = await client.CompactResponseAsync(requestContent, requestOptions: null);

        Assert.That(result, Is.Not.Null);

        using JsonDocument responseJson = JsonDocument.Parse(result.GetRawResponse().Content.ToString());
        JsonElement root = responseJson.RootElement;

        Assert.That(root.GetProperty("object").GetString(), Is.EqualTo("response.compaction"));
        Assert.That(root.TryGetProperty("output", out JsonElement outputElement), Is.True);
        Assert.That(outputElement.GetArrayLength(), Is.GreaterThan(0));

        // Verify that the output contains a compaction item.
        bool hasCompactionItem = false;
        foreach (JsonElement item in outputElement.EnumerateArray())
        {
            if (item.GetProperty("type").GetString() == "compaction")
            {
                hasCompactionItem = true;
                Assert.That(item.TryGetProperty("encrypted_content", out _), Is.True);
            }
        }
        Assert.That(hasCompactionItem, Is.True, "Expected the compaction output to contain a compaction item.");

        // Verify usage information is present.
        Assert.That(root.TryGetProperty("usage", out JsonElement usageElement), Is.True);
        Assert.That(usageElement.GetProperty("input_tokens").GetInt32(), Is.GreaterThan(0));
        Assert.That(usageElement.GetProperty("total_tokens").GetInt32(), Is.GreaterThan(0));
    }

    private static async Task<string> CreateResponseAndGetIdAsync(ResponsesClient client)
    {
        using BinaryContent content = BinaryContent.Create(BinaryData.FromString($$"""
            {
                "model": "{{TestModel.Responses}}",
                "input": "Say hello."
            }
            """));

        ClientResult result = await client.CreateResponseAsync(content, requestOptions: null);
        return GetId(result);
    }

    private static string GetId(ClientResult result)
    {
        using JsonDocument document = JsonDocument.Parse(result.GetRawResponse().Content);
        return document.RootElement.GetProperty("id").GetString();
    }

    private static string GetEventType(JsonElement sseEvent) => sseEvent.GetProperty("type").GetString();

    private static List<string> GetItemIds(JsonElement page)
        => page.GetProperty("data").EnumerateArray().Select(item => item.GetProperty("id").GetString()).ToList();

    private static string GetOutputText(JsonElement response)
        => string.Concat(response.GetProperty("output").EnumerateArray()
            .Where(item => item.GetProperty("type").GetString() == "message")
            .SelectMany(item => item.GetProperty("content").EnumerateArray())
            .Where(part => part.GetProperty("type").GetString() == "output_text")
            .Select(part => part.GetProperty("text").GetString()));

    private async Task<List<JsonElement>> ReadServerSentEventsAsync(ClientResult result, Func<JsonElement, bool> stopAfter = null)
    {
        using PipelineResponse response = result.GetRawResponse();

        Assert.That(response.Headers.TryGetValue("Content-Type", out string contentType), Is.True);
        Assert.That(contentType, Does.StartWith("text/event-stream"));
        Assert.That(response.ContentStream, Is.Not.Null);

        List<JsonElement> events = [];
        SseParser<string> parser = SseParser.Create(response.ContentStream);

        if (IsAsync)
        {
            await foreach (SseItem<string> item in parser.EnumerateAsync())
            {
                if (AddEvent(events, item, stopAfter))
                {
                    break;
                }
            }
        }
        else
        {
            foreach (SseItem<string> item in parser.Enumerate())
            {
                if (AddEvent(events, item, stopAfter))
                {
                    break;
                }
            }
        }

        return events;
    }

    private static bool AddEvent(List<JsonElement> events, SseItem<string> item, Func<JsonElement, bool> stopAfter)
    {
        using JsonDocument document = JsonDocument.Parse(item.Data);
        JsonElement sseEvent = document.RootElement.Clone();
        events.Add(sseEvent);
        return stopAfter?.Invoke(sseEvent) == true;
    }
}

#pragma warning restore OPENAI001