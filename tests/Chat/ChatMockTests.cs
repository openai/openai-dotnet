using Microsoft.ClientModel.TestFramework;
using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;
using OpenAI.Chat;
using System;
using System.ClientModel;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Chat;

[Parallelizable(ParallelScope.All)]
[Category("Chat")]
[Category("Smoke")]
public class ChatMockTests : ClientTestBase
{
    private static readonly ApiKeyCredential s_fakeCredential = new ApiKeyCredential("key");

    public ChatMockTests(bool isAsync) : base(isAsync)
    {
    }

    private static readonly List<ChatMessage> s_messages = new()
    {
        new UserChatMessage("Message content.")
    };

    [Test]
    public async Task CompleteChatDeserializesId()
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "id": "chat_id"
        }
        """);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, clientOptions));

        ChatCompletion chatCompletion = await client.CompleteChatAsync(s_messages);

        Assert.That(chatCompletion.Id, Is.EqualTo("chat_id"));
    }

    [Test]
    public async Task CompleteChatDeserializesCreatedAt()
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "created": 1704096000
        }
        """);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, clientOptions));

        ChatCompletion chatCompletion = await client.CompleteChatAsync(s_messages);

        Assert.That(chatCompletion.CreatedAt.ToUnixTimeSeconds(), Is.EqualTo(1704096000));
    }

    [Test]
    public async Task CompleteChatDeserializesModel()
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "model": "model_name"
        }
        """);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, clientOptions));

        ChatCompletion chatCompletion = await client.CompleteChatAsync(s_messages);

        Assert.That(chatCompletion.Model, Is.EqualTo("model_name"));
    }

    [Test]
    public async Task CompleteChatDeserializesSystemFingerprint()
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "system_fingerprint": "fingerprint_value"
        }
        """);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, clientOptions));

        ChatCompletion chatCompletion = await client.CompleteChatAsync(s_messages);

        Assert.That(chatCompletion.SystemFingerprint, Is.EqualTo("fingerprint_value"));
    }

    [Test]
    public async Task CompleteChatDeserializesUsage()
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "usage": {
                "prompt_tokens": 10,
                "completion_tokens": 20,
                "total_tokens": 30
            }
        }
        """);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, clientOptions));

        ChatCompletion chatCompletion = await client.CompleteChatAsync(s_messages);

        Assert.That(chatCompletion.Usage.InputTokenCount, Is.EqualTo(10));
        Assert.That(chatCompletion.Usage.OutputTokenCount, Is.EqualTo(20));
        Assert.That(chatCompletion.Usage.TotalTokenCount, Is.EqualTo(30));
    }

    [Test]
    [TestCase("stop", ChatFinishReason.Stop)]
    [TestCase("length", ChatFinishReason.Length)]
    [TestCase("content_filter", ChatFinishReason.ContentFilter)]
    [TestCase("tool_calls", ChatFinishReason.ToolCalls)]
    [TestCase("function_call", ChatFinishReason.FunctionCall)]
    public async Task CompleteChatDeserializesFinishReason(string stringReason, ChatFinishReason expectedReason)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, $$"""
        {
            "choices": [
                {
                    "finish_reason": "{{stringReason}}"
                }
            ]
        }
        """);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, clientOptions));

        ChatCompletion chatCompletion = await client.CompleteChatAsync(s_messages);

        Assert.That(chatCompletion.FinishReason, Is.EqualTo(expectedReason));
    }

    [Test]
    [TestCase("system", ChatMessageRole.System)]
    [TestCase("user", ChatMessageRole.User)]
    [TestCase("assistant", ChatMessageRole.Assistant)]
    [TestCase("tool", ChatMessageRole.Tool)]
    [TestCase("function", ChatMessageRole.Function)]
    public async Task CompleteChatDeserializesRole(string stringRole, ChatMessageRole expectedRole)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, $$"""
        {
            "choices": [
                {
                    "message": {
                        "role": "{{stringRole}}"
                    }
                }
            ]
        }
        """);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, clientOptions));

        ChatCompletion chatCompletion = await client.CompleteChatAsync(s_messages);

        Assert.That(chatCompletion.Role, Is.EqualTo(expectedRole));
    }

    [Test]
    public async Task CompleteChatDeserializesTextContent()
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "choices": [
                {
                    "message": {
                        "content": "This is the content."
                    }
                }
            ]
        }
        """);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, clientOptions));

        ChatCompletion chatCompletion = await client.CompleteChatAsync(s_messages);
        ChatMessageContentPart contentPart = chatCompletion.Content.Single();

        Assert.That(contentPart.Kind, Is.EqualTo(ChatMessageContentPartKind.Text));
        Assert.That(contentPart.Text, Is.EqualTo("This is the content."));
    }

    [Test]
    public void CompleteChatRespectsTheCancellationToken()
    {
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential));
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();

        Assert.That(async () => await client.CompleteChatAsync(s_messages, cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
    }

    [Test]
    public void CompleteChatStreamingAsyncRespectsTheCancellationToken()
    {
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential));
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();

        IAsyncEnumerator<StreamingChatCompletionUpdate> enumerator = client
            .CompleteChatStreamingAsync(s_messages, cancellationToken: cancellationSource.Token)
            .GetAsyncEnumerator();

        Assert.That(async () => await enumerator.MoveNextAsync(), Throws.InstanceOf<OperationCanceledException>());
    }

    [SyncOnly]
    [Test]
    public void StreamingChatCanBeCancelled()
    {
        MockPipelineResponse response = CreateStreamingChatResponse();
        OpenAIClientOptions options = GetClientOptionsWithMockResponse(response);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, options));
        IEnumerable<ChatMessage> messages = [new UserChatMessage("What are the best pizza toppings? Give me a breakdown on the reasons.")];

        using CancellationTokenSource cancellationTokenSource = new();
        CollectionResult<StreamingChatCompletionUpdate> streamingResult = client.CompleteChatStreaming(messages, cancellationToken: cancellationTokenSource.Token);
        using IEnumerator<StreamingChatCompletionUpdate> enumerator = streamingResult.GetEnumerator();

        Assert.That(enumerator.MoveNext(), Is.True);
        StreamingChatCompletionUpdate firstUpdate = enumerator.Current;

        Assert.That(firstUpdate, Is.Not.Null);
        Assert.That(cancellationTokenSource.IsCancellationRequested, Is.False);

        cancellationTokenSource.Cancel();

        Assert.That(cancellationTokenSource.IsCancellationRequested, Is.True);
        Assert.That(cancellationTokenSource.Token.IsCancellationRequested, Is.True);
        Assert.Throws<OperationCanceledException>(() => enumerator.MoveNext());
    }

    [AsyncOnly]
    [Test]
    public async Task StreamingChatCanBeCancelledAsync()
    {
        MockPipelineResponse response = CreateStreamingChatResponse();
        OpenAIClientOptions options = GetClientOptionsWithMockResponse(response);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, options));
        IEnumerable<ChatMessage> messages = [new UserChatMessage("What are the best pizza toppings? Give me a breakdown on the reasons.")];

        using CancellationTokenSource cancellationTokenSource = new();
        AsyncCollectionResult<StreamingChatCompletionUpdate> streamingResult = client.CompleteChatStreamingAsync(messages, cancellationToken: cancellationTokenSource.Token);
        await using IAsyncEnumerator<StreamingChatCompletionUpdate> enumerator = streamingResult.GetAsyncEnumerator();

        Assert.That(await enumerator.MoveNextAsync(), Is.True);
        StreamingChatCompletionUpdate firstUpdate = enumerator.Current;

        Assert.That(firstUpdate, Is.Not.Null);
        Assert.That(cancellationTokenSource.IsCancellationRequested, Is.False);

        cancellationTokenSource.Cancel();

        Assert.That(cancellationTokenSource.IsCancellationRequested, Is.True);
        Assert.That(cancellationTokenSource.Token.IsCancellationRequested, Is.True);
        Assert.That(
            async () => await enumerator.MoveNextAsync(),
            Throws.TypeOf<OperationCanceledException>());
    }

    [Test]
    public async Task CompleteChatStreamingClosesNetworkStream()
    {
        MockPipelineResponse response = CreateStreamingChatResponse();
        OpenAIClientOptions options = GetClientOptionsWithMockResponse(response);
        ChatClient client = CreateProxyFromClient(new ChatClient("model", s_fakeCredential, options));
        IEnumerable<ChatMessage> messages = [new UserChatMessage("What are the best pizza toppings? Give me a breakdown on the reasons.")];

        int updateCount = 0;
        TimeSpan? firstTokenReceiptTime = null;
        TimeSpan? latestTokenReceiptTime = null;
        Stopwatch stopwatch = Stopwatch.StartNew();
        AsyncCollectionResult<StreamingChatCompletionUpdate> streamingResult = client.CompleteChatStreamingAsync(messages);

        Assert.That(streamingResult, Is.InstanceOf<AsyncCollectionResult<StreamingChatCompletionUpdate>>());
        Assert.That(response.IsDisposed, Is.False);

        await foreach (StreamingChatCompletionUpdate chatUpdate in streamingResult)
        {
            firstTokenReceiptTime ??= stopwatch.Elapsed;
            latestTokenReceiptTime = stopwatch.Elapsed;
            updateCount++;

            Console.WriteLine(stopwatch.Elapsed.TotalMilliseconds);
        }

        stopwatch.Stop();

        Assert.That(response.IsDisposed);
    }

    [Test]
    public void CompleteChatStreamingSurfacesErrorAsException()
    {
        List<string> updates = [];

        Assert.That(
            async () => await CompleteChatStreamingWithResponseAsync(
                """
                data: {"id":"chat_id","choices":[{"index":0,"delta":{"content":"Hello"}}]}

                data: {"error":{"message":"The server had an error processing your request.","type":"server_error","param":null,"code":null}}

                data: [DONE]


                """,
                updates),
            Throws.TypeOf<ClientResultException>()
                .With.Message.Contains("server_error")
                .And.Message.Contains("The server had an error processing your request."));

        Assert.That(updates, Is.EqualTo(new[] { "Hello" }));
    }

    [Test]
    public void CompleteChatStreamingSurfacesErrorThatIsNotAnObject()
    {
        Assert.That(
            async () => await CompleteChatStreamingWithResponseAsync(
                """
                data: {"error":"overloaded"}


                """,
                []),
            Throws.TypeOf<ClientResultException>().With.Message.Contains("overloaded"));
    }

    [Test]
    public async Task CompleteChatStreamingIgnoresNullError()
    {
        List<string> updates = [];

        await CompleteChatStreamingWithResponseAsync(
            """
            data: {"id":"chat_id","choices":[{"index":0,"delta":{"content":"Hello"}}],"error":null}

            data: [DONE]


            """,
            updates);

        Assert.That(updates, Is.EqualTo(new[] { "Hello" }));
    }

    private async Task CompleteChatStreamingWithResponseAsync(string content, List<string> updates)
    {
        OpenAIClientOptions clientOptions = new()
        {
            Transport = new MockPipelineTransport(_ => new MockPipelineResponse(200).WithContent(content))
            {
                ExpectSyncPipeline = !IsAsync
            }
        };
        ChatClient client = new("model", s_fakeCredential, clientOptions);

        if (IsAsync)
        {
            await foreach (StreamingChatCompletionUpdate update in client.CompleteChatStreamingAsync(s_messages))
            {
                updates.Add(string.Concat(update.ContentUpdate.Select(part => part.Text)));
            }
        }
        else
        {
            foreach (StreamingChatCompletionUpdate update in client.CompleteChatStreaming(s_messages))
            {
                updates.Add(string.Concat(update.ContentUpdate.Select(part => part.Text)));
            }
        }
    }

    [Test]
    public async Task CompleteChatStreamingKeepsUsageWhenStreamOptionsArePatched()
    {
        ChatCompletionOptions options = new();
        options.Patch.Set("$.stream_options.include_obfuscation"u8, false);

        using JsonDocument document = JsonDocument.Parse(await CompleteChatStreamingAndGetRequestBodyAsync(options));
        JsonElement streamOptions = document.RootElement.GetProperty("stream_options");
        Assert.That(streamOptions.GetProperty("include_obfuscation").GetBoolean(), Is.False);
        Assert.That(streamOptions.GetProperty("include_usage").GetBoolean(), Is.True);
    }

    [Test]
    public async Task CompleteChatStreamingDoesNotModifyPatchedOptions()
    {
        ChatCompletionOptions options = new();
        options.Patch.Set("$.stream_options.include_obfuscation"u8, false);
        options.Patch.Set("$.temperature"u8, 0.5);
        string patchBefore = options.Patch.ToString("JP");

        await CompleteChatStreamingAndGetRequestBodyAsync(options);
        await CompleteChatStreamingAndGetRequestBodyAsync(options);

        Assert.That(options.Patch.ToString("JP"), Is.EqualTo(patchBefore));
    }

    [Test]
    public async Task CompleteChatStreamingRespectsPatchedIncludeUsage()
    {
        ChatCompletionOptions options = new();
        options.Patch.Set("$.stream_options.include_usage"u8, false);

        using JsonDocument document = JsonDocument.Parse(await CompleteChatStreamingAndGetRequestBodyAsync(options));
        Assert.That(document.RootElement.GetProperty("stream_options").GetProperty("include_usage").GetBoolean(), Is.False);
    }

    [Test]
    public async Task CompleteChatStreamingRespectsRemovedStreamOptions()
    {
        ChatCompletionOptions options = new();
        options.Patch.Remove("$.stream_options"u8);

        using JsonDocument document = JsonDocument.Parse(await CompleteChatStreamingAndGetRequestBodyAsync(options));
        Assert.That(document.RootElement.TryGetProperty("stream_options", out _), Is.False);
    }

    [Test]
    public async Task CompleteChatStreamingPatchedStreamOptionsKeepMessageBytes()
    {
        ChatMessage[] messages = [new UserChatMessage("a<b>&c '\"q\" </script> \u00e9 \ud83d\ude00")];
        ChatCompletionOptions patched = new();
        patched.Patch.Set("$.stream_options.include_obfuscation"u8, false);

        using JsonDocument plain = JsonDocument.Parse(await CompleteChatStreamingAndGetRequestBodyAsync(new ChatCompletionOptions(), messages));
        using JsonDocument withPatch = JsonDocument.Parse(await CompleteChatStreamingAndGetRequestBodyAsync(patched, messages));
        Assert.That(withPatch.RootElement.GetProperty("messages").GetRawText(), Is.EqualTo(plain.RootElement.GetProperty("messages").GetRawText()));
    }

    [Test]
    public async Task CompleteChatStreamingPatchedStreamOptionsAllowDeepJsonSchema()
    {
        const int SchemaDepth = 64;
        string schema = string.Concat(Enumerable.Repeat("{\"a\":", SchemaDepth - 1)) + "{}" + new string('}', SchemaDepth - 1);
        ChatCompletionOptions options = new()
        {
            ResponseFormat = ChatResponseFormat.CreateJsonSchemaFormat("deep", BinaryData.FromString(schema))
        };
        options.Patch.Set("$.stream_options.include_obfuscation"u8, false);

        using JsonDocument document = JsonDocument.Parse(await CompleteChatStreamingAndGetRequestBodyAsync(options), new JsonDocumentOptions { MaxDepth = 256 });
        Assert.That(document.RootElement.GetProperty("stream_options").GetProperty("include_usage").GetBoolean(), Is.True);
    }

    private async Task<string> CompleteChatStreamingAndGetRequestBodyAsync(ChatCompletionOptions options, IEnumerable<ChatMessage> messages = null)
    {
        string requestBody = null;
        OpenAIClientOptions clientOptions = new()
        {
            Transport = new MockPipelineTransport(message =>
            {
                using MemoryStream stream = new();
                message.Request.Content.WriteTo(stream);
                requestBody = Encoding.UTF8.GetString(stream.ToArray());
                return CreateStreamingChatResponse();
            })
            {
                ExpectSyncPipeline = !IsAsync
            }
        };
        ChatClient client = new("model", s_fakeCredential, clientOptions);

        if (IsAsync)
        {
            await foreach (StreamingChatCompletionUpdate _ in client.CompleteChatStreamingAsync(messages ?? s_messages, options))
            {
            }
        }
        else
        {
            foreach (StreamingChatCompletionUpdate _ in client.CompleteChatStreaming(messages ?? s_messages, options))
            {
            }
        }

        return requestBody;
    }

    private OpenAIClientOptions GetClientOptionsWithMockResponse(int status, string content)
    {
        MockPipelineResponse response = new MockPipelineResponse(status).WithContent(content);
        return GetClientOptionsWithMockResponse(response);
    }

    private OpenAIClientOptions GetClientOptionsWithMockResponse(MockPipelineResponse response)
    {
        return new OpenAIClientOptions()
        {
            Transport = new MockPipelineTransport(_ => response)
            {
                ExpectSyncPipeline = !IsAsync
            }
        };
    }

    private static MockPipelineResponse CreateStreamingChatResponse()
        => new MockPipelineResponse(200).WithContent("""
            data: {"id":"chatcmpl-A7mKGugwaczn3YyrJLlZY6CM0Wlkr","object":"chat.completion.chunk","created":1726417424,"model":"gpt-4o-mini-2024-07-18","system_fingerprint":"fp_483d39d857","choices":[{"index":0,"delta":{"role":"assistant","content":"","refusal":null},"logprobs":null,"finish_reason":null}],"usage":null}

            data: {"id":"chatcmpl-A7mKGugwaczn3YyrJLlZY6CM0Wlkr","object":"chat.completion.chunk","created":1726417424,"model":"gpt-4o-mini-2024-07-18","system_fingerprint":"fp_483d39d857","choices":[{"index":0,"delta":{"content":"The"},"logprobs":null,"finish_reason":null}],"usage":null}

            data: [DONE]
            """);
}
