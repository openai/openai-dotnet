using Microsoft.ClientModel.TestFramework.Mocks;
using Moq;
using NUnit.Framework;
using OpenAI.Examples;
using OpenAI.Responses;
using System;
using System.ClientModel;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Responses;

#pragma warning disable OPENAI001

public class RemoteMcpAuthenticationTests
{
    [TestCase(false, "y", true)]
    [TestCase(true, "Y", true)]
    [TestCase(false, "n", false)]
    [TestCase(true, "n", false)]
    [TestCase(false, "", false)]
    [TestCase(true, "", false)]
    public async Task HandlesApprovalOnlyResponse(bool useAsync, string answer, bool expectedApproval)
    {
        using StringReader input = new(answer);
        using StringWriter output = new();
        using MockPipelineResponse first = new();
        using MockPipelineResponse second = new();
        ResponseResult pending = new()
        {
            Id = "resp_1",
            OutputItems = { ResponseItem.CreateMcpApprovalRequestItem("req_1", "stripe", "list_products",
                BinaryData.FromString("""{"limit":3}""")) }
        };
        ResponseResult final = new()
        {
            OutputItems = { ResponseItem.CreateAssistantMessageItem(expectedApproval ? "Products" : "Declined") }
        };

        Mock<ResponsesClient> client = new(MockBehavior.Strict);
        if (useAsync)
        {
            client.SetupSequence(c => c.CreateResponseAsync(It.IsAny<CreateResponseOptions>(), It.IsAny<CancellationToken>()))
                .ReturnsAsync(ClientResult.FromValue(pending, first))
                .ReturnsAsync(ClientResult.FromValue(final, second));
            await ResponseExamples.ListStripeProductsAsync(client.Object, "test-token", input, output);
        }
        else
        {
            client.SetupSequence(c => c.CreateResponse(It.IsAny<CreateResponseOptions>(), It.IsAny<CancellationToken>()))
                .Returns(ClientResult.FromValue(pending, first))
                .Returns(ClientResult.FromValue(final, second));
            ResponseExamples.ListStripeProducts(client.Object, "test-token", input, output);
        }

        Assert.That(client.Invocations, Has.Count.EqualTo(2));
        var followUp = (CreateResponseOptions)client.Invocations[1].Arguments[0];
        Assert.That(followUp.PreviousResponseId, Is.EqualTo("resp_1"));
        Assert.That(((McpTool)followUp.Tools.Single()).AuthorizationToken, Is.EqualTo("test-token"));
        var decision = (McpToolCallApprovalResponseItem)followUp.InputItems.Single();
        Assert.That(decision.ApprovalRequestId, Is.EqualTo("req_1"));
        Assert.That(decision.Approved, Is.EqualTo(expectedApproval));
        Assert.That(output.ToString(), Is.EqualTo(
            "Allow stripe.list_products({\"limit\":3})? [y/N]" + Environment.NewLine +
            $"[ASSISTANT]: {final.GetOutputText()}" + Environment.NewLine));
    }
}

#pragma warning restore OPENAI001
