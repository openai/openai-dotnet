using NUnit.Framework;
using OpenAI.Responses;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace OpenAI.Examples;

// This example uses experimental APIs which are subject to change. To use experimental APIs,
// please acknowledge their experimental status by suppressing the corresponding warning.
#pragma warning disable OPENAI001

public partial class ResponseExamples
{
    [Test]
    public async Task Example05_RemoteMcpAsync()
    {
        List<ResponseItem> inputItems =
        [
            ResponseItem.CreateUserMessageItem("Use read_wiki_structure to list three topics in the openai/openai-dotnet wiki."),
        ];

        CreateResponseOptions options = new("gpt-6.2-sol", inputItems)
        {
            Tools = {
                new McpTool(serverLabel: "deepwiki", serverUri: new Uri("https://mcp.deepwiki.com/mcp"))
                {
                    AllowedTools = new McpToolFilter { ToolNames = { "read_wiki_structure" } },
                    ToolCallApprovalPolicy = DefaultMcpToolCallApprovalPolicy.NeverRequireApproval // An implicit conversion is used here for convenience.
                }
            }
        };

        ResponsesClient client = new(apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY"));

        ResponseResult response = await client.CreateResponseAsync(options);

        Console.WriteLine($"[ASSISTANT]: {response.GetOutputText()}");
    }
}

#pragma warning restore OPENAI001