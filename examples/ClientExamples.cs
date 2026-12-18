using NUnit.Framework;
using OpenAI.Audio;
using OpenAI.Chat;
using OpenAI.Embeddings;
using OpenAI.Files;
using OpenAI.Images;
using OpenAI.Realtime;
using OpenAI.Responses;
using System;

namespace OpenAI.Examples.Miscellaneous;

public partial class ClientExamples
{
    [Test]
    public void CreateChatClient()
    {
        ChatClient client = new("gpt-6.2-sol", Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
    }

    [Test]
    public void CreateEmbeddingClient()
    {
        EmbeddingClient client = new("text-embedding-3-small", Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
    }

    [Test]
    public void CreateImageClient()
    {
        ImageClient client = new("gpt-image-2.6-flare", Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
    }

    [Test]
    public void CreateMultipleAudioClients()
    {
        OpenAIClient client = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
        AudioClient transcriptionClient = client.GetAudioClient("gpt-transcribe");
#pragma warning disable OPENAI002
        RealtimeClient speechClient = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
#pragma warning restore OPENAI002
    }

// This example uses experimental APIs which are subject to change. To use experimental APIs,
// please acknowledge their experimental status by suppressing the corresponding warning.
#pragma warning disable OPENAI001

    [Test]
    public void CreateResponsesAndFileClients()
    {
        OpenAIClient openAIClient = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
        OpenAIFileClient fileClient = openAIClient.GetOpenAIFileClient();
        ResponsesClient responsesClient = openAIClient.GetResponsesClient();
    }

#pragma warning restore OPENAI001

}
