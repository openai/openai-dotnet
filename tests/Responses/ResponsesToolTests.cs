using Azure;
using Microsoft.ClientModel.TestFramework;
using NUnit.Framework;
using OpenAI.Containers;
using OpenAI.Files;
using OpenAI.Responses;
using OpenAI.Tests.Utility;
using OpenAI.VectorStores;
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

[Category("Responses")]
[Category("ResponsesTools")]
public partial class ResponsesToolTests : OpenAIRecordedTestBase
{
    public ResponsesToolTests(bool isAsync) : base(isAsync)
    {
        TestTimeoutInSeconds = 30;
    }

    [RecordedTest]
    [TestCase(true)]
    [TestCase(false)]
    public async Task FunctionToolWorks(bool isStateless)
    {
        ResponsesClient client = GetProxiedResponsesClient();

        List<ResponseItem> inputItems = [ResponseItem.CreateUserMessageItem("What should I wear for the weather in San Francisco, CA?")];

        CreateResponseOptions options = new(TestModel.Responses, inputItems)
        {
            Tools = { s_GetWeatherAtLocationTool },
            ToolChoice = new ResponseFunctionToolChoice(s_GetWeatherAtLocationToolName),
            StoredOutputEnabled = !isStateless
        };

        // First turn.
        ResponseResult response1 = await client.CreateResponseAsync(options);
        Assert.That(response1, Is.Not.Null);
        Assert.That(response1.Id, Is.Not.Null.And.Not.Empty);
        Assert.That(response1.Tools.Count, Is.EqualTo(1));
        Assert.That(response1.Tools[0], Is.InstanceOf<FunctionTool>());
        Assert.That(response1.OutputItems, Has.Count.EqualTo(1));
        Assert.That(response1.OutputItems[0], Is.InstanceOf<FunctionCallResponseItem>());

        FunctionTool responseTool = response1.Tools[0] as FunctionTool;
        Assert.That(responseTool, Is.Not.Null);
        Assert.That(responseTool.FunctionName, Is.EqualTo(s_GetWeatherAtLocationTool.FunctionName));
        Assert.That(responseTool.FunctionDescription, Is.EqualTo(s_GetWeatherAtLocationTool.FunctionDescription));

        FunctionCallResponseItem functionCall = response1.OutputItems[0] as FunctionCallResponseItem;
        Assert.That(functionCall, Is.Not.Null);
        Assert.That(functionCall.Id, Is.Not.Null.And.Not.Empty);
        Assert.That(functionCall.Status, Is.EqualTo(FunctionCallStatus.Completed));
        Assert.That(functionCall.CallId, Is.Not.Null.And.Not.Empty);
        Assert.That(functionCall.FunctionName, Is.EqualTo(s_GetWeatherAtLocationToolName));
        Assert.That(functionCall.FunctionArguments, Is.Not.Null);
        Assert.That(() =>
        {
            using JsonDocument document = JsonDocument.Parse(functionCall.FunctionArguments);
            Assert.That(document.RootElement.GetProperty("location").GetString(), Is.Not.Null.And.Not.Empty);
            Assert.That(document.RootElement.GetProperty("unit").GetString(), Is.AnyOf("C", "F", "K"));
        }, Throws.Nothing);

        ResponseItem functionCallOutput = ResponseItem.CreateFunctionCallOutputItem(
            functionCall.CallId,
            [ResponseContentPart.CreateInputTextPart("22 degrees Celsius and windy")]);

        if (isStateless)
        {
            foreach (ResponseItem outputItem in response1.OutputItems)
            {
                options.InputItems.Add(outputItem);
            }
            Assert.That(options.InputItems.Count, Is.EqualTo(2));
        }
        else
        {
            options.PreviousResponseId = response1.Id;
            options.InputItems.Clear();
            Assert.That(options.InputItems.Count, Is.EqualTo(0));
        }

        options.ToolChoice = ResponseToolChoiceEnum.Auto;
        options.InputItems.Add(functionCallOutput);

        // Second turn.
        ResponseResult response2 = await client.CreateResponseAsync(options);
        Assert.That(response2, Is.Not.Null);
        Assert.That(response2.OutputItems, Has.Count.EqualTo(1));
        Assert.That(response2.OutputItems[0], Is.InstanceOf<MessageResponseItem>());
        Assert.That(response2.GetOutputText(), Is.Not.Null.And.Not.Empty);
        Assert.That(response2.GetOutputText(), Does.Contain("22"));
    }

    [RecordedTest]
    [AsyncOnly]
    public async Task FunctionToolStreamingWorks()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        List<ResponseItem> inputItems = [ResponseItem.CreateUserMessageItem("What should I wear for the weather in San Francisco, CA?")];

        CreateResponseOptions options = new(TestModel.Responses, inputItems)
        {
            Tools = { s_GetWeatherAtLocationTool },
            ToolChoice = new ResponseFunctionToolChoice(s_GetWeatherAtLocationToolName),
            StreamingEnabled = true,
        };

        StringBuilder argumentsBuilder = new();
        int argumentsDeltaCount = 0;
        int argumentsDoneCount = 0;
        string toolCallItemId = null;
        FunctionCallResponseItem completedFunctionToolCall = null;

        await foreach (StreamingResponseUpdate update in await client.CreateResponseStreamingAsync(options))
        {
            if (update is StreamingResponseFunctionCallArgumentsDeltaUpdate argumentsDeltaUpdate)
            {
                Assert.That(argumentsDeltaUpdate.Delta, Is.Not.Null);
                Assert.That(argumentsDeltaUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                Assert.That(argumentsDeltaUpdate.OutputIndex, Is.GreaterThanOrEqualTo(0));
                toolCallItemId ??= argumentsDeltaUpdate.ItemId;
                Assert.That(argumentsDeltaUpdate.ItemId, Is.EqualTo(toolCallItemId));
                argumentsBuilder.Append(argumentsDeltaUpdate.Delta);
                argumentsDeltaCount++;
            }
            else if (update is StreamingResponseFunctionCallArgumentsDoneUpdate argumentsDoneUpdate)
            {
                Assert.That(argumentsDoneUpdate.ItemId, Is.EqualTo(toolCallItemId));
                Assert.That(argumentsDoneUpdate.OutputIndex, Is.GreaterThanOrEqualTo(0));
                Assert.That(argumentsDoneUpdate.FunctionArguments.ToString(), Is.EqualTo(argumentsBuilder.ToString()));
                Assert.DoesNotThrow(() =>
                {
                    using JsonDocument document = JsonDocument.Parse(argumentsDoneUpdate.FunctionArguments);
                    Assert.That(document.RootElement.GetProperty("location").GetString(), Is.Not.Null.And.Not.Empty);
                    Assert.That(document.RootElement.GetProperty("unit").GetString(), Is.AnyOf("C", "F", "K"));
                });
                argumentsDoneCount++;
            }
            else if (update is StreamingResponseOutputItemDoneUpdate outputItemDoneUpdate
                && outputItemDoneUpdate.Item is FunctionCallResponseItem functionToolCall)
            {
                completedFunctionToolCall = functionToolCall;
            }
        }

        Assert.That(argumentsDeltaCount, Is.GreaterThan(0));
        Assert.That(argumentsDoneCount, Is.EqualTo(1));
        Assert.That(completedFunctionToolCall, Is.Not.Null);
        Assert.That(completedFunctionToolCall.Id, Is.EqualTo(toolCallItemId));
        Assert.That(completedFunctionToolCall.Status, Is.EqualTo(FunctionCallStatus.Completed));
        Assert.That(completedFunctionToolCall.FunctionName, Is.EqualTo(s_GetWeatherAtLocationToolName));
        Assert.That(completedFunctionToolCall.FunctionArguments.ToString(), Is.EqualTo(argumentsBuilder.ToString()));
    }

    [RecordedTest]
    [TestCase(true)]
    [TestCase(false)]
    public async Task CustomToolWorks(bool isStateless)
    {
        const string toolName = "code_exec";

        ResponsesClient client = GetProxiedResponsesClient();

        List<ResponseItem> inputItems = [ResponseItem.CreateUserMessageItem("Use the code_exec tool to print hello world to the console.")];

        CustomTool customTool = new(toolName)
        {
            ToolDescription = "Executes arbitrary Python code.",
            ToolFormat = new CustomToolTextFormat(),
        };

        CreateResponseOptions options = new("gpt-5.6", inputItems)
        {
            Tools = { customTool },
            ToolChoice = ResponseToolChoiceEnum.Required,
            StoredOutputEnabled = !isStateless,
        };

        // First turn.
        ResponseResult response1 = await client.CreateResponseAsync(options);
        Assert.That(response1, Is.Not.Null);
        Assert.That(response1.Id, Is.Not.Null.And.Not.Empty);
        Assert.That(response1.Tools.Count, Is.EqualTo(1));
        Assert.That(response1.Tools[0], Is.InstanceOf<CustomTool>());
        Assert.That(response1.OutputItems, Has.Count.EqualTo(1));
        Assert.That(response1.OutputItems[0], Is.InstanceOf<CustomToolCallItem>());

        CustomTool responseTool = response1.Tools[0] as CustomTool;
        Assert.That(responseTool, Is.Not.Null);
        Assert.That(responseTool.ToolName, Is.EqualTo(customTool.ToolName));
        Assert.That(responseTool.ToolDescription, Is.EqualTo(customTool.ToolDescription));
        Assert.That(responseTool.ToolFormat, Is.TypeOf<CustomToolTextFormat>());

        CustomToolCallItem customToolCall = response1.OutputItems[0] as CustomToolCallItem;
        Assert.That(customToolCall, Is.Not.Null);
        Assert.That(customToolCall.Id, Is.Not.Null.And.Not.Empty);
        Assert.That(customToolCall.Status, Is.EqualTo(CustomToolCallStatus.Completed));
        Assert.That(customToolCall.CallId, Is.Not.Null.And.Not.Empty);
        Assert.That(customToolCall.ToolName, Is.EqualTo(toolName));
        Assert.That(customToolCall.Input, Does.Contain("hello").IgnoreCase);

        ResponseItem customToolOutput = ResponseItem.CreateCustomToolCallOutputItem(customToolCall.CallId, [ResponseContentPart.CreateInputTextPart("hello world")]);

        if (isStateless)
        {
            foreach (ResponseItem outputItem in response1.OutputItems)
            {
                options.InputItems.Add(outputItem);
            }
            Assert.That(options.InputItems.Count, Is.EqualTo(2));
        }
        else
        {
            options.PreviousResponseId = response1.Id;
            options.InputItems.Clear();
            Assert.That(options.InputItems.Count, Is.EqualTo(0));
        }

        options.ToolChoice = ResponseToolChoiceEnum.Auto;
        options.InputItems.Add(customToolOutput);

        // Second turn.
        ResponseResult response2 = await client.CreateResponseAsync(options);
        Assert.That(response2, Is.Not.Null);
        Assert.That(response2.OutputItems, Has.Count.EqualTo(1));
        Assert.That(response2.OutputItems[0], Is.InstanceOf<MessageResponseItem>());
        Assert.That(response2.GetOutputText(), Is.Not.Null.And.Not.Empty);
        Assert.That(response2.GetOutputText(), Does.Contain("hello world").IgnoreCase);
    }

    [RecordedTest]
    [AsyncOnly]
    public async Task AsyncCustomToolAcceptsOutputAfterAnInterveningTurn()
    {
        const string model = "gpt-6-astra";
        const string toolName = "lookup_inventory";
        const string inventoryResult = "inventory-code-7429";
        const string instructions = "Use lookup_inventory when asked to look up inventory. Do not invent its result. "
            + "You can answer an unrelated question while the lookup is pending.";

        ResponsesClient client = GetProxiedResponsesClient();
        CustomTool tool = new(toolName)
        {
            ToolDescription = "Looks up the inventory code for an item. Pass the item name as plain text.",
            IsAsync = true,
        };
        CreateResponseOptions initial = new(model, [ResponseItem.CreateUserMessageItem("Use lookup_inventory to find the inventory code for a blue mug.")])
        {
            Instructions = instructions,
            Tools = { tool },
            ToolChoice = new ResponseCustomToolChoice(toolName),
            StoredOutputEnabled = true,
        };

        ResponseResult first = await client.CreateResponseAsync(initial);
        Assert.That(((CustomTool)first.Tools.Single()).IsAsync, Is.True);
        CustomToolCallItem call = first.OutputItems.OfType<CustomToolCallItem>().Single();
        Assert.That(call.IsAsync, Is.True);
        Assert.That(call.CallId, Is.Not.Null.And.Not.Empty);
        Assert.That(call.ToolName, Is.EqualTo(toolName));

        CreateResponseOptions independent = new(model, [ResponseItem.CreateUserMessageItem("While the lookup is pending, answer this unrelated question: what is 2 + 2? Reply with the digit.")])
        {
            Instructions = instructions,
            PreviousResponseId = first.Id,
            Tools = { tool },
            ToolChoice = ResponseToolChoiceEnum.None,
            StoredOutputEnabled = true,
        };
        ResponseResult interim = await client.CreateResponseAsync(independent);
        Assert.That(interim.GetOutputText(), Does.Contain("4"));

        CustomToolCallOutputItem output = new(call.CallId, [ResponseContentPart.CreateInputTextPart(inventoryResult)]);
        CreateResponseOptions continuation = new(model, [output])
        {
            Instructions = instructions + " When the inventory result arrives, reply with the exact code.",
            PreviousResponseId = interim.Id,
            Tools = { tool },
            ToolChoice = ResponseToolChoiceEnum.None,
        };
        ResponseResult final = await client.CreateResponseAsync(continuation);
        Assert.That(final.GetOutputText(), Does.Contain(inventoryResult));
    }

    [RecordedTest]
    [AsyncOnly]
    public async Task CustomToolStreamingWorks()
    {
        const string toolName = "code_exec";

        ResponsesClient client = GetProxiedResponsesClient();

        List<ResponseItem> inputItems = [ResponseItem.CreateUserMessageItem("Use the code_exec tool to print hello world to the console.")];

        CustomTool customTool = new(toolName)
        {
            ToolDescription = "Executes arbitrary Python code.",
            ToolFormat = new CustomToolTextFormat(),
        };

        CreateResponseOptions options = new("gpt-5.6", inputItems)
        {
            Tools = { customTool },
            ToolChoice = ResponseToolChoiceEnum.Required,
            StreamingEnabled = true,
        };

        StringBuilder inputBuilder = new();
        int inputDeltaCount = 0;
        int inputDoneCount = 0;
        string toolCallItemId = null;
        CustomToolCallItem completedCustomToolCall = null;

        await foreach (StreamingResponseUpdate update in await client.CreateResponseStreamingAsync(options))
        {
            if (update is StreamingResponseCustomToolCallInputDeltaUpdate inputDeltaUpdate)
            {
                Assert.That(inputDeltaUpdate.InputDelta, Is.Not.Null);
                Assert.That(inputDeltaUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                Assert.That(inputDeltaUpdate.OutputIndex, Is.GreaterThanOrEqualTo(0));
                toolCallItemId ??= inputDeltaUpdate.ItemId;
                Assert.That(inputDeltaUpdate.ItemId, Is.EqualTo(toolCallItemId));
                inputBuilder.Append(inputDeltaUpdate.InputDelta);
                inputDeltaCount++;
            }
            else if (update is StreamingResponseCustomToolCallInputDoneUpdate inputDoneUpdate)
            {
                Assert.That(inputDoneUpdate.ItemId, Is.EqualTo(toolCallItemId));
                Assert.That(inputDoneUpdate.OutputIndex, Is.GreaterThanOrEqualTo(0));
                Assert.That(inputDoneUpdate.Input, Is.EqualTo(inputBuilder.ToString()));
                inputDoneCount++;
            }
            else if (update is StreamingResponseOutputItemDoneUpdate outputItemDoneUpdate
                && outputItemDoneUpdate.Item is CustomToolCallItem customToolCall)
            {
                completedCustomToolCall = customToolCall;
            }
        }

        Assert.That(inputDeltaCount, Is.GreaterThan(0));
        Assert.That(inputDoneCount, Is.EqualTo(1));
        Assert.That(completedCustomToolCall, Is.Not.Null);
        Assert.That(completedCustomToolCall.Id, Is.EqualTo(toolCallItemId));
        Assert.That(completedCustomToolCall.Status, Is.EqualTo(CustomToolCallStatus.Completed));
        Assert.That(completedCustomToolCall.ToolName, Is.EqualTo(toolName));
        Assert.That(completedCustomToolCall.Input, Is.EqualTo(inputBuilder.ToString()));
    }

    [RecordedTest]
    public async Task CustomToolWithGrammarWorks()
    {
        const string grammarDefinition = "^[0-9]+ \\+ [0-9]+$";

        ResponsesClient client = GetProxiedResponsesClient();

        List<ResponseItem> inputItems = [ResponseItem.CreateUserMessageItem("Use the math_exp tool to add four plus four.")];

        CustomTool customTool = new("math_exp")
        {
            ToolDescription = "Creates a mathematical addition expression.",
            ToolFormat = new CustomToolGrammarFormat(grammarDefinition, CustomToolGrammarFormatSyntax.Regex),
        };

        CreateResponseOptions options = new("gpt-5.6", inputItems)
        {
            Tools = { customTool },
            ToolChoice = ResponseToolChoiceEnum.Required,
        };

        ResponseResult response = await client.CreateResponseAsync(options);
        Assert.That(response, Is.Not.Null);
        Assert.That(response.Id, Is.Not.Null.And.Not.Empty);
        Assert.That(response.Tools.Count, Is.EqualTo(1));
        Assert.That(response.Tools[0], Is.InstanceOf<CustomTool>());
        Assert.That(response.OutputItems, Has.Count.EqualTo(1));
        Assert.That(response.OutputItems[0], Is.InstanceOf<CustomToolCallItem>());

        CustomTool responseTool = response.Tools[0] as CustomTool;
        Assert.That(responseTool, Is.Not.Null);
        Assert.That(responseTool.ToolFormat, Is.InstanceOf<CustomToolGrammarFormat>());

        CustomToolGrammarFormat responseToolFormat = responseTool.ToolFormat as CustomToolGrammarFormat;
        Assert.That(responseToolFormat, Is.Not.Null);
        Assert.That(responseToolFormat.Syntax, Is.EqualTo(CustomToolGrammarFormatSyntax.Regex));
        Assert.That(responseToolFormat.Definition, Is.EqualTo(grammarDefinition));

        CustomToolCallItem customToolCall = response.OutputItems[0] as CustomToolCallItem;
        Assert.That(customToolCall, Is.Not.Null);
        Assert.That(customToolCall.Status, Is.EqualTo(CustomToolCallStatus.Completed));
        Assert.That(customToolCall.ToolName, Is.EqualTo(customTool.ToolName));
        Assert.That(customToolCall.Input, Does.Match(grammarDefinition)); // e.g.: "4 + 4"
    }


    [RecordedTest]
    public async Task MCPToolWorks()
    {
        string serverLabel = "microsoft-learn";
        Uri serverUri = new Uri("https://learn.microsoft.com/api/mcp");
        string toolName = "microsoft_docs_search";

        McpToolCallApprovalPolicy approvalPolicy = new McpToolCallApprovalPolicy(DefaultMcpToolCallApprovalPolicy.NeverRequireApproval);

        CreateResponseOptions options = new("gpt-5.6", [ResponseItem.CreateUserMessageItem("Search Microsoft Learn documentation for the OpenAI service.")])
        {
            Tools = {
                new McpTool(serverLabel, serverUri)
                {
                    ServerDescription = "A Microsoft Learn MCP server for searching documentation.",
                    ToolCallApprovalPolicy = approvalPolicy
                }
            },
            MaxToolCallCount = 1,
        };

        ResponsesClient client = GetProxiedResponsesClient();

        ResponseResult response = await client.CreateResponseAsync(options);
        Assert.That(response.OutputItems, Has.Count.GreaterThan(0));

        // Check tool list.
        List<McpToolDefinitionListItem> toolDefinitionListItems = response.OutputItems.OfType<McpToolDefinitionListItem>().ToList();
        Assert.That(toolDefinitionListItems, Has.Count.EqualTo(1));

        McpToolDefinitionListItem listItem = toolDefinitionListItems[0];
        Assert.That(listItem.ToolDefinitions, Has.Count.GreaterThan(0));

        McpToolDefinition searchToolDefinition = listItem.ToolDefinitions.Where(toolDefinition => toolDefinition.Name == toolName).FirstOrDefault();
        Assert.That(searchToolDefinition, Is.Not.Null);
        Assert.That(searchToolDefinition!.InputSchema, Is.Not.Null);
        Assert.That(searchToolDefinition!.Annotations, Is.Not.Null);

        // Check tool call.
        List<McpToolCallItem> toolCallItems = response.OutputItems.OfType<McpToolCallItem>().ToList();
        Assert.That(toolCallItems, Has.Count.EqualTo(1));

        McpToolCallItem toolCallItem = toolCallItems.FirstOrDefault(item => item.ToolName == toolName);
        Assert.That(toolCallItem, Is.Not.Null);
        Assert.That(toolCallItem!.ServerLabel, Is.EqualTo(serverLabel));
        Assert.That(toolCallItem!.ToolName, Is.EqualTo(toolName));
        Assert.That(toolCallItem!.ToolArguments, Is.Not.Null);
        Assert.That(toolCallItem!.ToolOutput, Is.Not.Null.Or.Empty);
        Assert.That(toolCallItem!.Error, Is.Null);

        // Check assistant message.
        MessageResponseItem assistantMessageItem = response.OutputItems.Last() as MessageResponseItem;
        Assert.That(assistantMessageItem, Is.Not.Null);
    }

    [RecordedTest]
    [AsyncOnly]
    public async Task MCPToolStreamingWorks()
    {
        string serverLabel = "microsoft-learn";
        Uri serverUri = new Uri("https://learn.microsoft.com/api/mcp");

        McpToolCallApprovalPolicy approvalPolicy = new McpToolCallApprovalPolicy(DefaultMcpToolCallApprovalPolicy.NeverRequireApproval);

        CreateResponseOptions options = new("gpt-5.6", [ResponseItem.CreateUserMessageItem("Search Microsoft Learn documentation for the OpenAI service.")])
        {
            Tools = {
                new McpTool(serverLabel, serverUri)
                {
                    ServerDescription = "A Microsoft Learn MCP server for searching documentation.",
                    ToolCallApprovalPolicy = approvalPolicy
                }
            },
            MaxToolCallCount = 1,
            StreamingEnabled = true,
        };

        ResponsesClient client = GetProxiedResponsesClient();

        AsyncStreamingResult<StreamingResponseUpdate> responseUpdates = await client.CreateResponseStreamingAsync(options);

        int mcpCallArgumentsDeltaUpdateCount = 0;
        int mcpCallArgumentsDoneUpdateCount = 0;
        int mcpCallCompletedUpdateCount = 0;
        int mcpCallFailedUpdateCount = 0;
        int mcpCallInProgressUpdateCount = 0;
        int mcpListToolsCompletedUpdateCount = 0;
        int mcpListToolsFailedUpdateCount = 0;
        int mcpListToolsInProgressUpdateCount = 0;

        StringBuilder argumentsBuilder = new StringBuilder();

        await foreach (StreamingResponseUpdate update in responseUpdates)
        {
            if (update is StreamingResponseMcpCallArgumentsDeltaUpdate mcpCallArgumentsDeltaUpdate)
            {
                mcpCallArgumentsDeltaUpdateCount++;

                BinaryData delta = mcpCallArgumentsDeltaUpdate.Delta;
                Assert.That(delta, Is.Not.Null);

                if (!delta.ToMemory().IsEmpty)
                {
                    argumentsBuilder.AppendLine(mcpCallArgumentsDeltaUpdate.Delta.ToString());
                }
            }

            if (update is StreamingResponseMcpCallArgumentsDoneUpdate mcpCallArgumentsDoneUpdate)
            {
                mcpCallArgumentsDoneUpdateCount++;

                BinaryData toolArguments = mcpCallArgumentsDoneUpdate.ToolArguments;
                Assert.That(toolArguments, Is.Not.Null);
                Assert.That(toolArguments.ToString(), Is.EqualTo(argumentsBuilder.ToString().ReplaceLineEndings(string.Empty)));

                argumentsBuilder.Clear();
            }

            if (update is StreamingResponseMcpCallCompletedUpdate mcpCallCompletedUpdate)
            {
                mcpCallCompletedUpdateCount++;
            }

            if (update is StreamingResponseMcpCallFailedUpdate mcpCallFailedUpdate)
            {
                mcpCallFailedUpdateCount++;
            }

            if (update is StreamingResponseMcpCallInProgressUpdate mcpCallInProgressUpdate)
            {
                mcpCallInProgressUpdateCount++;
            }

            if (update is StreamingResponseMcpListToolsCompletedUpdate mcpListToolsCompletedUpdate)
            {
                mcpListToolsCompletedUpdateCount++;
            }

            if (update is StreamingResponseMcpListToolsFailedUpdate mcpListToolsFailedUpdate)
            {
                mcpListToolsFailedUpdateCount++;
            }

            if (update is StreamingResponseMcpListToolsInProgressUpdate mcpListToolsInProgressUpdate)
            {
                mcpListToolsInProgressUpdateCount++;
            }
        }

        Assert.That(mcpListToolsFailedUpdateCount, Is.EqualTo(0));
        Assert.That(mcpListToolsInProgressUpdateCount, Is.GreaterThan(0));
        Assert.That(mcpListToolsCompletedUpdateCount, Is.EqualTo(mcpListToolsInProgressUpdateCount));

        Assert.That(mcpCallFailedUpdateCount, Is.EqualTo(0));
        Assert.That(mcpCallInProgressUpdateCount, Is.GreaterThan(0));
        Assert.That(mcpCallCompletedUpdateCount, Is.EqualTo(mcpCallInProgressUpdateCount));

        Assert.That(mcpCallArgumentsDoneUpdateCount, Is.GreaterThan(0));
        Assert.That(mcpCallArgumentsDeltaUpdateCount, Is.GreaterThanOrEqualTo(mcpCallArgumentsDoneUpdateCount));
    }

    [RecordedTest]
    [TestCase(true)]
    [TestCase(false)]
    public async Task MCPToolNeverRequiresApproval(bool useGlobalPolicy)
    {
        string serverLabel = "microsoft-learn";
        Uri serverUri = new Uri("https://learn.microsoft.com/api/mcp");
        string toolName = "microsoft_docs_search";

        McpToolCallApprovalPolicy approvalPolicy = useGlobalPolicy
            ? new McpToolCallApprovalPolicy(DefaultMcpToolCallApprovalPolicy.NeverRequireApproval)
            : new McpToolCallApprovalPolicy(
                new CustomMcpToolCallApprovalPolicy()
                {
                    ToolsNeverRequiringApproval = new McpToolFilter()
                    {
                        ToolNames = { toolName }
                    }
                });

        CreateResponseOptions options = new("gpt-5.6", [ResponseItem.CreateUserMessageItem("Search Microsoft Learn documentation for the OpenAI service.")])
        {
            Tools = {
                new McpTool(serverLabel, serverUri)
                {
                    ServerDescription = "A Microsoft Learn MCP server for searching documentation.",
                    ToolCallApprovalPolicy = approvalPolicy
                }
            },
            MaxToolCallCount = 1,
        };

        ResponsesClient client = GetProxiedResponsesClient();

        ResponseResult response = await client.CreateResponseAsync(options);
        Assert.That(response.OutputItems, Has.Count.GreaterThan(0));
        Assert.That(response.OutputItems.OfType<McpToolDefinitionListItem>().ToList(), Has.Count.EqualTo(1));

        // Confirm there are no approval requests and that the tool was called.
        Assert.That(response.OutputItems.OfType<McpToolCallApprovalRequestItem>().ToList(), Has.Count.EqualTo(0));
        Assert.That(response.OutputItems.OfType<McpToolCallItem>().ToList(), Has.Count.EqualTo(1));

        McpToolCallItem toolCallItem = response.OutputItems
            .OfType<McpToolCallItem>()
            .FirstOrDefault(item => item.ToolName == toolName);
        Assert.That(toolCallItem, Is.Not.Null);
        Assert.That(toolCallItem!.ServerLabel, Is.EqualTo(serverLabel));
    }

    [RecordedTest]
    [TestCase(true)]
    [TestCase(false)]
    public async Task MCPToolAlwaysRequiresApproval(bool useGlobalPolicy)
    {
        string serverLabel = "microsoft-learn";
        Uri serverUri = new Uri("https://learn.microsoft.com/api/mcp");
        string toolName = "microsoft_docs_search";

        McpToolCallApprovalPolicy approvalPolicy = useGlobalPolicy
            ? new McpToolCallApprovalPolicy(DefaultMcpToolCallApprovalPolicy.AlwaysRequireApproval)
            : new McpToolCallApprovalPolicy(
                new CustomMcpToolCallApprovalPolicy()
                {
                    ToolsAlwaysRequiringApproval = new McpToolFilter()
                    {
                        ToolNames = { toolName }
                    }
                });

        CreateResponseOptions options = new("gpt-5.6", [ResponseItem.CreateUserMessageItem("Search Microsoft Learn documentation for the OpenAI service.")])
        {
            Tools = {
                new McpTool(serverLabel, serverUri)
                {
                    ServerDescription = "A Microsoft Learn MCP server for searching documentation.",
                    ToolCallApprovalPolicy = approvalPolicy
                }
            },
            MaxToolCallCount = 1,
        };

        ResponsesClient client = GetProxiedResponsesClient();

        ResponseResult response1 = await client.CreateResponseAsync(options);
        Assert.That(response1.OutputItems, Has.Count.GreaterThan(0));
        Assert.That(response1.OutputItems.OfType<McpToolDefinitionListItem>().ToList(), Has.Count.EqualTo(1));
        Assert.That(response1.OutputItems.OfType<McpToolCallItem>().ToList(), Has.Count.EqualTo(0));

        // Check that it stopped at the approval request.
        McpToolCallApprovalRequestItem approvalRequestItem = response1.OutputItems.Last() as McpToolCallApprovalRequestItem;
        Assert.That(approvalRequestItem, Is.Not.Null);

        // Prepare the response.
        McpToolCallApprovalResponseItem approvalResponseItem = new(approvalRequestItem!.Id, true);
        options.PreviousResponseId = response1.Id;
        options.InputItems.Clear();
        options.InputItems.Add(approvalResponseItem);

        ResponseResult response2 = await client.CreateResponseAsync(options);
        Assert.That(response2.OutputItems, Has.Count.GreaterThan(0));
        Assert.That(response2.OutputItems.OfType<McpToolCallItem>().ToList(), Has.Count.EqualTo(1));

        McpToolCallItem toolCallItem = response2.OutputItems
            .OfType<McpToolCallItem>()
            .FirstOrDefault(item => item.ToolName == toolName);
        Assert.That(toolCallItem, Is.Not.Null);
        Assert.That(toolCallItem!.ServerLabel, Is.EqualTo(serverLabel));
    }

    [RecordedTest]
    public async Task MCPToolWithAllowedTools()
    {
        string serverLabel = "microsoft-learn";
        Uri serverUri = new Uri("https://learn.microsoft.com/api/mcp");
        string toolName = "microsoft_docs_search";

        McpToolCallApprovalPolicy approvalPolicy = new McpToolCallApprovalPolicy(DefaultMcpToolCallApprovalPolicy.NeverRequireApproval);

        CreateResponseOptions options = new("gpt-5.6", [ResponseItem.CreateUserMessageItem("Search Microsoft Learn documentation for the OpenAI service.")])
        {
            Tools = {
                new McpTool(serverLabel, serverUri)
                {
                    ServerDescription = "A Microsoft Learn MCP server for searching documentation.",
                    ToolCallApprovalPolicy = approvalPolicy,
                    AllowedTools = new McpToolFilter()
                    {
                        ToolNames = { toolName }
                    }
                }
            },
            MaxToolCallCount = 1,
        };

        ResponsesClient client = GetProxiedResponsesClient();

        ResponseResult response = await client.CreateResponseAsync(options);
        Assert.That(response.OutputItems, Has.Count.GreaterThan(0));
        Assert.That(response.OutputItems.OfType<McpToolDefinitionListItem>().ToList(), Has.Count.EqualTo(1));
        Assert.That(response.OutputItems.OfType<McpToolCallApprovalRequestItem>().ToList(), Has.Count.EqualTo(0));

        List<McpToolCallItem> toolCallItems = response.OutputItems.OfType<McpToolCallItem>().ToList();
        Assert.That(toolCallItems, Has.Count.EqualTo(1));

        McpToolCallItem toolCallItem = toolCallItems.FirstOrDefault(item => item.ToolName == toolName);
        Assert.That(toolCallItem, Is.Not.Null);
        Assert.That(toolCallItem!.ServerLabel, Is.EqualTo(serverLabel));
        Assert.That(toolCallItem!.ToolName, Is.EqualTo(toolName));
        Assert.That(toolCallItem!.ToolArguments, Is.Not.Null);
        Assert.That(toolCallItem!.ToolOutput, Is.Not.Null.Or.Empty);
        Assert.That(toolCallItem!.Error, Is.Null);
    }

    [RecordedTest]
    public async Task MCPToolWithDisallowedTools()
    {
        string serverLabel = "microsoft-learn";
        Uri serverUri = new Uri("https://learn.microsoft.com/api/mcp");

        McpToolCallApprovalPolicy approvalPolicy = new McpToolCallApprovalPolicy(DefaultMcpToolCallApprovalPolicy.NeverRequireApproval);

        CreateResponseOptions options = new("gpt-5.6", [ResponseItem.CreateUserMessageItem("Search Microsoft Learn documentation for the OpenAI service.")])
        {
            Tools = {
                new McpTool(serverLabel, serverUri)
                {
                    ServerDescription = "A Microsoft Learn MCP server for searching documentation.",
                    ToolCallApprovalPolicy = approvalPolicy,
                    AllowedTools = new McpToolFilter()
                    {
                        ToolNames = { "not_microsoft_docs_search" } // This is not a real tool. We use this to implicitly disallow everything else.
                    }
                }
            },
            MaxToolCallCount = 1,
        };

        ResponsesClient client = GetProxiedResponsesClient();

        ResponseResult response = await client.CreateResponseAsync(options);
        Assert.That(response.OutputItems, Has.Count.GreaterThan(0));
        Assert.That(response.OutputItems.OfType<McpToolDefinitionListItem>().ToList(), Has.Count.EqualTo(1));
        Assert.That(response.OutputItems.OfType<McpToolCallApprovalRequestItem>().ToList(), Has.Count.EqualTo(0));
        Assert.That(response.OutputItems.OfType<McpToolCallItem>().ToList(), Has.Count.EqualTo(0));
    }

    [RecordedTest]
    public async Task FileSearch()
    {
        OpenAIFileClient fileClient = GetProxiedOpenAIClient<OpenAIFileClient>();
        OpenAIFile testFile = await fileClient.UploadFileAsync(
            BinaryData.FromString("""
                    Travis's favorite food is pizza.
                    """),
            "test_favorite_foods.txt",
            FileUploadPurpose.UserData);
        Validate(testFile);

        VectorStoreClient vscClient = GetProxiedOpenAIClient<VectorStoreClient>();
        VectorStore vectorStore = await vscClient.CreateVectorStoreAsync(
            new VectorStoreCreationOptions()
            {
                FileIds = { testFile.Id },
            });
        Validate(vectorStore);

        if (Mode != RecordedTestMode.Playback)
        {
            await Task.Delay(TimeSpan.FromSeconds(5));
        }

        ResponsesClient client = GetProxiedResponsesClient();

        ResponseResult response = await client.CreateResponseAsync(
            new CreateResponseOptions(TestModel.Responses, [ResponseItem.CreateUserMessageItem("Using the file search tool, what's Travis's favorite food?")])
            {
                Tools =
                {
                    ResponseTool.CreateFileSearchTool(vectorStoreIds: [vectorStore.Id]),
                }
            });
        Assert.That(response.OutputItems?.Count, Is.EqualTo(2));
        FileSearchCallResponseItem fileSearchCall = response.OutputItems[0] as FileSearchCallResponseItem;
        Assert.That(fileSearchCall, Is.Not.Null);
        Assert.That(fileSearchCall?.Status, Is.EqualTo(FileSearchCallStatus.Completed));
        Assert.That(fileSearchCall?.Queries, Has.Count.GreaterThan(0));
        MessageResponseItem message = response.OutputItems[1] as MessageResponseItem;
        Assert.That(message, Is.Not.Null);
        ResponseContentPart messageContentPart = message.Content?.FirstOrDefault();
        Assert.That(messageContentPart, Is.Not.Null);
        Assert.That(messageContentPart.Text, Does.Contain("pizza"));
        Assert.That(messageContentPart.OutputTextAnnotations, Is.Not.Null.And.Not.Empty);
        FileCitationMessageAnnotation annotation = messageContentPart.OutputTextAnnotations[0] as FileCitationMessageAnnotation;
        Assert.That(annotation.FileId, Is.EqualTo(testFile.Id));
        Assert.That(annotation.Filename, Is.EqualTo(testFile.Filename));
        Assert.That(annotation.Index, Is.GreaterThan(0));

        await foreach (ResponseItem inputItem in client.GetResponseInputItemsAsync(new ResponseItemCollectionOptions(response.Id)))
        {
            Console.WriteLine(ModelReaderWriter.Write(inputItem).ToString());
        }
    }

    [RecordedTest]
    [AsyncOnly]
    public async Task FileSearchCallStreaming()
    {
        OpenAIFileClient fileClient = GetProxiedOpenAIClient<OpenAIFileClient>();
        OpenAIFile testFile = await fileClient.UploadFileAsync(
            BinaryData.FromString("""
                    Travis's favorite food is pizza.
                    """),
            "test_favorite_foods.txt",
            FileUploadPurpose.UserData);
        Validate(testFile);

        VectorStoreClient vscClient = GetProxiedOpenAIClient<VectorStoreClient>();
        VectorStore vectorStore = await vscClient.CreateVectorStoreAsync(
            new VectorStoreCreationOptions()
            {
                FileIds = { testFile.Id },
            });
        Validate(vectorStore);

        if (Mode != RecordedTestMode.Playback)
        {
            await Task.Delay(TimeSpan.FromSeconds(5));
        }

        ResponsesClient client = GetProxiedResponsesClient();

        CreateResponseOptions responseOptions = new(TestModel.Responses, [ResponseItem.CreateUserMessageItem("Using the file search tool, what's Travis's favorite food?")])
        {
            Tools =
            {
                ResponseTool.CreateFileSearchTool(vectorStoreIds: [vectorStore.Id]),
            },
            StreamingEnabled = true,
        };

        string fileSearchItemId = null;
        int inProgressCount = 0;
        int searchingCount = 0;
        int completedCount = 0;
        bool gotFinishedFileSearchItem = false;
        int annotationAddedCount = 0;
        string messageItemId = null;
        FileCitationMessageAnnotation fileCitationAnnotation = null;

        await foreach (StreamingResponseUpdate update
            in await client.CreateResponseStreamingAsync(responseOptions))
        {
            if (update is StreamingResponseFileSearchCallInProgressUpdate fileSearchCallInProgressUpdate)
            {
                Assert.That(fileSearchCallInProgressUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                fileSearchItemId ??= fileSearchCallInProgressUpdate.ItemId;
                Assert.That(fileSearchItemId, Is.EqualTo(fileSearchCallInProgressUpdate.ItemId));
                Assert.That(fileSearchCallInProgressUpdate.OutputIndex, Is.EqualTo(0));
                inProgressCount++;
            }
            else if (update is StreamingResponseFileSearchCallSearchingUpdate fileSearchCallSearchingUpdate)
            {
                Assert.That(fileSearchCallSearchingUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                fileSearchItemId ??= fileSearchCallSearchingUpdate.ItemId;
                Assert.That(fileSearchItemId, Is.EqualTo(fileSearchCallSearchingUpdate.ItemId));
                Assert.That(fileSearchCallSearchingUpdate.OutputIndex, Is.EqualTo(0));
                searchingCount++;
            }
            else if (update is StreamingResponseFileSearchCallCompletedUpdate fileSearchCallCompletedUpdate)
            {
                Assert.That(fileSearchCallCompletedUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                fileSearchItemId ??= fileSearchCallCompletedUpdate.ItemId;
                Assert.That(fileSearchItemId, Is.EqualTo(fileSearchCallCompletedUpdate.ItemId));
                Assert.That(fileSearchCallCompletedUpdate.OutputIndex, Is.EqualTo(0));
                completedCount++;
            }
            else if (update is StreamingResponseOutputTextAnnotationAddedUpdate outputTextAnnotationAddedUpdate)
            {
                Assert.That(outputTextAnnotationAddedUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                Assert.That(outputTextAnnotationAddedUpdate.OutputIndex, Is.EqualTo(1));
                Assert.That(outputTextAnnotationAddedUpdate.ContentIndex, Is.EqualTo(0));
                Assert.That(outputTextAnnotationAddedUpdate.AnnotationIndex, Is.EqualTo(0));
                Assert.That(outputTextAnnotationAddedUpdate.Annotation, Is.InstanceOf<FileCitationMessageAnnotation>());

                messageItemId ??= outputTextAnnotationAddedUpdate.ItemId;
                Assert.That(outputTextAnnotationAddedUpdate.ItemId, Is.EqualTo(messageItemId));

                fileCitationAnnotation = (FileCitationMessageAnnotation)outputTextAnnotationAddedUpdate.Annotation;
                Assert.That(fileCitationAnnotation.FileId, Is.EqualTo(testFile.Id));
                Assert.That(fileCitationAnnotation.Filename, Is.EqualTo(testFile.Filename));
                Assert.That(fileCitationAnnotation.Index, Is.GreaterThan(0));
                annotationAddedCount++;
            }
            else if (update is StreamingResponseOutputItemDoneUpdate outputItemDoneUpdate)
            {
                if (outputItemDoneUpdate.Item is FileSearchCallResponseItem fileSearchCallItem)
                {
                    Assert.That(fileSearchCallItem.Status, Is.EqualTo(FileSearchCallStatus.Completed));
                    Assert.That(fileSearchCallItem.Id, Is.EqualTo(fileSearchItemId));
                    gotFinishedFileSearchItem = true;
                }
            }
        }

        Assert.That(gotFinishedFileSearchItem, Is.True);
        Assert.That(inProgressCount, Is.EqualTo(1));
        Assert.That(searchingCount, Is.EqualTo(1));
        Assert.That(completedCount, Is.EqualTo(1));
        Assert.That(fileSearchItemId, Is.Not.Null.And.Not.Empty);
        Assert.That(annotationAddedCount, Is.GreaterThan(0));
        Assert.That(messageItemId, Is.Not.Null.And.Not.Empty);
        Assert.That(fileCitationAnnotation, Is.Not.Null);
    }

    [RecordedTest]
    public async Task CodeInterpreterToolWithoutFileIds()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        ResponseTool codeInterpreterTool = ResponseTool.CreateCodeInterpreterTool(new CodeInterpreterToolContainer(CodeInterpreterToolContainerConfiguration.CreateAutomaticContainerConfiguration()));
        CreateResponseOptions responseOptions = new(TestModel.Responses, [ResponseItem.CreateUserMessageItem("Calculate the factorial of 5 using Python code.")])
        {
            Tools = { codeInterpreterTool },
        };

        ResponseResult response = await client.CreateResponseAsync(
            responseOptions);

        Assert.That(response, Is.Not.Null);
        Assert.That(response.OutputItems, Has.Count.EqualTo(2));
        Assert.That(response.OutputItems[0], Is.InstanceOf<CodeInterpreterCallResponseItem>());
        Assert.That(response.OutputItems[1], Is.InstanceOf<MessageResponseItem>());

        MessageResponseItem message = (MessageResponseItem)response.OutputItems[1];
        Assert.That(message.Content, Has.Count.GreaterThan(0));
        Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));
        Assert.That(message.Content[0].Text, Is.Not.Null.And.Not.Empty);

        // Basic validation that the response was created successfully
        Assert.That(response.Id, Is.Not.Null.And.Not.Empty);

        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<CodeInterpreterTool>());
    }

    [RecordedTest]
    public async Task CodeInterpreterToolWithEmptyFileIds()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        ResponseTool codeInterpreterTool = ResponseTool.CreateCodeInterpreterTool(new(new AutomaticCodeInterpreterToolContainerConfiguration()));
        CreateResponseOptions responseOptions = new(TestModel.Responses, [ResponseItem.CreateUserMessageItem("Generate a simple chart using matplotlib. Ensure you emit debug logging and include any resulting log file output.")])
        {
            Tools = { codeInterpreterTool },
        };

        ResponseResult response = await client.CreateResponseAsync(
            responseOptions);

        Assert.That(response, Is.Not.Null);
        Assert.That(response, Is.Not.Null);
        Assert.That(response.OutputItems, Has.Count.EqualTo(2));
        Assert.That(response.OutputItems[0], Is.InstanceOf<CodeInterpreterCallResponseItem>());
        Assert.That(response.OutputItems[1], Is.InstanceOf<MessageResponseItem>());

        MessageResponseItem message = (MessageResponseItem)response.OutputItems[1];
        Assert.That(message.Content, Has.Count.GreaterThan(0));
        Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));
        Assert.That(message.Content[0].Text, Is.Not.Null.And.Not.Empty);

        // Basic validation that the response was created successfully
        Assert.That(response.Id, Is.Not.Null.And.Not.Empty);

        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<CodeInterpreterTool>());
    }

    [RecordedTest]
    public async Task CodeInterpreterToolWithContainerIdFromContainerApi()
    {
        ContainerClient containerClient = GetProxiedOpenAIClient<ContainerClient>();
        ResponsesClient client = GetProxiedResponsesClient();

        // Create a container first using the Containers API
        ContainerCreationOptions containerBody = new("test-container-for-code-interpreter");
        var containerResult = await containerClient.CreateContainerAsync(containerBody);
        Assert.That(containerResult.Value, Is.Not.Null);
        Assert.That(containerResult.Value.Id, Is.Not.Null.And.Not.Empty);

        string containerId = containerResult.Value.Id;

        try
        {
            // Create CodeInterpreter tool with the container ID
            ResponseTool codeInterpreterTool = ResponseTool.CreateCodeInterpreterTool(new(containerId));
            CreateResponseOptions responseOptions = new(TestModel.Responses, [ResponseItem.CreateUserMessageItem("Calculate the factorial of 5 using Python code.")])
            {
                Tools = { codeInterpreterTool },
            };

            ResponseResult response = await client.CreateResponseAsync(
                responseOptions);

            Assert.That(response, Is.Not.Null);
            Assert.That(response.OutputItems, Has.Count.EqualTo(2));
            Assert.That(response.OutputItems[0], Is.InstanceOf<CodeInterpreterCallResponseItem>());
            Assert.That(response.OutputItems[1], Is.InstanceOf<MessageResponseItem>());

            MessageResponseItem message = (MessageResponseItem)response.OutputItems[1];
            Assert.That(message.Content, Has.Count.GreaterThan(0));
            Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));
            Assert.That(message.Content[0].Text, Is.Not.Null.And.Not.Empty);

            // Basic validation that the response was created successfully
            Assert.That(response.Id, Is.Not.Null.And.Not.Empty);

            Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<CodeInterpreterTool>());
        }
        finally
        {
            // Clean up the container
            try
            {
                await containerClient.DeleteContainerAsync(containerId);
            }
            catch
            {
                // Best effort cleanup - don't fail test if cleanup fails
            }
        }
    }

    [RecordedTest]
    public async Task CodeInterpreterToolWithUploadedFileIds()
    {
        OpenAIFileClient fileClient = GetProxiedOpenAIClient<OpenAIFileClient>();
        ResponsesClient client = GetProxiedResponsesClient();

        // Create some test files to upload
        string csvContent = "name,age,city\nAlice,30,New York\nBob,25,Los Angeles\nCharlie,35,Chicago";
        string pythonContent = "# This is a simple Python file\ndef hello():\n    print('Hello from uploaded file!')\n\nif __name__ == '__main__':\n    hello()";

        List<string> fileIds = new();

        try
        {
            // Upload CSV file
            using Stream csvStream = BinaryData.FromString(csvContent).ToStream();
            OpenAIFile csvFile = await fileClient.UploadFileAsync(csvStream, "test_data.csv", FileUploadPurpose.Assistants);
            Validate(csvFile);
            fileIds.Add(csvFile.Id);

            // Upload Python file
            using Stream pythonStream = BinaryData.FromString(pythonContent).ToStream();
            OpenAIFile pythonFile = await fileClient.UploadFileAsync(pythonStream, "test_script.py", FileUploadPurpose.Assistants);
            Validate(pythonFile);
            fileIds.Add(pythonFile.Id);

            // Create CodeInterpreter tool with uploaded file IDs
            ResponseTool codeInterpreterTool = ResponseTool.CreateCodeInterpreterTool(new(CodeInterpreterToolContainerConfiguration.CreateAutomaticContainerConfiguration(fileIds)));
            CreateResponseOptions responseOptions = new(TestModel.Responses, [ResponseItem.CreateUserMessageItem("Analyze the CSV data in the uploaded file and create a simple visualization. Also run the Python script that was uploaded.")])
            {
                Tools = { codeInterpreterTool },
            };

            ResponseResult response = await client.CreateResponseAsync(
                responseOptions);

            Assert.That(response, Is.Not.Null);
            Assert.That(response.OutputItems, Is.Not.Null.And.Not.Empty);

            // Basic validation that the response was created successfully
            Assert.That(response.Id, Is.Not.Null.And.Not.Empty);
            Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<CodeInterpreterTool>());
        }
        catch
        {
            // If the test fails, still try to clean up the files immediately
            // (They'll also be cleaned up in OneTimeTearDown, but this is more immediate)
            foreach (string fileId in fileIds)
            {
                try
                {
                    await fileClient.DeleteFileAsync(fileId);
                }
                catch
                {
                    // Best effort cleanup
                }
            }
            throw;
        }
    }

    [RecordedTest]
    [AsyncOnly]
    public async Task CodeInterpreterToolStreaming()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        ResponseTool codeInterpreterTool = ResponseTool.CreateCodeInterpreterTool(new CodeInterpreterToolContainer(new AutomaticCodeInterpreterToolContainerConfiguration()));
        CreateResponseOptions responseOptions = new(TestModel.Responses, [ResponseItem.CreateUserMessageItem("Calculate the factorial of 5 using Python code and show me the code step by step.")])
        {
            Tools = { codeInterpreterTool },
            StreamingEnabled = true,
        };

        int inProgressCount = 0;
        int interpretingCount = 0;
        int codeDeltaCount = 0;
        int codeDoneCount = 0;
        int completedCount = 0;
        bool gotFinishedCodeInterpreterItem = false;
        StringBuilder codeBuilder = new StringBuilder();

        await foreach (StreamingResponseUpdate update
            in await client.CreateResponseStreamingAsync(responseOptions))
        {
            ValidateCodeInterpreterEvent(ref inProgressCount, ref interpretingCount, ref codeDeltaCount, ref codeDoneCount, ref completedCount, ref gotFinishedCodeInterpreterItem, codeBuilder, update);
        }

        Assert.That(gotFinishedCodeInterpreterItem, Is.True);
        Assert.That(inProgressCount, Is.GreaterThan(0));
        Assert.That(interpretingCount, Is.GreaterThan(0));
        Assert.That(codeDeltaCount, Is.GreaterThan(0)); // We should get at least some delta events
        Assert.That(codeDoneCount, Is.EqualTo(1)); // Should be exactly one "done" event
        Assert.That(completedCount, Is.GreaterThan(0));
    }

    [RecordedTest]
    [AsyncOnly]
    public async Task CodeInterpreterToolStreamingWithFiles()
    {
        OpenAIFileClient fileClient = GetProxiedOpenAIClient<OpenAIFileClient>();
        ResponsesClient client = GetProxiedResponsesClient();

        // Create test CSV data
        string csvContent = "x,y\n1,2\n2,4\n3,6\n4,8\n5,10";
        List<string> fileIds = new();

        try
        {
            // Upload CSV file
            using Stream csvStream = BinaryData.FromString(csvContent).ToStream();
            OpenAIFile csvFile = await fileClient.UploadFileAsync(csvStream, "test_data.csv", FileUploadPurpose.Assistants);
            Validate(csvFile);
            fileIds.Add(csvFile.Id);

            // Create CodeInterpreter tool with uploaded file IDs
            ResponseTool codeInterpreterTool = ResponseTool.CreateCodeInterpreterTool(new CodeInterpreterToolContainer(CodeInterpreterToolContainerConfiguration.CreateAutomaticContainerConfiguration(fileIds)));
            CreateResponseOptions responseOptions = new(TestModel.Responses, [ResponseItem.CreateUserMessageItem("Load the CSV file and create a simple plot visualization showing the relationship between x and y values.")])
            {
                Tools = { codeInterpreterTool },
                StreamingEnabled = true,
            };

            int inProgressCount = 0;
            int interpretingCount = 0;
            int codeDeltaCount = 0;
            int codeDoneCount = 0;
            int completedCount = 0;
            bool gotFinishedCodeInterpreterItem = false;
            StringBuilder codeBuilder = new StringBuilder();

            await foreach (StreamingResponseUpdate update
                in await client.CreateResponseStreamingAsync(responseOptions))
            {
                ValidateCodeInterpreterEvent(ref inProgressCount, ref interpretingCount, ref codeDeltaCount, ref codeDoneCount, ref completedCount, ref gotFinishedCodeInterpreterItem, codeBuilder, update);
            }

            Assert.That(gotFinishedCodeInterpreterItem, Is.True);
            Assert.That(inProgressCount, Is.GreaterThan(0));
            Assert.That(interpretingCount, Is.GreaterThan(0));
            Assert.That(codeDeltaCount, Is.GreaterThan(0));
            Assert.That(codeDoneCount, Is.GreaterThanOrEqualTo(1)); // Should be at least one "done" event
            Assert.That(completedCount, Is.GreaterThan(0));
        }
        catch
        {
            // If the test fails, still try to clean up the files immediately
            foreach (string fileId in fileIds)
            {
                try
                {
                    await fileClient.DeleteFileAsync(fileId);
                }
                catch
                {
                    // Best effort cleanup
                }
            }
            throw;
        }
    }

    [RecordedTest]
    public async Task ComputerToolWithScreenshotRoundTrip()
    {
        ResponsesClient client = GetProxiedResponsesClient();
        ResponseTool computerTool = ResponseTool.CreateComputerTool(ComputerToolEnvironment.Windows, 1024, 768);
        CreateResponseOptions responseOptions = new(
            "computer-use-preview-2025-03-11",
            [
                ResponseItem.CreateDeveloperMessageItem("Call tools when the user asks to perform computer-related tasks like clicking interface elements."),
                ResponseItem.CreateUserMessageItem("Click on the Save button.")
            ])
        {
            Tools = { computerTool },
            TruncationMode = ResponseTruncationMode.Auto,
        };
        ResponseResult response = await client.CreateResponseAsync(responseOptions);

        while (true)
        {
            Assert.That(response.OutputItems.Count, Is.GreaterThan(0));
            ResponseItem outputItem = response.OutputItems?.LastOrDefault();
            if (outputItem is ComputerCallResponseItem computerCall)
            {
                if (computerCall.Action.Kind == ComputerCallActionKind.Screenshot)
                {
                    string screenshotPath = Path.Join("Assets", "images_screenshot_with_save_1024_768.png");
                    BinaryData screenshotBytes = BinaryData.FromBytes(File.ReadAllBytes(screenshotPath));
                    ResponseItem screenshotReply = ResponseItem.CreateComputerCallOutputItem(
                        computerCall.CallId,
                        ComputerCallOutput.CreateComputerScreenshotOutput(screenshotBytes, "image/png"));

                    responseOptions.PreviousResponseId = response.Id;
                    responseOptions.InputItems.Clear();
                    responseOptions.InputItems.Add(screenshotReply);
                    response = await client.CreateResponseAsync(responseOptions);
                }
                else if (computerCall.Action.Kind == ComputerCallActionKind.Click)
                {
                    Console.WriteLine($"Instruction from model: click");
                    break;
                }
            }
            else if (outputItem is MessageResponseItem message
                && message.Content?.FirstOrDefault()?.Text?.ToLower() is string assistantText
                && (
                    assistantText.Contains("should i")
                    || assistantText.Contains("shall i")
                    || assistantText.Contains("can you confirm")
                    || assistantText.Contains("could you confirm")
                    || assistantText.Contains("please confirm")))
            {
                responseOptions.PreviousResponseId = response.Id;
                responseOptions.InputItems.Clear();
                responseOptions.InputItems.Add(
                    ResponseItem.CreateAssistantMessageItem("Yes, proceed."));
                response = await client.CreateResponseAsync(responseOptions);
            }
            else
            {
                break;
            }
        }
    }

    [RecordedTest]
    public async Task ImageGenToolWorks()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        CreateResponseOptions options = new(
            TestModel.Responses,
            [ResponseItem.CreateUserMessageItem("Generate an image of gray tabby cat hugging an otter with an orange scarf")])
        {
            Tools =
            {
                ResponseTool.CreateImageGenerationTool(
                    model: "gpt-image-2.6-flare",
                    quality: ImageGenerationToolQuality.High,
                    size: ImageGenerationToolSize.W1024xH1024,
                    outputFileFormat: ImageGenerationToolOutputFileFormat.Png,
                    moderationLevel: ImageGenerationToolModerationLevel.Auto,
                    background: ImageGenerationToolBackground.Transparent)
            }
        };

        ResponseResult response = await client.CreateResponseAsync(options);

        Assert.That(response.OutputItems, Has.Count.EqualTo(2));
        Assert.That(response.OutputItems[0], Is.InstanceOf<ImageGenerationCallResponseItem>());
        Assert.That(response.OutputItems[1], Is.InstanceOf<MessageResponseItem>());

        MessageResponseItem message = (MessageResponseItem)response.OutputItems[1];
        Assert.That(message.Content, Has.Count.GreaterThan(0));
        Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));

        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<ImageGenerationTool>());

        ImageGenerationCallResponseItem imageGenResponse = (ImageGenerationCallResponseItem)response.OutputItems[0];
        Assert.That(imageGenResponse.Status, Is.EqualTo(ImageGenerationCallStatus.Completed));
        Assert.That(imageGenResponse.ImageResultBytes.ToArray(), Is.Not.Null.And.Not.Empty);
    }

    [RecordedTest]
    public async Task ImageGenToolWithAction()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        ImageGenerationTool imageGenTool = ResponseTool.CreateImageGenerationTool(
            model: "gpt-image-2.6-flare",
            quality: ImageGenerationToolQuality.High,
            size: ImageGenerationToolSize.W1024xH1024,
            outputFileFormat: ImageGenerationToolOutputFileFormat.Png,
            moderationLevel: ImageGenerationToolModerationLevel.Auto,
            background: ImageGenerationToolBackground.Transparent,
            action: ImageGenerationToolAction.Generate);

        CreateResponseOptions options = new(
            TestModel.Responses,
            [ResponseItem.CreateUserMessageItem("Generate an image of a golden retriever playing fetch in a sunny park")])
        {
            Tools = { imageGenTool }
        };

        ResponseResult response = await client.CreateResponseAsync(options);

        Assert.That(response.OutputItems, Has.Count.EqualTo(2));
        Assert.That(response.OutputItems[0], Is.InstanceOf<ImageGenerationCallResponseItem>());
        Assert.That(response.OutputItems[1], Is.InstanceOf<MessageResponseItem>());

        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<ImageGenerationTool>());
        ImageGenerationTool responseTool = (ImageGenerationTool)response.Tools.First();
        // The action is not populated in the Tool response. It is, however, in the ImageGenerationCallResponseItem
        // Assert.That(responseTool.Action, Is.EqualTo(ImageGenerationToolAction.Generate));

        ImageGenerationCallResponseItem imageGenResponse = (ImageGenerationCallResponseItem)response.OutputItems[0];
        Assert.That(imageGenResponse.Status, Is.EqualTo(ImageGenerationCallStatus.Completed));
        Assert.That(imageGenResponse.ImageResultBytes.ToArray(), Is.Not.Null.And.Not.Empty);
        Assert.That(imageGenResponse.Action, Is.EqualTo(ImageGenerationToolAction.Generate));
        Assert.That(imageGenResponse.Background, Is.EqualTo(ImageGenerationToolBackground.Transparent));
        Assert.That(imageGenResponse.Quality, Is.EqualTo(ImageGenerationToolQuality.High));
        Assert.That(imageGenResponse.Size, Is.EqualTo(ImageGenerationToolSize.W1024xH1024));
        Assert.That(imageGenResponse.RevisedPrompt, Is.Not.Null.And.Not.Empty);
    }

    [RecordedTest]
    [AsyncOnly]
    public async Task ImageGenToolStreaming()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        const string message = "Draw a gorgeous image of a river made of white owl feathers, snaking its way through a serene winter landscape";

        CreateResponseOptions responseOptions = new(TestModel.Responses, [ResponseItem.CreateUserMessageItem(message)])
        {
            Tools =
            {
                ResponseTool.CreateImageGenerationTool(
                    model: "gpt-image-2.6-flare",
                    quality: ImageGenerationToolQuality.High,
                    size: ImageGenerationToolSize.W1024xH1024,
                    outputFileFormat: ImageGenerationToolOutputFileFormat.Png,
                    moderationLevel: ImageGenerationToolModerationLevel.Auto,
                    partialImageCount: 1,
                    background: ImageGenerationToolBackground.Transparent)
            },
            StreamingEnabled = true,
        };

        string imageGenItemId = null;
        int partialCount = 0;
        int inProgressCount = 0;
        int generateCount = 0;
        bool gotCompletedImageGenItem = false;
        bool gotCompletedResponseItem = false;

        await foreach (StreamingResponseUpdate update
            in await client.CreateResponseStreamingAsync(responseOptions))
        {
            if (update is StreamingResponseImageGenerationCallPartialImageUpdate imageGenCallInPartialUpdate)
            {
                Assert.That(imageGenCallInPartialUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                imageGenItemId ??= imageGenCallInPartialUpdate.ItemId;
                Assert.That(imageGenItemId, Is.EqualTo(imageGenCallInPartialUpdate.ItemId));
                Assert.That(imageGenCallInPartialUpdate.OutputIndex, Is.EqualTo(0));
                Assert.That(imageGenCallInPartialUpdate.PartialImageBytes, Is.Not.Null);
                partialCount++;
            }
            else if (update is StreamingResponseImageGenerationCallInProgressUpdate imageGenCallInProgressUpdate)
            {
                Assert.That(imageGenCallInProgressUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                imageGenItemId ??= imageGenCallInProgressUpdate.ItemId;
                Assert.That(imageGenItemId, Is.EqualTo(imageGenCallInProgressUpdate.ItemId));
                Assert.That(imageGenCallInProgressUpdate.OutputIndex, Is.EqualTo(0));
                inProgressCount++;
            }
            else if (update is StreamingResponseImageGenerationCallGeneratingUpdate imageGenCallGeneratingUpdate)
            {
                Assert.That(imageGenCallGeneratingUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                imageGenItemId ??= imageGenCallGeneratingUpdate.ItemId;
                Assert.That(imageGenItemId, Is.EqualTo(imageGenCallGeneratingUpdate.ItemId));
                Assert.That(imageGenCallGeneratingUpdate.OutputIndex, Is.EqualTo(0));
                generateCount++;
            }
            else if (update is StreamingResponseImageGenerationCallCompletedUpdate outputItemCompleteUpdate)
            {
                Assert.That(outputItemCompleteUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                imageGenItemId ??= outputItemCompleteUpdate.ItemId;
                Assert.That(imageGenItemId, Is.EqualTo(outputItemCompleteUpdate.ItemId));
                Assert.That(outputItemCompleteUpdate.OutputIndex, Is.EqualTo(0));
                gotCompletedImageGenItem = true;
            }
            else if (update is StreamingResponseOutputItemDoneUpdate outputItemDoneUpdate)
            {
                if (outputItemDoneUpdate.Item is ImageGenerationCallResponseItem imageGenCallItem)
                {
                    Assert.That(imageGenCallItem.Id, Is.Not.Null.And.Not.Empty);
                    imageGenItemId ??= imageGenCallItem.Id;
                    Assert.That(imageGenItemId, Is.EqualTo(outputItemDoneUpdate.Item.Id));
                    Assert.That(outputItemDoneUpdate.OutputIndex, Is.EqualTo(0));
                    gotCompletedResponseItem = true;
                }
            }
        }

        Assert.That(gotCompletedResponseItem || gotCompletedImageGenItem, Is.True);
        Assert.That(partialCount, Is.EqualTo(1));
        Assert.That(inProgressCount, Is.EqualTo(1));
        Assert.That(generateCount, Is.EqualTo(1));
        Assert.That(imageGenItemId, Is.Not.Null.And.Not.Empty);
    }

#if NET10_0_OR_GREATER
    [RecordedTest]
    public async Task ImageGenToolInputMaskWithImageBytes()
    {
        ResponsesClient client = GetProxiedResponsesClient(options: new() { NetworkTimeout = TimeSpan.FromMinutes(5) });

        string imagePath = Path.Combine("Assets", "images_empty_room.png");
        string imageMediaType = "image/png";
        BinaryData imageBytes = BinaryData.FromBytes(await File.ReadAllBytesAsync(imagePath), imageMediaType);

        string maskPath = Path.Combine("Assets", "images_empty_room_with_mask.png");
        string maskMediaType = "image/png";
        BinaryData maskBytes = BinaryData.FromBytes(File.ReadAllBytes(maskPath), maskMediaType);

        List<ResponseItem> inputItems = [
            ResponseItem.CreateUserMessageItem("Edit this image by adding a big cat with big round eyes and large cat ears, sitting in an empty room and looking at the camera."),
            ResponseItem.CreateUserMessageItem([ResponseContentPart.CreateInputImagePart(imageBytes)])
        ];

        CreateResponseOptions options = new(TestModel.Responses, inputItems)
        {
            Tools =
            {
                ResponseTool.CreateImageGenerationTool(
                    model: "gpt-image-1-mini",
                    outputFileFormat: ImageGenerationToolOutputFileFormat.Png,
                    size: ImageGenerationToolSize.W1024xH1024,
                    quality: ImageGenerationToolQuality.Low,
                    inputImageMask: new(maskBytes))
            }
        };

        ResponseResult response = await client.CreateResponseAsync(options);

        Assert.That(response.OutputItems, Has.Count.EqualTo(2));
        Assert.That(response.OutputItems[0], Is.InstanceOf<ImageGenerationCallResponseItem>());
        Assert.That(response.OutputItems[1], Is.InstanceOf<MessageResponseItem>());

        MessageResponseItem message = (MessageResponseItem)response.OutputItems[1];
        Assert.That(message.Content, Has.Count.GreaterThan(0));
        Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));

        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<ImageGenerationTool>());

        ImageGenerationCallResponseItem imageGenResponse = (ImageGenerationCallResponseItem)response.OutputItems[0];
        Assert.That(imageGenResponse.Status, Is.EqualTo(ImageGenerationCallStatus.Completed));
        Assert.That(imageGenResponse.ImageResultBytes.ToArray(), Is.Not.Null.And.Not.Empty);
    }
#endif

    [RecordedTest]
    public async Task ImageGenToolInputMaskWithImageUri()
    {
        ResponsesClient client = GetProxiedResponsesClient(options: new() { NetworkTimeout = TimeSpan.FromMinutes(5) });

        Uri imageUri = new("https://github.com/openai/openai-dotnet/blob/db6328accdd7927f19915cdc5412eb841f2447c1/tests/Assets/images_empty_room.png?raw=true");
        Uri maskUri = new("https://github.com/openai/openai-dotnet/blob/db6328accdd7927f19915cdc5412eb841f2447c1/tests/Assets/images_empty_room_with_mask.png?raw=true");

        List<ResponseItem> inputItems = [
            ResponseItem.CreateUserMessageItem("Edit this image by adding a big cat with big round eyes and large cat ears, sitting in an empty room and looking at the camera."),
            ResponseItem.CreateUserMessageItem([ResponseContentPart.CreateInputImagePart(imageUri)])
        ];

        CreateResponseOptions options = new(TestModel.Responses, inputItems)
        {
            Tools =
            {
                ResponseTool.CreateImageGenerationTool(
                    model: "gpt-image-1-mini",
                    outputFileFormat: ImageGenerationToolOutputFileFormat.Png,
                    size: ImageGenerationToolSize.W1024xH1024,
                    quality: ImageGenerationToolQuality.Low,
                    inputImageMask: new(maskUri))
            }
        };

        ResponseResult response = await client.CreateResponseAsync(options);

        Assert.That(response.OutputItems, Has.Count.EqualTo(2));
        Assert.That(response.OutputItems[0], Is.InstanceOf<ImageGenerationCallResponseItem>());
        Assert.That(response.OutputItems[1], Is.InstanceOf<MessageResponseItem>());

        MessageResponseItem message = (MessageResponseItem)response.OutputItems[1];
        Assert.That(message.Content, Has.Count.GreaterThan(0));
        Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));

        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<ImageGenerationTool>());

        ImageGenerationCallResponseItem imageGenResponse = (ImageGenerationCallResponseItem)response.OutputItems[0];
        Assert.That(imageGenResponse.Status, Is.EqualTo(ImageGenerationCallStatus.Completed));
        Assert.That(imageGenResponse.ImageResultBytes.ToArray(), Is.Not.Null.And.Not.Empty);
    }

    [RecordedTest]
    [Category("MPFD")]
    public async Task ImageGenToolInputMaskWithFileId()
    {
        ResponsesClient client = GetProxiedResponsesClient(options: new() { NetworkTimeout = TimeSpan.FromMinutes(5) });

        OpenAIFileClient fileClient = GetProxiedOpenAIClient<OpenAIFileClient>();

        string imageFilename = "images_empty_room.png";
        string imagePath = Path.Combine("Assets", imageFilename);
        BinaryData imageBytes = BinaryData.FromBytes(File.ReadAllBytes(imagePath));

        string maskFilename = "images_empty_room_with_mask.png";
        string maskPath = Path.Combine("Assets", maskFilename);
        BinaryData maskBytes = BinaryData.FromBytes(File.ReadAllBytes(maskPath));

        OpenAIFile imageFile;
        using (Recording.DisableRequestBodyRecording()) // Temp pending https://github.com/Azure/azure-sdk-tools/issues/11901
        {
            imageFile = await fileClient.UploadFileAsync(imageBytes, imageFilename, FileUploadPurpose.UserData);
        }
        Validate(imageFile);

        OpenAIFile maskFile;
        using (Recording.DisableRequestBodyRecording()) // Temp pending https://github.com/Azure/azure-sdk-tools/issues/11901
        {
            maskFile = await fileClient.UploadFileAsync(maskBytes, maskFilename, FileUploadPurpose.UserData);
        }
        Validate(imageFile);

        if (Mode != RecordedTestMode.Playback)
        {
            await Task.Delay(TimeSpan.FromSeconds(10));
        }

        List<ResponseItem> inputItems = [
            ResponseItem.CreateUserMessageItem("Edit this image by adding a big cat with big round eyes and large cat ears, sitting in an empty room and looking at the camera."),
            ResponseItem.CreateUserMessageItem([ResponseContentPart.CreateInputImagePart(imageFileId: imageFile.Id)])
        ];

        CreateResponseOptions options = new(TestModel.Responses, inputItems)
        {
            Tools =
            {
                ResponseTool.CreateImageGenerationTool(
                    model: "gpt-image-1-mini",
                    outputFileFormat: ImageGenerationToolOutputFileFormat.Png,
                    size: ImageGenerationToolSize.W1024xH1024,
                    quality: ImageGenerationToolQuality.Low,
                    inputImageMask: new(fileId: maskFile.Id))
            }
        };

        ResponseResult response = await client.CreateResponseAsync(options);

        Assert.That(response.OutputItems, Has.Count.EqualTo(2));
        Assert.That(response.OutputItems[0], Is.InstanceOf<ImageGenerationCallResponseItem>());
        Assert.That(response.OutputItems[1], Is.InstanceOf<MessageResponseItem>());

        MessageResponseItem message = (MessageResponseItem)response.OutputItems[1];
        Assert.That(message.Content, Has.Count.GreaterThan(0));
        Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));

        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<ImageGenerationTool>());

        ImageGenerationCallResponseItem imageGenResponse = (ImageGenerationCallResponseItem)response.OutputItems[0];
        Assert.That(imageGenResponse.Status, Is.EqualTo(ImageGenerationCallStatus.Completed));
        Assert.That(imageGenResponse.ImageResultBytes.ToArray(), Is.Not.Null.And.Not.Empty);
    }

    [RecordedTest]
    public async Task WebSearchCall()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        List<ResponseItem> inputItems =
        [
            ResponseItem.CreateUserMessageItem("Searching the internet, tell me about something good that happened today.")
        ];

        CreateResponseOptions createResponseOptions = new(TestModel.Responses, inputItems)
        {
            Tools =
            {
                new WebSearchTool()
                {
                    UserLocation = new WebSearchToolApproximateLocation() { City = "Redmond", Region = "Washington", Country = "US" },
                    SearchContextSize = WebSearchToolContextSize.Low
                }
            },
            ToolChoice = new ResponseWebSearchToolChoice(),
            IncludedProperties = { IncludedResponseProperty.WebSearchCallActionSources }
        };

        ResponseResult response = await client.CreateResponseAsync(createResponseOptions);
        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<WebSearchTool>());
        Assert.That(response.OutputItems, Has.Count.GreaterThan(0));

        List<WebSearchCallResponseItem> webSearchCalls = response.OutputItems.OfType<WebSearchCallResponseItem>().ToList();
        Assert.That(webSearchCalls, Has.Count.GreaterThan(0));
        Assert.That(webSearchCalls.All(call => call.Action != null), Is.True);

        List<WebSearchCallResponseItem> searchWebSearchCalls = webSearchCalls.Where(call => call.Action is WebSearchSearchAction).ToList();
        Assert.That(searchWebSearchCalls, Has.Count.GreaterThan(0));
        foreach (WebSearchCallResponseItem call in searchWebSearchCalls)
        {
            WebSearchSearchAction searchAction = (WebSearchSearchAction)call.Action;
            Assert.That(searchAction.Queries, Has.Count.GreaterThan(0));
            Assert.That(searchAction.Sources, Has.Count.GreaterThan(0));
        }

        MessageResponseItem message = response.OutputItems.Last() as MessageResponseItem;
        Assert.That(message, Is.Not.Null);
        Assert.That(message.Content, Has.Count.GreaterThan(0));
        Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));
        Assert.That(message.Content[0].Text, Is.Not.Null.And.Not.Empty);
        Assert.That(message.Content[0].OutputTextAnnotations, Has.Count.GreaterThan(0));
    }

    [RecordedTest]
    public async Task WebSearchCallWithReasoning()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        List<ResponseItem> inputItems =
        [
            ResponseItem.CreateUserMessageItem("Open the following page and tell me what it says about sources: https://developers.openai.com/api/docs/guides/tools-web-search")
        ];

        // NOTE: The "open page" and "find in page" actions are only support by reasoning models.
        CreateResponseOptions createResponseOptions = new("gpt-5.1", inputItems)
        {
            Tools = { new WebSearchTool() },
            ToolChoice = new ResponseWebSearchPreviewToolChoice(),
            ReasoningOptions = new() { ReasoningEffortLevel = ResponseReasoningEffortLevel.High },
            IncludedProperties = { IncludedResponseProperty.WebSearchCallActionSources }
        };

        ResponseResult response = await client.CreateResponseAsync(createResponseOptions);
        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<WebSearchTool>());
        Assert.That(response.OutputItems, Has.Count.GreaterThan(0));

        List<WebSearchCallResponseItem> webSearchCalls = response.OutputItems.OfType<WebSearchCallResponseItem>().ToList();
        Assert.That(webSearchCalls, Has.Count.GreaterThan(0));
        Assert.That(webSearchCalls.All(call => call.Action != null), Is.True);

        List<WebSearchCallResponseItem> openPageWebSearchCalls = webSearchCalls.Where(call => call.Action is WebSearchOpenPageAction).ToList();
        Assert.That(openPageWebSearchCalls, Has.Count.GreaterThan(0));
        foreach (WebSearchCallResponseItem call in openPageWebSearchCalls)
        {
            WebSearchOpenPageAction openPageAction = (WebSearchOpenPageAction)call.Action;
            Assert.That(openPageAction.Uri.AbsoluteUri, Is.Not.Null.Or.Empty);
        }

        List<WebSearchCallResponseItem> findInPageWebSearchCalls = webSearchCalls.Where(call => call.Action is WebSearchFindInPageAction).ToList();
        Assert.That(findInPageWebSearchCalls, Has.Count.GreaterThan(0));
        foreach (WebSearchCallResponseItem call in findInPageWebSearchCalls)
        {
            WebSearchFindInPageAction findInPageAction = (WebSearchFindInPageAction)call.Action;
            Assert.That(findInPageAction.Uri.AbsoluteUri, Is.Not.Null.Or.Empty);
            Assert.That(findInPageAction.Pattern, Is.Not.Null.Or.Empty);
        }

        MessageResponseItem message = response.OutputItems.Last() as MessageResponseItem;
        Assert.That(message, Is.Not.Null);
        Assert.That(message.Content, Has.Count.GreaterThan(0));
        Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));
        Assert.That(message.Content[0].Text, Is.Not.Null.And.Not.Empty);
        Assert.That(message.Content[0].OutputTextAnnotations, Has.Count.GreaterThan(0));
    }

    [RecordedTest]
    public async Task WebSearchCallPreview()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        List<ResponseItem> inputItems =
        [
            ResponseItem.CreateUserMessageItem("Searching the internet, tell me about something good that happened today.")
        ];

        CreateResponseOptions createResponseOptions = new(TestModel.Responses, inputItems)
        {
            Tools = { new WebSearchPreviewTool() },
            ToolChoice = new ResponseWebSearchPreviewToolChoice(),
            IncludedProperties = { IncludedResponseProperty.WebSearchCallActionSources }
        };

        ResponseResult response = await client.CreateResponseAsync(createResponseOptions);
        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<WebSearchPreviewTool>());
        Assert.That(response.OutputItems, Has.Count.GreaterThan(0));

        List<WebSearchCallResponseItem> webSearchCalls = response.OutputItems.OfType<WebSearchCallResponseItem>().ToList();
        Assert.That(webSearchCalls, Has.Count.GreaterThan(0));
        Assert.That(webSearchCalls.All(call => call.Action != null), Is.True);

        List<WebSearchCallResponseItem> searchWebSearchCalls = webSearchCalls.Where(call => call.Action is WebSearchSearchAction).ToList();
        Assert.That(searchWebSearchCalls, Has.Count.GreaterThan(0));
        foreach (WebSearchCallResponseItem call in searchWebSearchCalls)
        {
            WebSearchSearchAction searchAction = (WebSearchSearchAction)call.Action;
            Assert.That(searchAction.Queries, Has.Count.GreaterThan(0));
            Assert.That(searchAction.Sources, Has.Count.GreaterThan(0));
        }

        MessageResponseItem message = response.OutputItems.Last() as MessageResponseItem;
        Assert.That(message, Is.Not.Null);
        Assert.That(message.Content, Has.Count.GreaterThan(0));
        Assert.That(message.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));
        Assert.That(message.Content[0].Text, Is.Not.Null.And.Not.Empty);
        Assert.That(message.Content[0].OutputTextAnnotations, Has.Count.GreaterThan(0));
    }

    [RecordedTest]
    [AsyncOnly]
    public async Task WebSearchCallStreaming()
    {
        ResponsesClient client = GetProxiedResponsesClient();

        List<ResponseItem> inputItems =
        [
            ResponseItem.CreateUserMessageItem("Searching the internet, tell me about something good that happened today.")
        ];

        CreateResponseOptions createResponseOptions = new(TestModel.Responses, inputItems)
        {
            Tools =
            {
                new WebSearchTool()
                {
                    UserLocation = new WebSearchToolApproximateLocation() { City = "Redmond", Region = "Washington", Country = "US" },
                    SearchContextSize = WebSearchToolContextSize.Low
                }
            },
            ToolChoice = new ResponseWebSearchToolChoice(),
            StreamingEnabled = true,
        };

        string searchItemId = null;
        int inProgressCount = 0;
        int searchingCount = 0;
        int completedCount = 0;
        bool gotFinishedSearchItem = false;

        await foreach (StreamingResponseUpdate update in await client.CreateResponseStreamingAsync(createResponseOptions))
        {
            if (update is StreamingResponseWebSearchCallInProgressUpdate searchCallInProgressUpdate)
            {
                Assert.That(searchCallInProgressUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                searchItemId ??= searchCallInProgressUpdate.ItemId;
                Assert.That(searchItemId, Is.EqualTo(searchCallInProgressUpdate.ItemId));
                Assert.That(searchCallInProgressUpdate.OutputIndex, Is.EqualTo(0));
                inProgressCount++;
            }
            else if (update is StreamingResponseWebSearchCallSearchingUpdate searchCallSearchingUpdate)
            {
                Assert.That(searchCallSearchingUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                searchItemId ??= searchCallSearchingUpdate.ItemId;
                Assert.That(searchItemId, Is.EqualTo(searchCallSearchingUpdate.ItemId));
                Assert.That(searchCallSearchingUpdate.OutputIndex, Is.EqualTo(0));
                searchingCount++;
            }
            else if (update is StreamingResponseWebSearchCallCompletedUpdate searchCallCompletedUpdate)
            {
                Assert.That(searchCallCompletedUpdate.ItemId, Is.Not.Null.And.Not.Empty);
                searchItemId ??= searchCallCompletedUpdate.ItemId;
                Assert.That(searchItemId, Is.EqualTo(searchCallCompletedUpdate.ItemId));
                Assert.That(searchCallCompletedUpdate.OutputIndex, Is.EqualTo(0));
                completedCount++;
            }
            else if (update is StreamingResponseOutputItemDoneUpdate outputItemDoneUpdate)
            {
                if (outputItemDoneUpdate.Item is WebSearchCallResponseItem webSearchCallItem)
                {
                    Assert.That(webSearchCallItem.Status, Is.EqualTo(WebSearchCallStatus.Completed));
                    Assert.That(webSearchCallItem.Id, Is.EqualTo(searchItemId));
                    gotFinishedSearchItem = true;
                }
            }
        }

        Assert.That(gotFinishedSearchItem, Is.True);
        Assert.That(searchingCount, Is.EqualTo(1));
        Assert.That(inProgressCount, Is.EqualTo(1));
        Assert.That(completedCount, Is.EqualTo(1));
        Assert.That(searchItemId, Is.Not.Null.And.Not.Empty);
    }

    [RecordedTest]
    [TestCase("CreateFile")]
    [TestCase("UpdateFile")]
    [TestCase("DeleteFile")]
    public async Task ApplyPatchToolWorks(string testCase)
    {
        ResponsesClient client = GetProxiedResponsesClient();

        string instructions = "You are a patch assistant. When the user requests file edits, respond by calling the apply_patch tool with the smallest valid set of operations.";

        string prompt = testCase switch
        {
            "CreateFile" =>
                """
                The user has the following files:
                <BEGIN_FILES>
                ===== src/app.py
                print("hello")
                <END_FILES>

                Create a new file named NOTES.md with exactly these two lines:
                review tests
                update docs

                Do not modify any existing files.
                """,
            "UpdateFile" =>
                """
                The user has the following files:
                < BEGIN_FILES >
                ===== lib/fib.py
                def fib(n):
                    if n <= 1:
                        return n
                    return fib(n - 1) + fib(n - 2)
                < END_FILES >

                Rename fib() to fibonacci() in lib / fib.py only.
                """,
            "DeleteFile" =>
                """
                The user has the following files:
                < BEGIN_FILES >
                ===== obsolete.txt
                This file is obsolete and can be removed.
                ===== src/app.py
                print("hello")
                < END_FILES >

                Delete obsolete.txt and do not modify any other files.
                """,
            _ => string.Empty
        };

        Assert.That(prompt, Is.Not.Null.Or.Empty);

        IList<ResponseItem> inputItems =
        [
            ResponseItem.CreateDeveloperMessageItem(instructions),
            ResponseItem.CreateUserMessageItem(prompt),
        ];

        CreateResponseOptions responseOptions = new("gpt-5.1", inputItems)
        {
            Tools = { ResponseTool.CreateApplyPatchTool() },
            ToolChoice = ResponseToolChoiceEnum.Required,
        };

        ResponseResult response = await client.CreateResponseAsync(responseOptions);
        Assert.That(response.OutputItems, Is.Not.Null.And.Not.Empty);
        Assert.That(response.Tools.FirstOrDefault(), Is.TypeOf<ApplyPatchTool>());

        List<ApplyPatchCallItem> applyPatchCalls = response.OutputItems.OfType<ApplyPatchCallItem>().ToList();
        Assert.That(applyPatchCalls, Has.Count.GreaterThan(0));
        Assert.That(applyPatchCalls.All(item => !string.IsNullOrEmpty(item.CallId)), Is.True);
        Assert.That(applyPatchCalls.All(item => item.Status.HasValue), Is.True);

        switch (testCase)
        {
            case "CreateFile":
                {
                    ApplyPatchCreateFileOperation createFileOperation = applyPatchCalls
                        .Select(item => item.Operation)
                        .OfType<ApplyPatchCreateFileOperation>()
                        .FirstOrDefault();
                    Assert.That(createFileOperation, Is.Not.Null);
                    Assert.That(createFileOperation.FilePath, Does.EndWith("NOTES.md").IgnoreCase);
                    Assert.That(createFileOperation.Diff, Does.Contain("review tests"));
                    Assert.That(createFileOperation.Diff, Does.Contain("update docs"));
                    break;
                }
            case "UpdateFile":
                {
                    ApplyPatchUpdateFileOperation updateFileOperation = applyPatchCalls
                        .Select(item => item.Operation)
                        .OfType<ApplyPatchUpdateFileOperation>()
                        .FirstOrDefault();
                    Assert.That(updateFileOperation, Is.Not.Null);
                    Assert.That(updateFileOperation.FilePath, Does.EndWith("lib/fib.py").IgnoreCase);
                    Assert.That(updateFileOperation.Diff, Does.Contain("return fib(n - 1) + fib(n - 2)"));
                    Assert.That(updateFileOperation.Diff, Does.Contain("return fibonacci(n - 1) + fibonacci(n - 2)"));
                    break;
                }
            case "DeleteFile":
                {
                    ApplyPatchDeleteFileOperation deleteFileOperation = applyPatchCalls
                        .Select(item => item.Operation)
                        .OfType<ApplyPatchDeleteFileOperation>()
                        .FirstOrDefault();
                    Assert.That(deleteFileOperation, Is.Not.Null);
                    Assert.That(deleteFileOperation.FilePath, Does.EndWith("obsolete.txt").IgnoreCase);
                    break;
                }
            default:
                {
                    Assert.Fail();
                    break;
                }
        }

        responseOptions.PreviousResponseId = response.Id;
    responseOptions.ToolChoice = ResponseToolChoiceEnum.Auto;
        responseOptions.InputItems.Clear();

        foreach (ApplyPatchCallItem applyPatchCall in applyPatchCalls)
        {
            responseOptions.InputItems.Add(new ApplyPatchCallOutputItem(applyPatchCall.CallId, ApplyPatchCallOutputStatus.Completed));
        }

        ResponseResult followUp = await client.CreateResponseAsync(responseOptions);
        MessageResponseItem assistantMessage = followUp.OutputItems.OfType<MessageResponseItem>().LastOrDefault();
        Assert.That(assistantMessage, Is.Not.Null);
        Assert.That(assistantMessage.Status, Is.EqualTo(MessageStatus.Completed));
        Assert.That(assistantMessage.Content, Has.Count.GreaterThan(0));
        Assert.That(assistantMessage.Content[0].Kind, Is.EqualTo(ResponseContentPartKind.OutputText));
        Assert.That(assistantMessage.Content[0].Text, Is.Not.Null.And.Not.Empty);
    }

    private List<string> FileIdsToDelete = [];
    private List<string> VectorStoreIdsToDelete = [];

    private void Validate<T>(T input) where T : class
    {
        if (input is OpenAIFile file)
        {
            FileIdsToDelete.Add(file.Id);
        }
        if (input is VectorStore vectorStore)
        {
            VectorStoreIdsToDelete.Add(vectorStore.Id);
        }
    }

    private static void ValidateCodeInterpreterEvent(ref int inProgressCount, ref int interpretingCount, ref int codeDeltaCount, ref int codeDoneCount, ref int completedCount, ref bool gotFinishedCodeInterpreterItem, StringBuilder codeBuilder, StreamingResponseUpdate update)
    {
        if (update is StreamingResponseCodeInterpreterCallInProgressUpdate codeInterpreterInProgressUpdate)
        {
            Assert.That(codeInterpreterInProgressUpdate.OutputIndex, Is.GreaterThanOrEqualTo(0));
            Assert.That(codeInterpreterInProgressUpdate.SequenceNumber, Is.GreaterThan(0));
            Assert.That(codeInterpreterInProgressUpdate.ItemId, Is.Not.Null.And.Not.Empty);
            inProgressCount++;
        }
        else if (update is StreamingResponseCodeInterpreterCallInterpretingUpdate codeInterpreterInterpretingUpdate)
        {
            Assert.That(codeInterpreterInterpretingUpdate.OutputIndex, Is.GreaterThanOrEqualTo(0));
            Assert.That(codeInterpreterInterpretingUpdate.SequenceNumber, Is.GreaterThan(0));
            Assert.That(codeInterpreterInterpretingUpdate.ItemId, Is.Not.Null.And.Not.Empty);
            interpretingCount++;
        }
        else if (update is StreamingResponseCodeInterpreterCallCodeDeltaUpdate codeInterpreterCodeDeltaUpdate)
        {
            Assert.That(codeInterpreterCodeDeltaUpdate.OutputIndex, Is.GreaterThanOrEqualTo(0));
            Assert.That(codeInterpreterCodeDeltaUpdate.SequenceNumber, Is.GreaterThan(0));
            Assert.That(codeInterpreterCodeDeltaUpdate.ItemId, Is.Not.Null.And.Not.Empty);
            Assert.That(codeInterpreterCodeDeltaUpdate.Delta, Is.Not.Null.And.Not.Empty);
            codeBuilder.Append(codeInterpreterCodeDeltaUpdate.Delta);
            codeDeltaCount++;
        }
        else if (update is StreamingResponseCodeInterpreterCallCodeDoneUpdate codeInterpreterCodeDoneUpdate)
        {
            Assert.That(codeInterpreterCodeDoneUpdate.OutputIndex, Is.GreaterThanOrEqualTo(0));
            Assert.That(codeInterpreterCodeDoneUpdate.SequenceNumber, Is.GreaterThan(0));
            Assert.That(codeInterpreterCodeDoneUpdate.ItemId, Is.Not.Null.And.Not.Empty);
            Assert.That(codeInterpreterCodeDoneUpdate.Code, Is.Not.Null.And.Not.Empty);
            // Verify that the accumulated deltas match the final code (if we got meaningful deltas)
            if (codeBuilder.Length > 0)
            {
                Assert.That(codeBuilder.ToString(), Does.Contain(codeInterpreterCodeDoneUpdate.Code));
            }
            codeDoneCount++;
        }
        else if (update is StreamingResponseCodeInterpreterCallCompletedUpdate codeInterpreterCompletedUpdate)
        {
            Assert.That(codeInterpreterCompletedUpdate.OutputIndex, Is.GreaterThanOrEqualTo(0));
            Assert.That(codeInterpreterCompletedUpdate.SequenceNumber, Is.GreaterThan(0));
            Assert.That(codeInterpreterCompletedUpdate.ItemId, Is.Not.Null.And.Not.Empty);
            completedCount++;
        }
        else if (update is StreamingResponseOutputItemDoneUpdate outputItemDoneUpdate)
        {
            if (outputItemDoneUpdate.Item is MessageResponseItem mri)
            {
                Assert.That(mri.Status, Is.EqualTo(MessageStatus.Completed));
                gotFinishedCodeInterpreterItem = true;
            }
        }
    }

    private static readonly string s_GetWeatherAtLocationToolName = "get_weather_at_location";
    private static readonly FunctionTool s_GetWeatherAtLocationTool = new(
        functionName: s_GetWeatherAtLocationToolName,
        functionParameters: BinaryData.FromBytes("""
            {
                "type": "object",
                "properties": {
                    "location": {
                        "type": "string"
                    },
                    "unit": {
                        "type": "string",
                        "enum": ["C", "F", "K"]
                    }
                },
                "required": ["location", "unit"],
                "additionalProperties": false
            }
            """u8.ToArray()),
        strictModeEnabled: true)
    {
        FunctionDescription = "Gets the weather at a specified location, optionally specifying units for temperature",
    };
}