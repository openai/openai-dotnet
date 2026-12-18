using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.ClientModel.TestFramework;
using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;
using OpenAI.Responses;

namespace OpenAI.Tests.Responses;

/// <summary>
/// Verifies that the Responses input-items pagers report no continuation token for terminal pages.
/// </summary>
[Category("Smoke")]
public class ResponseInputItemsContinuationTokenTests
{
    private const string TerminalPageJson = """
        {
          "object": "list",
          "data": [
            {
              "id": "msg_terminal",
              "type": "message",
              "status": "completed",
              "content": [{ "type": "input_text", "text": "terminal item" }],
              "role": "user"
            }
          ],
          "first_id": "msg_terminal",
          "has_more": false,
          "last_id": "msg_terminal"
        }
        """;

    private const string NonTerminalPageJson = """
        {
          "object": "list",
          "data": [
            {
              "id": "msg_first",
              "type": "message",
              "status": "completed",
              "content": [{ "type": "input_text", "text": "first item" }],
              "role": "user"
            }
          ],
          "first_id": "msg_first",
          "has_more": true,
          "last_id": "msg_first"
        }
        """;

    [Test]
    public void SyncTerminalPageReportsNullContinuationToken()
    {
        ResponsesClient client = CreateClient(TerminalPageJson, isAsync: false);
        CollectionResult<ResponseItem> collection = client.GetResponseInputItems(
            new ResponseItemCollectionOptions("resp_test"));

        ClientResult page = collection.GetRawPages().First();
        Assert.That(collection.GetContinuationToken(page), Is.Null);

        // Automatic enumeration still stops after the single terminal page.
        Assert.That(collection.Count(), Is.EqualTo(1));
    }

    [Test]
    public void SyncNonTerminalPageReportsContinuationToken()
    {
        ResponsesClient client = CreateClient(NonTerminalPageJson, isAsync: false);
        CollectionResult<ResponseItem> collection = client.GetResponseInputItems(
            new ResponseItemCollectionOptions("resp_test"));

        ClientResult page = collection.GetRawPages().First();
        Assert.That(collection.GetContinuationToken(page), Is.Not.Null);
    }

    [Test]
    public async Task AsyncTerminalPageReportsNullContinuationToken()
    {
        ResponsesClient client = CreateClient(TerminalPageJson, isAsync: true);
        AsyncCollectionResult<ResponseItem> collection = client.GetResponseInputItemsAsync(
            new ResponseItemCollectionOptions("resp_test"));

        ClientResult page = null;
        await foreach (ClientResult candidate in collection.GetRawPagesAsync())
        {
            page = candidate;
            break;
        }
        Assert.That(page, Is.Not.Null);
        Assert.That(collection.GetContinuationToken(page), Is.Null);

        int count = 0;
        await foreach (ResponseItem _ in collection)
        {
            count++;
        }
        Assert.That(count, Is.EqualTo(1));
    }

    [Test]
    public async Task AsyncNonTerminalPageReportsContinuationToken()
    {
        ResponsesClient client = CreateClient(NonTerminalPageJson, isAsync: true);
        AsyncCollectionResult<ResponseItem> collection = client.GetResponseInputItemsAsync(
            new ResponseItemCollectionOptions("resp_test"));

        ClientResult page = null;
        await foreach (ClientResult candidate in collection.GetRawPagesAsync())
        {
            page = candidate;
            break;
        }
        Assert.That(page, Is.Not.Null);
        Assert.That(collection.GetContinuationToken(page), Is.Not.Null);
    }

    private static ResponsesClient CreateClient(string pageJson, bool isAsync)
    {
        ResponsesClientOptions options = new()
        {
            Transport = new MockPipelineTransport(_ =>
                new MockPipelineResponse(200).WithContent(BinaryContent.Create(BinaryData.FromString(pageJson))))
            {
                ExpectSyncPipeline = !isAsync
            }
        };
        return new ResponsesClient(new ApiKeyCredential("fake-key"), options);
    }
}
