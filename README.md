# OpenAI .NET API library

[![NuGet stable version](https://img.shields.io/nuget/v/openai.svg)](https://www.nuget.org/packages/OpenAI)

The OpenAI .NET library provides convenient access to the OpenAI REST API from .NET applications.

It is generated from our [OpenAPI specification](https://github.com/openai/openai-openapi) in collaboration with Microsoft.

## Table of Contents

- [Getting started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Install the NuGet package](#install-the-nuget-package)
  - [Experimental APIs](#experimental-apis)
- [Using the client library](#using-the-client-library)
  - [Namespace organization](#namespace-organization)
  - [Using the async API](#using-the-async-api)
  - [Using the `OpenAIClient` class](#using-the-openaiclient-class)
- [How to use dependency injection](#how-to-use-dependency-injection)
- [How to use chat completions with streaming](#how-to-use-chat-completions-with-streaming)
- [How to use chat completions with tools and function calling](#how-to-use-chat-completions-with-tools-and-function-calling)
- [How to use chat completions with structured outputs](#how-to-use-chat-completions-with-structured-outputs)
- [How to use chat completions with audio](#how-to-use-chat-completions-with-audio)
- [How to use responses with streaming and reasoning](#how-to-use-responses-with-streaming-and-reasoning)
- [How to use responses with structured outputs](#how-to-use-responses-with-structured-outputs)
- [How to use responses with file search](#how-to-use-responses-with-file-search)
- [How to use responses with web search](#how-to-use-responses-with-web-search)
- [How to create decisions](#how-to-create-decisions)
- [How to generate text embeddings](#how-to-generate-text-embeddings)
- [How to generate images](#how-to-generate-images)
- [How to transcribe audio](#how-to-transcribe-audio)
- [Migrating Assistants examples to Responses](#migrating-assistants-examples-to-responses)
- [How to work with Azure OpenAI](#how-to-work-with-azure-openai)
- [Advanced scenarios](#advanced-scenarios)
  - [Using mutual TLS](#using-mutual-tls)
  - [Using protocol methods](#using-protocol-methods)
  - [Mock a client for testing](#mock-a-client-for-testing)
  - [Automatically retrying errors](#automatically-retrying-errors)
  - [Observability](#observability)

## Getting started

### Prerequisites

To call the OpenAI REST API, you will need an API key. To obtain one, first [create a new OpenAI account](https://platform.openai.com/signup) or [log in](https://platform.openai.com/login). Next, navigate to the [API key page](https://platform.openai.com/account/api-keys) and select "Create new secret key", optionally naming the key. Make sure to save your API key somewhere safe and do not share it with anyone.

### Install the NuGet package

Add the client library to your .NET project by installing the [NuGet](https://www.nuget.org/) package via your IDE or by running the following command in the .NET CLI:

```cli
dotnet add package OpenAI
```

Note that the code examples included below were written using [.NET 10](https://dotnet.microsoft.com/download/dotnet/10.0). The OpenAI .NET library is compatible with all .NET Standard 2.0 applications, but the syntax used in some of the code examples in this document may depend on newer language features.

### Experimental APIs

Some client APIs are marked with `[Experimental]` while their .NET design is still evolving. Using one produces a compiler error that you must explicitly suppress for its diagnostic ID. See [Preview APIs](https://learn.microsoft.com/dotnet/fundamentals/apicompat/preview-apis) for .NET guidance and [Feature lifecycle](./docs/FeatureLifecycle.md) for how OpenAI .NET APIs are introduced and promoted to stable.

## Using the client library

The public API listings for this library can be found in the [`api/`](https://github.com/openai/openai-dotnet/tree/main/api) folder (organized by target framework), and there are many [code examples](https://github.com/openai/openai-dotnet/tree/main/examples) to help. To generate text, use `ResponsesClient` from `OpenAI.Responses`. The Responses client and types use the experimental diagnostic `OPENAI001`.

```C# Snippet:ReadMe_Responses_Basic
#pragma warning disable OPENAI001 // Responses is experimental.
ResponsesClient client = new(apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY"));

ResponseResult response = client.CreateResponse("gpt-6.2-sol", "Say 'this is a test.'");
Console.WriteLine(response.GetOutputText());
#pragma warning restore OPENAI001
```

While you can pass your API key directly as a string, it is highly recommended that you keep it in a secure location and instead access it via an environment variable or configuration file as shown above to avoid storing it in source control.

### Using a custom base URL and API key

If you need to connect to an alternative API endpoint (for example, a proxy or self-hosted OpenAI-compatible LLM), you can specify a custom base URL and API key using the `ApiKeyCredential` and `ResponsesClientOptions`.

```C# Snippet:ReadMe_CustomUrl
ResponsesClient client = new(
    credential: new ApiKeyCredential(Environment.GetEnvironmentVariable("OPENAI_API_KEY")),
    options: new ResponsesClientOptions()
    {
        Endpoint = new Uri("https://YOUR_BASE_URL")
    });
```

Set `Endpoint` to the base URI of a deployment that supports the Responses API.

### Namespace organization

The library is organized into namespaces by feature areas in the OpenAI REST API. Each namespace contains a corresponding client class.

| Namespace                     | Client class                 |
| ------------------------------|------------------------------|
| `OpenAI.Assistants`           | `AssistantClient`            |
| `OpenAI.Audio`                | `AudioClient`                |
| `OpenAI.Batch`                | `BatchClient`                |
| `OpenAI.Chat`                 | `ChatClient`                 |
| `OpenAI.Decisions`            | `DecisionsClient`            |
| `OpenAI.Embeddings`           | `EmbeddingClient`            |
| `OpenAI.Evals`                | `EvaluationClient`           |
| `OpenAI.FineTuning`           | `FineTuningClient`           |
| `OpenAI.Files`                | `OpenAIFileClient`           |
| `OpenAI.Images`               | `ImageClient`                |
| `OpenAI.Models`               | `OpenAIModelClient`          |
| `OpenAI.Moderations`          | `ModerationClient`           |
| `OpenAI.Realtime`             | `RealtimeClient`             |
| `OpenAI.Responses`            | `ResponsesClient`            |
| `OpenAI.VectorStores`         | `VectorStoreClient`          |

### Using the async API

Use `CreateResponseAsync` to await a Responses API request.

```C# Snippet:ReadMe_Responses_Async
ResponseResult response = await client.CreateResponseAsync("gpt-6.2-sol", "Say 'this is a test.'");
```

### Using the `OpenAIClient` class

In addition to the namespaces mentioned above, there is also the parent `OpenAI` namespace itself:

```csharp
using OpenAI;
```

This namespace contains the `OpenAIClient` class, which offers certain conveniences when you need to work with multiple feature area clients. Specifically, you can use an instance of this class to create instances of the other clients and have them share the same implementation details, which might be more efficient.

You can create an `OpenAIClient` by specifying the API key that all clients will use for authentication:

```C# Snippet:ReadMe_OpenAIClient_Create
OpenAIClient client = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
```

Use `GetAudioClient` to transcribe files. Create a `RealtimeClient` with your API key to [synthesize speech over Realtime](examples/Audio/Example01_SimpleTextToSpeechAsync.cs). The Realtime client uses the `OpenAI.Realtime` namespace and [experimental API](#experimental-apis) warning `OPENAI002`. Choose the speech model when starting a session.

```C# Snippet:ReadMe_OpenAIClient_GetAudioClient
AudioClient transcriptionClient = client.GetAudioClient("gpt-transcribe");
RealtimeClient speechClient = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
```

## How to use dependency injection

The OpenAI clients are **thread-safe** and can be safely registered as **singletons** in ASP.NET Core's Dependency Injection container. This maximizes resource efficiency and HTTP connection reuse. In your *Program.cs* file, register the `ResponsesClient`. Import `OpenAI.Responses` and suppress `SCME0002` for the configuration API and `OPENAI001` for the Responses types. Set `Clients__ResponsesClient__Credential__CredentialSource` to `ApiKeyCredential` and supply your API key through `Clients__ResponsesClient__Credential__Key` in the application environment.

```C# Snippet:ReadMe_DependencyInjection_Register
builder.AddResponsesClient("Clients:ResponsesClient");
```

Then inject and use the client in your controllers or services:

```C# Snippet:ReadMe_DependencyInjection_Controller
[ApiController]
[Route("api/[controller]")]
public class ResponsesController : ControllerBase
{
    private readonly ResponsesClient _client;

    public ResponsesController(ResponsesClient client)
    {
        _client = client;
    }

    [HttpPost("create")]
    public async Task<IActionResult> CreateResponse([FromBody] string message)
    {
        ResponseResult response = await _client.CreateResponseAsync("gpt-6.2-sol", message);
        return Ok(new { response = response.GetOutputText() });
    }
}
```

> For a complete ASP.NET Core sample project, see the [dependency injection sample](examples/aspnet-core/README.md).

## How to use chat completions with streaming

With `OpenAI.Chat.ChatClient`, use [`CompleteChatStreaming`](examples/Chat/Example02_SimpleChatStreaming.cs) or [`CompleteChatStreamingAsync`](examples/Chat/Example02_SimpleChatStreamingAsync.cs) to read text as it arrives.

## How to use chat completions with tools and function calling

The [Chat function calling example](examples/Chat/Example03_FunctionCalling.cs) uses `gpt-6-luna` with reasoning disabled. Add the assistant message to the conversation, return a `ToolChatMessage` for each tool call ID, and send the updated history back to the model.

## How to use chat completions with structured outputs

Set `ChatCompletionOptions.ResponseFormat` to a [JSON schema](examples/Chat/Example06_StructuredOutputs.cs). For the Responses API, see [structured outputs](#how-to-use-responses-with-structured-outputs).

## How to use chat completions with audio

Use `gpt-audio-1.5` for chat completions with audio input and output.

This example demonstrates:
  1. Supplying user audio input on a chat completion request
  1. Requesting model audio output from the chat completion operation
  1. Retrieving audio output from a `ChatCompletion` instance
  1. Using past audio output as `ChatMessage` conversation history

```C# Snippet:ReadMe_ChatAudio
#pragma warning disable OPENAI001 // Chat audio is experimental.
ChatClient client = new("gpt-audio-1.5", Environment.GetEnvironmentVariable("OPENAI_API_KEY"));

// Input audio is provided to a request by adding an audio content part to a user message
string audioFilePath = Path.Combine("Assets", "realtime_whats_the_weather_pcm16_24khz_mono.wav");
byte[] audioFileRawBytes = File.ReadAllBytes(audioFilePath);
BinaryData audioData = BinaryData.FromBytes(audioFileRawBytes);

List<ChatMessage> messages =
[
    new UserChatMessage(ChatMessageContentPart.CreateInputAudioPart(audioData, ChatInputAudioFormat.Wav)),
];

// Output audio is requested by configuring ChatCompletionOptions to include the appropriate
// ResponseModalities values and corresponding AudioOptions.
ChatCompletionOptions options = new()
{
    ResponseModalities = ChatResponseModalities.Text | ChatResponseModalities.Audio,
    AudioOptions = new(ChatOutputAudioVoice.Alloy, ChatOutputAudioFormat.Mp3),
};

ChatCompletion completion = client.CompleteChat(messages, options);

void PrintAudioContent()
{
    if (completion.OutputAudio is ChatOutputAudio outputAudio)
    {
        Console.WriteLine($"Response audio transcript: {outputAudio.Transcript}");
        string outputFilePath = $"{outputAudio.Id}.mp3";
        using (FileStream outputFileStream = File.OpenWrite(outputFilePath))
        {
            outputFileStream.Write(outputAudio.AudioBytes);
        }

        Console.WriteLine($"Response audio written to file: {outputFilePath}");
        Console.WriteLine($"Valid on followup requests until: {outputAudio.ExpiresOn}");
    }
}

PrintAudioContent();

// To refer to past audio output, create an assistant message from the earlier ChatCompletion, use the earlier
// response content part, or use ChatMessageContentPart.CreateAudioPart(string) to manually instantiate a part.
messages.Add(new AssistantChatMessage(completion));
messages.Add("Can you say that like a pirate?");

completion = client.CompleteChat(messages, options);

PrintAudioContent();
#pragma warning restore OPENAI001
```

Streaming is highly parallel: `StreamingChatCompletionUpdate` instances can include a `OutputAudioUpdate` that may
contain any of:

- The `Id` of the streamed audio content, which can be referenced by subsequent `AssistantChatMessage` instances via `ChatAudioReference` once the streaming response is complete; this may appear across multiple `StreamingChatCompletionUpdate` instances but will always be the same value when present
- The `ExpiresAt` value that describes when the `Id` will no longer be valid for use with `ChatAudioReference` in subsequent requests; this typically appears once and only once, in the final `StreamingOutputAudioUpdate`
- Incremental `TranscriptUpdate` and/or `AudioBytesUpdate` values, which can incrementally consumed and, when concatenated, form the complete audio transcript and audio output for the overall response; many of these typically appear

## How to use responses with streaming and reasoning

```C# Snippet:ReadMe_ResponsesStreaming
ResponsesClient client = new(
    apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY"));

CreateResponseOptions options = new()
{
    Model = "gpt-6.2-sol",
    ReasoningOptions = new ResponseReasoningOptions()
    {
        ReasoningEffortLevel = ResponseReasoningEffortLevel.High,
    },
};

options.InputItems.Add(ResponseItem.CreateUserMessageItem("What's the optimal strategy to win at poker?"));
ResponseResult response = await client.CreateResponseAsync(options);

CreateResponseOptions streamingOptions = new()
{
    Model = "gpt-6.2-sol",
    ReasoningOptions = new ResponseReasoningOptions()
    {
        ReasoningEffortLevel = ResponseReasoningEffortLevel.High,
    },
    StreamingEnabled = true,
};

streamingOptions.InputItems.Add(ResponseItem.CreateUserMessageItem("What's the optimal strategy to win at poker?"));

await foreach (StreamingResponseUpdate update
    in await client.CreateResponseStreamingAsync(streamingOptions))
{
    if (update is StreamingResponseOutputItemAddedUpdate itemUpdate
        && itemUpdate.Item is ReasoningResponseItem reasoningItem)
    {
        Console.WriteLine($"[Reasoning] ({reasoningItem.Status})");
    }
    else if (update is StreamingResponseOutputItemDoneUpdate itemDone
        && itemDone.Item is ReasoningResponseItem reasoningDone)
    {
        Console.WriteLine($"[Reasoning DONE] ({reasoningDone.Status})");
    }
    else if (update is StreamingResponseOutputTextDeltaUpdate delta)
    {
        Console.Write(delta.Delta);
    }
}
```

## How to use responses with structured outputs

Set `TextOptions.TextFormat` to a JSON Schema to generate structured output.

```C# Snippet:ReadMe_StructuredOutputs
ResponsesClient client = new(apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY"));

CreateResponseOptions options = new()
{
    Model = "gpt-6.2-sol",
    TextOptions = new ResponseTextOptions
    {
        TextFormat = ResponseTextFormat.CreateJsonSchemaFormat(
            jsonSchemaFormatName: "location",
            jsonSchema: BinaryData.FromString("""
                {
                    "type": "object",
                    "properties": {
                        "city": { "type": "string" }
                    },
                    "required": ["city"],
                    "additionalProperties": false
                }
                """),
            jsonSchemaIsStrict: true),
    },
};
options.InputItems.Add(ResponseItem.CreateUserMessageItem("Extract the city: The meeting is in Lisbon."));

ResponseResult response = client.CreateResponse(options);
Console.WriteLine(response.GetOutputText());
```

See the [Structured Outputs guide](https://developers.openai.com/api/docs/guides/structured-outputs) for supported schemas and how to handle refusals. For tools that call your own code, see how to [identify function calls](docs/guides/tools/responses/function_calling.cs) and [return a result for each call](examples/Responses/Example03_FunctionCalling.cs). The latter example builds against this repository. With NuGet 2.15.0, pass the output string directly to `new FunctionCallOutputResponseItem(callId, output)`.

## How to use responses with file search

Replace `vs-123` with the ID of a [vector store](https://developers.openai.com/api/docs/guides/tools-file-search) after its files finish indexing.

```C# Snippet:ReadMe_ResponsesFileSearch
ResponsesClient client = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
string vectorStoreId = "vs-123";

ResponseTool fileSearchTool
    = ResponseTool.CreateFileSearchTool(vectorStoreIds: [vectorStoreId]);

CreateResponseOptions options = new()
{
    Model = "gpt-6.2-sol",
    Tools = { fileSearchTool }
};

options.InputItems.Add(ResponseItem.CreateUserMessageItem("According to available files, what's the secret number?"));
ResponseResult response = await client.CreateResponseAsync(options);

foreach (ResponseItem outputItem in response.OutputItems)
{
    if (outputItem is FileSearchCallResponseItem fileSearchCall)
    {
        Console.WriteLine($"[file_search] ({fileSearchCall.Status}): {fileSearchCall.Id}");
        foreach (string query in fileSearchCall.Queries)
        {
            Console.WriteLine($"  - {query}");
        }
    }
    else if (outputItem is MessageResponseItem message)
    {
        Console.WriteLine($"[{message.Role}] {message.Content.FirstOrDefault()?.Text}");
    }
}
```

## How to use responses with web search

```C# Snippet:ReadMe_ResponsesWebSearch
ResponsesClient client = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));

CreateResponseOptions options = new()
{
    Model = "gpt-6.2-sol",
    Tools = { ResponseTool.CreateWebSearchTool() },
};

options.InputItems.Add(ResponseItem.CreateUserMessageItem("What's a happy news headline from today?"));
ResponseResult response = await client.CreateResponseAsync(options);

foreach (ResponseItem item in response.OutputItems)
{
    if (item is WebSearchCallResponseItem webSearchCall)
    {
        Console.WriteLine($"[Web search invoked]({webSearchCall.Status}) {webSearchCall.Id}");
    }
    else if (item is MessageResponseItem message)
    {
        Console.WriteLine($"[{message.Role}] {message.Content?.FirstOrDefault()?.Text}");
    }
}
```

## How to create decisions

The Decisions API evaluates predicate, choice, and score questions against supplied input. The .NET APIs remain experimental (`OPENAI001`), even though the REST API is generally available.

```C# Snippet:ReadMe_Decisions
DecisionsClient client = new(Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
DecisionCreationOptions options = new()
{
    Model = "gpt-6-luna",
    InputItems =
    {
        new DecisionsUserMessageItem
        {
            Content =
            {
                new DecisionsInputTextContentPart("The order total is $42."),
            },
        },
    },
    Questions =
    {
        new DecisionsPredicateQuestion
        {
            Name = "positive_total",
            Instructions =
            {
                new DecisionsInputTextInstructionsPart { Text = "The order total is positive." },
            },
        },
    },
};

DecisionResource decision = await client.CreateDecisionAsync(options);
DecisionsPredicateAnswer answer = (DecisionsPredicateAnswer)decision.Answers[0];
Console.WriteLine(answer.Probability);
```

See the [Decisions API guide](https://developers.openai.com/api/docs/guides/decisions) for service behavior and constraints.

## How to generate text embeddings

In this example, you want to create a trip-planning website that allows customers to write a prompt describing the kind of hotel that they are looking for and then offers hotel recommendations that closely match this description. To achieve this, it is possible to use text embeddings to measure the relatedness of text strings. In summary, you can get embeddings of the hotel descriptions, store them in a vector database, and use them to build a search index that you can query using the embedding of a given customer's prompt.

To generate a text embedding, use `EmbeddingClient` from the `OpenAI.Embeddings` namespace:

```C# Snippet:ReadMe_Embeddings
string description = "Best hotel in town if you like luxury hotels. They have an amazing infinity pool, a spa,"
    + " and a really helpful concierge. The location is perfect -- right downtown, close to all the tourist"
    + " attractions. We highly recommend this hotel.";

OpenAIEmbedding embedding = client.GenerateEmbedding(description);
ReadOnlyMemory<float> vector = embedding.ToFloats();
```

Notice that the resulting embedding is a list (also called a vector) of floating point numbers represented as an instance of `ReadOnlyMemory<float>`. By default, the length of the embedding vector will be 1536 when using the `text-embedding-3-small` model or 3072 when using the `text-embedding-3-large` model. Generally, larger embeddings perform better, but using them also tends to cost more in terms of compute, memory, and storage. You can reduce the dimensions of the embedding by creating an instance of the `EmbeddingGenerationOptions` class, setting the `Dimensions` property, and passing it as an argument in your call to the `GenerateEmbedding` method:

```C# Snippet:ReadMe_Embeddings_WithDimensions
string description = "Best hotel in town if you like luxury hotels.";
EmbeddingGenerationOptions options = new() { Dimensions = 512 };

OpenAIEmbedding embedding = client.GenerateEmbedding(description, options);
```

## How to generate images

In this example, you want to build an app to help interior designers prototype new ideas based on the latest design trends. As part of the creative process, an interior designer can use this app to generate images for inspiration simply by describing the scene in their head as a prompt. As expected, high-quality, strikingly dramatic images with finer details deliver the best results for this application.

To generate an image, use `ImageClient` from the `OpenAI.Images` namespace:

```C# Snippet:ReadMe_Images_CreateClient
ImageClient client = new("gpt-image-2.6-flare", Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
```

Describe the scene in the prompt and choose a supported quality and size. GPT Image returns the image bytes directly. The default output format is PNG.

```C# Snippet:ReadMe_Images_Options
string prompt = "The concept for a living room that blends Scandinavian simplicity with Japanese minimalism for"
    + " a serene and cozy atmosphere. It's a space that invites relaxation and mindfulness, with natural light"
    + " and fresh air. Using neutral tones, including colors like white, beige, gray, and black, that create a"
    + " sense of harmony. Featuring sleek wood furniture with clean lines and subtle curves to add warmth and"
    + " elegance. Plants and flowers in ceramic pots adding color and life to a space. They can serve as focal"
    + " points, creating a connection with nature. Soft textiles and cushions in organic fabrics adding comfort"
    + " and softness to a space. They can serve as accents, adding contrast and texture.";

#pragma warning disable OPENAI001 // HighQuality is experimental.
ImageGenerationOptions options = new()
{
    Quality = GeneratedImageQuality.HighQuality,
    Size = GeneratedImageSize.W1024xH1024
};
#pragma warning restore OPENAI001
```

Finally, call the `ImageClient`'s `GenerateImage` method by passing the prompt and the `ImageGenerationOptions` instance as arguments:

```C# Snippet:ReadMe_Images_Generate
GeneratedImage image = client.GenerateImage(prompt, options);
BinaryData bytes = image.ImageBytes;
```

For illustrative purposes, you could then save the generated image to local storage:

```C# Snippet:ReadMe_Images_Save
using FileStream stream = File.OpenWrite($"{Guid.NewGuid()}.png");
bytes.ToStream().CopyTo(stream);
```

## How to transcribe audio

Use `AudioClient` from `OpenAI.Audio` to get the text of a recording. This example uses [a short MP3](examples/Assets/audio_houseplant_care.mp3). The model returns plain transcription text without word timestamps or speaker labels.

```C# Snippet:ReadMe_Audio_Transcribe
AudioClient client = new("gpt-transcribe", Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
string audioFilePath = Path.Combine("Assets", "audio_houseplant_care.mp3");
AudioTranscription transcription = client.TranscribeAudio(audioFilePath);
Console.WriteLine(transcription.Text);
```

For live translation, see the [Realtime translation example](examples/Audio/Example04_SimpleTranslationAsync.cs).

## Migrating Assistants examples to Responses

The Assistants API has shut down. Use [Responses](https://developers.openai.com/api/docs/guides/migrate-to-responses) for model calls and [Conversations](examples/Conversations) for stored conversation state.

| Previous task | Current example |
| --- | --- |
| Search files and run application functions | [Index a document, search it and handle each function call](examples/Responses/Example11_FileSearchWithToolsAsync.cs) |
| Run code in a sandbox | [Code interpreter](https://developers.openai.com/api/docs/guides/tools-code-interpreter) |
| Describe an image incrementally | [Stream a vision response](examples/Responses/Example09_StreamingVisionAsync.cs) |

## How to work with Azure OpenAI

Switching from OpenAI to Azure OpenAI is simple, and in most cases requires little to no code changes. To get started quickly, check out the starter kit at https://aka.ms/openai/start. If you want to understand how endpoint switching works, you can also read: https://aka.ms/openai/switch.

### Secure Access with Microsoft Entra ID (No API Keys)
The starter kit includes examples showing how to call Azure OpenAI securely using Microsoft Entra ID instead of API keys. This is the recommended approach for production scenarios. Here’s a direct link to the .NET sample using Entra ID in the starter kit: https://github.com/Azure-Samples/azure-openai-starter/blob/main/src/dotnet/responses_example_entra.cs

Below is the core pattern using the OpenAI SDK for .NET with Azure OpenAI + Entra ID:

```C# Snippet:ReadMe_AzureOpenAI
var endpoint = Environment.GetEnvironmentVariable("AZURE_OPENAI_ENDPOINT")
    ?? throw new InvalidOperationException("AZURE_OPENAI_ENDPOINT is required.");

var client = new ResponsesClient(
    new BearerTokenPolicy(new DefaultAzureCredential(), "https://ai.azure.com/.default"),
    new ResponsesClientOptions { Endpoint = new Uri($"{endpoint}/openai/v1/") }
);

var response = await client.CreateResponseAsync("gpt-5-mini", "Hello world!");
Console.WriteLine(response.Value.GetOutputText());
```

### Why this works

- One OpenAI SDK: You use the official OpenAI SDK for .NET. Azure OpenAI is just a different endpoint you point the client library to.
- Unified /openai/v1/ endpoint: Azure OpenAI uses the same path shape as OpenAI, so most client code can stay unchanged.
- Enterprise-ready auth: Azure Identity SDK with Microsoft Entra ID lets you access Azure OpenAI without storing secrets.
- Drop‑in model switching: Swap "gpt-5-mini" or any other model as long as the Azure model deployment has the same name as the model.

## Advanced scenarios

### Using mutual TLS

The API mTLS beta combines your API key with a client certificate. For how request authentication works, certificate requirements, activation, and supported API operations, see the [OpenAI Mutual TLS Beta Program](https://help.openai.com/en/articles/10876024-openai-mutual-tls-beta-program). To upload and activate the issuing CA programmatically, see the [Certificates API reference](https://developers.openai.com/api/reference/resources/admin/subresources/organization/subresources/certificates/).

Upload and activate the CA certificate that signs the client leaf; keep the leaf certificate and its private key in the PFX used by the application. Certificate-chain support is available by request and must be enabled for your organization. Without it, the leaf must be signed directly by the uploaded CA. When chain support is enabled, the PFX/PKCS#12 file must contain exactly one certificate with a private key—the leaf—and every intermediate certificate needed to build a chain to the uploaded CA.

Configure that bundle on a `SocketsHttpHandler`, then provide its `HttpClient` to the SDK through `HttpClientPipelineTransport`. This example uses `X509CertificateLoader`, available in .NET 9 and later.

Choose the base URL that matches your data residency:

| Scope | Base URL |
| --- | --- |
| Global | `https://mtls.api.openai.com/v1` |
| EU Data Residency | `https://mtls-eu.api.openai.com/v1` |

```C# Snippet:ReadMe_MutualTls
string pfxPath = Environment.GetEnvironmentVariable("OPENAI_CLIENT_PFX_PATH")
    ?? throw new InvalidOperationException("OPENAI_CLIENT_PFX_PATH is required.");
string apiKey = Environment.GetEnvironmentVariable("OPENAI_API_KEY")
    ?? throw new InvalidOperationException("OPENAI_API_KEY is required.");

X509Certificate2Collection certificates =
    X509CertificateLoader.LoadPkcs12CollectionFromFile(
        pfxPath,
        Environment.GetEnvironmentVariable("OPENAI_CLIENT_PFX_PASSWORD"));

try
{
    X509Certificate2 clientCertificate =
        certificates.Single(certificate => certificate.HasPrivateKey);
    X509Certificate2Collection intermediateCertificates = new(
        certificates
            .Where(certificate => !certificate.HasPrivateKey)
            .ToArray());
    SslStreamCertificateContext certificateContext =
        SslStreamCertificateContext.Create(
            clientCertificate,
            intermediateCertificates,
            // Build the local chain without revocation network lookups.
            offline: true);

    SocketsHttpHandler handler = new()
    {
        // Do not automatically follow a redirect with a certificate-bearing handler.
        AllowAutoRedirect = false,
    };
    handler.SslOptions.ClientCertificateContext = certificateContext;

    using HttpClient httpClient = new(handler)
    {
        // Let the SDK pipeline enforce OpenAIClientOptions.NetworkTimeout.
        Timeout = System.Threading.Timeout.InfiniteTimeSpan,
    };
    OpenAIClientOptions options = new()
    {
        Endpoint = new Uri("https://mtls.api.openai.com/v1"),
        Transport = new HttpClientPipelineTransport(httpClient),
    };

    OpenAIClient client = new(
        new ApiKeyCredential(apiKey),
        options);

    ResponseResult response = await client
        .GetResponsesClient()
        .CreateResponseAsync("gpt-6.2-sol", "Reply with exactly: mTLS request succeeded.");
    Console.WriteLine(response.GetOutputText());
}
finally
{
    foreach (X509Certificate2 certificate in certificates)
    {
        certificate.Dispose();
    }
}
```

Keep the `HttpClient` alive for as long as the OpenAI client uses it, and create a new handler, transport, and client when rotating the certificate so new TLS connections use the replacement credentials. This transport recipe applies to HTTP clients created from `OpenAIClient`; it does not configure Realtime WebSocket connections.

See the [complete mTLS example](examples/MutualTls/README.md) for setup and a runnable end-to-end request.

### Using protocol methods

In addition to the client methods that use strongly-typed request and response objects, the .NET library also provides _protocol methods_ that enable more direct access to the REST API. Protocol methods are "binary in, binary out" accepting `BinaryContent` as request bodies and providing `BinaryData` as response bodies.

To call the `ResponsesClient.CreateResponse` protocol method, pass the request body as `BinaryContent`.

```C# Snippet:ReadMe_ProtocolMethods
ResponsesClient client = new(apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY"));

BinaryData input = BinaryData.FromBytes("""
    {
        "model": "gpt-6.2-sol",
        "input": "Say 'this is a test.'"
    }
    """u8.ToArray());

using BinaryContent content = BinaryContent.Create(input);
ClientResult result = client.CreateResponse(content);
BinaryData output = result.GetRawResponse().Content;

Console.WriteLine(output);
```

Notice how you can then call the resulting `ClientResult`'s `GetRawResponse` method and retrieve the response body as `BinaryData` via the `PipelineResponse`'s `Content` property.

### Mock a client for testing

The OpenAI .NET library has been designed to support mocking, providing key features such as:

- Client methods made virtual to allow overriding.
- Model factories to assist in instantiating API output models that lack public constructors.

To illustrate how mocking works, suppose you want to validate the behavior of the following method using the [Moq](https://github.com/devlooped/moq) library. Given the path to an audio file, it determines whether it contains a specified secret word:

```C# Snippet:ReadMe_Mocking_MethodUnderTest
bool ContainsSecretWord(AudioClient client, string audioFilePath, string secretWord)
{
    AudioTranscription transcription = client.TranscribeAudio(audioFilePath);
    return transcription.Text.Contains(secretWord);
}
```

Create mocks of `AudioClient` and `ClientResult<AudioTranscription>`, set up methods and properties that will be invoked, then test the behavior of the `ContainsSecretWord` method. Since the `AudioTranscription` class does not provide public constructors, it must be instantiated by the `OpenAIAudioModelFactory` static class:

```C# Snippet:ReadMe_Mocking_Test
// Instantiate mocks and the AudioTranscription object.
Mock<AudioClient> mockClient = new();
AudioTranscription transcription = OpenAIAudioModelFactory.AudioTranscription(text: "I swear I saw an apple flying yesterday!");

// Set up mocks' properties and methods.
mockClient
    .Setup(client => client.TranscribeAudio(It.IsAny<string>()))
    .Returns(ClientResult.FromValue(transcription, Mock.Of<PipelineResponse>()));

// Perform validation.
AudioClient client = mockClient.Object;
bool containsSecretWord = ContainsSecretWord(client, "<audioFilePath>", "apple");

Assert.That(containsSecretWord, Is.True);
```

All namespaces have their corresponding model factory to support mocking with the exception of the `OpenAI.Assistants` and `OpenAI.VectorStores` namespaces, for which model factories are coming soon.

### Automatically retrying errors

By default, the client classes will automatically retry the following errors up to three additional times using exponential backoff:

- 408 Request Timeout
- 429 Too Many Requests
- 500 Internal Server Error
- 502 Bad Gateway
- 503 Service Unavailable
- 504 Gateway Timeout

### Observability

OpenAI .NET library supports experimental distributed tracing and metrics with OpenTelemetry. Check out [Observability with OpenTelemetry](./docs/Observability.md) for more details.

### Telemetry and privacy

To help OpenAI understand which platforms the SDK runs on, requests include a small set of headers by default describing the library and the runtime that issued them:

| Header | Example |
| --- | --- |
| `X-Stainless-Lang` | `csharp` |
| `X-Stainless-Package-Version` | `2.12.0` |
| `X-Stainless-Runtime` | `dotnet` |
| `X-Stainless-Runtime-Version` | `8.0.11` |
| `X-Stainless-OS` | `Windows` |
| `X-Stainless-Arch` | `x64` |

These restate, in a machine-parseable form, information already present in the `User-Agent` header the library has always sent, plus the process CPU architecture. They contain no user names, machine names, file paths, or persistent identifiers, and nothing that is unique to you or to your installation: every value is derived locally, and two installations of the same package version on the same platform and runtime send byte-for-byte identical values.

To turn this off, set the `OPENAI_DISABLE_TELEMETRY` environment variable to `true`, or set the corresponding context switch in your application code before creating any clients:

```csharp
AppContext.SetSwitch("OpenAI.DisableTelemetry", true);
```

Opting out suppresses both these headers and the `User-Agent` header that the library adds. It does not affect the `Authorization`, `OpenAI-Organization`, or `OpenAI-Project` headers, and a `User-Agent` you supply yourself is still sent.

See [Telemetry and privacy](./docs/Observability.md#telemetry-and-privacy) for the full contract.
