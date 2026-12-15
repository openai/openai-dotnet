import "@typespec/http";
import "@typespec/openapi";
import "@typespec/sse";

import "./models.tsp";
import "./models_items.tsp";
import "./models_streaming.tsp";
import "./models_tools.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.SSE;

namespace OpenAI.Responses;

@tag("Responses")
@operationId("createResponse")
@summary("Create a model response")
@post
@route("/responses")
op createResponse(
  @body body: CreateResponse,
  @header accept: ResponseAccept,
):
  | Response
  | (BadRequestResponse & ResponseErrorResponse)
  | (NotFoundResponse & ResponseErrorResponse)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: ResponseErrorResponse;
    }
  | {
      @statusCode statusCode: 503;
      @header("Retry-After") RetryAfter?: integer;
      @body body: ResponseErrorResponse;
    };

// TODO:
// - Define createResponseStreaming operation
// - Add @sharedRoute decorator to createResponse operation
// - Remove client decorator `@@usage(ResponseStreamEvent, Usage.output);`
//
// @tag("Responses")
// @operationId("createResponseStreaming")
// @summary("Create a model response")
// @post
// @route("/responses")
// @sharedRoute
// op createResponseStreaming(
//   @body body: CreateResponse,
// ):
//   | {
//       @header contentType: "text/event-stream";
//       @body body: SSEStream<ResponseStreamEvent>;
//     }
//   | (BadRequestResponse & ResponseErrorResponse)
//   | (NotFoundResponse & ResponseErrorResponse)
//   | {
//       @statusCode statusCode: 429;
//       @header("Retry-After") RetryAfter?: integer;
//       @body body: ResponseErrorResponse;
//     }
//   | {
//       @statusCode statusCode: 503;
//       @header("Retry-After") RetryAfter?: integer;
//       @body body: ResponseErrorResponse;
//     };

model DotNetResponseRetrievalOptions {
  @query(#{ name: "include[]", explode: true }) include?: Includable[],
  @query(#{ explode: true }) stream?: boolean,
  @query(#{ explode: true }) starting_after?: integer,
  @query(#{ explode: true }) include_obfuscation?: boolean,
}

alias ResponseAccept = "application/json" | "text/event-stream";

@tag("Responses")
@operationId("getResponse")
@summary("Get a model response")
@get
@route("/responses/{response_id}")
op getResponse(
  @path response_id: string,
  @header accept: ResponseAccept,
  ...DotNetResponseRetrievalOptions
):
  | Response
  | (NotFoundResponse & ResponseErrorResponse)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: ResponseErrorResponse;
    };

// TODO:
// - Define getResponseStreaming operation
// - Add @sharedRoute decorator to getResponse operation
// - Remove client decorator `@@usage(ResponseStreamEvent, Usage.output);`
//
// @tag("Responses")
// @operationId("getResponseStreaming")
// @summary("Get a model response")
// @get
// @route("/responses/{response_id}")
// @sharedRoute
// op getResponseStreaming(
//   @path response_id: string,
//   @query(#{ explode: true }) include?: Includable[],
//   @query(#{ explode: true }) stream?: boolean,
//   @query(#{ explode: true }) starting_after?: integer,
//   @query(#{ explode: true }) include_obfuscation?: boolean,
// ):
//   | {
//       @header contentType: "text/event-stream";
//       @body body: SSEStream<ResponseStreamEvent>;
//     }
//   | (NotFoundResponse & ResponseErrorResponse)
//   | {
//       @statusCode statusCode: 429;
//       @header("Retry-After") RetryAfter?: integer;
//       @body body: ResponseErrorResponse;
//     };

@tag("Responses")
@operationId("deleteResponse")
@summary("Delete a model response")
@delete
@route("/responses/{response_id}")
op deleteResponse(@path response_id: string):
  | DeleteResponseResponse
  | (NotFoundResponse & ResponseErrorResponse)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: ResponseErrorResponse;
    };

@tag("Responses")
@operationId("cancelResponse")
@summary("Cancel a response")
@post
@route("/responses/{response_id}/cancel")
op cancelResponse(@path response_id: string):
  | Response
  | (NotFoundResponse & ResponseErrorResponse)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: ResponseErrorResponse;
    };

model DotNetResponsesItemCollectionOptions {
  @query(#{ explode: true }) limit?: integer,
  @query(#{ explode: true }) order?: ResponseItemCollectionOrder,
  @query(#{ explode: true }) @continuationToken after?: string,
  @query(#{ name: "include[]", explode: true }) include?: ItemIncludable[],
}

@tag("Responses")
@operationId("listInputItems")
@summary("List input items")
@get
@route("/responses/{response_id}/input_items")
@list
op listInputItems(
  @path response_id: string,
  ...DotNetResponsesItemCollectionOptions
):
  | ResponseItemList
  | (NotFoundResponse & ResponseErrorResponse)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: ResponseErrorResponse;
    };

@tag("Responses")
@operationId("getInputTokenCounts")
@summary("Get input token counts")
@post
@route("/responses/input_tokens")
op getInputTokenCounts(@body body: TokenCountsBody):
  | TokenCountsResource
  | (BadRequestResponse & ResponseErrorResponse)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: ResponseErrorResponse;
    };

@tag("Responses")
@operationId("compactConversation")
@summary("Compact conversation")
@post
@route("/responses/compact")
op compactConversation(@body body: CompactResponseMethodPublicBody):
  | CompactResource
  | (BadRequestResponse & ResponseErrorResponse)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: ResponseErrorResponse;
    }
  | {
      @statusCode statusCode: 503;
      @header("Retry-After") RetryAfter?: integer;
      @body body: ResponseErrorResponse;
    };
