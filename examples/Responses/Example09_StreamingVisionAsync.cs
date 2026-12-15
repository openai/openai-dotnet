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
        byte[] image = await File.ReadAllBytesAsync(Path.Combine("Assets", "images_dog_and_cat.png"));
        ResponseItem message = ResponseItem.CreateUserMessageItem([
            ResponseContentPart.CreateInputTextPart("Describe the animals in this image."),
            ResponseContentPart.CreateInputImagePart(BinaryData.FromBytes(image, "image/png"))
        ]);
        CreateResponseOptions options = new("gpt-6.2-sol", [message]) { StreamingEnabled = true };

        await foreach (StreamingResponseUpdate update in await client.CreateResponseStreamingAsync(options))
        {
            if (update is StreamingResponseOutputTextDeltaUpdate text)
            {
                Console.Write(text.Delta);
            }
        }
    }
}

#pragma warning restore OPENAI001
