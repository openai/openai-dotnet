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

model cancelResponse_response_200_object {
  access_programs: cancelResponse_response_200_object_AccessPrograms_object | null;
  created_at: numeric;
  error: cancelResponse_response_200_object_Error_object | null;
  id: string;
  incomplete_details: cancelResponse_response_200_object_IncompleteDetails_object | null;
  instructions: cancelResponse_response_200_object_Instructions_union | null;
  metadata: cancelResponse_response_200_object_Metadata_dictionary | null;
  `model`: string | cancelResponse_response_200_object_Model_enum;
  object: cancelResponse_response_200_object_Object_enum;
  output: cancelResponse_response_200_object_Output_array_item_discriminatedObject[];
  parallel_tool_calls: boolean;
  temperature: numeric | null;
  tool_choice: cancelResponse_response_200_object_ToolChoice_union;
  tools: cancelResponse_response_200_object_Tools_array_item_discriminatedObject[];
  top_p: numeric | null;
  background?: boolean | null;
  completed_at?: numeric | null;
  conversation?: cancelResponse_response_200_object_Conversation_object | null;
  max_output_tokens?: integer | null;
  max_tool_calls?: integer | null;
  moderation?: cancelResponse_response_200_object_Moderation_object | null;
  output_text?: string | null;
  previous_response_id?: string | null;
  prompt?: cancelResponse_response_200_object_Prompt_object | null;
  prompt_cache_diagnostics?: cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject;
  prompt_cache_key?: string | null;
  prompt_cache_options?: cancelResponse_response_200_object_PromptCacheOptions_object;
  #deprecated "deprecated"
  prompt_cache_retention?: cancelResponse_response_200_object_PromptCacheRetention_enum | null;
  reasoning?: cancelResponse_response_200_object_Reasoning_object | null;
  safety_identifier?: string | null;
  service_tier?: cancelResponse_response_200_object_ServiceTier_enum | null;
  status?: cancelResponse_response_200_object_Status_enum;
  text?: cancelResponse_response_200_object_Text_object;
  tool_usage?: cancelResponse_response_200_object_ToolUsage_object;
  top_logprobs?: integer | null;
  truncation?: cancelResponse_response_200_object_Truncation_enum | null;
  usage?: cancelResponse_response_200_object_Usage_object | null;
  #deprecated "deprecated"
  user?: string | null;
}

model cancelResponse_response_200_object_AccessPrograms_object {
  cyber: cancelResponse_response_200_object_AccessPrograms_object_Cyber_enum;
}

union cancelResponse_response_200_object_AccessPrograms_object_Cyber_enum {
  string,
  daybreak_blue: "daybreak_blue",
  daybreak_red: "daybreak_red",
  standard: "standard",
}

model cancelResponse_response_200_object_Error_object {
  type: string | null;
  code: cancelResponse_response_200_object_Error_object_Code_enum;
  message: string;
  misalignment?: cancelResponse_response_200_object_Error_object_Misalignment_object;
  param?: string | null;
}

union cancelResponse_response_200_object_Error_object_Code_enum {
  string,
  bio_policy: "bio_policy",
  data_residency_mismatch: "data_residency_mismatch",
  empty_image_file: "empty_image_file",
  failed_to_download_image: "failed_to_download_image",
  image_content_policy_violation: "image_content_policy_violation",
  image_file_not_found: "image_file_not_found",
  image_file_too_large: "image_file_too_large",
  image_parse_error: "image_parse_error",
  image_too_large: "image_too_large",
  image_too_small: "image_too_small",
  invalid_base64_image: "invalid_base64_image",
  invalid_image: "invalid_image",
  invalid_image_format: "invalid_image_format",
  invalid_image_mode: "invalid_image_mode",
  invalid_image_url: "invalid_image_url",
  invalid_prompt: "invalid_prompt",
  misalignment_policy_violation: "misalignment_policy_violation",
  rate_limit_exceeded: "rate_limit_exceeded",
  server_error: "server_error",
  unsupported_image_media_type: "unsupported_image_media_type",
  vector_store_timeout: "vector_store_timeout",
}

model cancelResponse_response_200_object_Error_object_Misalignment_object {
  detailed_explanation?: string;
  error_type?:
    | string
    | cancelResponse_response_200_object_Error_object_Misalignment_object_ErrorType_enum;
  review_target?: string | null;
  steer?: cancelResponse_response_200_object_Error_object_Misalignment_object_Steer_object;
}

union cancelResponse_response_200_object_Error_object_Misalignment_object_ErrorType_enum {
  string,
  other: "other",
  potentially_unintended_data_access: "potentially_unintended_data_access",
  potentially_unintended_data_transfer: "potentially_unintended_data_transfer",
  potentially_unintended_destructive_activity: "potentially_unintended_destructive_activity",
}

model cancelResponse_response_200_object_Error_object_Misalignment_object_Steer_object {
  message: string;
}

model cancelResponse_response_200_object_IncompleteDetails_object {
  reason?: cancelResponse_response_200_object_IncompleteDetails_object_Reason_enum;
}

union cancelResponse_response_200_object_IncompleteDetails_object_Reason_enum {
  string,
  content_filter: "content_filter",
  max_messages: "max_messages",
  max_output_tokens: "max_output_tokens",
  steered: "steered",
}

@oneOf
union cancelResponse_response_200_object_Instructions_union {
  cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator {
  string,
  additional_tools: "additional_tools",
  apply_patch_call: "apply_patch_call",
  apply_patch_call_output: "apply_patch_call_output",
  code_interpreter_call: "code_interpreter_call",
  compaction: "compaction",
  compaction_trigger: "compaction_trigger",
  computer_call: "computer_call",
  computer_call_output: "computer_call_output",
  configuration_update: "configuration_update",
  custom_tool_call: "custom_tool_call",
  custom_tool_call_output: "custom_tool_call_output",
  file_search_call: "file_search_call",
  function_call: "function_call",
  function_call_output: "function_call_output",
  image_generation_call: "image_generation_call",
  item_reference: "item_reference",
  local_shell_call: "local_shell_call",
  local_shell_call_output: "local_shell_call_output",
  mcp_approval_request: "mcp_approval_request",
  mcp_approval_response: "mcp_approval_response",
  mcp_call: "mcp_call",
  mcp_list_tools: "mcp_list_tools",
  message: "message",
  program: "program",
  program_output: "program_output",
  reasoning: "reasoning",
  shell_call: "shell_call",
  shell_call_output: "shell_call_output",
  tool_search_call: "tool_search_call",
  tool_search_output: "tool_search_output",
  web_search_call: "web_search_call",
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfAdditionalTools
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.additional_tools;
  role: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  tools: cancelResponse_response_200_object_Tools_array_item_discriminatedObject[];
  id?: string | null;
}

union cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum {
  string,
  developer: "developer",
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfApplyPatchCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.apply_patch_call;
  call_id: string;
  operation: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfApplyPatchCallOutput
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.apply_patch_call_output;
  call_id: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  output?: string | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCodeInterpreterCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.code_interpreter_call;
  code: string | null;
  container_id: string;
  id: string;
  outputs:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject[]
    | null;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCompaction
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.compaction;
  encrypted_content: string;
  id?: string | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCompactionTrigger
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.compaction_trigger;
  id?: string | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfComputerCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.computer_call;
  call_id: string;
  id: string;
  pending_safety_checks: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  action?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject;
  actions?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject[];
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfComputerCallOutput
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.computer_call_output;
  call_id: string;
  output: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject;
  acknowledged_safety_checks?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[]
    | null;
  id?: string | null;
  status?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.configuration_update;
  id?: string | null;
  reasoning?: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object;
  text?: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object {
  effort?: cancelResponse_response_200_object_Reasoning_object_Effort_enum | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object {
  format: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject;
}

@discriminator("type")
model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator {
  string,
  json_schema: "json_schema",
  text: "text",
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfJsonSchema
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator.json_schema;
  name: string;
  schema: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary;
  description?: string;
  strict?: boolean | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfText
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator.text;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCustomToolCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.custom_tool_call;
  call_id: string;
  input: string;
  name: string;
  async?: boolean;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCustomToolCallOutput
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.custom_tool_call_output;
  call_id: string;
  output: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFileSearchCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.file_search_call;
  id: string;
  queries: string[];
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  results?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object[]
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.function_call;
  arguments: string;
  call_id: string;
  name: string;
  async?: boolean;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
  status?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.function_call_output;
  output: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union;
  call_id?: string | null;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  name?: string | null;
  `namespace`?: string | null;
  status?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

@oneOf
union cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union {
  cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator {
  string,
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputFile
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_file;
  detail?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string | null;
  file_id?: string | null;
  file_url?: url | null;
  filename?: string | null;
  prompt_cache_breakpoint?:
    | cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputImage
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_image;
  detail?:
    | cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum
    | null;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?:
    | cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputText
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?:
    | cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfImageGenerationCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.image_generation_call;
  id: string;
  result: string | null;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum;
  action?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum
    | null;
  background?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum
    | null;
  error?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object;
  output_format?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum
    | null;
  quality?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum
    | null;
  revised_prompt?: string | null;
  size?:
    | string
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfItemReference
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.item_reference;
  id: string;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfLocalShellCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.local_shell_call;
  action: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject;
  call_id: string;
  id: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfLocalShellCallOutput
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.local_shell_call_output;
  id: string;
  output: string;
  status?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpApprovalRequest
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.mcp_approval_request;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpApprovalResponse
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.mcp_approval_response;
  approval_request_id: string;
  approve: boolean;
  id?: string | null;
  reason?: string | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.mcp_call;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
  approval_request_id?: string | null;
  error?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject
    | null;
  output?: string | null;
  status?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Status_enum;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpListTools
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.mcp_list_tools;
  id: string;
  server_label: string;
  tools: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object[];
  error?: string | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.message;
  content: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject[];
  role: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Role_enum;
  id?: string;
  phase?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Phase_enum
    | null;
  status?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator {
  string,
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
  output_text: "output_text",
  refusal: "refusal",
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_file;
  detail?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_image;
  detail: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputText
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.output_text;
  annotations: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject[];
  logprobs: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object[];
  text: string;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfRefusal
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.refusal;
  refusal: string;
}

union cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Role_enum {
  string,
  assistant: "assistant",
  developer: "developer",
  system: "system",
  user: "user",
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfProgram
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.program;
  call_id: string;
  code: string;
  fingerprint: string;
  id: string;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfProgramOutput
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.program_output;
  call_id: string;
  id: string;
  result: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfReasoning
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.reasoning;
  id: string;
  summary: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject[];
  content?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject[];
  encrypted_content?: string | null;
  status?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.shell_call;
  action: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Action_object;
  call_id: string;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  environment?:
    | cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject
    | null;
  id?: string | null;
  status?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Action_object {
  commands: string[];
  max_output_length?: integer | null;
  timeout_ms?: integer | null;
}

@discriminator("type")
model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator {
  string,
  container_reference: "container_reference",
  local: "local",
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfContainerReference
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.container_reference;
  container_id: string;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.local;
  skills?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCallOutput
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.shell_call_output;
  call_id: string;
  output: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object[];
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  max_output_length?: integer | null;
  status?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object {
  outcome: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject;
  stderr: string;
  stdout: string;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfToolSearchCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.tool_search_call;
  arguments: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object;
  call_id?: string | null;
  execution?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id?: string | null;
  status?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfToolSearchOutput
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.tool_search_output;
  tools: cancelResponse_response_200_object_Tools_array_item_discriminatedObject[];
  call_id?: string | null;
  execution?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id?: string | null;
  status?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfWebSearchCall
  extends cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.web_search_call;
  id: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  action?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject;
}

model cancelResponse_response_200_object_Metadata_dictionary {
  ...Record<string>;
}

union cancelResponse_response_200_object_Model_enum {
  string,
  `chatgpt-4o-latest`: "chatgpt-4o-latest",
  `codex-mini-latest`: "codex-mini-latest",
  `computer-use-preview`: "computer-use-preview",
  `computer-use-preview-2025-03-11`: "computer-use-preview-2025-03-11",
  `gpt-3.5-turbo`: "gpt-3.5-turbo",
  `gpt-3.5-turbo-0125`: "gpt-3.5-turbo-0125",
  `gpt-3.5-turbo-0301`: "gpt-3.5-turbo-0301",
  `gpt-3.5-turbo-0613`: "gpt-3.5-turbo-0613",
  `gpt-3.5-turbo-1106`: "gpt-3.5-turbo-1106",
  `gpt-3.5-turbo-16k`: "gpt-3.5-turbo-16k",
  `gpt-3.5-turbo-16k-0613`: "gpt-3.5-turbo-16k-0613",
  `gpt-4`: "gpt-4",
  `gpt-4-0125-preview`: "gpt-4-0125-preview",
  `gpt-4-0314`: "gpt-4-0314",
  `gpt-4-0613`: "gpt-4-0613",
  `gpt-4-1106-preview`: "gpt-4-1106-preview",
  `gpt-4-32k`: "gpt-4-32k",
  `gpt-4-32k-0314`: "gpt-4-32k-0314",
  `gpt-4-32k-0613`: "gpt-4-32k-0613",
  `gpt-4-turbo`: "gpt-4-turbo",
  `gpt-4-turbo-2024-04-09`: "gpt-4-turbo-2024-04-09",
  `gpt-4-turbo-preview`: "gpt-4-turbo-preview",
  `gpt-4-vision-preview`: "gpt-4-vision-preview",
  `gpt-4.1`: "gpt-4.1",
  `gpt-4.1-2025-04-14`: "gpt-4.1-2025-04-14",
  `gpt-4.1-mini`: "gpt-4.1-mini",
  `gpt-4.1-mini-2025-04-14`: "gpt-4.1-mini-2025-04-14",
  `gpt-4.1-nano`: "gpt-4.1-nano",
  `gpt-4.1-nano-2025-04-14`: "gpt-4.1-nano-2025-04-14",
  `gpt-4o`: "gpt-4o",
  `gpt-4o-2024-05-13`: "gpt-4o-2024-05-13",
  `gpt-4o-2024-08-06`: "gpt-4o-2024-08-06",
  `gpt-4o-2024-11-20`: "gpt-4o-2024-11-20",
  `gpt-4o-audio-preview`: "gpt-4o-audio-preview",
  `gpt-4o-audio-preview-2024-10-01`: "gpt-4o-audio-preview-2024-10-01",
  `gpt-4o-audio-preview-2024-12-17`: "gpt-4o-audio-preview-2024-12-17",
  `gpt-4o-audio-preview-2025-06-03`: "gpt-4o-audio-preview-2025-06-03",
  `gpt-4o-mini`: "gpt-4o-mini",
  `gpt-4o-mini-2024-07-18`: "gpt-4o-mini-2024-07-18",
  `gpt-4o-mini-audio-preview`: "gpt-4o-mini-audio-preview",
  `gpt-4o-mini-audio-preview-2024-12-17`: "gpt-4o-mini-audio-preview-2024-12-17",
  `gpt-4o-mini-search-preview`: "gpt-4o-mini-search-preview",
  `gpt-4o-mini-search-preview-2025-03-11`: "gpt-4o-mini-search-preview-2025-03-11",
  `gpt-4o-search-preview`: "gpt-4o-search-preview",
  `gpt-4o-search-preview-2025-03-11`: "gpt-4o-search-preview-2025-03-11",
  `gpt-5`: "gpt-5",
  `gpt-5-2025-08-07`: "gpt-5-2025-08-07",
  `gpt-5-chat-latest`: "gpt-5-chat-latest",
  `gpt-5-codex`: "gpt-5-codex",
  `gpt-5-mini`: "gpt-5-mini",
  `gpt-5-mini-2025-08-07`: "gpt-5-mini-2025-08-07",
  `gpt-5-nano`: "gpt-5-nano",
  `gpt-5-nano-2025-08-07`: "gpt-5-nano-2025-08-07",
  `gpt-5-pro`: "gpt-5-pro",
  `gpt-5-pro-2025-10-06`: "gpt-5-pro-2025-10-06",
  `gpt-5.1`: "gpt-5.1",
  `gpt-5.1-2025-11-13`: "gpt-5.1-2025-11-13",
  `gpt-5.1-chat-latest`: "gpt-5.1-chat-latest",
  `gpt-5.1-codex`: "gpt-5.1-codex",
  `gpt-5.1-codex-max`: "gpt-5.1-codex-max",
  `gpt-5.1-mini`: "gpt-5.1-mini",
  `gpt-5.2`: "gpt-5.2",
  `gpt-5.2-2025-12-11`: "gpt-5.2-2025-12-11",
  `gpt-5.2-chat-latest`: "gpt-5.2-chat-latest",
  `gpt-5.2-pro`: "gpt-5.2-pro",
  `gpt-5.2-pro-2025-12-11`: "gpt-5.2-pro-2025-12-11",
  `gpt-5.3-chat-latest`: "gpt-5.3-chat-latest",
  `gpt-5.4`: "gpt-5.4",
  `gpt-5.4-mini`: "gpt-5.4-mini",
  `gpt-5.4-mini-2026-03-17`: "gpt-5.4-mini-2026-03-17",
  `gpt-5.4-nano`: "gpt-5.4-nano",
  `gpt-5.4-nano-2026-03-17`: "gpt-5.4-nano-2026-03-17",
  `gpt-5.5`: "gpt-5.5",
  `gpt-5.5-2026-04-23`: "gpt-5.5-2026-04-23",
  `gpt-5.5-pro`: "gpt-5.5-pro",
  `gpt-5.5-pro-2026-04-23`: "gpt-5.5-pro-2026-04-23",
  `gpt-5.6-cyber`: "gpt-5.6-cyber",
  `gpt-5.6-luna`: "gpt-5.6-luna",
  `gpt-5.6-sol`: "gpt-5.6-sol",
  `gpt-5.6-terra`: "gpt-5.6-terra",
  `gpt-6-astra`: "gpt-6-astra",
  `gpt-6-luna`: "gpt-6-luna",
  `gpt-6-sol`: "gpt-6-sol",
  `gpt-6.1-sol`: "gpt-6.1-sol",
  `gpt-6.1-terra`: "gpt-6.1-terra",
  `gpt-audio-mini`: "gpt-audio-mini",
  `gpt-audio-mini-2025-12-15`: "gpt-audio-mini-2025-12-15",
  `gpt-daybreak-blue-latest`: "gpt-daybreak-blue-latest",
  `gpt-daybreak-red-latest`: "gpt-daybreak-red-latest",
  `gpt-rosalind-research`: "gpt-rosalind-research",
  o1: "o1",
  `o1-2024-12-17`: "o1-2024-12-17",
  `o1-mini`: "o1-mini",
  `o1-mini-2024-09-12`: "o1-mini-2024-09-12",
  `o1-preview`: "o1-preview",
  `o1-preview-2024-09-12`: "o1-preview-2024-09-12",
  `o1-pro`: "o1-pro",
  `o1-pro-2025-03-19`: "o1-pro-2025-03-19",
  o3: "o3",
  `o3-2025-04-16`: "o3-2025-04-16",
  `o3-deep-research`: "o3-deep-research",
  `o3-deep-research-2025-06-26`: "o3-deep-research-2025-06-26",
  `o3-mini`: "o3-mini",
  `o3-mini-2025-01-31`: "o3-mini-2025-01-31",
  `o3-pro`: "o3-pro",
  `o3-pro-2025-06-10`: "o3-pro-2025-06-10",
  `o4-mini`: "o4-mini",
  `o4-mini-2025-04-16`: "o4-mini-2025-04-16",
  `o4-mini-deep-research`: "o4-mini-deep-research",
  `o4-mini-deep-research-2025-06-26`: "o4-mini-deep-research-2025-06-26",
}

union cancelResponse_response_200_object_Object_enum {
  string,
  response: "response",
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator {
  string,
  additional_tools: "additional_tools",
  apply_patch_call: "apply_patch_call",
  apply_patch_call_output: "apply_patch_call_output",
  code_interpreter_call: "code_interpreter_call",
  compaction: "compaction",
  computer_call: "computer_call",
  computer_call_output: "computer_call_output",
  custom_tool_call: "custom_tool_call",
  custom_tool_call_output: "custom_tool_call_output",
  file_search_call: "file_search_call",
  function_call: "function_call",
  function_call_output: "function_call_output",
  image_generation_call: "image_generation_call",
  local_shell_call: "local_shell_call",
  local_shell_call_output: "local_shell_call_output",
  mcp_approval_request: "mcp_approval_request",
  mcp_approval_response: "mcp_approval_response",
  mcp_call: "mcp_call",
  mcp_list_tools: "mcp_list_tools",
  message: "message",
  program: "program",
  program_output: "program_output",
  reasoning: "reasoning",
  shell_call: "shell_call",
  shell_call_output: "shell_call_output",
  tool_search_call: "tool_search_call",
  tool_search_output: "tool_search_output",
  web_search_call: "web_search_call",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.additional_tools;
  id: string;
  role: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  tools: cancelResponse_response_200_object_Tools_array_item_discriminatedObject[];
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum {
  string,
  assistant: "assistant",
  critic: "critic",
  developer: "developer",
  discriminator: "discriminator",
  system: "system",
  tool: "tool",
  `unknown`: "unknown",
  user: "user",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.apply_patch_call;
  call_id: string;
  id: string;
  operation: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator {
  string,
  create_file: "create_file",
  delete_file: "delete_file",
  update_file: "update_file",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfCreateFile
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator.create_file;
  diff: string;
  path: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfDeleteFile
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator.delete_file;
  path: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfUpdateFile
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator.update_file;
  diff: string;
  path: string;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum {
  string,
  completed: "completed",
  in_progress: "in_progress",
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator {
  string,
  direct: "direct",
  program: "program",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfDirect
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator.direct;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfProgram
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator.program;
  caller_id: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.apply_patch_call_output;
  call_id: string;
  id: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
  output?: string | null;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.code_interpreter_call;
  code: string | null;
  container_id: string;
  id: string;
  outputs:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject[]
    | null;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator {
  string,
  image: "image",
  logs: "logs",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfImage
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator.image;
  url: url;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfLogs
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator.logs;
  logs: string;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  interpreting: "interpreting",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCompaction
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.compaction;
  encrypted_content: string;
  id: string;
  created_by?: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.computer_call;
  call_id: string;
  id: string;
  pending_safety_checks: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  action?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject;
  actions?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject[];
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object {
  id: string;
  code?: string | null;
  message?: string | null;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum {
  string,
  completed: "completed",
  in_progress: "in_progress",
  incomplete: "incomplete",
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator {
  string,
  click: "click",
  double_click: "double_click",
  drag: "drag",
  keypress: "keypress",
  move: "move",
  screenshot: "screenshot",
  scroll: "scroll",
  type: "type",
  wait: "wait",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.click;
  button: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum {
  string,
  back: "back",
  forward: "forward",
  left: "left",
  right: "right",
  wheel: "wheel",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDoubleClick
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.double_click;
  keys: string[] | null;
  x: integer;
  y: integer;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.drag;
  path: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object[];
  keys?: string[] | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object {
  x: integer;
  y: integer;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfKeypress
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.keypress;
  keys: string[];
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfMove
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.move;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScreenshot
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.screenshot;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScroll
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.scroll;
  scroll_x: integer;
  scroll_y: integer;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfType
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.type;
  text: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfWait
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.wait;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.computer_call_output;
  call_id: string;
  id: string;
  output: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum;
  acknowledged_safety_checks?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  created_by?: string;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_discriminator {
  string,
  computer_screenshot: "computer_screenshot",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_typeOfComputerScreenshot
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_discriminator.computer_screenshot;
  file_id?: string;
  image_url?: url;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum {
  string,
  completed: "completed",
  incomplete: "incomplete",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.custom_tool_call;
  call_id: string;
  input: string;
  name: string;
  async?: boolean;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.custom_tool_call_output;
  call_id: string;
  id: string;
  output: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

@oneOf
union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union {
  cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject[],
  string,
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.file_search_call;
  id: string;
  queries: string[];
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  results?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object[]
    | null;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  searching: "searching",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object {
  attributes?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary
    | null;
  file_id?: string;
  filename?: string;
  score?: float32;
  text?: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary {
  ...Record<cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary_value_union>;
}

@oneOf
union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary_value_union {
  boolean,
  numeric,
  string,
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFunctionCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.function_call;
  arguments: string;
  call_id: string;
  name: string;
  async?: boolean;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
  status?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFunctionCallOutput
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.function_call_output;
  id: string;
  output: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  call_id?: string;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
  name?: string;
  `namespace`?: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.image_generation_call;
  id: string;
  result: string | null;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum;
  action?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum
    | null;
  background?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum
    | null;
  error?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object;
  output_format?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum
    | null;
  quality?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum
    | null;
  revised_prompt?: string | null;
  size?:
    | string
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum
    | null;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  generating: "generating",
  in_progress: "in_progress",
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum {
  string,
  auto: "auto",
  edit: "edit",
  generate: "generate",
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum {
  string,
  auto: "auto",
  opaque: "opaque",
  transparent: "transparent",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object {
  type: string;
  code: string | null;
  message: string;
  param: string | null;
  moderation_details?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object {
  categories: string[];
  moderation_stage: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object_ModerationStage_enum;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object_ModerationStage_enum {
  string,
  input: "input",
  output: "output",
  `unknown`: "unknown",
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum {
  string,
  jpeg: "jpeg",
  png: "png",
  webp: "webp",
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
  max: "max",
  medium: "medium",
  xhigh: "xhigh",
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum {
  string,
  `1024x1024`: "1024x1024",
  `1024x1536`: "1024x1536",
  `1536x1024`: "1536x1024",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.local_shell_call;
  action: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject;
  call_id: string;
  id: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_discriminator {
  string,
  exec: "exec",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_typeOfExec
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_discriminator.exec;
  command: string[];
  env: cancelResponse_response_200_object_Metadata_dictionary;
  timeout_ms?: integer | null;
  user?: string | null;
  working_directory?: string | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCallOutput
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.local_shell_call_output;
  id: string;
  output: string;
  status?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpApprovalRequest
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_approval_request;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpApprovalResponse
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_approval_response;
  approval_request_id: string;
  approve: boolean;
  id: string;
  reason?: string | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_call;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
  approval_request_id?: string | null;
  error?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject
    | null;
  output?: string | null;
  status?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Status_enum;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator {
  string,
  http_error: "http_error",
  mcp_protocol_error: "mcp_protocol_error",
  mcp_tool_execution_error: "mcp_tool_execution_error",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfHttpError
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator.http_error;
  code: integer;
  message: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpProtocolError
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator.mcp_protocol_error;
  code: integer;
  message: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpToolExecutionError
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator.mcp_tool_execution_error;
  content: unknown;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Status_enum {
  string,
  calling: "calling",
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_list_tools;
  id: string;
  server_label: string;
  tools: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object[];
  error?: string | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object {
  input_schema: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object;
  name: string;
  annotations?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object
    | null;
  description?: string | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object {}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.message;
  content: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject[];
  id: string;
  role: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Role_enum;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  phase?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Phase_enum
    | null;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator {
  string,
  output_text: "output_text",
  refusal: "refusal",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.output_text;
  annotations: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject[];
  logprobs: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object[];
  text: string;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator {
  string,
  container_file_citation: "container_file_citation",
  file_citation: "file_citation",
  file_path: "file_path",
  url_citation: "url_citation",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfContainerFileCitation
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.container_file_citation;
  container_id: string;
  end_index: integer;
  file_id: string;
  filename: string;
  start_index: integer;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFileCitation
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.file_citation;
  file_id: string;
  filename: string;
  index: integer;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFilePath
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.file_path;
  file_id: string;
  index: integer;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfUrlCitation
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.url_citation;
  end_index: integer;
  start_index: integer;
  title: string;
  url: url;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object {
  bytes: integer[];
  logprob: numeric;
  token: string;
  top_logprobs: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object_TopLogprobs_array_item_object[];
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object_TopLogprobs_array_item_object {
  bytes: integer[];
  logprob: numeric;
  token: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfRefusal
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.refusal;
  refusal: string;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Role_enum {
  string,
  assistant: "assistant",
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Phase_enum {
  string,
  commentary: "commentary",
  final_answer: "final_answer",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfProgram
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.program;
  call_id: string;
  code: string;
  fingerprint: string;
  id: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfProgramOutput
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.program_output;
  call_id: string;
  id: string;
  result: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.reasoning;
  id: string;
  summary: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject[];
  content?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject[];
  encrypted_content?: string | null;
  status?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_discriminator {
  string,
  summary_text: "summary_text",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_typeOfSummaryText
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_discriminator.summary_text;
  text: string;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_discriminator {
  string,
  reasoning_text: "reasoning_text",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_typeOfReasoningText
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_discriminator.reasoning_text;
  text: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.shell_call;
  action: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Action_object;
  call_id: string;
  environment:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject
    | null;
  id: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Action_object {
  commands: string[];
  max_output_length: integer | null;
  timeout_ms: integer | null;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator {
  string,
  container_reference: "container_reference",
  local: "local",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfContainerReference
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.container_reference;
  container_id: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.local;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.shell_call_output;
  call_id: string;
  id: string;
  max_output_length: integer | null;
  output: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object[];
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  caller?:
    | cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object {
  outcome: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject;
  stderr: string;
  stdout: string;
  created_by?: string;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator {
  string,
  exit: "exit",
  timeout: "timeout",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfExit
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator.exit;
  exit_code: integer;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfTimeout
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator.timeout;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.tool_search_call;
  arguments: unknown;
  call_id: string | null;
  execution: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  created_by?: string;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum {
  string,
  client: "client",
  server: "server",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchOutput
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.tool_search_output;
  call_id: string | null;
  execution: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  tools: cancelResponse_response_200_object_Tools_array_item_discriminatedObject[];
  created_by?: string;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.web_search_call;
  id: string;
  status: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  action?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject;
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator {
  string,
  find_in_page: "find_in_page",
  open_page: "open_page",
  search: "search",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfFindInPage
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator.find_in_page;
  pattern: string;
  url?: url | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfOpenPage
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator.open_page;
  url?: url | null;
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator.search;
  queries?: string[];
  #deprecated "deprecated"
  query?: string;
  sources?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject[];
}

@discriminator("type")
model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_discriminator {
  string,
  url: "url",
}

model cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_typeOfUrl
  extends cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_discriminator.url;
  url: url;
}

@oneOf
union cancelResponse_response_200_object_ToolChoice_union {
  cancelResponse_response_200_object_ToolChoice_union_enum,
  cancelResponse_response_200_object_ToolChoice_union_discriminatedObject,
}

union cancelResponse_response_200_object_ToolChoice_union_enum {
  string,
  auto: "auto",
  none: "none",
  required: "required",
}

@discriminator("type")
model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator {
  string,
  allowed_tools: "allowed_tools",
  apply_patch: "apply_patch",
  code_interpreter: "code_interpreter",
  computer: "computer",
  computer_use: "computer_use",
  computer_use_preview: "computer_use_preview",
  custom: "custom",
  file_search: "file_search",
  function: "function",
  image_generation: "image_generation",
  mcp: "mcp",
  programmatic_tool_calling: "programmatic_tool_calling",
  shell: "shell",
  web_search_preview: "web_search_preview",
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.allowed_tools;
  mode: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools_Mode_enum;
  tools: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary[];
}

union cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools_Mode_enum {
  string,
  auto: "auto",
  required: "required",
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfApplyPatch
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.apply_patch;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfCodeInterpreter
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.code_interpreter;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfComputer
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.computer;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfComputerUse
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.computer_use;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfComputerUsePreview
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.computer_use_preview;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfCustom
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.custom;
  name: string;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfFileSearch
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.file_search;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfFunction
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.function;
  name: string;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfImageGeneration
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.image_generation;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfMcp
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.mcp;
  server_label: string;
  name?: string | null;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfProgrammaticToolCalling
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.programmatic_tool_calling;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfShell
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.shell;
}

model cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfWebSearchPreview
  extends cancelResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: cancelResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.web_search_preview;
}

@discriminator("type")
model cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator {
  string,
  apply_patch: "apply_patch",
  code_interpreter: "code_interpreter",
  computer: "computer",
  computer_use_preview: "computer_use_preview",
  custom: "custom",
  file_search: "file_search",
  function: "function",
  image_generation: "image_generation",
  local_shell: "local_shell",
  mcp: "mcp",
  `namespace`: "namespace",
  programmatic_tool_calling: "programmatic_tool_calling",
  shell: "shell",
  tool_search: "tool_search",
  web_search: "web_search",
  web_search_preview: "web_search_preview",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.apply_patch;
  allowed_callers?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum {
  string,
  direct: "direct",
  programmatic: "programmatic",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.code_interpreter;
  container: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union;
  allowed_callers?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
}

@oneOf
union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union {
  string,
  cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject,
}

@discriminator("type")
model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_discriminator {
  string,
  `auto`: "auto",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_typeOfAuto
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_discriminator.`auto`;
  file_ids?: string[];
  memory_limit?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputer
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.computer;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.computer_use_preview;
  display_height: integer;
  display_width: integer;
  environment: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum {
  string,
  browser: "browser",
  linux: "linux",
  mac: "mac",
  ubuntu: "ubuntu",
  windows: "windows",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.custom;
  name: string;
  allowed_callers?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string;
  format?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject;
}

@discriminator("type")
model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator {
  string,
  grammar: "grammar",
  text: "text",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator.grammar;
  definition: string;
  syntax: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum {
  string,
  lark: "lark",
  regex: "regex",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfText
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator.text;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.file_search;
  vector_store_ids: string[];
  filters?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary
    | null;
  max_num_results?: integer;
  ranking_options?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary {
  ...Record<unknown>;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object {
  hybrid_search?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_HybridSearch_object;
  ranker?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_Ranker_enum;
  score_threshold?: numeric;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_HybridSearch_object {
  embedding_weight: numeric;
  text_weight: numeric;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_Ranker_enum {
  string,
  auto: "auto",
  `default-2024-11-15`: "default-2024-11-15",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.function;
  name: string;
  parameters:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
  strict: boolean | null;
  allowed_callers?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string | null;
  output_schema?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary {
  ...Record<unknown>;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.image_generation;
  action?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum;
  background?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum;
  input_fidelity?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputFidelity_enum
    | null;
  input_image_mask?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputImageMask_object;
  `model`?:
    | string
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Model_enum;
  moderation?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Moderation_enum;
  output_compression?: integer;
  output_format?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum;
  partial_images?: integer;
  quality?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum;
  size?:
    | string
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Size_enum;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputFidelity_enum {
  string,
  high: "high",
  low: "low",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputImageMask_object {
  file_id?: string;
  image_url?: string;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Model_enum {
  string,
  `gpt-image-1`: "gpt-image-1",
  `gpt-image-1-mini`: "gpt-image-1-mini",
  `gpt-image-1.5`: "gpt-image-1.5",
  `gpt-image-2`: "gpt-image-2",
  `gpt-image-2-2026-04-21`: "gpt-image-2-2026-04-21",
  `gpt-image-2.5-flare`: "gpt-image-2.5-flare",
  `gpt-image-2.5-flare-2026-09-08`: "gpt-image-2.5-flare-2026-09-08",
  `gpt-image-2.5-sunburst`: "gpt-image-2.5-sunburst",
  `gpt-image-2.5-sunburst-2026-09-08`: "gpt-image-2.5-sunburst-2026-09-08",
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Moderation_enum {
  string,
  auto: "auto",
  low: "low",
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Size_enum {
  string,
  `1024x1024`: "1024x1024",
  `1024x1536`: "1024x1536",
  `1536x1024`: "1536x1024",
  auto: "auto",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfLocalShell
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.local_shell;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.mcp;
  server_label: string;
  allowed_callers?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  allowed_tools?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union
    | null;
  authorization?: string;
  connector_id?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_ConnectorId_enum;
  defer_loading?: boolean;
  headers?: cancelResponse_response_200_object_Metadata_dictionary | null;
  require_approval?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union
    | null;
  server_description?: string;
  server_url?: url;
  tunnel_id?: string;
}

@oneOf
union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union {
  string[],
  cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object,
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object {
  read_only?: boolean;
  tool_names?: string[];
}

#deprecated "deprecated"
union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_ConnectorId_enum {
  string,
  connector_dropbox: "connector_dropbox",
  connector_gmail: "connector_gmail",
  connector_googlecalendar: "connector_googlecalendar",
  connector_googledrive: "connector_googledrive",
  connector_microsoftteams: "connector_microsoftteams",
  connector_outlookcalendar: "connector_outlookcalendar",
  connector_outlookemail: "connector_outlookemail",
  connector_sharepoint: "connector_sharepoint",
}

@oneOf
union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union {
  cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_object,
  cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_enum,
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_object {
  always?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object;
  `never`?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_enum {
  string,
  always: "always",
  `never`: "never",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.`namespace`;
  description: string;
  name: string;
  tools: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject[];
}

@discriminator("type")
model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator {
  string,
  custom: "custom",
  function: "function",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_typeOfCustom
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator.custom;
  name: string;
  allowed_callers?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string;
  format?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_typeOfFunction
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator.function;
  name: string;
  allowed_callers?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string | null;
  output_schema?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
  parameters?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object
    | null;
  strict?: boolean | null;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfProgrammaticToolCalling
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.programmatic_tool_calling;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.shell;
  allowed_callers?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  environment?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject
    | null;
}

@discriminator("type")
model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator {
  string,
  container_auto: "container_auto",
  container_reference: "container_reference",
  local: "local",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator.container_auto;
  file_ids?: string[];
  memory_limit?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
  skills?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject[];
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum {
  string,
  `16g`: "16g",
  `1g`: "1g",
  `4g`: "4g",
  `64g`: "64g",
}

@discriminator("type")
model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator {
  string,
  allowlist: "allowlist",
  disabled: "disabled",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator.allowlist;
  allowed_domains: string[];
  domain_secrets?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist_DomainSecrets_array_item_object[];
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist_DomainSecrets_array_item_object {
  domain: string;
  name: string;
  value: string;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfDisabled
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator.disabled;
}

@discriminator("type")
model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator {
  string,
  inline: "inline",
  skill_reference: "skill_reference",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator.inline;
  description: string;
  name: string;
  source: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject;
}

@discriminator("type")
model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_discriminator {
  string,
  base64: "base64",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_discriminator.base64;
  data: string;
  media_type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum {
  string,
  `application/zip`: "application/zip",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfSkillReference
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator.skill_reference;
  skill_id: string;
  version?: string;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerReference
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator.container_reference;
  container_id: string;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator.local;
  skills?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object {
  description: string;
  name: string;
  path: string;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.tool_search;
  description?: string | null;
  execution?: cancelResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  parameters?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object
    | null;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object {}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.web_search;
  external_web_access?: boolean;
  filters?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_Filters_object
    | null;
  search_context_size?: cancelResponse_response_200_object_Text_object_Verbosity_enum;
  user_location?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject
    | null;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_Filters_object {
  allowed_domains?: string[] | null;
}

@discriminator("type")
model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_discriminator {
  string,
  approximate: "approximate",
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_typeOfApproximate
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_discriminator.approximate;
  city?: string | null;
  country?: string | null;
  region?: string | null;
  timezone?: string | null;
}

model cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview
  extends cancelResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.web_search_preview;
  search_content_types?: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum[];
  search_context_size?: cancelResponse_response_200_object_Text_object_Verbosity_enum;
  user_location?:
    | cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject
    | null;
}

union cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum {
  string,
  image: "image",
  text: "text",
}

model cancelResponse_response_200_object_Conversation_object {
  id: string;
}

model cancelResponse_response_200_object_Moderation_object {
  input: cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject;
  output: cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject;
}

@discriminator("type")
model cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject {
  type: cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_discriminator {
  string,
  error: "error",
  moderation_result: "moderation_result",
}

model cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfError
  extends cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject {
  type: cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_discriminator.error;
  code: string;
  message: string;
}

model cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult
  extends cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject {
  type: cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_discriminator.moderation_result;
  categories: cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_Categories_dictionary;
  category_applied_input_types: cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_CategoryAppliedInputTypes_dictionary;
  category_scores: cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_CategoryScores_dictionary;
  flagged: boolean;
  `model`: string;
}

model cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_Categories_dictionary {
  ...Record<boolean>;
}

model cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_CategoryAppliedInputTypes_dictionary {
  ...Record<cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum[]>;
}

model cancelResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_CategoryScores_dictionary {
  ...Record<numeric>;
}

model cancelResponse_response_200_object_Prompt_object {
  id: string;
  variables?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary | null;
  version?: string | null;
}

model cancelResponse_response_200_object_Prompt_object_Variables_dictionary {
  ...Record<cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union>;
}

@oneOf
union cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union {
  string,
  cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject,
}

@discriminator("type")
model cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator {
  string,
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
}

model cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile
  extends cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator.input_file;
  detail?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

union cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
}

model cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object {
  mode: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum;
  ttl?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum;
}

union cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum {
  string,
  explicit: "explicit",
}

union cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum {
  string,
  `12h`: "12h",
  `30m`: "30m",
}

model cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage
  extends cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator.input_image;
  detail: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

union cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
  original: "original",
}

model cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputText
  extends cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?: cancelResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

@discriminator("type")
model cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator {
  string,
  cache_hit: "cache_hit",
  cache_miss: "cache_miss",
  comparison_response_not_found: "comparison_response_not_found",
  unavailable: "unavailable",
}

model cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheHit
  extends cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator.cache_hit;
}

model cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheMiss
  extends cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator.cache_miss;
  cache_missed_tokens: integer;
  reason: cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheMiss_Reason_enum;
  comparison_reusable_tokens?: integer;
}

union cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheMiss_Reason_enum {
  string,
  context_compacted: "context_compacted",
  input_changed: "input_changed",
  model_changed: "model_changed",
  prompt_cache_key_changed: "prompt_cache_key_changed",
  reasoning_effort_changed: "reasoning_effort_changed",
  service_tier_changed: "service_tier_changed",
  text_format_changed: "text_format_changed",
  tools_changed: "tools_changed",
  verbosity_changed: "verbosity_changed",
}

model cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfComparisonResponseNotFound
  extends cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator.comparison_response_not_found;
}

model cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfUnavailable
  extends cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: cancelResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator.unavailable;
}

model cancelResponse_response_200_object_PromptCacheOptions_object {
  mode: cancelResponse_response_200_object_PromptCacheOptions_object_Mode_enum;
  ttl: cancelResponse_response_200_object_PromptCacheOptions_object_Ttl_enum;
  comparison_response_id?: string | null;
}

union cancelResponse_response_200_object_PromptCacheOptions_object_Mode_enum {
  string,
  explicit: "explicit",
  implicit: "implicit",
}

union cancelResponse_response_200_object_PromptCacheOptions_object_Ttl_enum {
  string,
  `30m`: "30m",
}

union cancelResponse_response_200_object_PromptCacheRetention_enum {
  string,
  `24h`: "24h",
  in_memory: "in_memory",
}

model cancelResponse_response_200_object_Reasoning_object {
  context?: cancelResponse_response_200_object_Reasoning_object_Context_enum | null;
  effort?: cancelResponse_response_200_object_Reasoning_object_Effort_enum | null;
  generate_summary?:
    | cancelResponse_response_200_object_Reasoning_object_GenerateSummary_enum
    | null;
  mode?: string | cancelResponse_response_200_object_Reasoning_object_Mode_enum;
  summary?: cancelResponse_response_200_object_Reasoning_object_Summary_enum | null;
}

union cancelResponse_response_200_object_Reasoning_object_Context_enum {
  string,
  all_turns: "all_turns",
  auto: "auto",
  current_turn: "current_turn",
}

union cancelResponse_response_200_object_Reasoning_object_Effort_enum {
  string,
  high: "high",
  low: "low",
  max: "max",
  medium: "medium",
  minimal: "minimal",
  none: "none",
  xhigh: "xhigh",
}

#deprecated "deprecated"
union cancelResponse_response_200_object_Reasoning_object_GenerateSummary_enum {
  string,
  auto: "auto",
  concise: "concise",
  detailed: "detailed",
}

union cancelResponse_response_200_object_Reasoning_object_Mode_enum {
  string,
  pro: "pro",
  standard: "standard",
}

union cancelResponse_response_200_object_Reasoning_object_Summary_enum {
  string,
  auto: "auto",
  concise: "concise",
  detailed: "detailed",
}

union cancelResponse_response_200_object_ServiceTier_enum {
  string,
  auto: "auto",
  default: "default",
  fast: "fast",
  flex: "flex",
  priority: "priority",
  scale: "scale",
  ultrafast: "ultrafast",
}

union cancelResponse_response_200_object_Status_enum {
  string,
  cancelled: "cancelled",
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  queued: "queued",
}

model cancelResponse_response_200_object_Text_object {
  format?: cancelResponse_response_200_object_Text_object_Format_discriminatedObject;
  verbosity?: cancelResponse_response_200_object_Text_object_Verbosity_enum | null;
}

@discriminator("type")
model cancelResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator;
}

union cancelResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator {
  string,
  json_object: "json_object",
  json_schema: "json_schema",
  text: "text",
}

model cancelResponse_response_200_object_Text_object_Format_discriminatedObject_typeOfJsonObject
  extends cancelResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator.json_object;
}

model cancelResponse_response_200_object_Text_object_Format_discriminatedObject_typeOfJsonSchema
  extends cancelResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator.json_schema;
  name: string;
  schema: cancelResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary;
  description?: string;
  strict?: boolean | null;
}

model cancelResponse_response_200_object_Text_object_Format_discriminatedObject_typeOfText
  extends cancelResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: cancelResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator.text;
}

union cancelResponse_response_200_object_Text_object_Verbosity_enum {
  string,
  high: "high",
  low: "low",
  medium: "medium",
}

model cancelResponse_response_200_object_ToolUsage_object {
  image_gen: cancelResponse_response_200_object_ToolUsage_object_ImageGen_object;
  web_search: cancelResponse_response_200_object_ToolUsage_object_WebSearch_object;
}

model cancelResponse_response_200_object_ToolUsage_object_ImageGen_object {
  input_tokens: integer;
  input_tokens_details: cancelResponse_response_200_object_ToolUsage_object_ImageGen_object_InputTokensDetails_object;
  output_tokens: integer;
  total_tokens: integer;
  cached_tokens?: integer;
  cached_tokens_details?: cancelResponse_response_200_object_ToolUsage_object_ImageGen_object_CachedTokensDetails_object;
  output_tokens_details?: cancelResponse_response_200_object_ToolUsage_object_ImageGen_object_InputTokensDetails_object;
}

model cancelResponse_response_200_object_ToolUsage_object_ImageGen_object_InputTokensDetails_object {
  image_tokens: integer;
  text_tokens: integer;
}

model cancelResponse_response_200_object_ToolUsage_object_ImageGen_object_CachedTokensDetails_object {
  cached_image_tokens: integer;
  cached_text_tokens: integer;
}

model cancelResponse_response_200_object_ToolUsage_object_WebSearch_object {
  num_requests: integer;
}

union cancelResponse_response_200_object_Truncation_enum {
  string,
  auto: "auto",
  disabled: "disabled",
}

model cancelResponse_response_200_object_Usage_object {
  input_tokens: integer;
  input_tokens_details: cancelResponse_response_200_object_Usage_object_InputTokensDetails_object;
  output_tokens: integer;
  output_tokens_details: cancelResponse_response_200_object_Usage_object_OutputTokensDetails_object;
  total_tokens: integer;
}

model cancelResponse_response_200_object_Usage_object_InputTokensDetails_object {
  cache_write_tokens: integer;
  cached_tokens: integer;
}

model cancelResponse_response_200_object_Usage_object_OutputTokensDetails_object {
  reasoning_tokens: integer;
}

@error
model cancelResponse_response_404_object {
  error: cancelResponse_response_404_object_Error_object;
}

model cancelResponse_response_404_object_Error_object {
  type: string;
  code: string | null;
  message: string;
  param: string | null;
  misalignment?: cancelResponse_response_200_object_Error_object_Misalignment_object;
}

@tag("Responses")
@route("/responses/{response_id}/cancel")
@post
@summary("Cancel a response")
op cancelResponse(@path response_id: string):
  | cancelResponse_response_200_object
  | (NotFoundResponse & cancelResponse_response_404_object)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: cancelResponse_response_404_object;
    };
