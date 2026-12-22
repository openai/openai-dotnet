using NUnit.Framework;
using OpenAI.Responses;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;

namespace OpenAI.Examples;

// This example uses experimental APIs which are subject to change. To use experimental APIs,
// please acknowledge their experimental status by suppressing the corresponding warning.
#pragma warning disable OPENAI001

public partial class ResponseExamples
{
    [Ignore("Compilation-only example.")]
    [Test]
    public async Task Example06_RemoteMcpAuthenticationAsync()
    {
        ResponsesClient client = new(apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
        string accessToken = Environment.GetEnvironmentVariable("STRIPE_OAUTH_ACCESS_TOKEN");
        await ListStripeProductsAsync(client, accessToken, Console.In, Console.Out);
    }

    internal static async Task ListStripeProductsAsync(
        ResponsesClient client, string accessToken, TextReader input, TextWriter output)
    {
        List<ResponseItem> inputItems =
        [
            ResponseItem.CreateUserMessageItem("List the first three products in my Stripe catalog."),
        ];

        CreateResponseOptions options = new("gpt-6.2-sol", inputItems)
        {
            Tools = {
                new McpTool(serverLabel: "stripe", serverUri: new Uri("https://mcp.stripe.com"))
                {
                    AuthorizationToken = accessToken,
                }
            }
        };

        const int maxApprovalRounds = 3;
        for (int round = 0; ; round++)
        {
            ResponseResult response = await client.CreateResponseAsync(options);
            var requests = response.OutputItems.OfType<McpToolCallApprovalRequestItem>().ToList();
            if (requests.Count == 0)
            {
                output.WriteLine($"[ASSISTANT]: {response.GetOutputText()}");
                return;
            }

            if (round == maxApprovalRounds)
            {
                output.WriteLine("Stopping because the server requested more approvals.");
                return;
            }

            // Keep the authenticated tool and send only the decisions for this response.
            options.PreviousResponseId = response.Id;
            options.InputItems.Clear();
            foreach (var request in requests)
            {
                output.WriteLine($"Allow {request.ServerLabel}.{request.ToolName}({request.ToolArguments})? [y/N]");
                bool approved = string.Equals(await input.ReadLineAsync(), "y", StringComparison.OrdinalIgnoreCase);
                options.InputItems.Add(ResponseItem.CreateMcpApprovalResponseItem(request.Id, approved));
            }
        }
    }
}

#pragma warning restore OPENAI001