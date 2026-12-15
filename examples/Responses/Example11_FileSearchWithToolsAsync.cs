using NUnit.Framework;
using OpenAI.Conversations;
using OpenAI.Files;
using OpenAI.Responses;
using OpenAI.VectorStores;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Examples;

#pragma warning disable OPENAI001

public partial class ResponseExamples
{
    [Test]
    public async Task Example11_FileSearchWithToolsAsync()
    {
        OpenAIClient client = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
        OpenAIFileClient files = client.GetOpenAIFileClient();
        VectorStoreClient stores = client.GetVectorStoreClient();
        OpenAIFile file = await files.UploadFileAsync(
            BinaryData.FromString("The San Francisco office is on the third floor. The Seattle office is on the fifth floor."),
            "offices.txt", FileUploadPurpose.UserData);
        try
        {
            VectorStore store = await stores.CreateVectorStoreAsync(new VectorStoreCreationOptions
            {
                FileIds = { file.Id }
            });
            try
            {
                using CancellationTokenSource timeout = new(TimeSpan.FromMinutes(1));
                // The store can be created before the file appears in its counts.
                while (store.FileCounts.Total == 0 || store.FileCounts.InProgress > 0)
                {
                    await Task.Delay(TimeSpan.FromSeconds(1), timeout.Token);
                    store = await stores.GetVectorStoreAsync(store.Id, timeout.Token);
                }
                if (store.FileCounts.Completed != 1)
                {
                    throw new InvalidOperationException("The office directory could not be indexed.");
                }

                ConversationClient conversations = client.GetConversationClient();
                ConversationResource conversation = await conversations.CreateConversationAsync(
                    new ConversationCreationOptions());
                try
                {
                    await FindOfficeAsync(client.GetResponsesClient(), store.Id, conversation.Id);
                }
                finally
                {
                    await conversations.DeleteConversationAsync(conversation.Id);
                }
            }
            finally
            {
                await stores.DeleteVectorStoreAsync(store.Id);
            }
        }
        finally
        {
            await files.DeleteFileAsync(file.Id);
        }
    }

    private static async Task FindOfficeAsync(ResponsesClient client, string storeId, string conversationId)
    {
        // Replace the sample location with the result of your application's location service.
        static string GetCurrentLocation() => "San Francisco";
        FunctionTool locationTool = ResponseTool.CreateFunctionTool(
            functionName: nameof(GetCurrentLocation),
            functionDescription: "Get the user's current city",
            functionParameters: null,
            strictModeEnabled: false);
        List<ResponseItem> items = [ResponseItem.CreateUserMessageItem(
            "Call GetCurrentLocation, then search the office directory. Which floor is my local office on?")];

        for (int turn = 0; turn < 5; turn++)
        {
            ResponseResult response = await client.CreateResponseAsync(new CreateResponseOptions("gpt-6.2-sol", items)
            {
                ConversationOptions = new(conversationId),
                Tools = { locationTool, ResponseTool.CreateFileSearchTool(vectorStoreIds: [storeId]) }
            });
            if (response.Status != ResponseStatus.Completed)
            {
                string status = response.Status?.ToString() ?? "missing";
                throw new InvalidOperationException($"Office lookup did not complete. Status: {status}");
            }

            FunctionCallResponseItem[] calls = response.OutputItems.OfType<FunctionCallResponseItem>().ToArray();
            if (calls.Length == 0)
            {
                string answer = response.GetOutputText();
                if (string.IsNullOrWhiteSpace(answer))
                {
                    throw new InvalidOperationException("The office lookup returned no answer.");
                }
                Console.WriteLine(answer);
                return;
            }

            // The conversation stores prior turns. Send just the new outputs, one per call.
            items.Clear();
            foreach (FunctionCallResponseItem call in calls)
            {
                if (call.FunctionName != nameof(GetCurrentLocation))
                {
                    throw new InvalidOperationException($"Unexpected function: {call.FunctionName}");
                }
                string city = GetCurrentLocation();
                // OpenAI 2.15.0 takes a string here. With that version, use
                // items.Add(new FunctionCallOutputResponseItem(call.CallId, city));
                items.Add(new FunctionCallOutputResponseItem(call.CallId,
                    [ResponseContentPart.CreateInputTextPart(city)]));
            }
        }
        throw new InvalidOperationException("The model exceeded the tool-call limit.");
    }
}

#pragma warning restore OPENAI001
