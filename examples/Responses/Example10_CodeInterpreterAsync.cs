using NUnit.Framework;
using OpenAI.Containers;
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
    [Test]
    public async Task Example10_CodeInterpreterAsync()
    {
        ResponsesClient client = new(apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY"));

        List<ResponseItem> inputItems =
        [
            ResponseItem.CreateUserMessageItem("Create an Excel spreadsheet that contains the mathematical times tables from 1-12 and make it available for download."),
        ];

        CodeInterpreterToolContainer container = new(CodeInterpreterToolContainerConfiguration.CreateAutomaticContainerConfiguration());
        CodeInterpreterTool codeInterpreterTool = new(container);

        CreateResponseOptions options = new("gpt-6.2-sol", inputItems)
        {
            Tools = { codeInterpreterTool }
        };

        ResponseResult response = await client.CreateResponseAsync(options);

        ContainerFileCitationMessageAnnotation containerFileCitation = response.OutputItems
            .OfType<MessageResponseItem>()
            .SelectMany(message => message.Content)
            .Where(part => part.Kind == ResponseContentPartKind.OutputText)
            .SelectMany(part => part.OutputTextAnnotations)
            .OfType<ContainerFileCitationMessageAnnotation>()
            .FirstOrDefault(citation => citation.Filename.EndsWith(".xlsx", StringComparison.OrdinalIgnoreCase))
            ?? throw new InvalidOperationException("The response did not include a spreadsheet.");

        // Download the file from the container and save it.
        ContainerClient containerClient = new(apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY"));
        BinaryData fileBytes = await containerClient.DownloadContainerFileAsync(containerFileCitation.ContainerId, containerFileCitation.FileId);
        using FileStream stream = new($"times-tables-{Guid.NewGuid()}.xlsx", FileMode.CreateNew);
        stream.Write(fileBytes.ToMemory().Span);
    }
}

#pragma warning restore OPENAI001