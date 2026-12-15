using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;
using OpenAI.Responses;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;

namespace OpenAI.Tests.Responses;

#pragma warning disable OPENAI001

[Category("Responses")]
[Category("Smoke")]
public partial class ResponsesSmokeTests
{
    [Test]
    public void CanCreateResponsesClientFromTopLevelClient()
    {
        Uri fakeUri = new("https://example.invalid");
        ApiKeyCredential fakeCredential = new("sk-not-a-real-credential");

        OpenAIClient topLevelClient = new(fakeCredential, new OpenAIClientOptions()
        {
            Endpoint = fakeUri,
        });

        ResponsesClient responsesClient = topLevelClient.GetResponsesClient();

        Assert.That(responsesClient, Is.Not.Null);
    }

    [Test]
    public void TopLevelClientOptionsPersistence()
    {
        MockPipelineTransport mockTransport = new(_ => new MockPipelineResponse(200).WithContent(BinaryContent.Create(BinaryData.FromString("{}"))));
        OpenAIClientOptions options = new()
        {
            Transport = mockTransport,
            Endpoint = new Uri("https://example.invalid/custom/responses/endpoint"),
        };
        Uri observedEndpoint = null;
        options.AddPolicy(new TestPipelinePolicy(message =>
        {
            observedEndpoint = message?.Request?.Uri;
        }),
        PipelinePosition.PerCall);

        OpenAIClient topLevelClient = new(new ApiKeyCredential("mock-credential"), options);
        ResponsesClient responsesClient = topLevelClient.GetResponsesClient();
        ClientResult result = responsesClient.CreateResponse(BinaryContent.Create(BinaryData.FromString("{}")));

        Assert.That(result, Is.Not.Null);
        Assert.That(observedEndpoint, Is.Not.Null);
        Assert.That(observedEndpoint.AbsoluteUri, Does.Contain("example.invalid/custom/responses/endpoint"));
    }

    [Test]
    public async Task StreamingResponseCanProcessUnknownEvent()
    {
        const string unknownEventKind = "response.unknown";
        using MockPipelineResponse response = new MockPipelineResponse(200).WithContent($$"""
            data: {"type":"response.output_text.delta","sequence_number":0,"item_id":"item_1","output_index":0,"content_index":0,"delta":"Hello"}

            data: {"type":"{{unknownEventKind}}","sequence_number":1}

            data: {"type":"response.output_text.delta","sequence_number":2,"item_id":"item_1","output_index":0,"content_index":0,"delta":" world"}

            data: [DONE]
            """);
        ResponsesClientOptions options = new()
        {
            Transport = new MockPipelineTransport(_ => response)
            {
                ExpectSyncPipeline = false,
            },
        };
        ResponsesClient client = new(new ApiKeyCredential("key"), options);
        CreateResponseOptions createOptions = new()
        {
            Model = "model",
            StreamingEnabled = true,
        };

        List<StreamingResponseUpdate> receivedUpdates = [];
        await foreach (StreamingResponseUpdate update in await client.CreateResponseStreamingAsync(createOptions))
        {
            receivedUpdates.Add(update);
        }

        Assert.That(receivedUpdates, Has.Count.EqualTo(3));
        Assert.That(receivedUpdates[0], Is.InstanceOf<StreamingResponseOutputTextDeltaUpdate>());
        Assert.That(receivedUpdates[1].Kind, Is.EqualTo(new StreamingResponseUpdateKind(unknownEventKind)));
        Assert.That(receivedUpdates[2], Is.InstanceOf<StreamingResponseOutputTextDeltaUpdate>());
    }

    [Test]
    public void SerializingMessagesWorks()
    {
        ResponseItem userMessageItem = ResponseItem.CreateUserMessageItem(
            [
                ResponseContentPart.CreateInputTextPart("hello, world!"),
            ]);
        string serializedMessage = ModelReaderWriter.Write(userMessageItem).ToString().ToLower();

        Assert.That(serializedMessage, Does.Contain("hello, world"));
        Assert.That(serializedMessage, Does.Contain("message"));
        Assert.That(serializedMessage, Does.Contain("user"));
        Console.WriteLine(serializedMessage);

        ResponseItem deserializedMessage = ModelReaderWriter.Read<ResponseItem>(BinaryData.FromString(serializedMessage));
        Assert.That(deserializedMessage, Is.Not.Null);
    }

    [Test]
    public void ItemSerialization()
    {
        foreach (ResponseItem item in new ResponseItem[]
        {
            ResponseItem.CreateComputerCallItem("call_abcd", ComputerCallAction.CreateScreenshotAction(), []),
            ResponseItem.CreateComputerCallOutputItem("call_abcd", ComputerCallOutput.CreateComputerScreenshotOutput("file_abcd")),
            ResponseItem.CreateFileSearchCallItem(["query1"]),
            ResponseItem.CreateFunctionCallItem("call_abcd", "function_name", BinaryData.Empty),
            ResponseItem.CreateFunctionCallOutputItem("call_abcd", [ResponseContentPart.CreateInputTextPart("functionOutput")]),
            ResponseItem.CreateReasoningItem("summary goes here"),
            ResponseItem.CreateReferenceItem("msg_1234"),
            ResponseItem.CreateAssistantMessageItem("Goodbye!", []),
            ResponseItem.CreateDeveloperMessageItem("Talk like a pirate"),
            ResponseItem.CreateSystemMessageItem("Talk like a ninja"),
            ResponseItem.CreateUserMessageItem("Hello, world"),
        })
        {
            BinaryData serializedItem = ModelReaderWriter.Write(item);
            Assert.That(serializedItem?.ToMemory().IsEmpty, Is.False);
            ResponseItem deserializedItem = ModelReaderWriter.Read<ResponseItem>(serializedItem);
            Assert.That(deserializedItem?.GetType(), Is.EqualTo(item.GetType()));
        }

        AssertSerializationRoundTrip<ReferenceResponseItem>(
            @"{""type"":""item_reference"",""id"":""msg_1234""}",
            referenceItem => Assert.That(referenceItem.Id, Is.EqualTo("msg_1234")));
        AssertSerializationRoundTrip<MessageResponseItem>(
            @"{""type"":""message"",""role"":""potato"",""potato_details"":{""cultivar"":""russet""}}",
            potatoMessage =>
            {
                Assert.That(potatoMessage.Role, Is.EqualTo(new MessageRole("potato")));
                Assert.That(potatoMessage.Content, Has.Count.EqualTo(0));
            });
    }

    [TestCase(null)]
    [TestCase(true)]
    [TestCase(false)]
    public void FunctionAsyncFlagRoundTripsInRequest(bool? asyncEnabled)
    {
        BinaryData emptyObject = BinaryData.FromString("{}");
        FunctionTool tool = new("function_name", emptyObject, strictModeEnabled: false) { AsyncEnabled = asyncEnabled };
        FunctionCallResponseItem item = new("call_abcd", "function_name", emptyObject) { IsAsync = asyncEnabled };
        CreateResponseOptions options = new("gpt-4.1", [item]) { Tools = { tool } };

        BinaryData serialized = ModelReaderWriter.Write(options, new ModelReaderWriterOptions("W"));
        using JsonDocument json = JsonDocument.Parse(serialized);
        foreach (string property in new[] { "tools", "input" })
        {
            bool hasAsync = json.RootElement.GetProperty(property)[0].TryGetProperty("async", out JsonElement value);
            Assert.That(hasAsync, Is.EqualTo(asyncEnabled.HasValue), property);
            if (asyncEnabled.HasValue)
            {
                Assert.That(value.GetBoolean(), Is.EqualTo(asyncEnabled.Value), property);
            }
        }

        CreateResponseOptions deserialized = ModelReaderWriter.Read<CreateResponseOptions>(serialized);
        Assert.That(((FunctionTool)deserialized.Tools[0]).AsyncEnabled, Is.EqualTo(asyncEnabled));
        Assert.That(((FunctionCallResponseItem)deserialized.InputItems[0]).IsAsync, Is.EqualTo(asyncEnabled));
    }

    [TestCase(null)]
    [TestCase("crm")]
    public void FunctionCallAndOutputPreserveInternalNamespaceWhenReplayed(string toolNamespace)
    {
        string namespaceProperty = toolNamespace is null ? "" : $",\"namespace\":{JsonSerializer.Serialize(toolNamespace)}";
        ResponseResult response = ModelReaderWriter.Read<ResponseResult>(BinaryData.FromString($$"""
            {"id":"resp_123","output":[
                {"type":"function_call","call_id":"call_123","name":"lookup_customer","arguments":"{}"{{namespaceProperty}}},
                {"type":"function_call_output","call_id":"call_123","output":"customer found"{{namespaceProperty}}}
            ]}
            """));

        Assert.That(response.OutputItems.Select(item => item.GetType()), Is.EqualTo(new[]
        {
            typeof(FunctionCallResponseItem),
            typeof(FunctionCallOutputResponseItem),
        }));

        CreateResponseOptions options = new("gpt-4.1", response.OutputItems);
        using JsonDocument request = JsonDocument.Parse(ModelReaderWriter.Write(options, new ModelReaderWriterOptions("W")));
        JsonElement input = request.RootElement.GetProperty("input");
        Assert.That(input.GetArrayLength(), Is.EqualTo(2));
        JsonElement output = input[1].GetProperty("output");
        Assert.That(output.GetArrayLength(), Is.EqualTo(1));
        Assert.That(output[0].GetProperty("type").GetString(), Is.EqualTo("input_text"));
        Assert.That(output[0].GetProperty("text").GetString(), Is.EqualTo("customer found"));
        foreach (JsonElement item in input.EnumerateArray())
        {
            bool hasNamespace = item.TryGetProperty("namespace", out JsonElement value);
            Assert.That(hasNamespace, Is.EqualTo(toolNamespace is not null));
            if (hasNamespace)
            {
                Assert.That(value.GetString(), Is.EqualTo(toolNamespace));
            }
        }
    }

    [Test]
    public void FunctionToolOmitsUnsetSchemaDeferredLoadingAndAllowedCallers()
    {
        FunctionTool tool = ResponseTool.CreateFunctionTool("get_temperature", BinaryData.FromString("{}"), strictModeEnabled: false);
        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool, new ModelReaderWriterOptions("W")));

        Assert.That(json.RootElement.TryGetProperty("async", out _), Is.False);
        Assert.That(json.RootElement.TryGetProperty("output_schema", out _), Is.False);
        Assert.That(json.RootElement.TryGetProperty("defer_loading", out _), Is.False);
        Assert.That(json.RootElement.TryGetProperty("allowed_callers", out _), Is.False);
    }

    [TestCase(true)]
    [TestCase(false)]
    public void FunctionToolRoundTripsSchemaDeferredLoadingAndAllowedCallers(bool deferLoading)
    {
        const string outputSchema = """{"type":"object","properties":{"temperature":{"type":"number"}},"required":["temperature"],"additionalProperties":false}""";
        ResponseTool tool = ModelReaderWriter.Read<ResponseTool>(BinaryData.FromString($$"""
            {"type":"function","name":"get_temperature","parameters":{},"strict":false,
             "output_schema":{{outputSchema}},"defer_loading":{{JsonSerializer.Serialize(deferLoading)}},"allowed_callers":["direct","programmatic"]}
            """));
        Assert.That(tool, Is.TypeOf<FunctionTool>());
        using JsonDocument expectedSchema = JsonDocument.Parse(outputSchema);
        using JsonDocument modelSchema = JsonDocument.Parse(((FunctionTool)tool).OutputSchema);
        Assert.That(JsonElement.DeepEquals(modelSchema.RootElement, expectedSchema.RootElement), Is.True);

        foreach (string format in new[] { "J", "W" })
        {
            using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool, new ModelReaderWriterOptions(format)));
            JsonElement toolJson = json.RootElement;
            Assert.That(JsonElement.DeepEquals(toolJson.GetProperty("output_schema"), expectedSchema.RootElement), Is.True);
            Assert.That(toolJson.GetProperty("defer_loading").GetBoolean(), Is.EqualTo(deferLoading));
            Assert.That(toolJson.GetProperty("allowed_callers").EnumerateArray().Select(caller => caller.GetString()), Is.EqualTo(new[] { "direct", "programmatic" }));
        }
    }

    [TestCase("", null)]
    [TestCase(",\"async\":false", false)]
    [TestCase(",\"async\":true", true)]
    public async Task CreateResponseSendsFunctionToolOptionsAndReadsCallAsyncFlag(string asyncProperty, bool? expectedIsAsync)
    {
        const string outputSchema = """{"type":"object","properties":{"temperature":{"type":"number"}},"required":["temperature"],"additionalProperties":false}""";
        const string parameters = """{"type":"object","properties":{},"additionalProperties":false}""";
        using MockPipelineResponse response = new MockPipelineResponse(200).WithContent($$"""
            {
                "id":"resp_123",
                "object":"response",
                "status":"completed",
                "model":"gpt-4.1",
                "tools":[{"type":"function","name":"get_temperature","parameters":{{parameters}},"strict":false,
                    "async":true,"output_schema":{{outputSchema}},"defer_loading":false,"allowed_callers":["direct"]}],
                "output":[{"type":"function_call","id":"fc_next","call_id":"call_next","name":"get_temperature",
                    "arguments":"{}","status":"completed"{{asyncProperty}}}]
            }
            """);
        byte[] requestBody = null;
        MockPipelineTransport transport = new(message =>
        {
            using MemoryStream content = new();
            message.Request.Content.WriteTo(content);
            requestBody = content.ToArray();
            return response;
        })
        {
            ExpectSyncPipeline = false,
        };
        ResponsesClient client = new(new ApiKeyCredential("mock-credential"), new ResponsesClientOptions { Transport = transport });
        CreateResponseOptions options = new("gpt-4.1", [new FunctionCallResponseItem("call_previous", "get_temperature", BinaryData.FromString("{}")) { IsAsync = false }])
        {
            Tools =
            {
                new FunctionTool("get_temperature", BinaryData.FromString(parameters), strictModeEnabled: false)
                {
                    AsyncEnabled = true,
                    OutputSchema = BinaryData.FromString(outputSchema),
                },
            },
        };

        ResponseResult result = (await client.CreateResponseAsync(options)).Value;

        using JsonDocument request = JsonDocument.Parse(requestBody);
        using JsonDocument schema = JsonDocument.Parse(outputSchema);
        JsonElement requestTool = request.RootElement.GetProperty("tools")[0];
        Assert.That(requestTool.GetProperty("async").GetBoolean(), Is.True);
        Assert.That(requestTool.TryGetProperty("defer_loading", out _), Is.False);
        Assert.That(JsonElement.DeepEquals(requestTool.GetProperty("output_schema"), schema.RootElement), Is.True);
        Assert.That(requestTool.TryGetProperty("allowed_callers", out _), Is.False);
        Assert.That(request.RootElement.GetProperty("input")[0].GetProperty("async").GetBoolean(), Is.False);

        Assert.That(result.Tools.Single(), Is.TypeOf<FunctionTool>());
        FunctionTool resultTool = (FunctionTool)result.Tools.Single();
        using JsonDocument returnedSchema = JsonDocument.Parse(resultTool.OutputSchema);
        using JsonDocument returnedTool = JsonDocument.Parse(ModelReaderWriter.Write(resultTool));
        Assert.That(resultTool.AsyncEnabled, Is.True);
        Assert.That(returnedTool.RootElement.GetProperty("defer_loading").GetBoolean(), Is.False);
        Assert.That(JsonElement.DeepEquals(returnedSchema.RootElement, schema.RootElement), Is.True);
        Assert.That(returnedTool.RootElement.GetProperty("allowed_callers")[0].GetString(), Is.EqualTo("direct"));
        Assert.That(result.OutputItems.Single(), Is.TypeOf<FunctionCallResponseItem>());
        Assert.That(((FunctionCallResponseItem)result.OutputItems.Single()).IsAsync, Is.EqualTo(expectedIsAsync));
    }

    [Test]
    public void ReasoningResponseItemDeserializesNullStatus()
    {
        ReasoningResponseItem reasoningItem = ModelReaderWriter.Read<ReasoningResponseItem>(
            BinaryData.FromString(@"{""type"":""reasoning"",""status"":null,""summary"":[]}"));

        Assert.That(reasoningItem.Status, Is.Null);
    }

    [Test]
    public void ResponseItemPreservesUnknownStatus()
    {
        AssertSerializationRoundTrip<FileSearchCallResponseItem>(
            @"{""type"":""file_search_call"",""id"":""fs_123"",""status"":""future_status"",""queries"":[]}",
            item => Assert.That(item.Status, Is.EqualTo(new FileSearchCallStatus("future_status"))));
    }

    [Test]
    public void ToolChoiceSerialization()
    {
        static void AssertChoiceEqual(ResponseToolChoice choice, string expected)
        {
            string serialized = ModelReaderWriter.Write(choice).ToString();
            Assert.That(serialized, Is.EqualTo(expected));

            AssertSerializationRoundTrip<ResponseToolChoice>(expected, deserializedChoice =>
            {
                Assert.That(deserializedChoice.DefaultToolChoice, Is.EqualTo(choice.DefaultToolChoice));
                Assert.That(deserializedChoice.CustomToolChoice?.GetType(), Is.EqualTo(choice.CustomToolChoice?.GetType()));
            });
        }

        AssertChoiceEqual(
            ResponseToolChoiceEnum.Auto, @"""auto""");
        AssertChoiceEqual(
            ResponseToolChoiceEnum.None, @"""none""");
        AssertChoiceEqual(
            ResponseToolChoiceEnum.Required, @"""required""");
        AssertChoiceEqual(
            new ResponseToolChoiceEnum("future_mode"), @"""future_mode""");
        AssertChoiceEqual(
            new ResponseFunctionToolChoice("foo"),
            @"{""type"":""function"",""name"":""foo""}");
        AssertChoiceEqual(
            new ResponseFileSearchToolChoice(),
            @"{""type"":""file_search""}");
        AssertChoiceEqual(
            new ResponseComputerToolChoice(),
            @"{""type"":""computer""}");
        AssertChoiceEqual(
            new ResponseComputerUsePreviewToolChoice(),
            @"{""type"":""computer_use_preview""}");
        AssertChoiceEqual(
            new ResponseWebSearchToolChoice(),
            @"{""type"":""web_search""}");
        AssertChoiceEqual(
            new ResponseWebSearchPreviewToolChoice(),
            @"{""type"":""web_search_preview""}");
        AssertChoiceEqual(
            new ResponseImageGenerationToolChoice(),
            @"{""type"":""image_generation""}");
        AssertChoiceEqual(
            new ResponseCodeInterpreterToolChoice(),
            @"{""type"":""code_interpreter""}");
        ResponseMcpToolChoice mcpToolChoice = new("foo_server")
        {
            ToolName = "bar_tool"
        };
        AssertChoiceEqual(
            mcpToolChoice,
            @"{""type"":""mcp"",""name"":""bar_tool"",""server_label"":""foo_server""}");

        AssertChoiceEqual(
            new ResponseProgrammaticToolCallingToolChoice(),
            @"{""type"":""programmatic_tool_calling""}");

        AssertChoiceEqual(
            new ResponseApplyPatchToolChoice(),
            @"{""type"":""apply_patch""}");

        AssertChoiceEqual(
            new ResponseShellToolChoice(),
            @"{""type"":""shell""}");

        AssertChoiceEqual(
            new ResponseAllowedToolsChoice(
                ResponseAllowedToolsChoiceMode.Required,
                [new ResponseFunctionToolChoice("search"), new ResponseCustomToolChoice("foo")]),
            """{"type":"allowed_tools","mode":"required","tools":[{"type":"function","name":"search"},{"type":"custom","name":"foo"}]}""");

        AssertChoiceEqual(
            new ResponseCustomToolChoice("foo"),
            @"{""type"":""custom"",""name"":""foo""}");

        AssertSerializationRoundTrip<ResponseToolChoice>(
            @"{""type"":""something_else""}",
            toolChoice => Assert.That(toolChoice.CustomToolChoice, Is.Not.Null));
    }

    [Test]
    public void ToolChoiceRejectsUninitializedSelectionMode()
    {
        var exception = Assert.Throws<ArgumentException>(() => new ResponseToolChoice(default(ResponseToolChoiceEnum)));
        Assert.That(exception.ParamName, Is.EqualTo("defaultToolChoice"));
    }

    [Test]
    public void ToolChoiceDeserializesStructuredFields()
    {
        AssertSerializationRoundTrip<ResponseToolChoice>(
            """{"type":"function","name":"search"}""",
            choice =>
            {
                Assert.That(choice.CustomToolChoice, Is.TypeOf<ResponseFunctionToolChoice>());
                Assert.That(((ResponseFunctionToolChoice)choice.CustomToolChoice).FunctionName, Is.EqualTo("search"));
            });
        AssertSerializationRoundTrip<ResponseToolChoice>(
            """{"type":"mcp","name":"search","server_label":"server"}""",
            choice =>
            {
                Assert.That(choice.CustomToolChoice, Is.TypeOf<ResponseMcpToolChoice>());
                ResponseMcpToolChoice mcpChoice = (ResponseMcpToolChoice)choice.CustomToolChoice;
                Assert.That(mcpChoice.ToolName, Is.EqualTo("search"));
                Assert.That(mcpChoice.ServerLabel, Is.EqualTo("server"));
            });
        AssertSerializationRoundTrip<ResponseToolChoice>(
            """{"type":"allowed_tools","mode":"required","tools":[{"type":"function","name":"search"}]}""",
            choice =>
            {
                Assert.That(choice.CustomToolChoice, Is.TypeOf<ResponseAllowedToolsChoice>());
                ResponseAllowedToolsChoice allowedChoice = (ResponseAllowedToolsChoice)choice.CustomToolChoice;
                Assert.That(allowedChoice.Mode, Is.EqualTo(ResponseAllowedToolsChoiceMode.Required));
                Assert.That(allowedChoice.Tools, Has.Count.EqualTo(1));
                Assert.That(allowedChoice.Tools[0], Is.TypeOf<ResponseFunctionToolChoice>());
                Assert.That(((ResponseFunctionToolChoice)allowedChoice.Tools[0]).FunctionName, Is.EqualTo("search"));
            });
    }

    [TestCase(true)]
    [TestCase(false)]
    public void ToolChoicePropagatesJsonPatchToObjectComponent(bool fromRawJson)
    {
        CreateResponseOptions options = fromRawJson
            ? ModelReaderWriter.Read<CreateResponseOptions>(
                BinaryData.FromString("""{"tool_choice":{"type":"function","name":"search","extra":true}}"""))
            : new() { ToolChoice = new ResponseFunctionToolChoice("search") };

#pragma warning disable SCME0001
        options.Patch.Set("$.tool_choice.name"u8, "\"patched\""u8);
        options.Patch.Set("$.tool_choice.additional_property"u8, "\"added\""u8);
        Assert.That(options.ToolChoice.CustomToolChoice.Patch.TryGetEncodedValue("$.additional_property"u8, out _), Is.True);
#pragma warning restore SCME0001

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(options));
        JsonElement choice = json.RootElement.GetProperty("tool_choice");
        Assert.That(choice.GetProperty("name").GetString(), Is.EqualTo("patched"));
        Assert.That(choice.GetProperty("additional_property").GetString(), Is.EqualTo("added"));
        if (fromRawJson)
        {
            Assert.That(choice.GetProperty("extra").GetBoolean(), Is.True);
        }
    }

    [TestCase(true)]
    [TestCase(false)]
    public void ToolChoicePropagatesJsonPatchLookupFromObjectComponent(bool fromRawJson)
    {
        CreateResponseOptions options = fromRawJson
            ? ModelReaderWriter.Read<CreateResponseOptions>(
                BinaryData.FromString("""{"tool_choice":{"type":"function","name":"search"}}"""))
            : new() { ToolChoice = new ResponseFunctionToolChoice("search") };

#pragma warning disable SCME0001
        options.ToolChoice.CustomToolChoice.Patch.Set("$.additional_property"u8, "\"patched\""u8);
        Assert.That(options.Patch.TryGetEncodedValue("$.tool_choice.additional_property"u8, out _), Is.True);
#pragma warning restore SCME0001
    }

    [TestCase(true)]
    [TestCase(false)]
    public void ToolChoicePreservesTypedChanges(bool fromRawJson)
    {
        CreateResponseOptions options = fromRawJson
            ? ModelReaderWriter.Read<CreateResponseOptions>(
                BinaryData.FromString("""{"tool_choice":{"type":"function","name":"search","extra":true}}"""))
            : new() { ToolChoice = new ResponseFunctionToolChoice("search") };
        ((ResponseFunctionToolChoice)options.ToolChoice.CustomToolChoice).FunctionName = "updated";

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(options));
        JsonElement choice = json.RootElement.GetProperty("tool_choice");
        Assert.That(choice.GetProperty("name").GetString(), Is.EqualTo("updated"));
        if (fromRawJson)
        {
            Assert.That(choice.GetProperty("extra").GetBoolean(), Is.True);
        }
    }

    [Test]
    public void ToolChoiceSupportsRootJsonPatchFromContainingModel(
        [Values] bool fromRawJson, [Values] bool replaceWithString)
    {
        string original = replaceWithString ? """{"type":"function","name":"search"}""" : "\"auto\"";
        CreateResponseOptions options = fromRawJson
            ? ModelReaderWriter.Read<CreateResponseOptions>(BinaryData.FromString($$"""{"tool_choice":{{original}}}"""))
            : new()
            {
                ToolChoice = replaceWithString
                    ? new ResponseToolChoice(new ResponseFunctionToolChoice("search"))
                    : new ResponseToolChoice(ResponseToolChoiceEnum.Auto)
            };
        string replacement = replaceWithString ? "\"required\"" : """{"type":"function","name":"patched"}""";

#pragma warning disable SCME0001
        options.Patch.Set("$.tool_choice"u8, Encoding.UTF8.GetBytes(replacement));
#pragma warning restore SCME0001

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(options));
        Assert.That(json.RootElement.GetProperty("tool_choice").GetRawText(), Is.EqualTo(replacement));
    }

    [TestCase("\"auto\"")]
    [TestCase("""{"type":"function","name":"search"}""")]
    public void ToolChoiceCanBeRemovedWithJsonPatch(string toolChoice)
    {
        BinaryData input = BinaryData.FromString($$"""{"tool_choice":{{toolChoice}}}""");
        CreateResponseOptions options = ModelReaderWriter.Read<CreateResponseOptions>(input);
        ResponseResult response = ModelReaderWriter.Read<ResponseResult>(input);

#pragma warning disable SCME0001
        options.Patch.Remove("$.tool_choice"u8);
        response.Patch.Remove("$.tool_choice"u8);
#pragma warning restore SCME0001

        using JsonDocument optionsJson = JsonDocument.Parse(ModelReaderWriter.Write(options));
        using JsonDocument responseJson = JsonDocument.Parse(ModelReaderWriter.Write(response));
        Assert.That(optionsJson.RootElement.TryGetProperty("tool_choice", out _), Is.False);
        Assert.That(responseJson.RootElement.TryGetProperty("tool_choice", out _), Is.False);
    }

    [TestCase(true)]
    [TestCase(false)]
    public void ToolChoicePropagatesJsonPatchThroughAllowedTools(bool fromRawJson)
    {
        CreateResponseOptions options = fromRawJson
            ? ModelReaderWriter.Read<CreateResponseOptions>(BinaryData.FromString(
                """{"tool_choice":{"type":"allowed_tools","mode":"required","tools":[{"type":"custom","name":"search"}]}}"""))
            : new()
            {
                ToolChoice = new ResponseAllowedToolsChoice(
                    ResponseAllowedToolsChoiceMode.Required, [new ResponseCustomToolChoice("search")])
            };

#pragma warning disable SCME0001
        options.Patch.Set("$.tool_choice.tools[0].name"u8, "\"patched\""u8);
        ResponseToolChoiceObject tool = ((ResponseAllowedToolsChoice)options.ToolChoice.CustomToolChoice).Tools[0];
        tool.Patch.Set("$.additional_property"u8, "\"added\""u8);
        Assert.That(options.Patch.TryGetEncodedValue("$.tool_choice.tools[0].additional_property"u8, out _), Is.True);
#pragma warning restore SCME0001

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(options));
        JsonElement toolJson = json.RootElement.GetProperty("tool_choice").GetProperty("tools")[0];
        Assert.That(toolJson.GetProperty("name").GetString(), Is.EqualTo("patched"));
        Assert.That(toolJson.GetProperty("additional_property").GetString(), Is.EqualTo("added"));
    }

    [Test]
    public void ToolChoicePropagatesJsonPatchThroughResponseResult()
    {
        ResponseResult response = ModelReaderWriter.Read<ResponseResult>(BinaryData.FromString(
            """{"id":"resp_123","tool_choice":{"type":"function","name":"search","extra":true}}"""));

#pragma warning disable SCME0001
        response.Patch.Set("$.tool_choice.name"u8, "\"patched\""u8);
        response.ToolChoice.CustomToolChoice.Patch.Set("$.additional_property"u8, "\"added\""u8);
        Assert.That(response.Patch.TryGetEncodedValue("$.tool_choice.additional_property"u8, out _), Is.True);
#pragma warning restore SCME0001

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(response));
        JsonElement choice = json.RootElement.GetProperty("tool_choice");
        Assert.That(choice.GetProperty("name").GetString(), Is.EqualTo("patched"));
        Assert.That(choice.GetProperty("additional_property").GetString(), Is.EqualTo("added"));
        Assert.That(choice.GetProperty("extra").GetBoolean(), Is.True);
    }

    [Test]
    public void ToolSerialization()
    {
        Assert.That(
            ModelReaderWriter.Read<ResponseTool>(
                BinaryData.FromString(@"{""type"": ""file_search""}")),
            Is.InstanceOf<ResponseTool>());
        Assert.That(
            ModelReaderWriter.Read<ResponseTool>(
                BinaryData.FromString(@"{""type"": ""something_else""}")),
            Is.InstanceOf<ResponseTool>());
    }

    [Test]
    public void ContentPartSerialization()
    {
        AssertSerializationRoundTrip<ResponseContentPart>(
            @"{""type"":""input_text"",""text"":""hello""}",
            textPart =>
            {
                Assert.That(textPart.Kind, Is.EqualTo(ResponseContentPartKind.InputText));
                Assert.That(textPart.Text, Is.EqualTo("hello"));
            });

        AssertSerializationRoundTrip<ResponseContentPart>(
            @"{""type"":""potato"",""potato_details"":{""cultivar"":""russet""}}",
            potatoPart =>
            {
                Assert.That(potatoPart.Kind, Is.EqualTo(new ResponseContentPartKind("potato")));
                Assert.That(potatoPart.Text, Is.Null);
            });
    }

    [Test]
    public void TextFormatSerialization()
    {
        AssertSerializationRoundTrip<ResponseTextFormat>(
            @"{""type"":""text""}",
            textFormat => Assert.That(textFormat.Kind == ResponseTextFormatKind.Text));
    }

    [Test]
    public void StableInputFileDataContentPartSerialization()
    {
        static void AssertExpectedFilePart(ResponseContentPart filePart)
        {
            Assert.That(filePart.Kind, Is.EqualTo(ResponseContentPartKind.InputFile));
            Assert.That(filePart.InputFileBytesMediaType, Is.EqualTo("text/plain"));
            Assert.That(filePart.InputFilename, Is.EqualTo("test_content_part.txt"));
            Assert.That(Convert.FromBase64String(Convert.ToBase64String(filePart.InputFileBytes.ToArray())), Is.EqualTo("hello world"));
            Assert.That(filePart.InputFileId, Is.Null);
        }

        ResponseContentPart filePart = ResponseContentPart.CreateInputFilePart(
            BinaryData.FromBytes(Encoding.UTF8.GetBytes("hello world")),
            "text/plain",
            "test_content_part.txt");

        AssertExpectedFilePart(filePart);

        BinaryData serializedFilePart = ModelReaderWriter.Write(filePart);
        Assert.That(serializedFilePart, Is.Not.Null);

        ResponseContentPart deserializedFilePart = ModelReaderWriter.Read<ResponseContentPart>(serializedFilePart);

        AssertExpectedFilePart(deserializedFilePart);
    }

    [Test]
    public void StableInputFileReferenceContentPartSerialization()
    {
        static void AssertExpectedFilePart(ResponseContentPart filePart)
        {
            Assert.That(filePart.Kind, Is.EqualTo(ResponseContentPartKind.InputFile));
            Assert.That(filePart.InputFileId, Is.EqualTo("asst_123abc"));
            Assert.That(filePart.InputFileBytes, Is.Null);
            Assert.That(filePart.InputFileBytesMediaType, Is.Null);
            Assert.That(filePart.InputFilename, Is.Null);
        }

        ResponseContentPart filePart = ResponseContentPart.CreateInputFilePart("asst_123abc");

        AssertExpectedFilePart(filePart);

        BinaryData serializedFilePart = ModelReaderWriter.Write(filePart);
        Assert.That(serializedFilePart, Is.Not.Null);

        ResponseContentPart deserializedFilePart = ModelReaderWriter.Read<ResponseContentPart>(serializedFilePart);

        AssertExpectedFilePart(deserializedFilePart);
    }

    [Test]
    public void StableInputFileUrlContentPartSerialization()
    {
        static void AssertExpectedFilePart(ResponseContentPart filePart)
        {
            Assert.That(filePart.Kind, Is.EqualTo(ResponseContentPartKind.InputFile));
            Assert.That(filePart.InputFileUri, Is.EqualTo("https://example.com/document.pdf"));
            Assert.That(filePart.InputFileId, Is.Null);
            Assert.That(filePart.InputFileBytes, Is.Null);
            Assert.That(filePart.InputFileBytesMediaType, Is.Null);
            Assert.That(filePart.InputFilename, Is.Null);
        }

        ResponseContentPart filePart = ResponseContentPart.CreateInputFilePart(
            new Uri("https://example.com/document.pdf"));

        AssertExpectedFilePart(filePart);

        BinaryData serializedFilePart = ModelReaderWriter.Write(filePart);
        Assert.That(serializedFilePart, Is.Not.Null);

        ResponseContentPart deserializedFilePart = ModelReaderWriter.Read<ResponseContentPart>(serializedFilePart);

        AssertExpectedFilePart(deserializedFilePart);
    }

    [Test]
    public void StableInputImageDataContentPartSerialization()
    {
        static void AssertExpectedImagePart(ResponseContentPart filePart)
        {
            Assert.That(filePart.Kind, Is.EqualTo(ResponseContentPartKind.InputImage));
            Assert.That(filePart.InputImageDetailLevel, Is.EqualTo(ResponseImageDetailLevel.Low));
            Assert.That(filePart.InputImageUri, Is.EqualTo($"data:image/png;base64,{Convert.ToBase64String(Encoding.UTF8.GetBytes("image data"))}"));
            Assert.That(filePart.InputImageFileId, Is.Null);
        }

        string imageMediaType = "image/png";
        byte[] imageBuffer = Encoding.UTF8.GetBytes("prefiximage datasuffix");
        BinaryData imageBytes = BinaryData.FromBytes(
            imageBuffer.AsMemory("prefix".Length, "image data".Length),
            imageMediaType);

        ResponseContentPart imagePart = ResponseContentPart.CreateInputImagePart(
            imageBytes,
            ResponseImageDetailLevel.Low);

        AssertExpectedImagePart(imagePart);

        BinaryData serializedFilePart = ModelReaderWriter.Write(imagePart);
        Assert.That(serializedFilePart, Is.Not.Null);

        ResponseContentPart deserializedFilePart = ModelReaderWriter.Read<ResponseContentPart>(serializedFilePart);

        AssertExpectedImagePart(deserializedFilePart);
    }

    [Test]
    public void StableInputImageFileContentPartSerialization()
    {
        static void AssertExpectedImagePart(ResponseContentPart filePart)
        {
            Assert.That(filePart.Kind, Is.EqualTo(ResponseContentPartKind.InputImage));
            Assert.That(filePart.InputImageDetailLevel, Is.EqualTo(ResponseImageDetailLevel.Auto));
            Assert.That(filePart.InputImageFileId, Is.EqualTo("image_123abc"));
            Assert.That(filePart.InputImageUri, Is.Null);
        }

        ResponseContentPart imagePart = ResponseContentPart.CreateInputImagePart(
            "image_123abc",
            ResponseImageDetailLevel.Auto);

        AssertExpectedImagePart(imagePart);

        BinaryData serializedFilePart = ModelReaderWriter.Write(imagePart);
        Assert.That(serializedFilePart, Is.Not.Null);

        ResponseContentPart deserializedFilePart = ModelReaderWriter.Read<ResponseContentPart>(serializedFilePart);

        AssertExpectedImagePart(deserializedFilePart);
    }

    [Test]
    public void StableInputImageUrlContentPartSerialization()
    {
        static void AssertExpectedImagePart(ResponseContentPart filePart)
        {
            Assert.That(filePart.Kind, Is.EqualTo(ResponseContentPartKind.InputImage));
            Assert.That(filePart.InputImageDetailLevel, Is.EqualTo(ResponseImageDetailLevel.High));
            Assert.That(filePart.InputImageUri, Is.EqualTo("https://example.com/image.jpg"));
            Assert.That(filePart.InputImageFileId, Is.Null);
        }

        ResponseContentPart imagePart = ResponseContentPart.CreateInputImagePart(
            new Uri("https://example.com/image.jpg"),
            ResponseImageDetailLevel.High);

        AssertExpectedImagePart(imagePart);

        BinaryData serializedFilePart = ModelReaderWriter.Write(imagePart);
        Assert.That(serializedFilePart, Is.Not.Null);

        ResponseContentPart deserializedFilePart = ModelReaderWriter.Read<ResponseContentPart>(serializedFilePart);

        AssertExpectedImagePart(deserializedFilePart);
    }

    [Test]
    public void StableInputTextContentPartSerialization()
    {
        static void AssertExpectedTextPart(ResponseContentPart filePart)
        {
            Assert.That(filePart.Kind, Is.EqualTo(ResponseContentPartKind.InputText));
            Assert.That(filePart.Text, Is.EqualTo("input message"));
        }

        ResponseContentPart filePart = ResponseContentPart.CreateInputTextPart("input message");

        AssertExpectedTextPart(filePart);

        BinaryData serializedFilePart = ModelReaderWriter.Write(filePart);
        Assert.That(serializedFilePart, Is.Not.Null);

        ResponseContentPart deserializedFilePart = ModelReaderWriter.Read<ResponseContentPart>(serializedFilePart);

        AssertExpectedTextPart(deserializedFilePart);
    }

    [Test]
    public void StableOutputTextContentPartSerialization()
    {
        static void AssertExpectedTextPart(ResponseContentPart filePart)
        {
            Assert.That(filePart.Kind, Is.EqualTo(ResponseContentPartKind.OutputText));
            Assert.That(filePart.Text, Is.EqualTo("output message"));
            Assert.That(filePart.OutputTextAnnotations.Count, Is.EqualTo(4));

            ContainerFileCitationMessageAnnotation containerFileAnnotation = filePart.OutputTextAnnotations.OfType<ContainerFileCitationMessageAnnotation>().SingleOrDefault();
            Assert.That(containerFileAnnotation, Is.Not.Null);
            Assert.That(containerFileAnnotation.ContainerId, Is.EqualTo("container67"));
            Assert.That(containerFileAnnotation.FileId, Is.EqualTo("file_123abc"));
            Assert.That(containerFileAnnotation.Filename, Is.EqualTo("example.txt"));
            Assert.That(containerFileAnnotation.StartIndex, Is.EqualTo(789));
            Assert.That(containerFileAnnotation.EndIndex, Is.EqualTo(987));

            FileCitationMessageAnnotation fileAnnotation = filePart.OutputTextAnnotations.OfType<FileCitationMessageAnnotation>().SingleOrDefault();
            Assert.That(fileAnnotation, Is.Not.Null);
            Assert.That(fileAnnotation.FileId, Is.EqualTo("file_123abc"));
            Assert.That(fileAnnotation.Filename, Is.EqualTo("example.txt"));
            Assert.That(fileAnnotation.Index, Is.EqualTo(789));

            FilePathMessageAnnotation filePathAnnotation = filePart.OutputTextAnnotations.OfType<FilePathMessageAnnotation>().SingleOrDefault();
            Assert.That(filePathAnnotation, Is.Not.Null);
            Assert.That(filePathAnnotation.FileId, Is.EqualTo("file_123abc"));
            Assert.That(filePathAnnotation.Index, Is.EqualTo(789));

            UriCitationMessageAnnotation uriAnnotation = filePart.OutputTextAnnotations.OfType<UriCitationMessageAnnotation>().SingleOrDefault();
            Assert.That(uriAnnotation, Is.Not.Null);
            Assert.That(uriAnnotation.Uri.AbsoluteUri, Is.EqualTo("https://example.com/document.md"));
            Assert.That(uriAnnotation.StartIndex, Is.EqualTo(789));
            Assert.That(uriAnnotation.EndIndex, Is.EqualTo(987));
        }

        ResponseContentPart textPart = ResponseContentPart.CreateOutputTextPart(
            "output message",
            [
                new ContainerFileCitationMessageAnnotation("container67", "file_123abc", 789, 987, "example.txt"),
                new FileCitationMessageAnnotation("file_123abc", 789, "example.txt"),
                new FilePathMessageAnnotation("file_123abc", 789),
                new UriCitationMessageAnnotation(new Uri("https://example.com/document.md"), 789, 987, "Example Title"),
            ]);

        AssertExpectedTextPart(textPart);

        BinaryData serializedFilePart = ModelReaderWriter.Write(textPart);
        Assert.That(serializedFilePart, Is.Not.Null);

        ResponseContentPart deserializedFilePart = ModelReaderWriter.Read<ResponseContentPart>(serializedFilePart);

        AssertExpectedTextPart(deserializedFilePart);
    }

    [Test]
    public void StableRefusalContentPartSerialization()
    {
        static void AssertExpectedRefusalPart(ResponseContentPart filePart)
        {
            Assert.That(filePart.Kind, Is.EqualTo(ResponseContentPartKind.Refusal));
            Assert.That(filePart.Refusal, Is.EqualTo("no bueno"));
        }

        ResponseContentPart refusalPart = ResponseContentPart.CreateRefusalPart("no bueno");

        AssertExpectedRefusalPart(refusalPart);

        BinaryData serializedFilePart = ModelReaderWriter.Write(refusalPart);
        Assert.That(serializedFilePart, Is.Not.Null);

        ResponseContentPart deserializedFilePart = ModelReaderWriter.Read<ResponseContentPart>(serializedFilePart);

        AssertExpectedRefusalPart(deserializedFilePart);
    }

    [TestCase("auto")]
    [TestCase("current_turn")]
    [TestCase("all_turns")]
    public void ReasoningContextSerialization(string context)
    {
        ResponseReasoningOptions options = new()
        {
            Context = new ResponseReasoningContext(context),
        };

        BinaryData serializedOptions = ModelReaderWriter.Write(options);
        Assert.That(serializedOptions.ToString(), Is.EqualTo($$"""{"context":"{{context}}"}"""));

        ResponseReasoningOptions deserializedOptions =
            ModelReaderWriter.Read<ResponseReasoningOptions>(serializedOptions);
        Assert.That(deserializedOptions.Context?.ToString(), Is.EqualTo(context));
    }

    [Test]
    public void ResponseResultDeserializesReasoningContext()
    {
        ResponseResult response = ModelReaderWriter.Read<ResponseResult>(
            BinaryData.FromString("""{"id":"resp_123","reasoning":{"context":"all_turns"}}"""));

        Assert.That(response.ReasoningOptions, Is.Not.Null);
        Assert.That(response.ReasoningOptions.Context, Is.EqualTo(ResponseReasoningContext.AllTurns));
    }

    private static void AssertSerializationRoundTrip<T>(
        string serializedJson,
        Action<T> instanceAssertionsAction)
            where T : class, IJsonModel<T>
    {
        BinaryData jsonBytes = BinaryData.FromString(serializedJson);
        Assert.That(jsonBytes?.ToMemory().IsEmpty, Is.False);
        T deserializedValue = ModelReaderWriter.Read<T>(jsonBytes);
        Assert.That(deserializedValue, Is.InstanceOf<T>());
        Assert.Multiple(() =>
        {
            instanceAssertionsAction.Invoke(deserializedValue);
        });
        BinaryData reserializedBytes = ModelReaderWriter.Write(deserializedValue);
        Assert.That(reserializedBytes.ToMemory().IsEmpty, Is.False);
        Assert.That(reserializedBytes.ToString(), Is.EqualTo(serializedJson));
    }

    [Test]
    [TestCase(true)]
    [TestCase(false)]
    public void SerializeMCPToolCallApprovalPolicyAsString(bool fromRawJson)
    {
        McpToolCallApprovalPolicy policy;

        if (fromRawJson)
        {
            BinaryData data = BinaryData.FromString($"\"always\"");

            // We deserialize the raw JSON. Later, we serialize it back and confirm nothing was lost in the process.
            policy = ModelReaderWriter.Read<McpToolCallApprovalPolicy>(data);
        }
        else
        {
            // We construct a new instance. Later, we serialize it and confirm it was constructed correctly.
            policy = DefaultMcpToolCallApprovalPolicy.AlwaysRequireApproval;
        }

        Assert.Multiple(() =>
        {
            Assert.That(policy.DefaultPolicy, Is.EqualTo(DefaultMcpToolCallApprovalPolicy.AlwaysRequireApproval));
            Assert.That(policy.CustomPolicy, Is.Null);
        });

        BinaryData serializedPolicy = ModelReaderWriter.Write(policy);
        using JsonDocument policyAsJson = JsonDocument.Parse(serializedPolicy);
        Assert.That(policyAsJson.RootElement, Is.Not.Null);
        Assert.That(policyAsJson.RootElement.ValueKind, Is.EqualTo(JsonValueKind.String));
        Assert.That(policyAsJson.RootElement.ToString(), Is.EqualTo("always"));
    }

    [Test]
    public void MCPToolCallApprovalPolicyRejectsNullComponents()
    {
        Assert.Throws<ArgumentNullException>(() => new McpToolCallApprovalPolicy((CustomMcpToolCallApprovalPolicy)null));
    }

    [Test]
    public void MCPToolCallApprovalPolicyImplicitConversionsPreserveNull()
    {
        CustomMcpToolCallApprovalPolicy customPolicy = null;
        McpToolCallApprovalPolicy policy = customPolicy;

        Assert.That(policy, Is.Null);
    }

    [Test]
    public void DeserializeNullMCPToolCallApprovalPolicy()
    {
        McpToolCallApprovalPolicy policy = ModelReaderWriter.Read<McpToolCallApprovalPolicy>(BinaryData.FromString("null"));

        Assert.That(policy, Is.Null);
    }

    [Test]
    [TestCase(true)]
    [TestCase(false)]
    public void SerializeMCPToolCallApprovalPolicyAsObject(bool fromRawJson)
    {
        const string alwaysApprovedToolName = "tool_1";
        const string neverApprovedToolName = "tool_2";

        McpToolCallApprovalPolicy policy;

        if (fromRawJson)
        {
            BinaryData data = BinaryData.FromString($$"""
            {
                "always": {
                    "tool_names": ["{{alwaysApprovedToolName}}"] 
                },
                "never": {
                    "tool_names": ["{{neverApprovedToolName}}"]
                },
                "additional_property": true
            }
            """);

            // We deserialize the raw JSON. Later, we serialize it back and confirm nothing was lost in the process.
            policy = ModelReaderWriter.Read<McpToolCallApprovalPolicy>(data);
        }
        else
        {
            // We construct a new instance. Later, we serialize it and confirm it was constructed correctly.
            policy = new CustomMcpToolCallApprovalPolicy()
            {
                ToolsAlwaysRequiringApproval = new McpToolFilter()
                {
                    ToolNames = { alwaysApprovedToolName }
                },
                ToolsNeverRequiringApproval = new McpToolFilter()
                {
                    ToolNames = { neverApprovedToolName }
                }
            };
        }

        Assert.Multiple(() =>
        {
            Assert.That(policy.DefaultPolicy, Is.Null);
            Assert.That(policy.CustomPolicy, Is.Not.Null);
        });

        BinaryData serializedPolicy = ModelReaderWriter.Write(policy);
        using JsonDocument policyAsJson = JsonDocument.Parse(serializedPolicy);
        Assert.That(policyAsJson.RootElement, Is.Not.Null);
        Assert.That(policyAsJson.RootElement.ValueKind, Is.EqualTo(JsonValueKind.Object));

        Assert.That(policyAsJson.RootElement.TryGetProperty("always", out JsonElement alwaysProperty), Is.True);
        Assert.That(alwaysProperty, Is.Not.Null);
        Assert.That(alwaysProperty.ValueKind, Is.EqualTo(JsonValueKind.Object));

        Assert.That(alwaysProperty.TryGetProperty("tool_names", out JsonElement alwaysToolNamesProperty), Is.True);
        Assert.That(alwaysToolNamesProperty, Is.Not.Null);
        Assert.That(alwaysToolNamesProperty.ValueKind, Is.EqualTo(JsonValueKind.Array));
        Assert.That(alwaysToolNamesProperty.EnumerateArray().FirstOrDefault(), Is.Not.Null);
        Assert.That(alwaysToolNamesProperty.EnumerateArray().FirstOrDefault().ValueKind, Is.EqualTo(JsonValueKind.String));
        Assert.That(alwaysToolNamesProperty.EnumerateArray().FirstOrDefault().ToString(), Is.EqualTo(alwaysApprovedToolName));

        Assert.That(policyAsJson.RootElement.TryGetProperty("never", out JsonElement neverProperty), Is.True);
        Assert.That(neverProperty, Is.Not.Null);
        Assert.That(neverProperty.ValueKind, Is.EqualTo(JsonValueKind.Object));

        Assert.That(neverProperty.TryGetProperty("tool_names", out JsonElement neverToolNamesProperty), Is.True);
        Assert.That(neverToolNamesProperty, Is.Not.Null);
        Assert.That(neverToolNamesProperty.ValueKind, Is.EqualTo(JsonValueKind.Array));
        Assert.That(neverToolNamesProperty.EnumerateArray().FirstOrDefault(), Is.Not.Null);
        Assert.That(neverToolNamesProperty.EnumerateArray().FirstOrDefault().ValueKind, Is.EqualTo(JsonValueKind.String));
        Assert.That(neverToolNamesProperty.EnumerateArray().FirstOrDefault().ToString(), Is.EqualTo(neverApprovedToolName));

        if (fromRawJson)
        {
            // Confirm that we also have the additional data.
            Assert.That(policyAsJson.RootElement.TryGetProperty("additional_property", out JsonElement additionalPropertyProperty), Is.True);
            Assert.That(additionalPropertyProperty, Is.Not.Null);
            Assert.That(additionalPropertyProperty.ValueKind, Is.EqualTo(JsonValueKind.True));
        }
    }

    [Test]
    public void MCPToolCallApprovalPolicyPropagatesJsonPatchToObjectComponent()
    {
        CustomMcpToolCallApprovalPolicy customPolicy = new()
        {
            ToolsAlwaysRequiringApproval = new McpToolFilter()
        };
        McpTool tool = ResponseTool.CreateMcpTool(
            "test",
            new Uri("https://example.com"),
            toolCallApprovalPolicy: new McpToolCallApprovalPolicy(customPolicy));

#pragma warning disable SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.
        tool.Patch.Set("$.require_approval.always.additional_property"u8, "patched");
#pragma warning restore SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool));
        JsonElement additionalProperty = json.RootElement
            .GetProperty("require_approval")
            .GetProperty("always")
            .GetProperty("additional_property");
        Assert.That(additionalProperty.GetString(), Is.EqualTo("patched"));
    }

    [Test]
    public void MCPToolCallApprovalPolicySupportsRootJsonPatchFromContainingModel()
    {
        BinaryData data = BinaryData.FromString("""
        {
            "type": "mcp",
            "server_label": "test",
            "require_approval": {
                "always": {}
            }
        }
        """);
        McpTool tool = ModelReaderWriter.Read<McpTool>(data);

#pragma warning disable SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.
        tool.Patch.Set("$.require_approval"u8, "\"never\""u8);
#pragma warning restore SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool));
        Assert.That(json.RootElement.GetProperty("require_approval").GetString(), Is.EqualTo("never"));
    }

    [TestCase("[]")]
    [TestCase("42")]
    [TestCase("true")]
    public void DeserializeMCPToolCallApprovalPolicyRejectsUnsupportedJsonShapes(string json)
    {
        BinaryData data = BinaryData.FromString(json);

        Assert.Throws<JsonException>(() => ModelReaderWriter.Read<McpToolCallApprovalPolicy>(data));
    }

    [TestCase(true)]
    [TestCase(false)]
    public void DeserializeMCPAllowedTools(bool useShorthandInput)
    {
        BinaryData data = BinaryData.FromString(useShorthandInput
            ? """{"type":"mcp","server_label":"test","allowed_tools":["search"]}"""
            : """{"type":"mcp","server_label":"test","allowed_tools":{"tool_names":["search"],"read_only":true}}""");

        McpTool tool = ModelReaderWriter.Read<McpTool>(data);

        Assert.That(tool.AllowedTools.ToolNames, Is.EqualTo(new[] { "search" }));
        Assert.That(tool.AllowedTools.IsReadOnly, Is.EqualTo(useShorthandInput ? null : true));
        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool));
        Assert.That(json.RootElement.GetProperty("allowed_tools").ValueKind, Is.EqualTo(JsonValueKind.Object));
    }

    [Test]
    public void DeserializeMCPAllowedToolsPreservesLonghandFields()
    {
        McpTool tool = ModelReaderWriter.Read<McpTool>(BinaryData.FromString(
            """{"type":"mcp","server_label":"test","allowed_tools":{"tool_names":["search"],"read_only":true}}"""));

        using (Assert.EnterMultipleScope())
        {
            Assert.That(tool.AllowedTools.ToolNames, Is.EqualTo(new[] { "search" }));
            Assert.That(tool.AllowedTools.IsReadOnly, Is.True);
        }

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool));
        JsonElement allowedTools = json.RootElement.GetProperty("allowed_tools");
        using (Assert.EnterMultipleScope())
        {
            Assert.That(allowedTools.GetProperty("tool_names")[0].GetString(), Is.EqualTo("search"));
            Assert.That(allowedTools.GetProperty("read_only").GetBoolean(), Is.True);
        }
    }

    [Test]
    public void DeserializeEmptyMCPAllowedTools()
    {
        McpTool tool = ModelReaderWriter.Read<McpTool>(BinaryData.FromString(
            """{"type":"mcp","server_label":"test","allowed_tools":[]}"""));

        Assert.That(tool.AllowedTools, Is.Not.Null);
        Assert.That(tool.AllowedTools.ToolNames, Is.Empty);

#pragma warning disable SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.
        tool.AllowedTools.Patch.Set("$.additional_property"u8, "\"patched\""u8);
#pragma warning restore SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool));
        JsonElement allowedTools = json.RootElement.GetProperty("allowed_tools");
        using (Assert.EnterMultipleScope())
        {
            Assert.That(allowedTools.GetProperty("tool_names").GetArrayLength(), Is.Zero);
            Assert.That(allowedTools.GetProperty("additional_property").GetString(), Is.EqualTo("patched"));
        }
    }

    [Test]
    public void DeserializeMCPAllowedToolsWithEmptyToolNames()
    {
        McpTool tool = ModelReaderWriter.Read<McpTool>(BinaryData.FromString(
            """{"type":"mcp","server_label":"test","allowed_tools":{"tool_names":[]}}"""));

        Assert.That(tool.AllowedTools, Is.Not.Null);
        Assert.That(tool.AllowedTools.ToolNames, Is.Empty);

#pragma warning disable SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.
        tool.AllowedTools.Patch.Set("$.additional_property"u8, "\"patched\""u8);
#pragma warning restore SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool));
        JsonElement allowedTools = json.RootElement.GetProperty("allowed_tools");
        using (Assert.EnterMultipleScope())
        {
            Assert.That(allowedTools.GetProperty("tool_names").GetArrayLength(), Is.Zero);
            Assert.That(allowedTools.GetProperty("additional_property").GetString(), Is.EqualTo("patched"));
        }
    }

    [TestCase("null", false)]
    [TestCase("42", true)]
    [TestCase("true", true)]
    [TestCase("[42]", true)]
    [TestCase("[{}]", true)]
    [TestCase("[true]", true)]
    public void DeserializeMCPAllowedToolsHandlesNullAndRejectsUnsupportedJsonShapes(string allowedTools, bool shouldThrow)
    {
        BinaryData data = BinaryData.FromString($$"""{"type":"mcp","server_label":"test","allowed_tools":{{allowedTools}}}""");

        if (shouldThrow)
        {
            Assert.Throws<InvalidOperationException>(() => ModelReaderWriter.Read<McpTool>(data));
        }
        else
        {
            McpTool tool = ModelReaderWriter.Read<McpTool>(data);
            Assert.That(tool.AllowedTools, Is.Null);
        }
    }

    [TestCase(true)]
    [TestCase(false)]
    public void DeserializeCustomToolCallOutput(bool useShorthandInput)
    {
        BinaryData data = BinaryData.FromString(useShorthandInput
            ? """{"type":"custom_tool_call_output","call_id":"call_123","output":"hello world"}"""
            : """{"type":"custom_tool_call_output","call_id":"call_123","output":[{"type":"input_text","text":"hello world"}]}""");

        CustomToolCallOutputItem item = ModelReaderWriter.Read<CustomToolCallOutputItem>(data);

        Assert.That(item.Output, Has.Count.EqualTo(1));
        Assert.That(item.Output[0].Text, Is.EqualTo("hello world"));
        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(item));
        Assert.That(json.RootElement.GetProperty("output").ValueKind, Is.EqualTo(JsonValueKind.Array));
    }

    [Test]
    public void DeserializeFunctionCallOutputPreservesMultimodalContent()
    {
        BinaryData data = BinaryData.FromString("""
            {
                "type": "function_call_output",
                "call_id": "call_123",
                "output": [
                    {"type": "input_text", "text": "Here is the result"},
                    {"type": "input_image", "file_id": "file_image", "detail": "high"},
                    {"type": "input_file", "file_id": "file_document", "filename": "result.pdf"}
                ]
            }
            """);

        FunctionCallOutputResponseItem item = ModelReaderWriter.Read<FunctionCallOutputResponseItem>(data);

        using (Assert.EnterMultipleScope())
        {
            Assert.That(item.FunctionOutput, Has.Count.EqualTo(3));
            Assert.That(item.FunctionOutput.Select(part => part.Kind), Is.EqualTo(new[]
            {
                ResponseContentPartKind.InputText,
                ResponseContentPartKind.InputImage,
                ResponseContentPartKind.InputFile,
            }));
            Assert.That(item.FunctionOutput[0].Text, Is.EqualTo("Here is the result"));
            Assert.That(item.FunctionOutput[1].InputImageFileId, Is.EqualTo("file_image"));
            Assert.That(item.FunctionOutput[1].InputImageDetailLevel, Is.EqualTo(ResponseImageDetailLevel.High));
            Assert.That(item.FunctionOutput[2].InputFileId, Is.EqualTo("file_document"));
            Assert.That(item.FunctionOutput[2].InputFilename, Is.EqualTo("result.pdf"));
        }

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(item));
        JsonElement output = json.RootElement.GetProperty("output");
        using (Assert.EnterMultipleScope())
        {
            Assert.That(output.ValueKind, Is.EqualTo(JsonValueKind.Array));
            Assert.That(output.GetArrayLength(), Is.EqualTo(3));
            Assert.That(output[0].GetProperty("text").GetString(), Is.EqualTo("Here is the result"));
            Assert.That(output[1].GetProperty("file_id").GetString(), Is.EqualTo("file_image"));
            Assert.That(output[1].GetProperty("detail").GetString(), Is.EqualTo("high"));
            Assert.That(output[2].GetProperty("file_id").GetString(), Is.EqualTo("file_document"));
            Assert.That(output[2].GetProperty("filename").GetString(), Is.EqualTo("result.pdf"));
        }
    }

    [Test]
    public void FunctionCallOutputRoundTripsBareBase64FileData()
    {
        BinaryData data = BinaryData.FromString("""
            {
                "type": "function_call_output",
                "call_id": "call_123",
                "output": [
                    {"type": "input_file", "filename": "result.txt", "file_data": "SGVsbG8="}
                ]
            }
            """);

        FunctionCallOutputResponseItem item = ModelReaderWriter.Read<FunctionCallOutputResponseItem>(data);
        BinaryData serialized = ModelReaderWriter.Write(item);
        using JsonDocument json = JsonDocument.Parse(serialized);
        ResponseContentPart file = ModelReaderWriter.Read<FunctionCallOutputResponseItem>(serialized).FunctionOutput.Single();

        using (Assert.EnterMultipleScope())
        {
            Assert.That(json.RootElement.GetProperty("output")[0].GetProperty("file_data").GetString(), Is.EqualTo("SGVsbG8="));
            Assert.That(file.Kind, Is.EqualTo(ResponseContentPartKind.InputFile));
            Assert.That(file.InputFilename, Is.EqualTo("result.txt"));
            Assert.That(file.InputFileBytes?.ToArray(), Is.EqualTo(Encoding.UTF8.GetBytes("Hello")));
            Assert.That(file.InputFileBytesMediaType, Is.Null);
        }
    }

    [Test]
    public void FunctionCallOutputRoundTripsEmptyFileDataUri()
    {
        FunctionCallOutputResponseItem item = new("call_123",
            [ResponseContentPart.CreateInputFilePart(BinaryData.FromBytes(Array.Empty<byte>()), "text/plain", "empty.txt")]);

        BinaryData serialized = ModelReaderWriter.Write(item);
        using JsonDocument json = JsonDocument.Parse(serialized);
        ResponseContentPart file = ModelReaderWriter.Read<FunctionCallOutputResponseItem>(serialized).FunctionOutput.Single();

        using (Assert.EnterMultipleScope())
        {
            Assert.That(json.RootElement.GetProperty("output")[0].GetProperty("file_data").GetString(), Is.EqualTo("data:text/plain;base64,"));
            Assert.That(file.Kind, Is.EqualTo(ResponseContentPartKind.InputFile));
            Assert.That(file.InputFilename, Is.EqualTo("empty.txt"));
            Assert.That(file.InputFileBytes?.ToArray(), Is.Empty);
            Assert.That(file.InputFileBytesMediaType, Is.EqualTo("text/plain"));
        }
    }

    [Test]
    public void DeserializeFunctionCallOutputAcceptsStringShorthand()
    {
        FunctionCallOutputResponseItem item = ModelReaderWriter.Read<FunctionCallOutputResponseItem>(BinaryData.FromString(
            """{"type":"function_call_output","call_id":"call_123","output":"plain text output"}"""));

        Assert.That(item.FunctionOutput, Has.Count.EqualTo(1));
        Assert.That(item.FunctionOutput[0].Kind, Is.EqualTo(ResponseContentPartKind.InputText));
        Assert.That(item.FunctionOutput[0].Text, Is.EqualTo("plain text output"));
    }

    [Test]
    public void DeserializeCustomToolCallOutputPreservesLonghandFields()
    {
        CustomToolCallOutputItem item = ModelReaderWriter.Read<CustomToolCallOutputItem>(BinaryData.FromString(
            """{"type":"custom_tool_call_output","call_id":"call_123","output":[{"type":"input_image","file_id":"file_123","detail":"high"}]}"""));

        using (Assert.EnterMultipleScope())
        {
            Assert.That(item.Output[0].InputImageFileId, Is.EqualTo("file_123"));
            Assert.That(item.Output[0].InputImageDetailLevel, Is.EqualTo(ResponseImageDetailLevel.High));
        }

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(item));
        JsonElement output = json.RootElement.GetProperty("output")[0];
        using (Assert.EnterMultipleScope())
        {
            Assert.That(output.GetProperty("file_id").GetString(), Is.EqualTo("file_123"));
            Assert.That(output.GetProperty("detail").GetString(), Is.EqualTo("high"));
        }
    }

    [TestCase("null")]
    [TestCase("{}")]
    [TestCase("42")]
    [TestCase("true")]
    public void DeserializeCustomToolCallOutputRejectsUnsupportedJsonShapes(string output)
    {
        BinaryData data = BinaryData.FromString($$"""{"type":"custom_tool_call_output","call_id":"call_123","output":{{output}}}""");

        Assert.Throws<InvalidOperationException>(() => ModelReaderWriter.Read<CustomToolCallOutputItem>(data));
    }

    [Test]
    [TestCase(true)]
    [TestCase(false)]
    public void SerializeCodeInterpreterToolContainerAsString(bool fromRawJson)
    {
        CodeInterpreterToolContainer container;
        string containerId = "myContainerId";

        if (fromRawJson)
        {
            BinaryData data = BinaryData.FromString($"\"{ containerId }\"");

            // We deserialize the raw JSON. Later, we serialize it back and confirm nothing was lost in the process.
            container = ModelReaderWriter.Read<CodeInterpreterToolContainer>(data);
        }
        else
        {
            // We construct a new instance. Later, we serialize it and confirm it was constructed correctly.
            container = containerId;
        }

        Assert.Multiple(() =>
        {
            Assert.That(container.ContainerId, Is.EqualTo(containerId));
            Assert.That(container.ContainerConfiguration, Is.Null);
        });

        BinaryData serializedContainer = ModelReaderWriter.Write(container);
        using JsonDocument containerAsJson = JsonDocument.Parse(serializedContainer);
        Assert.That(containerAsJson.RootElement, Is.Not.Null);
        Assert.That(containerAsJson.RootElement.ValueKind, Is.EqualTo(JsonValueKind.String));
        Assert.That(containerAsJson.RootElement.ToString(), Is.EqualTo(containerId));
    }

    [Test]
    public void CodeInterpreterToolContainerRejectsNullComponents()
    {
        Assert.Throws<ArgumentNullException>(() => new CodeInterpreterToolContainer((string)null));
        Assert.Throws<ArgumentNullException>(() => new CodeInterpreterToolContainer((CodeInterpreterToolContainerConfiguration)null));
    }

    [Test]
    public void CodeInterpreterToolContainerImplicitConversionsPreserveNull()
    {
        string containerId = null;
        CodeInterpreterToolContainerConfiguration containerConfiguration = null;

        CodeInterpreterToolContainer containerFromId = containerId;
        CodeInterpreterToolContainer containerFromConfiguration = containerConfiguration;

        Assert.Multiple(() =>
        {
            Assert.That(containerFromId, Is.Null);
            Assert.That(containerFromConfiguration, Is.Null);
        });
    }

    [Test]
    public void DeserializeNullCodeInterpreterToolContainer()
    {
        CodeInterpreterToolContainer container = ModelReaderWriter.Read<CodeInterpreterToolContainer>(BinaryData.FromString("null"));

        Assert.That(container, Is.Null);
    }

    [Test]
    [TestCase(true)]
    [TestCase(false)]
    public void SerializeCodeInterpreterToolContainerAsObject(bool fromRawJson)
    {
        const string fileId = "myFileId";

        CodeInterpreterToolContainer container;

        if (fromRawJson)
        {
            BinaryData data = BinaryData.FromString($$"""
            {
                "type": "auto",
                "file_ids": ["{{fileId}}"],
                "additional_property": true
            }
            """);

            // We deserialize the raw JSON. Later, we serialize it back and confirm nothing was lost in the process.
            container = ModelReaderWriter.Read<CodeInterpreterToolContainer>(data);
        }
        else
        {
            // We construct a new instance. Later, we serialize it and confirm it was constructed correctly.
            AutomaticCodeInterpreterToolContainerConfiguration autoConfig = new()
            {
                FileIds = { fileId }
            };

            container = autoConfig;
        }

        Assert.Multiple(() =>
        {
            Assert.That(container.ContainerId, Is.Null);
            Assert.That(container.ContainerConfiguration, Is.Not.Null);
        });

        BinaryData serializedContainer = ModelReaderWriter.Write(container);
        using JsonDocument containerAsJson = JsonDocument.Parse(serializedContainer);
        Assert.That(containerAsJson.RootElement, Is.Not.Null);
        Assert.That(containerAsJson.RootElement.ValueKind, Is.EqualTo(JsonValueKind.Object));

        Assert.That(containerAsJson.RootElement.TryGetProperty("type", out JsonElement typeProperty), Is.True);
        Assert.That(typeProperty, Is.Not.Null);
        Assert.That(typeProperty.ValueKind, Is.EqualTo(JsonValueKind.String));
        Assert.That(typeProperty.ToString(), Is.EqualTo("auto"));

        Assert.That(containerAsJson.RootElement.TryGetProperty("file_ids", out JsonElement fileIdsProperty), Is.True);
        Assert.That(fileIdsProperty, Is.Not.Null);
        Assert.That(fileIdsProperty.ValueKind, Is.EqualTo(JsonValueKind.Array));
        Assert.That(fileIdsProperty.EnumerateArray().FirstOrDefault(), Is.Not.Null);
        Assert.That(fileIdsProperty.EnumerateArray().FirstOrDefault().ValueKind, Is.EqualTo(JsonValueKind.String));
        Assert.That(fileIdsProperty.EnumerateArray().FirstOrDefault().ToString(), Is.EqualTo(fileId));

        if (fromRawJson)
        {
            // Confirm that we also have the additional data.
            Assert.That(containerAsJson.RootElement.TryGetProperty("additional_property", out JsonElement additionalPropertyProperty), Is.True);
            Assert.That(additionalPropertyProperty, Is.Not.Null);
            Assert.That(additionalPropertyProperty.ValueKind, Is.EqualTo(JsonValueKind.True));
        }
    }

    [Test]
    public void CodeInterpreterToolContainerPropagatesJsonPatchToObjectComponent()
    {
        ResponseTool tool = ResponseTool.CreateCodeInterpreterTool(
            new CodeInterpreterToolContainer(new AutomaticCodeInterpreterToolContainerConfiguration()));

#pragma warning disable SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.
        tool.Patch.Set("$.container.additional_property"u8, "patched");
#pragma warning restore SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool));
        Assert.That(json.RootElement.GetProperty("container").GetProperty("additional_property").GetString(), Is.EqualTo("patched"));
    }

    [Test]
    public void CodeInterpreterToolContainerSupportsRootJsonPatchFromContainingModel()
    {
        BinaryData data = BinaryData.FromString("""
        {
            "type": "code_interpreter",
            "container": {
                "type": "auto"
            }
        }
        """);
        CodeInterpreterTool tool = ModelReaderWriter.Read<CodeInterpreterTool>(data);

#pragma warning disable SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.
        tool.Patch.Set("$.container"u8, "\"container_123\""u8);
#pragma warning restore SCME0001 // Type is for evaluation purposes only and is subject to change or removal in future updates.

        using JsonDocument json = JsonDocument.Parse(ModelReaderWriter.Write(tool));
        Assert.That(json.RootElement.GetProperty("container").GetString(), Is.EqualTo("container_123"));
    }

    [TestCase("[]")]
    [TestCase("42")]
    [TestCase("true")]
    public void DeserializeCodeInterpreterToolContainerRejectsUnsupportedJsonShapes(string json)
    {
        BinaryData data = BinaryData.FromString(json);

        Assert.Throws<JsonException>(() => ModelReaderWriter.Read<CodeInterpreterToolContainer>(data));
    }

    [Test]
    public void CanSerializeCodeInterpreterCallLogsOutput()
    {
        var customLogs = "Custom logs!";
        CodeInterpreterCallLogsOutput logOutput = new(customLogs);
        logOutput.Patch.Set("$.custom_property"u8, "custom_property");

        BinaryData serialized = ModelReaderWriter.Write(logOutput);
        using JsonDocument doc = JsonDocument.Parse(serialized.ToString());
        JsonElement root = doc.RootElement;

        Assert.That(root, Is.Not.Null);
        Assert.That(root.ValueKind, Is.EqualTo(JsonValueKind.Object));

        Assert.That(root.TryGetProperty("type", out JsonElement typeProperty), Is.True);
        Assert.That(typeProperty, Is.Not.Null);
        Assert.That(typeProperty.ValueKind, Is.EqualTo(JsonValueKind.String));
        Assert.That(typeProperty.ToString(), Is.EqualTo("logs"));

        Assert.That(root.TryGetProperty("logs", out JsonElement logsProperty), Is.True);
        Assert.That(logsProperty, Is.Not.Null);
        Assert.That(logsProperty.ValueKind, Is.EqualTo(JsonValueKind.String));
        Assert.That(logsProperty.ToString(), Is.EqualTo(customLogs));

        Assert.That(root.TryGetProperty("custom_property", out JsonElement customProperty), Is.True);
        Assert.That(customProperty, Is.Not.Null);
        Assert.That(customProperty.ValueKind, Is.EqualTo(JsonValueKind.String));
        Assert.That(customProperty.ToString(), Is.EqualTo("custom_property"));
    }

}
