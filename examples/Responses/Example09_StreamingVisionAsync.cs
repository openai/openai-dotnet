using NUnit.Framework;
using OpenAI.Responses;
using System;
using System.IO;
using System.Threading.Tasks;

namespace OpenAI.Examples;

#pragma warning disable OPENAI001

public partial class ResponseExamples
{
    [Test]
    public async Task Example09_StreamingVisionAsync()
    {
        ResponsesClient client = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
        byte[] image = await File.ReadAllBytesAsync(Path.Join("Assets", "images_dog_and_cat.png"));
        ResponseItem message = ResponseItem.CreateUserMessageItem([
            ResponseContentPart.CreateInputTextPart("Describe the animals in this image."),
            ResponseContentPart.CreateInputImagePart(BinaryData.FromBytes(image, "image/png"))
        ]);
        CreateResponseOptions options = new("gpt-6.2-sol", [message]) { StreamingEnabled = true };

        bool receivedText = false;
        await foreach (StreamingResponseUpdate update in await client.CreateResponseStreamingAsync(options))
        {
            switch (update)
            {
                case StreamingResponseOutputTextDeltaUpdate text:
                    Console.Write(text.Delta);
                    receivedText |= !string.IsNullOrWhiteSpace(text.Delta);
                    break;
                case StreamingResponseFailedUpdate failed:
                    string code = failed.Response?.Error?.Code.ToString() ?? "unknown error";
                    throw new InvalidOperationException($"Vision response failed: {code}");
                case StreamingResponseIncompleteUpdate incomplete:
                    string reason = incomplete.Response?.IncompleteStatusDetails?.Reason?.ToString() ?? "unknown reason";
                    throw new InvalidOperationException($"Vision response incomplete: {reason}");
                case StreamingResponseErrorUpdate error:
                    throw new InvalidOperationException($"Vision stream error: {error.Code ?? "unknown error"}");
                case StreamingResponseCompletedUpdate:
                    if (!receivedText)
                    {
                        throw new InvalidOperationException("The response contained no image description.");
                    }
                    return;
            }
        }
        throw new InvalidOperationException("The stream ended before the response completed.");
    }
}

#pragma warning restore OPENAI001
