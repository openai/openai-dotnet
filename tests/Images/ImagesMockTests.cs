using Microsoft.ClientModel.TestFramework;
using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;
using OpenAI.Images;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Images;

[Parallelizable(ParallelScope.All)]
[Category("Images")]
[Category("Smoke")]
public class ImagesMockTests : ClientTestBase
{
    private static readonly ApiKeyCredential s_fakeCredential = new ApiKeyCredential("key");

    public ImagesMockTests(bool isAsync)
        : base(isAsync)
    {
    }

    public enum ImageSourceKind
    {
        UsingStream,
        UsingFilePath
    }

    private static Array s_imageSourceKindSource = Enum.GetValues(typeof(ImageSourceKind));

    [Test]
    public async Task GenerateImageDeserializesRevisedPrompt()
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));

        GeneratedImage image = await client.GenerateImageAsync("prompt");

        Assert.That(image.RevisedPrompt, Is.EqualTo("new prompt"));
    }

    [Test]
    public void GenerateImageRespectsTheCancellationToken()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();
        Assert.That(async () => await client.GenerateImageAsync("prompt", cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
    }

    [Test]
    public async Task GenerateImagesDeserializesCreatedAt()
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "created": 1704096000,
            "data": []
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));

        GeneratedImageCollection images = await client.GenerateImagesAsync("prompt", 2);
        Assert.That(images.CreatedAt.ToUnixTimeSeconds(), Is.EqualTo(1704096000));
    }

    [Test]
    public async Task GenerateImagesDeserializesRevisedPrompt()
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));

        GeneratedImageCollection images = await client.GenerateImagesAsync("prompt", 2);
        GeneratedImage image = images.Single();

        Assert.That(image.RevisedPrompt, Is.EqualTo("new prompt"));
    }

    [Test]
    public void GenerateImagesRespectsTheCancellationToken()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();

        Assert.That(async () => await client.GenerateImagesAsync("prompt", 2, cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
    }

    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageEditDeserializesRevisedPrompt(ImageSourceKind imageSourceKind)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string maskFilename = "images_empty_room_with_mask.png";
        string maskImagePath = Path.Combine("Assets", maskFilename);
        GeneratedImage image = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream stream = new MemoryStream();

            image = await client.GenerateImageEditAsync(stream, "filename", "prompt");
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            image = await client.GenerateImageEditAsync(maskImagePath, "prompt");
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        Assert.That(image.RevisedPrompt, Is.EqualTo("new prompt"));
    }

    [Test]
    public void GenerateImageEditFromStreamRespectsTheCancellationToken()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using Stream stream = new MemoryStream();
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();

        Assert.That(async () => await client.GenerateImageEditAsync(stream, "filename", "prompt", cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
    }

    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageEditWithMaskDeserializesRevisedPrompt(ImageSourceKind imageSourceKind)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string originalImageFilename = "images_empty_room.png";
        string maskFilename = "images_empty_room_with_mask.png";
        string originalImagePath = Path.Combine("Assets", originalImageFilename);
        string maskImagePath = Path.Combine("Assets", maskFilename);
        GeneratedImage image = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream stream = new MemoryStream();
            using Stream mask = new MemoryStream();

            image = await client.GenerateImageEditAsync(stream, "filename", "prompt", mask, "maskFilename");
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            image = await client.GenerateImageEditAsync(originalImagePath, "prompt", maskImagePath);
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        Assert.That(image.RevisedPrompt, Is.EqualTo("new prompt"));
    }

    [Test]
    public void GenerateImageEditFromStreamWithMaskRespectsTheCancellationToken()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using Stream stream = new MemoryStream();
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();

        Assert.That(async () => await client.GenerateImageEditAsync(stream, "filename", "prompt", stream, "maskFilename", cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
    }

    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageEditsDeserializesCreatedAt(ImageSourceKind imageSourceKind)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "created": 1704096000,
            "data": []
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string maskFilename = "images_empty_room_with_mask.png";
        string maskImagePath = Path.Combine("Assets", maskFilename);
        GeneratedImageCollection images = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream stream = new MemoryStream();

            images = await client.GenerateImageEditsAsync(stream, "filename", "prompt", 2);
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            images = await client.GenerateImageEditsAsync(maskImagePath, "prompt", 2);
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        Assert.That(images.CreatedAt.ToUnixTimeSeconds(), Is.EqualTo(1704096000));
    }

    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageEditsDeserializesRevisedPrompt(ImageSourceKind imageSourceKind)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string maskFilename = "images_empty_room_with_mask.png";
        string maskImagePath = Path.Combine("Assets", maskFilename);
        GeneratedImageCollection images = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream stream = new MemoryStream();

            images = await client.GenerateImageEditsAsync(stream, "filename", "prompt", 2);
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            images = await client.GenerateImageEditsAsync(maskImagePath, "prompt", 2);
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        GeneratedImage image = images.Single();
        Assert.That(image.RevisedPrompt, Is.EqualTo("new prompt"));
    }

    [Test]
    public void GenerateImageEditsFromStreamRespectsTheCancellationToken()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using Stream stream = new MemoryStream();
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();

        Assert.That(async () => await client.GenerateImageEditsAsync(stream, "filename", "prompt", 2, cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
    }

    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageEditsWithMaskDeserializesRevisedPrompt(ImageSourceKind imageSourceKind)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string originalImageFilename = "images_empty_room.png";
        string maskFilename = "images_empty_room_with_mask.png";
        string originalImagePath = Path.Combine("Assets", originalImageFilename);
        string maskImagePath = Path.Combine("Assets", maskFilename);
        GeneratedImageCollection images = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream stream = new MemoryStream();
            using Stream mask = new MemoryStream();

            images = await client.GenerateImageEditsAsync(stream, "filename", "prompt", mask, "maskFilename", 2);
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            images = await client.GenerateImageEditsAsync(originalImagePath, "prompt", maskImagePath, 2);
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        GeneratedImage image = images.Single();
        Assert.That(image.RevisedPrompt, Is.EqualTo("new prompt"));
    }

    [Test]
    public void GenerateImageEditsFromStreamWithMaskRespectsTheCancellationToken()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using Stream stream = new MemoryStream();
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();

        Assert.That(async () => await client.GenerateImageEditsAsync(stream, "filename", "prompt", stream, "maskFilename", 2, cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
    }

#pragma warning disable CS0618
    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageEditWithMultipleImagesDeserializesRevisedPrompt(ImageSourceKind imageSourceKind)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string firstImagePath = Path.Combine("Assets", "images_empty_room.png");
        string secondImagePath = Path.Combine("Assets", "images_dog_and_cat.png");
        GeneratedImage image = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream firstStream = new MemoryStream();
            using Stream secondStream = new MemoryStream();

            image = await client.GenerateImageEditAsync([firstStream, secondStream], ["first.png", "second.png"], "prompt");
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            image = await client.GenerateImageEditAsync([firstImagePath, secondImagePath], "prompt");
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        Assert.That(image.RevisedPrompt, Is.EqualTo("new prompt"));
    }

    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageEditsWithMultipleImagesSendsImageCount(ImageSourceKind imageSourceKind)
    {
        string requestBody = null;
        MockPipelineResponse response = new MockPipelineResponse(200).WithContent("""
        {
            "data": [
                {
                    "revised_prompt": "first prompt"
                },
                {
                    "revised_prompt": "second prompt"
                }
            ]
        }
        """);

        OpenAIClientOptions clientOptions = new()
        {
            Transport = new MockPipelineTransport(message =>
            {
                requestBody = ReadRequestBody(message);
                return response;
            })
            {
                ExpectSyncPipeline = !IsAsync
            }
        };

        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string firstImagePath = Path.Combine("Assets", "images_empty_room.png");
        string secondImagePath = Path.Combine("Assets", "images_dog_and_cat.png");
        GeneratedImageCollection images = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream firstStream = new MemoryStream(Encoding.UTF8.GetBytes("first image payload"));
            using Stream secondStream = new MemoryStream(Encoding.UTF8.GetBytes("second image payload"));

            images = await client.GenerateImageEditsAsync([firstStream, secondStream], ["first.png", "second.png"], "prompt", imageCount: 2);
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            images = await client.GenerateImageEditsAsync([firstImagePath, secondImagePath], "prompt", imageCount: 2);
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        Assert.That(images.Select(image => image.RevisedPrompt), Is.EqualTo(new[] { "first prompt", "second prompt" }));

        string[] lines = SplitLines(requestBody);
        Assert.That(lines.Count(line => IsFormDataHeader(line, "image[]")), Is.EqualTo(2));
        int imageCountHeaderIndex = Array.FindIndex(lines, line => IsFormDataHeader(line, "n"));
        Assert.That(imageCountHeaderIndex, Is.GreaterThanOrEqualTo(0));
        Assert.That(lines.Skip(imageCountHeaderIndex + 1).First(line => line.Length > 0 && !line.StartsWith("Content-", StringComparison.Ordinal)), Is.EqualTo("2"));
    }

    [Test]
    public async Task GenerateImageEditWithMultipleImagesUsesImageArrayFieldName()
    {
        string requestBody = null;
        MockPipelineResponse response = new MockPipelineResponse(200).WithContent("""
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);

        OpenAIClientOptions clientOptions = new()
        {
            Transport = new MockPipelineTransport(message =>
            {
                requestBody = ReadRequestBody(message);
                return response;
            })
            {
                ExpectSyncPipeline = !IsAsync
            }
        };

        ImageClient client = CreateProxyFromClient(new ImageClient("gpt-image-1", s_fakeCredential, clientOptions));
        string firstImagePayload = "first image payload";
        string secondImagePayload = "second image payload";
        using Stream firstStream = new MemoryStream(Encoding.UTF8.GetBytes(firstImagePayload));
        using Stream secondStream = new MemoryStream(Encoding.UTF8.GetBytes(secondImagePayload));

        await client.GenerateImageEditAsync([firstStream, secondStream], ["first.png", "second.png"], "prompt");

        string[] lines = SplitLines(requestBody);
        string[] imageContentDispositions = lines.Where(line => IsFormDataHeader(line, "image[]")).ToArray();

        Assert.That(imageContentDispositions, Has.Length.EqualTo(2));
        Assert.That(imageContentDispositions[0], Does.Contain("first.png"));
        Assert.That(imageContentDispositions[1], Does.Contain("second.png"));

        // Each image body must follow its own header, and the second image must come after the first.
        int firstHeaderIndex = Array.FindIndex(lines, line => IsFormDataHeader(line, "image[]") && line.Contains("first.png"));
        int firstPayloadIndex = Array.IndexOf(lines, firstImagePayload);
        int secondHeaderIndex = Array.FindIndex(lines, line => IsFormDataHeader(line, "image[]") && line.Contains("second.png"));
        int secondPayloadIndex = Array.IndexOf(lines, secondImagePayload);

        Assert.That(firstHeaderIndex, Is.GreaterThanOrEqualTo(0));
        Assert.That(firstPayloadIndex, Is.GreaterThan(firstHeaderIndex));
        Assert.That(secondHeaderIndex, Is.GreaterThan(firstPayloadIndex));
        Assert.That(secondPayloadIndex, Is.GreaterThan(secondHeaderIndex));

        int modelHeaderIndex = Array.FindIndex(lines, line => IsFormDataHeader(line, "model"));
        Assert.That(modelHeaderIndex, Is.GreaterThanOrEqualTo(0));
        Assert.That(Array.IndexOf(lines, "gpt-image-1"), Is.GreaterThan(modelHeaderIndex));
        Assert.That(lines.Any(line => IsFormDataHeader(line, "prompt")), Is.True);
    }

    [Test]
    public async Task GenerateImageEditsWithMultipleImageFilePathsSendOnlyTheFileNames()
    {
        List<string> requestBodies = [];
        OpenAIClientOptions clientOptions = new()
        {
            Transport = new MockPipelineTransport(message =>
            {
                requestBodies.Add(ReadRequestBody(message));
                return new MockPipelineResponse(200).WithContent("""
                {
                    "data": [
                        {
                            "revised_prompt": "new prompt"
                        }
                    ]
                }
                """);
            })
            {
                ExpectSyncPipeline = !IsAsync
            }
        };

        ImageClient client = CreateProxyFromClient(new ImageClient("gpt-image-1", s_fakeCredential, clientOptions));
        string localDirectoryName = $"local-{Guid.NewGuid():N}";
        string localDirectory = Path.Combine(Path.GetTempPath(), localDirectoryName, "nested");
        Directory.CreateDirectory(localDirectory);
        try
        {
            string firstImagePath = Path.Combine(localDirectory, "first.png");
            string secondImagePath = Path.Combine(localDirectory, "second.png");
            File.WriteAllText(firstImagePath, "first image payload");
            File.WriteAllText(secondImagePath, "second image payload");

            await client.GenerateImageEditAsync([firstImagePath, secondImagePath], "prompt");
            await client.GenerateImageEditsAsync([firstImagePath, secondImagePath], "prompt", imageCount: 2);

            Assert.That(requestBodies, Has.Count.EqualTo(2));
            foreach (string requestBody in requestBodies)
            {
                string[] imageContentDispositions = SplitLines(requestBody).Where(line => IsFormDataHeader(line, "image[]")).ToArray();

                Assert.That(imageContentDispositions, Has.Length.EqualTo(2));
                Assert.That(imageContentDispositions[0], Does.Contain("first.png"));
                Assert.That(imageContentDispositions[1], Does.Contain("second.png"));
                Assert.That(requestBody, Does.Not.Contain(localDirectoryName));
            }
        }
        finally
        {
            Directory.Delete(Path.Combine(Path.GetTempPath(), localDirectoryName), recursive: true);
        }
    }

    [Test]
    public async Task GenerateImageEditWithMultipleImagesClearsImageCountFromReusedOptions()
    {
        List<string> requestBodies = [];
        MockPipelineResponse response = new MockPipelineResponse(200).WithContent("""
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);

        OpenAIClientOptions clientOptions = new()
        {
            Transport = new MockPipelineTransport(message =>
            {
                requestBodies.Add(ReadRequestBody(message));
                return response;
            })
            {
                ExpectSyncPipeline = !IsAsync
            }
        };

        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        ImageEditOptions options = new();
        using Stream firstStream = new MemoryStream(Encoding.UTF8.GetBytes("first image payload"));
        using Stream secondStream = new MemoryStream(Encoding.UTF8.GetBytes("second image payload"));
        using Stream thirdStream = new MemoryStream(Encoding.UTF8.GetBytes("third image payload"));
        using Stream fourthStream = new MemoryStream(Encoding.UTF8.GetBytes("fourth image payload"));

        // The plural overload stores its image count in the options; reusing those options with the
        // singular overload, which generates one image, must not carry the count over.
        await client.GenerateImageEditsAsync([firstStream, secondStream], ["first.png", "second.png"], "prompt", imageCount: 3, options);
        await client.GenerateImageEditAsync([thirdStream, fourthStream], ["third.png", "fourth.png"], "prompt", options);

        Assert.That(requestBodies, Has.Count.EqualTo(2));
        Assert.That(SplitLines(requestBodies[0]).Any(line => IsFormDataHeader(line, "n")), Is.True);
        Assert.That(SplitLines(requestBodies[1]).Any(line => IsFormDataHeader(line, "n")), Is.False);
    }

    private static string ReadRequestBody(PipelineMessage message)
    {
        using MemoryStream stream = new();
        message.Request.Content.WriteTo(stream);
        return Encoding.UTF8.GetString(stream.ToArray());
    }

    private static string[] SplitLines(string body)
        => body.Split(["\r\n", "\n"], StringSplitOptions.None);

    private static bool IsFormDataHeader(string line, string fieldName)
        => line.StartsWith("Content-Disposition: form-data;", StringComparison.Ordinal)
            && (line.EndsWith($"name={fieldName}", StringComparison.Ordinal)
                || line.Contains($"name={fieldName};", StringComparison.Ordinal)
                || line.Contains($"name=\"{fieldName}\"", StringComparison.Ordinal));

    [Test]
    public void GenerateImageEditsWithMultipleImagesValidatesArguments()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using Stream stream = new MemoryStream();

        Assert.That(async () => await client.GenerateImageEditAsync((IEnumerable<Stream>)null, ["first.png"], "prompt"),
                Throws.InstanceOf<ArgumentNullException>());
        Assert.That(async () => await client.GenerateImageEditAsync([stream], ["first.png", "second.png"], "prompt"),
                Throws.InstanceOf<ArgumentException>());
        Assert.That(async () => await client.GenerateImageEditAsync(Array.Empty<Stream>(), Array.Empty<string>(), "prompt"),
                Throws.InstanceOf<ArgumentException>());
        Assert.That(async () => await client.GenerateImageEditsAsync((IEnumerable<Stream>)null, ["first.png"], "prompt", 2),
                Throws.InstanceOf<ArgumentNullException>());
        Assert.That(async () => await client.GenerateImageEditsAsync([stream], ["first.png", "second.png"], "prompt", 2),
                Throws.InstanceOf<ArgumentException>());
        Assert.That(async () => await client.GenerateImageEditsAsync(Array.Empty<Stream>(), Array.Empty<string>(), "prompt", 2),
                Throws.InstanceOf<ArgumentException>());
    }

    [Test]
    public void GenerateImageEditsWithMultipleImageFilePathsValidatesArgumentsBeforeOpeningFiles()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        string missingImagePath = Path.Combine("Assets", "missing_image.png");
        Assert.That(File.Exists(missingImagePath), Is.False);

        // Opening the missing file first would throw FileNotFoundException instead.
        Assert.That(async () => await client.GenerateImageEditAsync([missingImagePath], null),
                Throws.InstanceOf<ArgumentNullException>());
        Assert.That(async () => await client.GenerateImageEditAsync([missingImagePath], ""),
                Throws.InstanceOf<ArgumentException>());
        Assert.That(async () => await client.GenerateImageEditAsync([missingImagePath, null], "prompt"),
                Throws.InstanceOf<ArgumentException>());
        Assert.That(async () => await client.GenerateImageEditsAsync([missingImagePath], null, 2),
                Throws.InstanceOf<ArgumentNullException>());
        Assert.That(async () => await client.GenerateImageEditsAsync([missingImagePath], "", 2),
                Throws.InstanceOf<ArgumentException>());
        Assert.That(async () => await client.GenerateImageEditsAsync([missingImagePath, null], "prompt", 2),
                Throws.InstanceOf<ArgumentException>());
    }

    [Test]
    public void GenerateImageEditsWithMultipleImagesRespectsTheCancellationToken()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using Stream stream = new MemoryStream();
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();

        Assert.That(async () => await client.GenerateImageEditAsync([stream], ["filename"], "prompt", cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
        Assert.That(async () => await client.GenerateImageEditsAsync([stream], ["filename"], "prompt", 2, cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
    }

    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageVariationDeserializesRevisedPrompt(ImageSourceKind imageSourceKind)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string imageFilename = "images_dog_and_cat.png";
        string imagePath = Path.Combine("Assets", imageFilename);
        GeneratedImage image = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream stream = new MemoryStream();

            image = await client.GenerateImageVariationAsync(stream, "filename");
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            image = await client.GenerateImageVariationAsync(imagePath);
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        Assert.That(image.RevisedPrompt, Is.EqualTo("new prompt"));
    }

    [Test]
    public void GenerateImageVariationFromStreamRespectsTheCancellationToken()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using Stream stream = new MemoryStream();
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();
        Assert.That(async () => await client.GenerateImageVariationAsync(stream, "filename", cancellationToken: cancellationSource.Token),
                Throws.InstanceOf<OperationCanceledException>());
    }

    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageVariationsDeserializesCreatedAt(ImageSourceKind imageSourceKind)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "created": 1704096000,
            "data": []
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string imageFilename = "images_dog_and_cat.png";
        string imagePath = Path.Combine("Assets", imageFilename);
        GeneratedImageCollection images = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream stream = new MemoryStream();

            images = await client.GenerateImageVariationsAsync(stream, "filename", 2);
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            images = await client.GenerateImageVariationsAsync(imagePath, 2);
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        Assert.That(images.CreatedAt.ToUnixTimeSeconds(), Is.EqualTo(1704096000));
    }

    [Test]
    [TestCaseSource(nameof(s_imageSourceKindSource))]
    public async Task GenerateImageVariationsDeserializesRevisedPrompt(ImageSourceKind imageSourceKind)
    {
        OpenAIClientOptions clientOptions = GetClientOptionsWithMockResponse(200, """
        {
            "data": [
                {
                    "revised_prompt": "new prompt"
                }
            ]
        }
        """);
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential, clientOptions));
        string imageFilename = "images_dog_and_cat.png";
        string imagePath = Path.Combine("Assets", imageFilename);
        GeneratedImageCollection images = null;

        if (imageSourceKind == ImageSourceKind.UsingStream)
        {
            using Stream stream = new MemoryStream();

            images = await client.GenerateImageVariationsAsync(stream, "filename", 2);
        }
        else if (imageSourceKind == ImageSourceKind.UsingFilePath)
        {
            images = await client.GenerateImageVariationsAsync(imagePath, 2);
        }
        else
        {
            Assert.Fail("Invalid source kind.");
        }

        GeneratedImage image = images.Single();
        Assert.That(image.RevisedPrompt, Is.EqualTo("new prompt"));
    }

    [Test]
    public void GenerateImageVariationsFromStreamRespectsTheCancellationToken()
    {
        ImageClient client = CreateProxyFromClient(new ImageClient("model", s_fakeCredential));
        using Stream stream = new MemoryStream();
        using CancellationTokenSource cancellationSource = new();
        cancellationSource.Cancel();

        Assert.That(async () => await client.GenerateImageVariationsAsync(stream, "filename", 2, cancellationToken: cancellationSource.Token),
            Throws.InstanceOf<OperationCanceledException>());
    }
#pragma warning restore CS0618

    private OpenAIClientOptions GetClientOptionsWithMockResponse(int status, string content)
    {
        MockPipelineResponse response = new MockPipelineResponse(status).WithContent(content);

        return new OpenAIClientOptions()
        {
            Transport = new MockPipelineTransport(_ => response)
            {
                ExpectSyncPipeline = !IsAsync,
            }
        };
    }
}
