using NUnit.Framework;
using OpenAI.Images;
using OpenAI.Realtime;
using OpenAI.Responses;
using System;
using System.IO;
using System.Threading.Tasks;

namespace OpenAI.Examples.Miscellaneous;

#pragma warning disable OPENAI001, OPENAI002

public partial class CombinationExamples
{
    [Test]
    public async Task AlpacaArtAssessor()
    {
        OpenAIClient client = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
        await GenerateAndReviewAsync(client,
            "A majestic alpaca on a mountain ridge, backed by a blue sky with sparse clouds.",
            "In two sentences, critique this image as a grumpy art critic.");
    }

    [Test]
    public async Task CuriousCreatureCreator()
    {
        OpenAIClient client = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
        ResponseResult idea = await client.GetResponsesClient().CreateResponseAsync(
            "gpt-6.2-sol", "Describe an imaginary household pet with a touch of magic in one sentence.");
        string description = idea.GetOutputText();
        Console.WriteLine(description);

        await Task.WhenAll(
            NarrateAsync(description),
            GenerateAndReviewAsync(client, description, "Praise this image in two sentences."));
    }

    private static async Task GenerateAndReviewAsync(OpenAIClient client, string prompt, string question)
    {
        ImageClient images = client.GetImageClient("gpt-image-2.6-flare");
        GeneratedImage image = await images.GenerateImageAsync(prompt);
        string path = $"{Guid.NewGuid()}.png";
        await File.WriteAllBytesAsync(path, image.ImageBytes.ToArray());
        Console.WriteLine($"Saved image to {path}");

        ResponseItem message = ResponseItem.CreateUserMessageItem([
            ResponseContentPart.CreateInputTextPart(question),
            ResponseContentPart.CreateInputImagePart(BinaryData.FromBytes(image.ImageBytes.ToMemory(), "image/png"))
        ]);
        ResponseResult review = await client.GetResponsesClient().CreateResponseAsync(
            new CreateResponseOptions("gpt-6.2-sol", [message]));
        string text = review.GetOutputText();
        Console.WriteLine(text);
        await NarrateAsync(text);
    }

    private static async Task NarrateAsync(string text)
    {
        RealtimeClient speech = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
        string path = $"{Guid.NewGuid()}.pcm";
        using FileStream output = File.Create(path);
        await AudioExamples.SynthesizeSpeechAsync(speech, text, output);
        Console.WriteLine($"Saved 24 kHz PCM16 audio to {path}");
    }
}

#pragma warning restore OPENAI001, OPENAI002
