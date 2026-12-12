using NUnit.Framework;
using OpenAI.Responses;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using System.Threading;

namespace OpenAI.Tests.Responses;

public class ResponsesProtocolAttributeTests
{
    [Test]
    public void ProtocolSurfaceIsNotExperimental()
    {
        Assert.That(typeof(ResponsesClient).GetCustomAttribute<ExperimentalAttribute>(), Is.Null);
        Assert.That(typeof(ResponsesClientOptions).GetCustomAttribute<ExperimentalAttribute>(), Is.Null);
        Assert.That(typeof(ResponseRetrievalOptions).GetCustomAttribute<ExperimentalAttribute>(), Is.Null);

        MethodInfo create = typeof(ResponsesClient).GetMethod(nameof(ResponsesClient.CreateResponse), [typeof(BinaryContent), typeof(RequestOptions)]);
        MethodInfo get = typeof(ResponsesClient).GetMethod(nameof(ResponsesClient.GetResponseAsync), [typeof(string), typeof(ResponseRetrievalOptions), typeof(RequestOptions)]);
        Assert.That(create, Is.Not.Null);
        Assert.That(get, Is.Not.Null);
        Assert.That(create.GetCustomAttribute<ExperimentalAttribute>(), Is.Null);
        Assert.That(get.GetCustomAttribute<ExperimentalAttribute>(), Is.Null);
        Assert.That(typeof(OpenAIClient).GetMethod(nameof(OpenAIClient.GetResponsesClient)).GetCustomAttribute<ExperimentalAttribute>(), Is.Null);
    }

    [Test]
    public void TypedAndScmeApisRemainExperimental()
    {
        Type client = typeof(ResponsesClient);
        Type creationOptions = client.Assembly.GetType("OpenAI.Responses.ResponseCreationOptions", throwOnError: true);
        Type settings = client.Assembly.GetType("OpenAI.Responses.ResponsesClientSettings", throwOnError: true);
        MethodInfo typedCreate = client.GetMethod("CreateResponse", [creationOptions, typeof(CancellationToken)]);
        MethodInfo typedDelete = client.GetMethod("DeleteResponse", [typeof(string), typeof(CancellationToken)]);
        MethodInfo streamingHook = client.GetMethod("CreateStreamingResult", BindingFlags.Instance | BindingFlags.NonPublic);
        ConstructorInfo settingsConstructor = client.GetConstructor([settings]);

        Assert.That(typedCreate?.GetCustomAttribute<ExperimentalAttribute>()?.DiagnosticId, Is.EqualTo("OPENAI001"));
        Assert.That(typedDelete?.GetCustomAttribute<ExperimentalAttribute>()?.DiagnosticId, Is.EqualTo("OPENAI001"));
        Assert.That(streamingHook?.GetCustomAttribute<ExperimentalAttribute>()?.DiagnosticId, Is.EqualTo("OPENAI001"));
        Assert.That(typeof(ResponseRetrievalOptions).GetProperty("Patch")?.GetCustomAttribute<ExperimentalAttribute>()?.DiagnosticId, Is.EqualTo("SCME0001"));
        Assert.That(settings.GetCustomAttribute<ExperimentalAttribute>()?.DiagnosticId, Is.EqualTo("SCME0002"));
        Assert.That(settingsConstructor?.GetCustomAttribute<ExperimentalAttribute>()?.DiagnosticId, Is.EqualTo("SCME0002"));
    }
}
