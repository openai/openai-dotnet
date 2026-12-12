using Microsoft.TypeSpec.Generator.Customizations;
using OpenAI.Telemetry;
using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Diagnostics.CodeAnalysis;
using System.IO;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Responses;

[CodeGenType("Responses")]
// CUSTOM: Suppress protocol method with pagination.
[CodeGenSuppress("GetResponseInputItems", typeof(string), typeof(ResponsesItemCollectionOptions), typeof(RequestOptions))]
// CUSTOM : Suppress protocol method with pagination.
[CodeGenSuppress("GetResponseInputItemsAsync", typeof(string), typeof(ResponsesItemCollectionOptions), typeof(RequestOptions))]

public partial class ResponsesClient
{
    private readonly OpenTelemetrySource _telemetry;

    // CUSTOM: Added as a convenience.
    /// <summary> Initializes a new instance of <see cref="ResponsesClient"/>. </summary>
    /// <param name="apiKey"> The API key to authenticate with the service. </param>
    /// <exception cref="ArgumentNullException"> <paramref name="apiKey"/> is null. </exception>
    public ResponsesClient(string apiKey) : this(new ApiKeyCredential(apiKey), new ResponsesClientOptions())
    {
    }

    // CUSTOM:
    // - Used a custom pipeline.
    // - Demoted the endpoint parameter to be a property in the options class.
    /// <summary> Initializes a new instance of <see cref="ResponsesClient"/>. </summary>
    /// <param name="credential"> The <see cref="ApiKeyCredential"/> to authenticate with the service. </param>
    /// <exception cref="ArgumentNullException"> <paramref name="credential"/> is null. </exception>
    public ResponsesClient(ApiKeyCredential credential) : this(credential, new ResponsesClientOptions())
    {
    }

    // CUSTOM:
    // - Used a custom pipeline.
    // - Demoted the endpoint parameter to be a property in the options class.
    /// <summary> Initializes a new instance of <see cref="ResponsesClient"/>. </summary>
    /// <param name="credential"> The <see cref="ApiKeyCredential"/> to authenticate with the service. </param>
    /// <param name="options"> The options to configure the client. </param>
    /// <exception cref="ArgumentNullException"> <paramref name="credential"/> is null. </exception>
    public ResponsesClient(ApiKeyCredential credential, ResponsesClientOptions options) : this(OpenAIClientUtilities.CreateApiKeyAuthenticationPolicy(credential), options)
    {
    }

    // CUSTOM: Added as a convenience.
    /// <summary> Initializes a new instance of <see cref="ResponsesClient"/>. </summary>
    /// <param name="authenticationPolicy"> The authentication policy used to authenticate with the service. </param>
    /// <exception cref="ArgumentNullException"> <paramref name="authenticationPolicy"/> is null. </exception>
    public ResponsesClient(AuthenticationPolicy authenticationPolicy) : this(authenticationPolicy, new ResponsesClientOptions())
    {
    }

    // CUSTOM: Added as a convenience.
    /// <summary> Initializes a new instance of <see cref="ResponsesClient"/>. </summary>
    /// <param name="authenticationPolicy"> The authentication policy used to authenticate with the service. </param>
    /// <param name="options"> The options to configure the client. </param>
    /// <exception cref="ArgumentNullException"> <paramref name="authenticationPolicy"/> is null. </exception>
    public ResponsesClient(AuthenticationPolicy authenticationPolicy, ResponsesClientOptions options)
    {
        Argument.AssertNotNull(authenticationPolicy, nameof(authenticationPolicy));
        options ??= new ResponsesClientOptions();

        Pipeline = OpenAIClientUtilities.CreatePipeline(authenticationPolicy, options, options.UserAgentApplicationId, options.OrganizationId, options.ProjectId);
        _endpoint = OpenAIClientUtilities.GetEndpoint(options.Endpoint);
        _telemetry = new OpenTelemetrySource(_endpoint, options.ClientLoggingOptions);
    }

    // CUSTOM:
    // - Used a custom pipeline.
    // - Demoted the endpoint parameter to be a property in the options class.
    // - Made protected.
    /// <summary> Initializes a new instance of <see cref="ResponsesClient"/>. </summary>
    /// <param name="pipeline"> The HTTP pipeline to send and receive REST requests and responses. </param>
    /// <param name="options"> The options to configure the client. </param>
    /// <exception cref="ArgumentNullException"> <paramref name="pipeline"/> is null. </exception>
    protected internal ResponsesClient(ClientPipeline pipeline, ResponsesClientOptions options)
    {
        Argument.AssertNotNull(pipeline, nameof(pipeline));
        options ??= new ResponsesClientOptions();

        Pipeline = pipeline;
        _endpoint = OpenAIClientUtilities.GetEndpoint(options.Endpoint);
        _telemetry = new OpenTelemetrySource(_endpoint, options.ClientLoggingOptions);
    }

    [Experimental("SCME0002")]
    public ResponsesClient(ResponsesClientSettings settings) : this(AuthenticationPolicy.Create(settings), settings?.Options)
    {
    }

    /// <summary>
    /// Gets the endpoint URI for the service.
    /// </summary>
    public virtual Uri Endpoint => _endpoint;

    #region CreateResponse

    // CUSTOM: Added protocol model method.
    [Experimental("OPENAI001")]
    public virtual ClientResult<ResponseResult> CreateResponse(ResponseCreationOptions options, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNull(options, nameof(options));

        if (options.StreamingEnabled == true)
        {
            throw new InvalidOperationException(
                $"{nameof(ResponseCreationOptions.StreamingEnabled)} must not be set to true when calling {nameof(CreateResponse)}. "
                + $"For streaming scenarios, call {nameof(CreateResponseStreamingAsync)} instead.");
        }

        using var scope = _telemetry?.StartResponsesScope(options);
        try
        {
            ClientResult result = CreateResponse((BinaryContent)options, cancellationToken.ToRequestOptions());
            var response = (ResponseResult)result;
            scope?.RecordResponseResult(response);
            return ClientResult.FromValue(response, result.GetRawResponse());
        }
        catch (Exception ex)
        {
            scope?.RecordException(ex);
            throw;
        }
    }

    // CUSTOM: Added protocol model method.
    [Experimental("OPENAI001")]
    public virtual Task<ClientResult<ResponseResult>> CreateResponseAsync(ResponseCreationOptions options, CancellationToken cancellationToken = default)
    {
        return CreateResponseAsync(options, cancellationToken.ToRequestOptions() ?? new RequestOptions());
    }

    internal virtual async Task<ClientResult<ResponseResult>> CreateResponseAsync(ResponseCreationOptions options, RequestOptions requestOptions)
    {
        Argument.AssertNotNull(options, nameof(options));
        Argument.AssertNotNull(requestOptions, nameof(requestOptions));

        if (options.StreamingEnabled == true)
        {
            throw new InvalidOperationException(
                $"{nameof(ResponseCreationOptions.StreamingEnabled)} must not be set to true when calling {nameof(CreateResponseAsync)} "
                + $"For streaming scenarios, call {nameof(CreateResponseStreamingAsync)} instead.");
        }

        if (requestOptions.BufferResponse is false)
        {
            throw new InvalidOperationException($"{nameof(RequestOptions.BufferResponse)} must be set to true when calling {nameof(CreateResponseAsync)}.");
        }

        using var scope = _telemetry?.StartResponsesScope(options);
        try
        {
            ClientResult result = await CreateResponseAsync((BinaryContent)options, requestOptions).ConfigureAwait(false);
            var response = (ResponseResult)result;
            scope?.RecordResponseResult(response);
            return ClientResult.FromValue(response, result.GetRawResponse());
        }
        catch (Exception ex)
        {
            scope?.RecordException(ex);
            throw;
        }
    }

    // CUSTOM: Added convenience method with no options.
    [Experimental("OPENAI001")]
    public virtual ClientResult<ResponseResult> CreateResponse(string model, IEnumerable<ResponseItem> inputItems, string previousResponseId = null, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(model, nameof(model));
        Argument.AssertNotNull(inputItems, nameof(inputItems));

        var options = new ResponseCreationOptions
        {
            Model = model,
        };
        if (previousResponseId is not null)
        {
            options.PreviousResponseId = previousResponseId;
        }

        foreach (var item in inputItems)
        {
            options.InputItems.Add(item);
        }

        return CreateResponse(options, cancellationToken);
    }

    // CUSTOM: Added convenience method with no options.
    [Experimental("OPENAI001")]
    public virtual Task<ClientResult<ResponseResult>> CreateResponseAsync(string model, IEnumerable<ResponseItem> inputItems, string previousResponseId = null, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(model, nameof(model));
        Argument.AssertNotNull(inputItems, nameof(inputItems));

        var options = new ResponseCreationOptions
        {
            Model = model,
        };
        if (previousResponseId is not null)
        {
            options.PreviousResponseId = previousResponseId;
        }

        foreach (var item in inputItems)
        {
            options.InputItems.Add(item);
        }

        return CreateResponseAsync(options, cancellationToken);
    }

    // CUSTOM: Added convenience method with no options.
    [Experimental("OPENAI001")]
    public virtual ClientResult<ResponseResult> CreateResponse(string model, string userInputText, string previousResponseId = null, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(model, nameof(model));
        Argument.AssertNotNullOrEmpty(userInputText, nameof(userInputText));

        var options = new ResponseCreationOptions
        {
            Model = model,
        };
        if (previousResponseId is not null)
        {
            options.PreviousResponseId = previousResponseId;
        }

        options.InputItems.Add(ResponseItem.CreateUserMessageItem(userInputText));

        return CreateResponse(options, cancellationToken);
    }

    // CUSTOM: Added convenience method with no options.
    [Experimental("OPENAI001")]
    public virtual Task<ClientResult<ResponseResult>> CreateResponseAsync(string model, string userInputText, string previousResponseId = null, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(model, nameof(model));
        Argument.AssertNotNullOrEmpty(userInputText, nameof(userInputText));

        var options = new ResponseCreationOptions
        {
            Model = model,
        };
        if (previousResponseId is not null)
        {
            options.PreviousResponseId = previousResponseId;
        }

        options.InputItems.Add(ResponseItem.CreateUserMessageItem(userInputText));

        return CreateResponseAsync(options, cancellationToken);
    }

    // CUSTOM: Added protocol model method.
    [Experimental("OPENAI001")]
    public virtual Task<AsyncStreamingResult<StreamingResponseUpdate>> CreateResponseStreamingAsync(ResponseCreationOptions options, CancellationToken cancellationToken = default)
    {
        return CreateResponseStreamingAsync(options, cancellationToken.ToRequestOptions(streaming: true));
    }

    internal Task<AsyncStreamingResult<StreamingResponseUpdate>> CreateResponseStreamingAsync(ResponseCreationOptions options, RequestOptions requestOptions)
    {
        Argument.AssertNotNull(options, nameof(options));
        Argument.AssertNotNull(requestOptions, nameof(requestOptions));

        if (options.StreamingEnabled != true)
        {
            throw new InvalidOperationException(
                $"{nameof(ResponseCreationOptions.StreamingEnabled)} must be set to true when calling {nameof(CreateResponseStreamingAsync)}. "
                + $"For non-streaming scenarios, call {nameof(CreateResponseAsync)} instead.");
        }

        if (requestOptions.BufferResponse is true)
        {
            throw new InvalidOperationException($"{nameof(RequestOptions.BufferResponse)} must be set to false when calling {nameof(CreateResponseStreamingAsync)}.");
        }

        return SseStreamingResult.CreateAsync(
            async () => await CreateResponseAsync((BinaryContent)options, requestOptions).ConfigureAwait(false),
            StreamingResponseUpdate.DeserializeStreamingResponseUpdate,
            requestOptions.CancellationToken,
            () => _telemetry?.StartResponsesStreamingScope(options),
            CreateStreamingResult);
    }

    // CUSTOM: Added convenience method with no options.
    [Experimental("OPENAI001")]
    public virtual Task<AsyncStreamingResult<StreamingResponseUpdate>> CreateResponseStreamingAsync(string model, IEnumerable<ResponseItem> inputItems, string previousResponseId = null, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(model, nameof(model));
        Argument.AssertNotNull(inputItems, nameof(inputItems));

        var options = new ResponseCreationOptions
        {
            Model = model,
            StreamingEnabled = true,
        };
        if (previousResponseId is not null)
        {
            options.PreviousResponseId = previousResponseId;
        }

        foreach (var item in inputItems)
        {
            options.InputItems.Add(item);
        }

        return CreateResponseStreamingAsync(options, cancellationToken);
    }

    // CUSTOM: Added convenience method with no options.
    [Experimental("OPENAI001")]
    public virtual Task<AsyncStreamingResult<StreamingResponseUpdate>> CreateResponseStreamingAsync(string model, string userInputText, string previousResponseId = null, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(model, nameof(model));
        Argument.AssertNotNullOrEmpty(userInputText, nameof(userInputText));

        var options = new ResponseCreationOptions
        {
            Model = model,
            StreamingEnabled = true,
        };
        if (previousResponseId is not null)
        {
            options.PreviousResponseId = previousResponseId;
        }

        options.InputItems.Add(ResponseItem.CreateUserMessageItem(userInputText));

        return CreateResponseStreamingAsync(options, cancellationToken);
    }

    #endregion

    #region GetResponse

    // CUSTOM: Temporary workaround for https://github.com/microsoft/typespec/issues/12818
    // TODO: Remove this customization this codegen issue is fixed.
    public virtual ClientResult GetResponse(string responseId, ResponseRetrievalOptions retrievalOptions, RequestOptions requestOptions)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        using PipelineMessage message = this.CreateGetResponseRequest(
            responseId: responseId,
            includedProperties: retrievalOptions?.IncludedProperties,
            streamingEnabled: retrievalOptions?.StreamingEnabled,
            startingAfterSequenceNumber: retrievalOptions?.StartingAfterSequenceNumber,
            streamObfuscationEnabled: retrievalOptions?.StreamObfuscationEnabled,
            options: requestOptions);

        return ClientResult.FromResponse(Pipeline.ProcessMessage(message, requestOptions));
    }

    // CUSTOM: Temporary workaround for https://github.com/microsoft/typespec/issues/12818
    // TODO: Remove this customization this codegen issue is fixed.
    public virtual async Task<ClientResult> GetResponseAsync(string responseId, ResponseRetrievalOptions retrievalOptions, RequestOptions requestOptions)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        using PipelineMessage message = this.CreateGetResponseRequest(
            responseId: responseId,
            includedProperties: retrievalOptions?.IncludedProperties,
            streamingEnabled: retrievalOptions?.StreamingEnabled,
            startingAfterSequenceNumber: retrievalOptions?.StartingAfterSequenceNumber,
            streamObfuscationEnabled: retrievalOptions?.StreamObfuscationEnabled,
            options: requestOptions);

        return ClientResult.FromResponse(await Pipeline.ProcessMessageAsync(message, requestOptions).ConfigureAwait(false));
    }

    // CUSTOM: Added guard against enabling streaming for a non-streaming method.
    [Experimental("OPENAI001")]
    public virtual ClientResult<ResponseResult> GetResponse(string responseId, ResponseRetrievalOptions retrievalOptions = default, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        if (retrievalOptions?.StreamingEnabled == true)
        {
            throw new InvalidOperationException(
                $"{nameof(ResponseRetrievalOptions.StreamingEnabled)} must not be set to true when calling {nameof(GetResponse)}. "
                + $"For streaming scenarios, call {nameof(GetResponseStreamingAsync)} instead.");
        }

        ClientResult result = GetResponse(responseId, retrievalOptions, cancellationToken.ToRequestOptions());
        return ClientResult.FromValue((ResponseResult)result, result.GetRawResponse());
    }

    // CUSTOM: Added guard against enabling streaming for a non-streaming method.
    [Experimental("OPENAI001")]
    public virtual async Task<ClientResult<ResponseResult>> GetResponseAsync(string responseId, ResponseRetrievalOptions retrievalOptions = default, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        if (retrievalOptions?.StreamingEnabled == true)
        {
            throw new InvalidOperationException(
                $"{nameof(ResponseRetrievalOptions.StreamingEnabled)} must not be set to true when calling {nameof(GetResponseAsync)}. "
                + $"For streaming scenarios, call {nameof(GetResponseStreamingAsync)} instead.");
        }

        ClientResult result = await GetResponseAsync(responseId, retrievalOptions, cancellationToken.ToRequestOptions()).ConfigureAwait(false);
        return ClientResult.FromValue((ResponseResult)result, result.GetRawResponse());
    }

    // CUSTOM: Added convenience method with streaming.
    [Experimental("OPENAI001")]
    public virtual Task<AsyncStreamingResult<StreamingResponseUpdate>> GetResponseStreamingAsync(string responseId, ResponseRetrievalOptions retrievalOptions, CancellationToken cancellationToken = default)
    {
        return GetResponseStreamingAsync(responseId, retrievalOptions, cancellationToken.ToRequestOptions(streaming: true));
    }

    // CUSTOM: Added convenience method with streaming and no options.
    [Experimental("OPENAI001")]
    public virtual Task<AsyncStreamingResult<StreamingResponseUpdate>> GetResponseStreamingAsync(string responseId, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        ResponseRetrievalOptions retrievalOptions = new()
        {
            StreamingEnabled = true,
        };

        return GetResponseStreamingAsync(responseId, retrievalOptions, cancellationToken);
    }

    internal Task<AsyncStreamingResult<StreamingResponseUpdate>> GetResponseStreamingAsync(string responseId, ResponseRetrievalOptions retrievalOptions, RequestOptions requestOptions)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));
        Argument.AssertNotNull(retrievalOptions, nameof(retrievalOptions));
        Argument.AssertNotNull(requestOptions, nameof(requestOptions));

        if (retrievalOptions.StreamingEnabled != true)
        {
            throw new InvalidOperationException(
                $"{nameof(ResponseRetrievalOptions.StreamingEnabled)} must be set to true when calling {nameof(GetResponseStreamingAsync)}. "
                + $"For non-streaming scenarios, call {nameof(GetResponseAsync)} instead.");
        }

        if (requestOptions.BufferResponse == true)
        {
            throw new InvalidOperationException(
                $"{nameof(RequestOptions.BufferResponse)} must be set to false when calling {nameof(GetResponseStreamingAsync)}. "
                + $"For non-streaming scenarios, call {nameof(GetResponseAsync)} instead.");
        }

        return SseStreamingResult.CreateAsync(
            async () => await GetResponseAsync(responseId, retrievalOptions, requestOptions).ConfigureAwait(false),
            StreamingResponseUpdate.DeserializeStreamingResponseUpdate,
            requestOptions.CancellationToken,
            resultFactory: CreateStreamingResult);
    }

    #endregion

    #region GetResponseInputItems

    // CUSTOM: Added protocol method that does not paginate.
    public virtual ClientResult GetResponseInputItemCollectionPage(string responseId, ResponsesItemCollectionOptions collectionOptions, RequestOptions requestOptions)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        using PipelineMessage message = CreateGetResponseInputItemsRequest(
            responseId: responseId,
            pageSizeLimit: collectionOptions?.PageSizeLimit,
            order: collectionOptions?.Order?.ToString(),
            afterId: collectionOptions?.AfterId,
            includedProperties: collectionOptions?.IncludedProperties,
            options: requestOptions);

        return ClientResult.FromResponse(Pipeline.ProcessMessage(message, requestOptions));
    }

    // CUSTOM: Added protocol method that does not paginate.
    public virtual async Task<ClientResult> GetResponseInputItemCollectionPageAsync(string responseId, ResponsesItemCollectionOptions collectionOptions, RequestOptions requestOptions)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        using PipelineMessage message = CreateGetResponseInputItemsRequest(
            responseId: responseId,
            pageSizeLimit: collectionOptions?.PageSizeLimit,
            order: collectionOptions?.Order?.ToString(),
            afterId: collectionOptions?.AfterId,
            includedProperties: collectionOptions?.IncludedProperties,
            options: requestOptions);

        return ClientResult.FromResponse(await Pipeline.ProcessMessageAsync(message, requestOptions).ConfigureAwait(false));
    }

    // CUSTOM: Added protocol model method that does not paginate.
    [Experimental("OPENAI001")]
    public virtual ClientResult<ResponsesItemCollectionPage> GetResponseInputItemCollectionPage(string responseId, ResponsesItemCollectionOptions collectionOptions = default, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        ClientResult result = GetResponseInputItemCollectionPage(responseId, collectionOptions, cancellationToken.ToRequestOptions());
        return ClientResult.FromValue((ResponsesItemCollectionPage)result, result.GetRawResponse());
    }

    // CUSTOM: Added protocol model method that does not paginate.
    [Experimental("OPENAI001")]
    public virtual async Task<ClientResult<ResponsesItemCollectionPage>> GetResponseInputItemCollectionPageAsync(string responseId, ResponsesItemCollectionOptions collectionOptions = default, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        ClientResult result = await GetResponseInputItemCollectionPageAsync(responseId, collectionOptions, cancellationToken.ToRequestOptions()).ConfigureAwait(false);
        return ClientResult.FromValue((ResponsesItemCollectionPage)result, result.GetRawResponse());
    }

    // CUSTOM: Temporary workaround for https://github.com/microsoft/typespec/issues/12818
    // TODO: Remove this customization this codegen issue is fixed.
    [Experimental("OPENAI001")]
    public virtual CollectionResult<ResponseItem> GetResponseInputItems(string responseId, ResponsesItemCollectionOptions collectionOptions = default, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        return new ResponsesClientGetResponseInputItemsCollectionResultOfT(
            client: this,
            responseId: responseId,
            pageSizeLimit: collectionOptions?.PageSizeLimit,
            order: collectionOptions?.Order?.ToString(),
            afterId: collectionOptions?.AfterId,
            includedProperties: collectionOptions?.IncludedProperties,
            options: cancellationToken.ToRequestOptions());
    }

    // CUSTOM: Temporary workaround for https://github.com/microsoft/typespec/issues/12818
    // TODO: Remove this customization this codegen issue is fixed.
    [Experimental("OPENAI001")]
    public virtual AsyncCollectionResult<ResponseItem> GetResponseInputItemsAsync(string responseId, ResponsesItemCollectionOptions collectionOptions = default, CancellationToken cancellationToken = default)
    {
        Argument.AssertNotNullOrEmpty(responseId, nameof(responseId));

        return new ResponsesClientGetResponseInputItemsAsyncCollectionResultOfT(
            client: this,
            responseId: responseId,
            pageSizeLimit: collectionOptions?.PageSizeLimit,
            order: collectionOptions?.Order?.ToString(),
            afterId: collectionOptions?.AfterId,
            includedProperties: collectionOptions?.IncludedProperties,
            options: cancellationToken.ToRequestOptions());
    }

    #endregion

    /// <summary>
    /// Creates the result that the streaming methods of this client return for an established streaming response.
    /// </summary>
    /// <remarks>
    /// Derived clients can override this method to observe or transform updates, typically by wrapping
    /// <paramref name="updateProducer"/> and then calling the base implementation. The returned result takes
    /// ownership of <paramref name="response"/>, so exactly one result must be created for it.
    /// </remarks>
    /// <param name="response"> The established streaming response. </param>
    /// <param name="updateProducer"> Reads the updates from the content stream of <paramref name="response"/>. </param>
    /// <param name="cancellationToken"> The cancellation token of the streaming operation. </param>
    /// <returns> A result that can be enumerated once and that owns <paramref name="response"/>. </returns>
    [Experimental("OPENAI001")]
    protected virtual AsyncStreamingResult<StreamingResponseUpdate> CreateStreamingResult(
        PipelineResponse response,
        Func<Stream, CancellationToken, IAsyncEnumerable<StreamingResponseUpdate>> updateProducer,
        CancellationToken cancellationToken)
    {
        Argument.AssertNotNull(response, nameof(response));
        Argument.AssertNotNull(updateProducer, nameof(updateProducer));

        return AsyncStreamingResult.Create(response, updateProducer, cancellationToken);
    }
}
