// SAMPLE: Generate response from remote MCP with approval through Responses API
// PAGE: https://platform.openai.com/docs/guides/tools-connectors-mcp#approvals
// GUIDANCE: Instructions to run this code: https://aka.ms/oai/net/start
#pragma warning disable OPENAI001

#:package OpenAI@2.*

using OpenAI.Responses;

string key = Environment.GetEnvironmentVariable("OPENAI_API_KEY")!;
ResponsesClient client = new(key);

CreateResponseOptions options = new() { Model = "gpt-6.2-sol" };
options.Tools.Add(
    ResponseTool.CreateMcpTool(
        serverLabel: "deepwiki",
        serverUri: new Uri("https://mcp.deepwiki.com/mcp"),
        allowedTools: new McpToolFilter { ToolNames = { "read_wiki_structure" } },
        toolCallApprovalPolicy: new McpToolCallApprovalPolicy(DefaultMcpToolCallApprovalPolicy.AlwaysRequireApproval)
    )
);

// STEP 1: Create response that requests tool call approval
options.InputItems.Add(
    ResponseItem.CreateUserMessageItem("Use read_wiki_structure to list three topics in the openai/openai-dotnet wiki.")
);
ResponseResult response1 = client.CreateResponse(options);

var requests = response1.OutputItems.OfType<McpToolCallApprovalRequestItem>().ToList();
if (requests.Count == 0)
{
    Console.WriteLine(response1.GetOutputText());
    return;
}

// Review each proposed call before sharing its arguments with the server.
options.PreviousResponseId = response1.Id;
options.InputItems.Clear();
foreach (var request in requests)
{
    Console.WriteLine($"Allow {request.ServerLabel}.{request.ToolName}({request.ToolArguments})? [y/N]");
    bool approved = string.Equals(Console.ReadLine(), "y", StringComparison.OrdinalIgnoreCase);
    options.InputItems.Add(ResponseItem.CreateMcpApprovalResponseItem(request.Id, approved: approved));
}

ResponseResult response2 = client.CreateResponse(options);
Console.WriteLine(response2.GetOutputText());
