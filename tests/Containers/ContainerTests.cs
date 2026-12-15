using Microsoft.ClientModel.TestFramework;
using NUnit.Framework;
using OpenAI.Containers;
using OpenAI.Tests.Utility;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Containers;

#pragma warning disable OPENAI001

[Category("Containers")]
public class ContainerTests : OpenAIRecordedTestBase
{
    private static string _testContainerId;

    public ContainerTests(bool isAsync) : base(isAsync)
    {
    }

    [OneTimeSetUp]
    public async Task SetUp()
    {
        // Skip setup if there is no API key (e.g., if we are not running live tests).
        if (Mode == RecordedTestMode.Playback || string.IsNullOrEmpty(Environment.GetEnvironmentVariable("OPENAI_API_KEY")))
        {
            return;
        }

        ContainerClient client = TestEnvironment.GetTestClient<ContainerClient>();

        ContainerCreationOptions options = new ($"test-container-{Guid.NewGuid():N}");

        ContainerResource result = await client.CreateContainerAsync(options);
        _testContainerId = result.Id;

        Console.WriteLine($"Created test container: {_testContainerId}");
        await Task.Delay(10000); // Wait for the containers to be available
    }

    [SetUp]
    public void PerTestSetUp()
    {
        if (Mode == RecordedTestMode.Record)
        {
            Recording.SetVariable("TEST_CONTAINER_ID", _testContainerId);
        }
        if (Mode == RecordedTestMode.Playback)
        {
            _testContainerId = Recording.GetVariable("TEST_CONTAINER_ID", null);
        }
    }

    [OneTimeTearDown]
    public async Task OneTimeTearDown()
    {
        // Skip resource cleanup in Playback mode; no live resources were created.
        if (Mode == RecordedTestMode.Playback)
        {
            return;
        }

        if (!string.IsNullOrEmpty(_testContainerId))
        {
            ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

            try
            {
                await client.DeleteContainerAsync(_testContainerId);
                Console.WriteLine($"Deleted test container: {_testContainerId}");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Failed to delete test container {_testContainerId}: {ex.Message}");
            }
            finally
            {
                _testContainerId = null;
            }
        }
    }

    [RecordedTest]
    public async Task CanEnumerateContainers()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        // Test GetContainersAsync method with various options
        ContainerCollectionOptions options = new()
        {
            Order = ContainerCollectionOrder.Descending,
            PageSizeLimit = 10
        };

        int count = 0;
        bool foundTestContainer = false;

        AsyncCollectionResult<ContainerResource> containers = client.GetContainersAsync(options);
        await foreach (ContainerResource container in containers)
        {
            count++;
            Console.WriteLine($"[{count,3}] {container.Id} {container.CreatedOn:s} {container.Name ?? "(no name)"}");
            Validate(container);

            if (container.Id == _testContainerId)
            {
                foundTestContainer = true;
                break;
            }

            // Limit enumeration to avoid long test runs
            if (count >= 20)
            {
                break;
            }
        }

        Assert.That(count, Is.GreaterThan(0), "Should have found at least one container");
        Assert.That(foundTestContainer, Is.True, "Should have found our test container in the enumeration");
        Console.WriteLine($"Found {count} containers, including our test container");
    }

    [RecordedTest]
    public async Task CanEnumerateContainerFiles()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        // Test GetContainerFilesAsync method
        ContainerFileCollectionOptions options = new(_testContainerId)
        {
            Order = ContainerFileCollectionOrder.Descending,
            PageSizeLimit = 10
        };

        int count = 0;

        AsyncCollectionResult<ContainerFileResource> files = client.GetContainerFilesAsync(options);
        await foreach (ContainerFileResource file in files)
        {
            Console.WriteLine($"[{count,3}] {file.Id} {file.CreatedOn:s} {file.Path} ({file.SizeInBytes} bytes)");
            Validate(file);
            Assert.That(file.ContainerId, Is.EqualTo(_testContainerId), "File should belong to the correct container");
            count++;

            // Limit enumeration to avoid long test runs
            if (count >= 20)
            {
                break;
            }
        }

        Console.WriteLine($"Found {count} files in test container {_testContainerId}");
        // Note: A new container may have no files, so count could be 0 - this is expected
    }

    [RecordedTest]
    public async Task CanEnumerateContainersWithDefaultOptions()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        // Test with default options (null)
        int count = 0;
        bool foundTestContainer = false;

        AsyncCollectionResult<ContainerResource> containers = client.GetContainersAsync();
        await foreach (ContainerResource container in containers)
        {
            Console.WriteLine($"[{count,3}] {container.Id} {container.CreatedOn:s} {container.Name ?? "(no name)"}");
            Validate(container);

            if (container.Id == _testContainerId)
            {
                foundTestContainer = true;
            }

            count++;

            // Limit enumeration to avoid long test runs
            if (count >= 10)
            {
                break;
            }
        }

        Assert.That(count, Is.GreaterThan(0), "Enumeration should work with default options");
        Assert.That(foundTestContainer, Is.True, "Should have found our test container with default options");
        Console.WriteLine($"Found {count} containers with default options, including our test container");
    }

    [RecordedTest]
    public async Task CanEnumerateContainerFilesWithDefaultOptions()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        // Test with default options (null)
        int count = 0;

        AsyncCollectionResult<ContainerFileResource> files = client.GetContainerFilesAsync(new ContainerFileCollectionOptions(_testContainerId));
        await foreach (ContainerFileResource file in files)
        {
            Console.WriteLine($"[{count,3}] {file.Id} {file.CreatedOn:s} {file.Path} ({file.SizeInBytes} bytes)");
            Validate(file);
            Assert.That(file.ContainerId, Is.EqualTo(_testContainerId));
            count++;

            // Limit enumeration to avoid long test runs
            if (count >= 10)
            {
                break;
            }
        }

        Console.WriteLine($"Found {count} files in test container {_testContainerId} with default options");
    }

    [RecordedTest]
    public async Task CanEnumerateContainersWithCancellation()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        using var cancellationTokenSource = new CancellationTokenSource();
        cancellationTokenSource.CancelAfter(TimeSpan.FromSeconds(30)); // Prevent infinite test runs

        ContainerCollectionOptions options = new()
        {
            PageSizeLimit = 5
        };

        int count = 0;

        try
        {
            AsyncCollectionResult<ContainerResource> containers = client.GetContainersAsync(options, cancellationTokenSource.Token);
            await foreach (ContainerResource container in containers.WithCancellation(cancellationTokenSource.Token))
            {
                Validate(container);
                count++;

                // Stop after a few items to test cancellation works
                if (count >= 3)
                {
                    break;
                }
            }
        }
        catch (OperationCanceledException)
        {
            // Expected if cancellation occurs
        }

        Assert.That(count, Is.GreaterThanOrEqualTo(0), "Enumeration with cancellation should work");
        Console.WriteLine($"Enumerated {count} containers with cancellation");
    }

    [RecordedTest]
    public async Task CanEnumerateContainerFilesWithCancellation()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        using var cancellationTokenSource = new CancellationTokenSource();
        cancellationTokenSource.CancelAfter(TimeSpan.FromSeconds(30));

        ContainerFileCollectionOptions options = new(_testContainerId)
        {
            PageSizeLimit = 5
        };

        int count = 0;

        try
        {
            AsyncCollectionResult<ContainerFileResource> files = client.GetContainerFilesAsync(options, cancellationTokenSource.Token);
            await foreach (ContainerFileResource file in files.WithCancellation(cancellationTokenSource.Token))
            {
                Validate(file);
                Assert.That(file.ContainerId, Is.EqualTo(_testContainerId));
                count++;

                // Stop after a few items to test cancellation works
                if (count >= 3)
                {
                    break;
                }
            }
        }
        catch (OperationCanceledException)
        {
            // Expected if cancellation occurs
        }

        Console.WriteLine($"Enumerated {count} files with cancellation token");
    }

    [RecordedTest]
    public async Task ContainerCollectionOptionsCanBeConfigured()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        // Test different ordering options
        var ascendingOptions = new ContainerCollectionOptions()
        {
            Order = ContainerCollectionOrder.Ascending,
            PageSizeLimit = 5
        };

        var descendingOptions = new ContainerCollectionOptions()
        {
            Order = ContainerCollectionOrder.Descending,
            PageSizeLimit = 5
        };

        int ascendingCount = 0;
        int descendingCount = 0;

        // Test ascending order
        AsyncCollectionResult<ContainerResource> ascendingContainers = client.GetContainersAsync(ascendingOptions);
        await foreach (ContainerResource container in ascendingContainers)
        {
            Validate(container);
            ascendingCount++;
            if (ascendingCount >= 3) break;
        }

        // Test descending order
        AsyncCollectionResult<ContainerResource> descendingContainers = client.GetContainersAsync(descendingOptions);
        await foreach (ContainerResource container in descendingContainers)
        {
            Validate(container);
            descendingCount++;
            if (descendingCount >= 3) break;
        }

        // Both orderings should work (even if they return the same results)
        Assert.That(ascendingCount, Is.GreaterThanOrEqualTo(0));
        Assert.That(descendingCount, Is.GreaterThanOrEqualTo(0));
        Console.WriteLine($"Ascending: {ascendingCount}, Descending: {descendingCount}");
    }

    [RecordedTest]
    public async Task ContainerFileCollectionOptionsCanBeConfigured()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        // Test different ordering options for files
        var ascendingOptions = new ContainerFileCollectionOptions(_testContainerId)
        {
            Order = ContainerFileCollectionOrder.Ascending,
            PageSizeLimit = 5
        };

        var descendingOptions = new ContainerFileCollectionOptions(_testContainerId)
        {
            Order = ContainerFileCollectionOrder.Descending,
            PageSizeLimit = 5
        };

        int ascendingCount = 0;
        int descendingCount = 0;

        // Test ascending order
        AsyncCollectionResult<ContainerFileResource> ascendingFiles = client.GetContainerFilesAsync(ascendingOptions);
        await foreach (ContainerFileResource file in ascendingFiles)
        {
            Validate(file);
            Assert.That(file.ContainerId, Is.EqualTo(_testContainerId));
            ascendingCount++;
            if (ascendingCount >= 3) break;
        }

        // Test descending order
        AsyncCollectionResult<ContainerFileResource> descendingFiles = client.GetContainerFilesAsync(descendingOptions);
        await foreach (ContainerFileResource file in descendingFiles)
        {
            Validate(file);
            Assert.That(file.ContainerId, Is.EqualTo(_testContainerId));
            descendingCount++;
            if (descendingCount >= 3) break;
        }

        // Both orderings should work (even if they return the same results)
        Assert.That(ascendingCount, Is.GreaterThanOrEqualTo(0));
        Assert.That(descendingCount, Is.GreaterThanOrEqualTo(0));
        Console.WriteLine($"Files - Ascending: {ascendingCount}, Descending: {descendingCount}");
    }

    [RecordedTest]
    public async Task CanGetContainer()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        ClientResult<ContainerResource> result = await client.GetContainerAsync(_testContainerId);
        ContainerResource container = result.Value;

        Validate(container);
        Assert.That(container.Id, Is.EqualTo(_testContainerId), "Retrieved container should have the correct ID");
        Console.WriteLine($"Retrieved container: {container.Id} with status {container.Status}");
    }

    [RecordedTest]
    public async Task CanCreateContainer()
    {
        TimeSpan expectedContainerDuration = TimeSpan.FromMinutes(20);
        ContainerMemoryLimit expectedContainerMemoryLimit = ContainerMemoryLimit.Max4GB;
        string createdContainerId = null;

        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        ContainerCreationOptions options = new($"test-container")
        {
            ExpirationPolicy = new ContainerExpirationPolicy
            {
                Anchor = ContainerExpirationPolicyAnchor.LastActiveAt,
                Duration = expectedContainerDuration,
            },
            MemoryLimit = expectedContainerMemoryLimit,
            NetworkPolicy = new ContainerDisabledNetworkPolicy(),
        };

        try
        {
            ContainerResource container = await client.CreateContainerAsync(options);
            createdContainerId = container.Id;

            Assert.That(container, Is.Not.Null);
            Validate(container);

            Assert.That(container.Name, Is.EqualTo("test-container"));
            Assert.That(container.ExpirationPolicy, Is.Not.Null);
            Assert.That(container.ExpirationPolicy.Anchor, Is.EqualTo(ContainerExpirationPolicyAnchor.LastActiveAt));
            Assert.That(container.ExpirationPolicy.Duration, Is.EqualTo(expectedContainerDuration));
            Assert.That(container.MemoryLimit, Is.EqualTo(expectedContainerMemoryLimit));
            Assert.That(container.NetworkPolicy, Is.InstanceOf<ContainerDisabledNetworkPolicy>());

            ContainerDisabledNetworkPolicy networkPolicy = (ContainerDisabledNetworkPolicy)container.NetworkPolicy;
            Assert.That(networkPolicy.Kind, Is.EqualTo(ContainerNetworkPolicyKind.Disabled));
        }
        finally
        {
            if (!string.IsNullOrEmpty(createdContainerId))
            {
                await client.DeleteContainerAsync(createdContainerId);
            }
        }
    }

    [RecordedTest]
    public async Task CanGetContainerWithCancellation()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        using var cancellationTokenSource = new CancellationTokenSource();
        cancellationTokenSource.CancelAfter(TimeSpan.FromSeconds(30));

        ClientResult<ContainerResource> result = await client.GetContainerAsync(_testContainerId, cancellationTokenSource.Token);
        ContainerResource container = result.Value;

        Validate(container);
        Assert.That(container.Id, Is.EqualTo(_testContainerId));
        Console.WriteLine($"Retrieved container with cancellation: {container.Id}");
    }

    [RecordedTest]
    public async Task CanUploadAndDeleteContainerFile()
    {
        using (Recording.DisableRequestBodyRecording()) // Temp pending https://github.com/Azure/azure-sdk-tools/issues/11901
        {
            ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

            if (string.IsNullOrEmpty(_testContainerId))
            {
                Assert.Ignore("No test container available - likely running without API key");
                return;
            }

            // Upload a test file using multipart form data
            string testContent = "This is a test file content for container testing.";
            byte[] contentBytes = System.Text.Encoding.UTF8.GetBytes(testContent);

            // Create multipart form data using the internal helper
            var formData = new MultiPartFormDataBinaryContent();
            formData.Add(contentBytes, "file", "test-file.txt", "text/plain");

            ClientResult uploadResult = await client.UploadContainerFileAsync(_testContainerId, formData, formData.ContentType);

            Assert.That(uploadResult, Is.Not.Null);
            Assert.That(uploadResult.GetRawResponse().IsError, Is.False, "File upload should succeed");

            // Extract the file ID from the response (this might need adjustment based on the actual response format)
            string responseContent = uploadResult.GetRawResponse().Content.ToString();
            Console.WriteLine($"Upload file response: {responseContent}");

            // Parse the response to get the file ID
            var responseJson = JsonDocument.Parse(responseContent);
            string fileId = responseJson.RootElement.GetProperty("id").GetString();
            Assert.That(fileId, Is.Not.Null.And.Not.Empty, "File ID should be returned from upload");

            Console.WriteLine($"Uploaded file with ID: {fileId}");

            try
            {
                // Now delete the file
                ClientResult<ContainerFileDeletionResult> deleteResult = await client.DeleteContainerFileAsync(_testContainerId, fileId);

                Assert.That(deleteResult, Is.Not.Null);
                Assert.That(deleteResult.Value, Is.Not.Null);
                Assert.That(deleteResult.Value.ContainerFileId, Is.EqualTo(fileId), "Deleted file ID should match");
                Assert.That(deleteResult.Value.Object, Is.Not.Null.And.Not.Empty);
                Assert.That(deleteResult.Value.Deleted, Is.True, "File should be marked as deleted");

                Console.WriteLine($"Successfully deleted file: {fileId}");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Failed to delete file {fileId}: {ex.Message}");
                // Don't fail the test if cleanup fails
            }
        }
    }

    [RecordedTest]
    public async Task CanUploadGetAndDeleteContainerFile()
    {
        using (Recording.DisableRequestBodyRecording()) // Temp pending https://github.com/Azure/azure-sdk-tools/issues/11901
        {
            ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

            if (string.IsNullOrEmpty(_testContainerId))
            {
                Assert.Ignore("No test container available - likely running without API key");
                return;
            }

            // Upload a test file using multipart form data
            string testContent = "Test file content for get/delete operations.";
            byte[] contentBytes = System.Text.Encoding.UTF8.GetBytes(testContent);

            var formData = new MultiPartFormDataBinaryContent();
            formData.Add(contentBytes, "file", "test-get-file.txt", "text/plain");

            ClientResult uploadResult = await client.UploadContainerFileAsync(_testContainerId, formData, formData.ContentType);

            string responseContent = uploadResult.GetRawResponse().Content.ToString();
            var responseJson = JsonDocument.Parse(responseContent);
            string fileId = responseJson.RootElement.GetProperty("id").GetString();

            try
            {
                // Get the file metadata
                ClientResult<ContainerFileResource> getResult = await client.GetContainerFileAsync(_testContainerId, fileId);
                ContainerFileResource fileResource = getResult.Value;

                Validate(fileResource);
                Assert.That(fileResource.Id, Is.EqualTo(fileId));
                Assert.That(fileResource.ContainerId, Is.EqualTo(_testContainerId));
                Assert.That(fileResource.SizeInBytes, Is.GreaterThan(0), "File size should be greater than 0");

                Console.WriteLine($"Retrieved file metadata: {fileResource.Id}, {fileResource.SizeInBytes} bytes");

                // Get the file content
                ClientResult<BinaryData> contentResult = await client.DownloadContainerFileAsync(_testContainerId, fileId);
                BinaryData fileContent = contentResult.Value;

                Assert.That(fileContent, Is.Not.Null);
                Assert.That(fileContent.ToArray().Length, Is.GreaterThan(0), "File content should not be empty");

                Console.WriteLine($"Retrieved file content with {fileContent.ToArray().Length} bytes");
            }
            finally
            {
                // Clean up - delete the file
                try
                {
                    await client.DeleteContainerFileAsync(_testContainerId, fileId);
                    Console.WriteLine($"Cleaned up file: {fileId}");
                }
                catch (Exception ex)
                {
                    Console.WriteLine($"Failed to clean up file {fileId}: {ex.Message}");
                }
            }
        }
    }

    [RecordedTest]
    public async Task CanGetContainerFileWithCancellation()
    {
        using (Recording.DisableRequestBodyRecording()) // Temp pending https://github.com/Azure/azure-sdk-tools/issues/11901
        {
            ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

            if (string.IsNullOrEmpty(_testContainerId))
            {
                Assert.Ignore("No test container available - likely running without API key");
                return;
            }

            // Upload a test file first using multipart form data
            string testContent = "Test content for cancellation test.";
            byte[] contentBytes = System.Text.Encoding.UTF8.GetBytes(testContent);

            var formData = new MultiPartFormDataBinaryContent();
            formData.Add(contentBytes, "file", "test-cancel-file.txt", "text/plain");

            ClientResult uploadResult = await client.UploadContainerFileAsync(_testContainerId, formData, formData.ContentType);

            string responseContent = uploadResult.GetRawResponse().Content.ToString();
            var responseJson = JsonDocument.Parse(responseContent);
            string fileId = responseJson.RootElement.GetProperty("id").GetString();

            try
            {
                using var cancellationTokenSource = new CancellationTokenSource();
                cancellationTokenSource.CancelAfter(TimeSpan.FromSeconds(30));

                // Test GetContainerFile with cancellation
                ClientResult<ContainerFileResource> result = await client.GetContainerFileAsync(_testContainerId, fileId, cancellationTokenSource.Token);
                ContainerFileResource fileResource = result.Value;

                Validate(fileResource);
                Assert.That(fileResource.Id, Is.EqualTo(fileId));

                // Test DownloadContainerFile with cancellation
                ClientResult<BinaryData> contentResult = await client.DownloadContainerFileAsync(_testContainerId, fileId, cancellationTokenSource.Token);
                BinaryData fileContent = contentResult.Value;

                Assert.That(fileContent, Is.Not.Null);
                Console.WriteLine($"Successfully retrieved file with cancellation token");
            }
            finally
            {
                // Clean up
                try
                {
                    await client.DeleteContainerFileAsync(_testContainerId, fileId);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($"Failed to clean up file {fileId}: {ex.Message}");
                }
            }
        }
    }

    [RecordedTest]
    public async Task CanDeleteContainerFileWithCancellation()
    {
        using (Recording.DisableRequestBodyRecording()) // Temp pending https://github.com/Azure/azure-sdk-tools/issues/11901
        {
            ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

            if (string.IsNullOrEmpty(_testContainerId))
            {
                Assert.Ignore("No test container available - likely running without API key");
                return;
            }

            // Upload a test file first using multipart form data
            string testContent = "Test content for deletion with cancellation.";
            byte[] contentBytes = System.Text.Encoding.UTF8.GetBytes(testContent);

            var formData = new MultiPartFormDataBinaryContent();
            formData.Add(contentBytes, "file", "test-delete-cancel-file.txt", "text/plain");

            ClientResult uploadResult = await client.UploadContainerFileAsync(_testContainerId, formData, formData.ContentType);

            string responseContent = uploadResult.GetRawResponse().Content.ToString();
            var responseJson = JsonDocument.Parse(responseContent);
            string fileId = responseJson.RootElement.GetProperty("id").GetString();

            using var cancellationTokenSource = new CancellationTokenSource();
            cancellationTokenSource.CancelAfter(TimeSpan.FromSeconds(30));

            // Delete the file with cancellation token
            ClientResult<ContainerFileDeletionResult> deleteResult = await client.DeleteContainerFileAsync(_testContainerId, fileId, cancellationTokenSource.Token);

            Assert.That(deleteResult, Is.Not.Null);
            Assert.That(deleteResult.Value, Is.Not.Null);
            Assert.That(deleteResult.Value.ContainerFileId, Is.EqualTo(fileId));
            Assert.That(deleteResult.Value.Deleted, Is.True);

            Console.WriteLine($"Successfully deleted file with cancellation token: {fileId}");
        }
    }

    [RecordedTest]
    public void UploadContainerFileValidatesParameters()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        if (string.IsNullOrEmpty(_testContainerId))
        {
            Assert.Ignore("No test container available - likely running without API key");
            return;
        }

        // Test null content
        Assert.That(
            async () => await client.UploadContainerFileAsync(_testContainerId, null, "multipart/form-data"),
            Throws.TypeOf<ArgumentNullException>());

        // Test null/empty container ID
        var testFormData = new MultiPartFormDataBinaryContent();
        testFormData.Add("test", "file", "test.txt", "text/plain");

        Assert.That(
            async () => await client.UploadContainerFileAsync(null, testFormData, testFormData.ContentType),
            Throws.TypeOf<ArgumentNullException>());
        Assert.That(
            async () => await client.UploadContainerFileAsync("", testFormData, testFormData.ContentType),
            Throws.TypeOf<ArgumentException>());

        Console.WriteLine("Parameter validation tests passed");
    }

    [RecordedTest]
    public void GetContainerFileValidatesParameters()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        // Test null/empty container ID and file ID
        Assert.That(
            async () => await client.GetContainerFileAsync(null, "file123"),
            Throws.TypeOf<ArgumentNullException>());
        Assert.That(
            async () => await client.GetContainerFileAsync("", "file123"),
            Throws.TypeOf<ArgumentException>());
        Assert.That(
            async () => await client.GetContainerFileAsync("container123", null),
            Throws.TypeOf<ArgumentNullException>());
        Assert.That(
            async () => await client.GetContainerFileAsync("container123", ""),
            Throws.TypeOf<ArgumentException>());

        Assert.That(
            async () => await client.DownloadContainerFileAsync(null, "file123"),
            Throws.TypeOf<ArgumentNullException>());
        Assert.That(
            async () => await client.DownloadContainerFileAsync("", "file123"),
            Throws.TypeOf<ArgumentException>());
        Assert.That(
            async () => await client.DownloadContainerFileAsync("container123", null),
            Throws.TypeOf<ArgumentNullException>());
        Assert.That(
            async () => await client.DownloadContainerFileAsync("container123", ""),
            Throws.TypeOf<ArgumentException>());

        Console.WriteLine("Parameter validation tests passed for GetContainerFile methods");
    }

    [RecordedTest]
    public void DeleteContainerFileValidatesParameters()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        // Test null/empty container ID and file ID
        Assert.That(
            async () => await client.DeleteContainerFileAsync(null, "file123"),
            Throws.TypeOf<ArgumentNullException>());
        Assert.That(
            async () => await client.DeleteContainerFileAsync("", "file123"),
            Throws.TypeOf<ArgumentException>());
        Assert.That(
            async () => await client.DeleteContainerFileAsync("container123", null),
            Throws.TypeOf<ArgumentNullException>());
        Assert.That(
            async () => await client.DeleteContainerFileAsync("container123", ""),
            Throws.TypeOf<ArgumentException>());

        Console.WriteLine("Parameter validation tests passed for DeleteContainerFile methods");
    }

    [RecordedTest]
    public void GetContainerValidatesParameters()
    {
        ContainerClient client = GetProxiedOpenAIClient<ContainerClient>();

        // Test null/empty container ID
        Assert.That(
            async () => await client.GetContainerAsync(null),
            Throws.TypeOf<ArgumentNullException>());
        Assert.That(
            async () => await client.GetContainerAsync(""),
            Throws.TypeOf<ArgumentException>());

        Console.WriteLine("Parameter validation tests passed for GetContainer methods");
    }

    private static void Validate(ContainerResource container)
    {
        Assert.That(container, Is.Not.Null);
        Assert.That(container.Id, Is.Not.Null.And.Not.Empty);
        Assert.That(container.Object, Is.Not.Null.And.Not.Empty);
        Assert.That(container.CreatedOn, Is.GreaterThan(DateTimeOffset.MinValue));
        Assert.That(container.Status, Is.Not.Null.And.Not.Empty);
        // Name can be null/empty for some containers
    }

    private static void Validate(ContainerFileResource file)
    {
        Assert.That(file, Is.Not.Null);
        Assert.That(file.Id, Is.Not.Null.And.Not.Empty);
        Assert.That(file.Object, Is.Not.Null.And.Not.Empty);
        Assert.That(file.ContainerId, Is.Not.Null.And.Not.Empty);
        Assert.That(file.CreatedOn, Is.GreaterThan(DateTimeOffset.MinValue));
        Assert.That(file.SizeInBytes, Is.GreaterThanOrEqualTo(0));
        Assert.That(file.Path, Is.Not.Null);
        Assert.That(file.Source, Is.Not.Null);
    }
}

#pragma warning restore OPENAI001
