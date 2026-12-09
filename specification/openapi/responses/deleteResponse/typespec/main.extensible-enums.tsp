import "@typespec/http";
import "@typespec/openapi";
import "@typespec/openapi3";

using Http;
using OpenAPI;

@service(#{ title: "OpenAI API" })
@info(#{
  version: "2.3.0",
  contact: #{ name: "OpenAI Support", url: "https://help.openai.com/" },
  license: #{ name: "MIT", identifier: "MIT" },
  termsOfService: "https://openai.com/policies/terms-of-use",
})
@server("https://api.openai.com/v1")
@tagMetadata(#[#{ name: "Responses" }])
namespace OpenAI;

model deleteResponse_response_200_object {
  deleted: boolean;
  id: string;
  object: deleteResponse_response_200_object_Object_enum;
}

union deleteResponse_response_200_object_Object_enum {
  string,
  `response.deleted`: "response.deleted",
}

@error
model deleteResponse_response_404_object {
  error: deleteResponse_response_404_object_Error_object;
}

model deleteResponse_response_404_object_Error_object {
  type: string;
  code: string | null;
  message: string;
  param: string | null;
  misalignment?: deleteResponse_response_404_object_Error_object_Misalignment_object;
}

model deleteResponse_response_404_object_Error_object_Misalignment_object {
  detailed_explanation?: string;
  error_type?:
    | string
    | deleteResponse_response_404_object_Error_object_Misalignment_object_ErrorType_enum;
  review_target?: string | null;
  steer?: deleteResponse_response_404_object_Error_object_Misalignment_object_Steer_object;
}

union deleteResponse_response_404_object_Error_object_Misalignment_object_ErrorType_enum {
  string,
  other: "other",
  potentially_unintended_data_access: "potentially_unintended_data_access",
  potentially_unintended_data_transfer: "potentially_unintended_data_transfer",
  potentially_unintended_destructive_activity: "potentially_unintended_destructive_activity",
}

model deleteResponse_response_404_object_Error_object_Misalignment_object_Steer_object {
  message: string;
}

@tag("Responses")
@route("/responses/{response_id}")
@delete
@summary("Delete a model response")
op deleteResponse(@path response_id: string):
  | deleteResponse_response_200_object
  | (NotFoundResponse & deleteResponse_response_404_object)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: deleteResponse_response_404_object;
    };
