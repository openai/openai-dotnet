#nullable enable

using System;
using System.ClientModel.Primitives;
using System.Diagnostics.CodeAnalysis;

namespace OpenAI.Diagnostics;

/// <summary> Configures synchronous, local notifications from the OpenAI HTTP retry policy. </summary>
[Experimental("OPENAI001")]
public static class RequestObserverExtensions
{
    /// <summary> Sets the callback invoked before each retry wait. Pass null to disable it. </summary>
    public static void SetOnRetry(this ClientPipelineOptions options, Action<RetryEvent>? callback)
    {
        Argument.AssertNotNull(options, nameof(options));
        options.AddPolicy(SetCallback(callback), PipelinePosition.PerCall);
    }

    /// <summary> Overrides the client's retry callback for this request. Pass null to disable it. </summary>
    public static void SetOnRetry(this RequestOptions options, Action<RetryEvent>? callback)
    {
        Argument.AssertNotNull(options, nameof(options));
        options.AddPolicy(SetCallback(callback), PipelinePosition.PerCall);
    }

    /// <summary> Sets the callback invoked at the end of each HTTP call. Pass null to disable it. </summary>
    public static void SetOnCallFinished(this ClientPipelineOptions options, Action<CallFinishedEvent>? callback)
    {
        Argument.AssertNotNull(options, nameof(options));
        options.AddPolicy(SetCallback(callback), PipelinePosition.PerCall);
    }

    /// <summary> Overrides the client's final callback for this request. Pass null to disable it. </summary>
    public static void SetOnCallFinished(this RequestOptions options, Action<CallFinishedEvent>? callback)
    {
        Argument.AssertNotNull(options, nameof(options));
        options.AddPolicy(SetCallback(callback), PipelinePosition.PerCall);
    }

    private static PipelinePolicy SetCallback<T>(Action<T>? callback)
        => new GenericActionPipelinePolicy(message => message.SetProperty(typeof(T), callback));
}
