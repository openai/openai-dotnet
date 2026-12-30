using Microsoft.ClientModel.TestFramework;
using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;
using OpenAI.Chat;
using OpenAI.Embeddings;
using OpenAI.Moderations;
using OpenAI.Responses;
using OpenAI.VectorStores;
using System;
using System.ClientModel;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.Json;
using System.Threading.Tasks;

namespace OpenAI.Tests.Miscellaneous;

[Parallelizable(ParallelScope.All)]
[Category("Smoke")]
public class SinglePassInputTests : ClientTestBase
{
    public SinglePassInputTests(bool isAsync) : base(isAsync)
    {
    }

    [Test]
    public async Task CompleteChatPreservesAllMessages()
    {
        using var messages = CreateQueue<ChatMessage>(new SystemChatMessage("Answer in Spanish."), new UserChatMessage("Hello"));
        using MemoryStream request = new();
        ChatClient client = CreateProxyFromClient(CreateClient(request).GetChatClient("model"));

        await client.CompleteChatAsync(messages.GetConsumingEnumerable());

        using JsonDocument body = JsonDocument.Parse(request.ToArray());
        Assert.That(body.RootElement.GetProperty("messages").EnumerateArray().Select(m => m.GetProperty("content").GetString()),
            Is.EqualTo(new[] { "Answer in Spanish.", "Hello" }));
    }

    [Test]
    public void CompleteChatRejectsNullAndEmptyMessages()
    {
        using MemoryStream request = new();
        ChatClient client = CreateProxyFromClient(CreateClient(request).GetChatClient("model"));
        using var empty = CreateQueue<ChatMessage>();

        Assert.That(async () => await client.CompleteChatAsync((IEnumerable<ChatMessage>)null),
            Throws.TypeOf<ArgumentNullException>().With.Property("ParamName").EqualTo("messages"));
        Assert.That(async () => await client.CompleteChatAsync(Array.Empty<ChatMessage>()),
            Throws.TypeOf<ArgumentException>().With.Property("ParamName").EqualTo("messages"));
        Assert.That(async () => await client.CompleteChatAsync(empty.GetConsumingEnumerable()),
            Throws.TypeOf<ArgumentException>().With.Property("ParamName").EqualTo("messages"));
        Assert.That(request.Length, Is.Zero);
    }

    [Test]
    public async Task GenerateEmbeddingsPreservesAllTextInputs()
    {
        using var inputs = CreateQueue("first", "second");
        using MemoryStream request = new();
        EmbeddingClient client = CreateProxyFromClient(CreateClient(request, """{"data":[]}""").GetEmbeddingClient("model"));

        await client.GenerateEmbeddingsAsync(inputs.GetConsumingEnumerable());

        using JsonDocument body = JsonDocument.Parse(request.ToArray());
        Assert.That(body.RootElement.GetProperty("input").EnumerateArray().Select(i => i.GetString()),
            Is.EqualTo(new[] { "first", "second" }));
    }

    [Test]
    public async Task GenerateEmbeddingsPreservesTheOnlyTokenInput()
    {
        using var inputs = CreateQueue<ReadOnlyMemory<int>>(new int[] { 1, 2 });
        using MemoryStream request = new();
        EmbeddingClient client = CreateProxyFromClient(CreateClient(request, """{"data":[]}""").GetEmbeddingClient("model"));

        await client.GenerateEmbeddingsAsync(inputs.GetConsumingEnumerable());

        using JsonDocument body = JsonDocument.Parse(request.ToArray());
        JsonElement tokens = body.RootElement.GetProperty("input").EnumerateArray().Single();
        Assert.That(tokens.EnumerateArray().Select(t => t.GetInt32()), Is.EqualTo(new[] { 1, 2 }));
    }

    [Test]
    public async Task AddFileBatchPreservesAllFileIds()
    {
        using var ids = CreateQueue("file-1", "file-2");
        using MemoryStream request = new();
        VectorStoreClient client = CreateProxyFromClient(CreateClient(request).GetVectorStoreClient());

        await client.AddFileBatchToVectorStoreAsync("vs_1", ids.GetConsumingEnumerable());

        using JsonDocument body = JsonDocument.Parse(request.ToArray());
        Assert.That(body.RootElement.GetProperty("file_ids").EnumerateArray().Select(i => i.GetString()),
            Is.EqualTo(new[] { "file-1", "file-2" }));
    }

    [Test]
    public async Task ClassifyTextPreservesAllInputs()
    {
        using var inputs = CreateQueue("first", "second");
        using MemoryStream request = new();
        ModerationClient client = CreateProxyFromClient(CreateClient(request, """{"results":[]}""").GetModerationClient("model"));

        await client.ClassifyTextAsync(inputs.GetConsumingEnumerable());

        using JsonDocument body = JsonDocument.Parse(request.ToArray());
        Assert.That(body.RootElement.GetProperty("input").EnumerateArray().Select(i => i.GetString()),
            Is.EqualTo(new[] { "first", "second" }));
    }

    [Test]
    public async Task ClassifyInputsPreservesAllParts()
    {
        using var inputs = CreateQueue(ModerationInputPart.CreateTextPart("first"), ModerationInputPart.CreateTextPart("second"));
        using MemoryStream request = new();
        const string response = """{"results":[{"flagged":false,"categories":{},"category_scores":{}}]}""";
        ModerationClient client = CreateProxyFromClient(CreateClient(request, response).GetModerationClient("model"));

        await client.ClassifyInputsAsync(inputs.GetConsumingEnumerable());

        using JsonDocument body = JsonDocument.Parse(request.ToArray());
        Assert.That(body.RootElement.GetProperty("input").EnumerateArray().Select(i => i.GetProperty("text").GetString()),
            Is.EqualTo(new[] { "first", "second" }));
    }

    private OpenAIClient CreateClient(MemoryStream request, string response = "{}")
    {
        MockPipelineTransport transport = new(message =>
        {
            message.Request.Content.WriteTo(request);
            return new MockPipelineResponse(200).WithContent(response);
        })
        {
            ExpectSyncPipeline = !IsAsync
        };
        return new OpenAIClient(new ApiKeyCredential("key"), new OpenAIClientOptions { Transport = transport });
    }

    internal static BlockingCollection<T> CreateQueue<T>(params T[] items)
    {
        BlockingCollection<T> queue = new(new ConcurrentQueue<T>(items));
        queue.CompleteAdding();
        return queue;
    }
}

[Category("Smoke")]
public class SinglePassInputModelTests
{
    [Test]
    public void ResponseUserMessagePreservesAllParts()
    {
        using var parts = SinglePassInputTests.CreateQueue(
            ResponseContentPart.CreateInputTextPart("first"), ResponseContentPart.CreateInputTextPart("second"));

        MessageResponseItem message = ResponseItem.CreateUserMessageItem(parts.GetConsumingEnumerable());

        Assert.That(message.Content.Select(part => part.Text), Is.EqualTo(new[] { "first", "second" }));
    }

    [Test]
    public void AssistantMessagePreservesTheOnlyToolCall()
    {
        ChatToolCall call = ChatToolCall.CreateFunctionToolCall("call_1", "lookup", BinaryData.FromString("{}"));
        using var calls = SinglePassInputTests.CreateQueue(call);

        AssistantChatMessage message = new(calls.GetConsumingEnumerable());

        Assert.That(message.ToolCalls, Is.EqualTo(new[] { call }));
    }

    [TestCase("user")]
    [TestCase("assistant")]
    [TestCase("tool")]
    public void ChatMessageAcceptsSinglePassContent(string role)
    {
        using var parts = SinglePassInputTests.CreateQueue(ChatMessageContentPart.CreateTextPart("hello"));

        ChatMessage Create(IEnumerable<ChatMessageContentPart> content) => role switch
        {
            "user" => new UserChatMessage(content),
            "assistant" => new AssistantChatMessage(content),
            "tool" => new ToolChatMessage("call_1", content),
            _ => throw new ArgumentOutOfRangeException(nameof(role))
        };

        Assert.That(Create(parts.GetConsumingEnumerable()).Content.Single().Text, Is.EqualTo("hello"));
        Assert.That(() => Create(Array.Empty<ChatMessageContentPart>()),
            Throws.TypeOf<ArgumentException>().With.Property("ParamName").EqualTo("contentParts"));
        Assert.That(() => Create(null), Throws.TypeOf<ArgumentNullException>());
    }
}
