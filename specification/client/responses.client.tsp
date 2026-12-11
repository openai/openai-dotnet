import "@typespec/http";
import "@azure-tools/typespec-client-generator-core";
import "../base/typespec/responses/main.tsp";

using TypeSpec.Http;
using Azure.ClientGenerator.Core;

namespace OpenAI.Responses {
  @@clientName(OpenAI.Responses, "ResponsesClient", "csharp");
  @@clientNamespace(OpenAI.Responses, "OpenAI.Responses", "csharp");
  @@dynamicModel(OpenAI.Responses, "csharp");

  /**
   * TEMPORARY: For now, this is needed until the streaming operations are implemented because otherwise nothing references these models.
   */
  @@usage(ResponseStreamEvent, Usage.output);

  /**
   * TEMPORARY: For now, do not generate convenience methods for these operations
   */
  @@convenientAPI(getInputTokenCounts, false, "csharp");
  @@convenientAPI(compactConversation, false, "csharp");

  // --------- Operation renames ------------
  @@clientName(getInputTokenCounts, "CountResponseInputTokens");
  @@clientName(compactConversation, "CompactResponse");
  @@clientName(listInputItems, "GetResponseInputItems");

  // --------- Model renames ------------
  @@clientName(ResponseItemCollectionOrder, "ResponsesItemCollectionOrder");
  @@clientName(ResponseItemCollectionOrder.asc, "Ascending");
  @@clientName(ResponseItemCollectionOrder.desc, "Descending");
  @@clientName(Includable, "ResponsesIncludedProperty");
  @@clientName(Includable.`computer_call_output.output.image_url`, "ComputerCallOutputImageUri");
  @@clientName(Includable.`message.input_image.image_url`, "MessageInputImageUri");
  @@clientName(Includable.`message.output_text.logprobs`, "MessageOutputTextLogProbabilities");
  @@clientName(ItemIncludable, "ResponsesItemIncludedProperty");
  @@clientName(ItemIncludable.`computer_call_output.output.image_url`, "ComputerCallOutputImageUri");
  @@clientName(ItemIncludable.`message.input_image.image_url`, "MessageInputImageUri");
  @@clientName(ItemIncludable.`message.output_text.logprobs`, "MessageOutputTextLogProbabilities");
  @@clientName(DotNetResponseRetrievalOptions, "ResponseRetrievalOptions");
  @@clientName(DotNetResponseRetrievalOptions.starting_after, "StartingAfterSequenceNumber");
  @@clientName(DotNetResponseRetrievalOptions.include, "IncludedProperties");
  @@clientName(DotNetResponseRetrievalOptions.stream, "StreamingEnabled");
  @@clientName(DotNetResponseRetrievalOptions.include_obfuscation, "StreamObfuscationEnabled");
  @@clientName(DotNetResponsesItemCollectionOptions, "ResponsesItemCollectionOptions");
  @@clientName(DotNetResponsesItemCollectionOptions.limit, "PageSizeLimit");
  @@clientName(DotNetResponsesItemCollectionOptions.after, "AfterId");
  @@clientName(DotNetResponsesItemCollectionOptions.include, "IncludedProperties");

  // --------- Numeric overrides ---------
  @@alternateType(getResponse::parameters.starting_after, int32);
  @@alternateType(listInputItems::parameters.limit, int32);
  @@alternateType(DotNetResponseRetrievalOptions.starting_after, int32);
  @@alternateType(DotNetResponsesItemCollectionOptions.limit, int32);

  // =============================================

  @@alternateType(TokenCountsResource.input_tokens, int32);
  @@alternateType(ResponseCustomToolCallInputDeltaEvent.output_index, int32);
  @@alternateType(ResponseCustomToolCallInputDoneEvent.output_index, int32);

  @@alternateType(CreateResponse.conversation, `ConversationParam-2`);
  @@alternateType(CreateResponse.`model`, string);
  @@alternateType(CreateResponse.service_tier, DotNetResponseServiceTier);
  @@alternateType(Response.`model`, string);
  @@alternateType(Response.service_tier, DotNetResponseServiceTier);

  // ------------ ItemResources ------------
  @@usage(ItemResource, Usage.input | Usage.output);
  @@visibility(ItemResource.id, Lifecycle.Read);

  @@visibility(CodeInterpreterToolCallItemResource.status, Lifecycle.Read);
  @@clientName(CodeInterpreterToolImageOutput.url, "ImageUri");

  @@visibility(ComputerToolCallItemResource.status, Lifecycle.Read);

  @@visibility(ComputerToolCallOutputItemResource.status, Lifecycle.Read);

  @@visibility(FileSearchToolCallItemResource.status, Lifecycle.Read);

  @@visibility(FunctionToolCallItemResource.status, Lifecycle.Read);
  @@alternateType(FunctionToolCallItemResource.arguments, unknown);
  @@clientName(FunctionToolCallItemResource.name, "FunctionName");
  @@clientName(FunctionToolCallItemResource.arguments, "FunctionArguments");

  @@clientName(FunctionToolCallOutputItem.output, "FunctionOutput");

  @@visibility(ReasoningItemResource.status, Lifecycle.Read);
  @@clientName(ReasoningItemResource.summary, "SummaryParts");

  @@visibility(WebSearchToolCallItemResource.status, Lifecycle.Read);

  @@visibility(ResponsesMessageItemResource.status, Lifecycle.Read);

  @@alternateType(MCPApprovalRequestItemResource.arguments, unknown);
  @@clientName(MCPApprovalRequestItemResource.name, "ToolName");
  @@clientName(MCPApprovalRequestItemResource.arguments, "ToolArguments");

  @@clientName(MCPApprovalResponseItemResource.approve, "Approved");

  @@alternateType(MCPCallItemResource.arguments, unknown);
  @@alternateType(MCPCallItemResource.error, unknown | null);
  @@clientName(MCPCallItemResource.name, "ToolName");
  @@clientName(MCPCallItemResource.arguments, "ToolArguments");
  @@clientName(MCPCallItemResource.output, "ToolOutput");

  @@alternateType(MCPListToolsItemResource.error, unknown | null);
  @@clientName(MCPListToolsItemResource.tools, "ToolDefinitions");

  @@visibility(ImageGenToolCallItemResource.status, Lifecycle.Read);
  @@clientName(ImageGenToolCallItemResource.result, "ImageResultBytes");

  @@visibility(ApplyPatchToolCallItemResource.status, Lifecycle.Read);

  // NOTE: Contrary to other tools, the "status" property of `ApplyPatchToolCallOutputItemResource`
  // is set by the client instead of being set by the server, and it is also required. The "status"
  // property is used to indicate if the client successfully applied the patch or not.

  // This is a data URL. Treat it as a string internally to avoid Uri limits.
  @@alternateType(ItemContentInputImage.image_url, string | null); 
  @@clientName(ItemContentInputImage.image_url, "ImageUri");

  // ------------ Tools ------------

  @@alternateType(CodeInterpreterTool.container, DotNetCodeInterpreterToolContainer);

  @@clientName(FileSearchTool.max_num_results, "MaxResultCount");

  @@clientName(CustomTool.name, "ToolName");
  @@clientName(CustomTool.description, "ToolDescription");
  @@clientName(CustomTool.format, "ToolFormat");

  @@clientName(CustomToolCallItem.name, "ToolName");
  @@alternateType(CustomToolCallOutputItem.output, ItemContent[]);

  @@alternateType(FunctionToolCallOutputItem.output, ItemContent[]);

  @@clientName(ResponseCustomToolCallInputDeltaEvent.delta, "InputDelta");

  @@clientName(FunctionTool.name, "FunctionName");
  @@clientName(FunctionTool.description, "FunctionDescription");
  @@clientName(FunctionTool.parameters, "FunctionParameters");
  @@clientName(FunctionTool.strict, "StrictModeEnabled");

  @@alternateType(MCPTool.server_url, url);
  @@alternateType(MCPTool.allowed_tools, MCPToolFilter | null);
  @@clientName(MCPTool.server_url, "ServerUri");
  @@clientName(MCPTool.authorization, "AuthorizationToken");

  @@clientName(MCPToolFilter.read_only, "IsReadOnly");

  @@clientName(Responses.listInputItems, "GetResponseInputItems");

  // This is a data URL. Treat it as a string internally to avoid Uri limits.
  @@alternateType(ImageGenToolInputImageMask.image_url, string);
  @@clientName(ImageGenToolInputImageMask.image_url, "ImageUri");

  // ------------ Tool Choice Objects ------------
  @@clientName(ToolChoiceObjectCustom.name, "ToolName");
  @@clientName(ToolChoiceObjectMCP.name, "ToolName");
  @@clientName(ToolChoiceObjectFunction.name, "FunctionName");


  // ------------ Streaming ------------

  @@usage(ResponseStreamEvent, Usage.json);

  @@alternateType(ResponseFunctionCallArgumentsDoneEvent.arguments, unknown);
  @@clientName(ResponseFunctionCallArgumentsDoneEvent.name, "FunctionName");
  @@clientName(ResponseFunctionCallArgumentsDoneEvent.arguments, "FunctionArguments");

  @@alternateType(ResponseFunctionCallArgumentsDeltaEvent.delta, unknown);

  @@alternateType(ResponseMcpCallArgumentsDoneEvent.arguments, unknown);
  @@clientName(ResponseMcpCallArgumentsDoneEvent.arguments, "ToolArguments");

  @@alternateType(ResponseMcpCallArgumentsDeltaEvent.delta, unknown);

  @@clientName(ResponseImageGenerationCallPartialImageEvent.partial_image_b64, "PartialImageBytes");

  @@clientName(ResponseOutputTextDeltaEvent.logprobs, "TokenLogProbabilities");
  @@clientName(ResponseOutputTextDoneEvent.logprobs, "TokenLogProbabilities");


  // ------------ Others ------------

  @@clientName(CreateResponse.prompt_cache_retention, "PromptCacheRetentionPolicy");
  @@clientName(Response.prompt_cache_retention, "PromptCacheRetentionPolicy");
  @@clientName(PromptCacheRetention.`24h`, "Max24Hours");
  @@clientName(ResponsesReasoningEffort.xhigh, "ExtraHigh");
  @@clientName(ResponseUsage.input_tokens_details::type.cache_write_tokens, "CacheWriteTokenCount");
}

// --------- Operation overrides ---------

namespace Customizations {
  /**
   * Move the optional query parameters into a property bag.
   */
  @get
  @route("/responses/{response_id}")
  op customGetResponse(
    @path response_id: string,
    @header accept: OpenAI.Responses.ResponseAccept,
    retrieval_options?: OpenAI.Responses.DotNetResponseRetrievalOptions
  ):
    | OpenAI.Responses.Response
    | (NotFoundResponse & OpenAI.Responses.ResponseErrorResponse)
    | {
        @statusCode statusCode: 429;
        @header("Retry-After") RetryAfter?: integer;
        @body body: OpenAI.Responses.ResponseErrorResponse;
      };
  @@override(OpenAI.Responses.getResponse, customGetResponse);

  /**
   * Move the optional query parameters into a property bag.
   */
  @get
  @route("/responses/{response_id}/input_items")
  @list
  op customListInputItems(
    @path response_id: string,
    collection_options?: OpenAI.Responses.DotNetResponsesItemCollectionOptions
  ):
    | OpenAI.Responses.ResponseItemList
    | (NotFoundResponse & OpenAI.Responses.ResponseErrorResponse)
    | {
        @statusCode statusCode: 429;
        @header("Retry-After") RetryAfter?: integer;
        @body body: OpenAI.Responses.ResponseErrorResponse;
      };
  @@override(OpenAI.Responses.listInputItems, customListInputItems);
}