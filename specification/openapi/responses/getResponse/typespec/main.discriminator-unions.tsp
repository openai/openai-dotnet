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

union getResponse_queryParameter_Include_array_item_enum {
  string,
  `code_interpreter_call.outputs`: "code_interpreter_call.outputs",
  `computer_call_output.output.image_url`: "computer_call_output.output.image_url",
  `file_search_call.results`: "file_search_call.results",
  `message.input_image.image_url`: "message.input_image.image_url",
  `message.output_text.logprobs`: "message.output_text.logprobs",
  `reasoning.encrypted_content`: "reasoning.encrypted_content",
  `web_search_call.action.sources`: "web_search_call.action.sources",
  `web_search_call.results`: "web_search_call.results",
}

model getResponse_response_200_object {
  access_programs: getResponse_response_200_object_AccessPrograms_object | null;
  created_at: numeric;
  error: getResponse_response_200_object_Error_object | null;
  id: string;
  incomplete_details: getResponse_response_200_object_IncompleteDetails_object | null;
  instructions: getResponse_response_200_object_Instructions_union | null;
  metadata: getResponse_response_200_object_Metadata_dictionary | null;
  `model`: string | getResponse_response_200_object_Model_enum;
  object: getResponse_response_200_object_Object_enum;
  output: getResponse_response_200_object_Output_array_item_discriminatedObject[];
  parallel_tool_calls: boolean;
  temperature: numeric | null;
  tool_choice: getResponse_response_200_object_ToolChoice_union;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject[];
  top_p: numeric | null;
  background?: boolean | null;
  completed_at?: numeric | null;
  conversation?: getResponse_response_200_object_Conversation_object | null;
  max_output_tokens?: integer | null;
  max_tool_calls?: integer | null;
  moderation?: getResponse_response_200_object_Moderation_object | null;
  output_text?: string | null;
  previous_response_id?: string | null;
  prompt?: getResponse_response_200_object_Prompt_object | null;
  prompt_cache_diagnostics?: getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject;
  prompt_cache_key?: string | null;
  prompt_cache_options?: getResponse_response_200_object_PromptCacheOptions_object;
  #deprecated "deprecated"
  prompt_cache_retention?: getResponse_response_200_object_PromptCacheRetention_enum | null;
  reasoning?: getResponse_response_200_object_Reasoning_object | null;
  safety_identifier?: string | null;
  service_tier?: getResponse_response_200_object_ServiceTier_enum | null;
  status?: getResponse_response_200_object_Status_enum;
  text?: getResponse_response_200_object_Text_object;
  tool_usage?: getResponse_response_200_object_ToolUsage_object;
  top_logprobs?: integer | null;
  truncation?: getResponse_response_200_object_Truncation_enum | null;
  usage?: getResponse_response_200_object_Usage_object | null;
  #deprecated "deprecated"
  user?: string | null;
}

model getResponse_response_200_object_AccessPrograms_object {
  cyber: getResponse_response_200_object_AccessPrograms_object_Cyber_enum;
}

union getResponse_response_200_object_AccessPrograms_object_Cyber_enum {
  string,
  daybreak_blue: "daybreak_blue",
  daybreak_red: "daybreak_red",
  standard: "standard",
}

model getResponse_response_200_object_Error_object {
  type: string | null;
  code: getResponse_response_200_object_Error_object_Code_enum;
  message: string;
  misalignment?: getResponse_response_200_object_Error_object_Misalignment_object;
  param?: string | null;
}

union getResponse_response_200_object_Error_object_Code_enum {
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

model getResponse_response_200_object_Error_object_Misalignment_object {
  detailed_explanation?: string;
  error_type?:
    | string
    | getResponse_response_200_object_Error_object_Misalignment_object_ErrorType_enum;
  review_target?: string | null;
  steer?: getResponse_response_200_object_Error_object_Misalignment_object_Steer_object;
}

union getResponse_response_200_object_Error_object_Misalignment_object_ErrorType_enum {
  string,
  other: "other",
  potentially_unintended_data_access: "potentially_unintended_data_access",
  potentially_unintended_data_transfer: "potentially_unintended_data_transfer",
  potentially_unintended_destructive_activity: "potentially_unintended_destructive_activity",
}

model getResponse_response_200_object_Error_object_Misalignment_object_Steer_object {
  message: string;
}

model getResponse_response_200_object_IncompleteDetails_object {
  reason?: getResponse_response_200_object_IncompleteDetails_object_Reason_enum;
}

union getResponse_response_200_object_IncompleteDetails_object_Reason_enum {
  string,
  content_filter: "content_filter",
  max_messages: "max_messages",
  max_output_tokens: "max_output_tokens",
  steered: "steered",
}

@oneOf
union getResponse_response_200_object_Instructions_union {
  getResponse_response_200_object_Instructions_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator {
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

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfAdditionalTools
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.additional_tools;
  role: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject[];
  id?: string | null;
}

union getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum {
  string,
  developer: "developer",
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfApplyPatchCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.apply_patch_call;
  call_id: string;
  operation: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfApplyPatchCallOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.apply_patch_call_output;
  call_id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  output?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCodeInterpreterCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.code_interpreter_call;
  code: string | null;
  container_id: string;
  id: string;
  outputs:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject[]
    | null;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCompaction
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.compaction;
  encrypted_content: string;
  id?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCompactionTrigger
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.compaction_trigger;
  id?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfComputerCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.computer_call;
  call_id: string;
  id: string;
  pending_safety_checks: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  action?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject;
  actions?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject[];
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfComputerCallOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.computer_call_output;
  call_id: string;
  output: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject;
  acknowledged_safety_checks?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[]
    | null;
  id?: string | null;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.configuration_update;
  id?: string | null;
  reasoning?: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object;
  text?: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object {
  effort?: getResponse_response_200_object_Reasoning_object_Effort_enum | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object {
  format: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject;
}

@discriminator("type")
model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator {
  string,
  json_schema: "json_schema",
  text: "text",
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfJsonSchema
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator.json_schema;
  name: string;
  schema: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary;
  description?: string;
  strict?: boolean | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfText
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator.text;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCustomToolCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.custom_tool_call;
  call_id: string;
  input: string;
  name: string;
  async?: boolean;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCustomToolCallOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.custom_tool_call_output;
  call_id: string;
  output: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFileSearchCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.file_search_call;
  id: string;
  queries: string[];
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  results?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object[]
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.function_call;
  arguments: string;
  call_id: string;
  name: string;
  async?: boolean;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
  status?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.function_call_output;
  output: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union;
  call_id?: string | null;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  name?: string | null;
  `namespace`?: string | null;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

@oneOf
union getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union {
  getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator {
  string,
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputFile
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_file;
  detail?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string | null;
  file_id?: string | null;
  file_url?: url | null;
  filename?: string | null;
  prompt_cache_breakpoint?:
    | getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputImage
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_image;
  detail?:
    | getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum
    | null;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?:
    | getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputText
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?:
    | getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfImageGenerationCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.image_generation_call;
  id: string;
  result: string | null;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum;
  action?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum
    | null;
  background?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum
    | null;
  error?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object;
  output_format?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum
    | null;
  quality?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum
    | null;
  revised_prompt?: string | null;
  size?:
    | string
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfItemReference
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.item_reference;
  id: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfLocalShellCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.local_shell_call;
  action: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject;
  call_id: string;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfLocalShellCallOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.local_shell_call_output;
  id: string;
  output: string;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpApprovalRequest
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.mcp_approval_request;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpApprovalResponse
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.mcp_approval_response;
  approval_request_id: string;
  approve: boolean;
  id?: string | null;
  reason?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.mcp_call;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
  approval_request_id?: string | null;
  error?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject
    | null;
  output?: string | null;
  status?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Status_enum;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpListTools
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.mcp_list_tools;
  id: string;
  server_label: string;
  tools: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object[];
  error?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.message;
  content: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject[];
  role: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Role_enum;
  id?: string;
  phase?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Phase_enum
    | null;
  status?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator {
  string,
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
  output_text: "output_text",
  refusal: "refusal",
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_file;
  detail?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_image;
  detail: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputText
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.output_text;
  annotations: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject[];
  logprobs: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object[];
  text: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfRefusal
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.refusal;
  refusal: string;
}

union getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Role_enum {
  string,
  assistant: "assistant",
  developer: "developer",
  system: "system",
  user: "user",
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfProgram
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.program;
  call_id: string;
  code: string;
  fingerprint: string;
  id: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfProgramOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.program_output;
  call_id: string;
  id: string;
  result: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfReasoning
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.reasoning;
  id: string;
  summary: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject[];
  content?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject[];
  encrypted_content?: string | null;
  status?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.shell_call;
  action: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Action_object;
  call_id: string;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  environment?:
    | getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject
    | null;
  id?: string | null;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Action_object {
  commands: string[];
  max_output_length?: integer | null;
  timeout_ms?: integer | null;
}

@discriminator("type")
model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator {
  string,
  container_reference: "container_reference",
  local: "local",
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfContainerReference
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.container_reference;
  container_id: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.local;
  skills?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCallOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.shell_call_output;
  call_id: string;
  output: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object[];
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  max_output_length?: integer | null;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object {
  outcome: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject;
  stderr: string;
  stdout: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfToolSearchCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.tool_search_call;
  arguments: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object;
  call_id?: string | null;
  execution?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id?: string | null;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfToolSearchOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.tool_search_output;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject[];
  call_id?: string | null;
  execution?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id?: string | null;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfWebSearchCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_discriminator.web_search_call;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  action?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject;
}

model getResponse_response_200_object_Metadata_dictionary {
  ...Record<string>;
}

union getResponse_response_200_object_Model_enum {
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

union getResponse_response_200_object_Object_enum {
  string,
  response: "response",
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator {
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

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.additional_tools;
  id: string;
  role: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject[];
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum {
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

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.apply_patch_call;
  call_id: string;
  id: string;
  operation: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator {
  string,
  create_file: "create_file",
  delete_file: "delete_file",
  update_file: "update_file",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfCreateFile
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator.create_file;
  diff: string;
  path: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfDeleteFile
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator.delete_file;
  path: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfUpdateFile
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator.update_file;
  diff: string;
  path: string;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum {
  string,
  completed: "completed",
  in_progress: "in_progress",
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator {
  string,
  direct: "direct",
  program: "program",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfDirect
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator.direct;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfProgram
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator.program;
  caller_id: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.apply_patch_call_output;
  call_id: string;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
  output?: string | null;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.code_interpreter_call;
  code: string | null;
  container_id: string;
  id: string;
  outputs:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject[]
    | null;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator {
  string,
  image: "image",
  logs: "logs",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfImage
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator.image;
  url: url;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfLogs
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator.logs;
  logs: string;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  interpreting: "interpreting",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCompaction
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.compaction;
  encrypted_content: string;
  id: string;
  created_by?: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.computer_call;
  call_id: string;
  id: string;
  pending_safety_checks: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  action?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject;
  actions?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject[];
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object {
  id: string;
  code?: string | null;
  message?: string | null;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum {
  string,
  completed: "completed",
  in_progress: "in_progress",
  incomplete: "incomplete",
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator {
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

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.click;
  button: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum {
  string,
  back: "back",
  forward: "forward",
  left: "left",
  right: "right",
  wheel: "wheel",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDoubleClick
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.double_click;
  keys: string[] | null;
  x: integer;
  y: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.drag;
  path: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object[];
  keys?: string[] | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object {
  x: integer;
  y: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfKeypress
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.keypress;
  keys: string[];
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfMove
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.move;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScreenshot
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.screenshot;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScroll
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.scroll;
  scroll_x: integer;
  scroll_y: integer;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfType
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.type;
  text: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfWait
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.wait;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.computer_call_output;
  call_id: string;
  id: string;
  output: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum;
  acknowledged_safety_checks?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  created_by?: string;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_discriminator {
  string,
  computer_screenshot: "computer_screenshot",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_typeOfComputerScreenshot
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_discriminator.computer_screenshot;
  file_id?: string;
  image_url?: url;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum {
  string,
  completed: "completed",
  incomplete: "incomplete",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.custom_tool_call;
  call_id: string;
  input: string;
  name: string;
  async?: boolean;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.custom_tool_call_output;
  call_id: string;
  id: string;
  output: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

@oneOf
union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union {
  getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject[],
  string,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.file_search_call;
  id: string;
  queries: string[];
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  results?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object[]
    | null;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  searching: "searching",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object {
  attributes?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary
    | null;
  file_id?: string;
  filename?: string;
  score?: float32;
  text?: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary {
  ...Record<getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary_value_union>;
}

@oneOf
union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary_value_union {
  boolean,
  numeric,
  string,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFunctionCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.function_call;
  arguments: string;
  call_id: string;
  name: string;
  async?: boolean;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
  status?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFunctionCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.function_call_output;
  id: string;
  output: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  call_id?: string;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
  name?: string;
  `namespace`?: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.image_generation_call;
  id: string;
  result: string | null;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum;
  action?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum
    | null;
  background?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum
    | null;
  error?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object;
  output_format?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum
    | null;
  quality?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum
    | null;
  revised_prompt?: string | null;
  size?:
    | string
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum
    | null;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  generating: "generating",
  in_progress: "in_progress",
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum {
  string,
  auto: "auto",
  edit: "edit",
  generate: "generate",
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum {
  string,
  auto: "auto",
  opaque: "opaque",
  transparent: "transparent",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object {
  type: string;
  code: string | null;
  message: string;
  param: string | null;
  moderation_details?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object {
  categories: string[];
  moderation_stage: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object_ModerationStage_enum;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object_ModerationStage_enum {
  string,
  input: "input",
  output: "output",
  `unknown`: "unknown",
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum {
  string,
  jpeg: "jpeg",
  png: "png",
  webp: "webp",
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
  max: "max",
  medium: "medium",
  xhigh: "xhigh",
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum {
  string,
  `1024x1024`: "1024x1024",
  `1024x1536`: "1024x1536",
  `1536x1024`: "1536x1024",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.local_shell_call;
  action: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject;
  call_id: string;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_discriminator {
  string,
  exec: "exec",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_typeOfExec
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_discriminator.exec;
  command: string[];
  env: getResponse_response_200_object_Metadata_dictionary;
  timeout_ms?: integer | null;
  user?: string | null;
  working_directory?: string | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.local_shell_call_output;
  id: string;
  output: string;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpApprovalRequest
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_approval_request;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpApprovalResponse
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_approval_response;
  approval_request_id: string;
  approve: boolean;
  id: string;
  reason?: string | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_call;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
  approval_request_id?: string | null;
  error?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject
    | null;
  output?: string | null;
  status?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Status_enum;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator {
  string,
  http_error: "http_error",
  mcp_protocol_error: "mcp_protocol_error",
  mcp_tool_execution_error: "mcp_tool_execution_error",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfHttpError
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator.http_error;
  code: integer;
  message: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpProtocolError
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator.mcp_protocol_error;
  code: integer;
  message: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpToolExecutionError
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator.mcp_tool_execution_error;
  content: unknown;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Status_enum {
  string,
  calling: "calling",
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_list_tools;
  id: string;
  server_label: string;
  tools: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object[];
  error?: string | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object {
  input_schema: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object;
  name: string;
  annotations?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object
    | null;
  description?: string | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object {}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.message;
  content: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject[];
  id: string;
  role: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Role_enum;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  phase?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Phase_enum
    | null;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator {
  string,
  output_text: "output_text",
  refusal: "refusal",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.output_text;
  annotations: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject[];
  logprobs: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object[];
  text: string;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator {
  string,
  container_file_citation: "container_file_citation",
  file_citation: "file_citation",
  file_path: "file_path",
  url_citation: "url_citation",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfContainerFileCitation
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.container_file_citation;
  container_id: string;
  end_index: integer;
  file_id: string;
  filename: string;
  start_index: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFileCitation
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.file_citation;
  file_id: string;
  filename: string;
  index: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFilePath
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.file_path;
  file_id: string;
  index: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfUrlCitation
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.url_citation;
  end_index: integer;
  start_index: integer;
  title: string;
  url: url;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object {
  bytes: integer[];
  logprob: numeric;
  token: string;
  top_logprobs: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object_TopLogprobs_array_item_object[];
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object_TopLogprobs_array_item_object {
  bytes: integer[];
  logprob: numeric;
  token: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfRefusal
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.refusal;
  refusal: string;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Role_enum {
  string,
  assistant: "assistant",
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Phase_enum {
  string,
  commentary: "commentary",
  final_answer: "final_answer",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfProgram
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.program;
  call_id: string;
  code: string;
  fingerprint: string;
  id: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfProgramOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.program_output;
  call_id: string;
  id: string;
  result: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.reasoning;
  id: string;
  summary: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject[];
  content?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject[];
  encrypted_content?: string | null;
  status?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_discriminator {
  string,
  summary_text: "summary_text",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_typeOfSummaryText
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_discriminator.summary_text;
  text: string;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_discriminator {
  string,
  reasoning_text: "reasoning_text",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_typeOfReasoningText
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_discriminator.reasoning_text;
  text: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.shell_call;
  action: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Action_object;
  call_id: string;
  environment:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject
    | null;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Action_object {
  commands: string[];
  max_output_length: integer | null;
  timeout_ms: integer | null;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator {
  string,
  container_reference: "container_reference",
  local: "local",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfContainerReference
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.container_reference;
  container_id: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.local;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.shell_call_output;
  call_id: string;
  id: string;
  max_output_length: integer | null;
  output: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object[];
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object {
  outcome: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject;
  stderr: string;
  stdout: string;
  created_by?: string;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator {
  string,
  exit: "exit",
  timeout: "timeout",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfExit
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator.exit;
  exit_code: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfTimeout
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator.timeout;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.tool_search_call;
  arguments: unknown;
  call_id: string | null;
  execution: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  created_by?: string;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum {
  string,
  client: "client",
  server: "server",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.tool_search_output;
  call_id: string | null;
  execution: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject[];
  created_by?: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_discriminator.web_search_call;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  action?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator {
  string,
  find_in_page: "find_in_page",
  open_page: "open_page",
  search: "search",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfFindInPage
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator.find_in_page;
  pattern: string;
  url?: url | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfOpenPage
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator.open_page;
  url?: url | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator.search;
  queries?: string[];
  #deprecated "deprecated"
  query?: string;
  sources?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject[];
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_discriminator {
  string,
  url: "url",
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_typeOfUrl
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_discriminator.url;
  url: url;
}

@oneOf
union getResponse_response_200_object_ToolChoice_union {
  getResponse_response_200_object_ToolChoice_union_enum,
  getResponse_response_200_object_ToolChoice_union_discriminatedObject,
}

union getResponse_response_200_object_ToolChoice_union_enum {
  string,
  auto: "auto",
  none: "none",
  required: "required",
}

@discriminator("type")
model getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator;
}

union getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator {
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

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.allowed_tools;
  mode: getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools_Mode_enum;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary[];
}

union getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools_Mode_enum {
  string,
  auto: "auto",
  required: "required",
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfApplyPatch
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.apply_patch;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfCodeInterpreter
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.code_interpreter;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfComputer
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.computer;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfComputerUse
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.computer_use;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfComputerUsePreview
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.computer_use_preview;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfCustom
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.custom;
  name: string;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfFileSearch
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.file_search;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfFunction
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.function;
  name: string;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfImageGeneration
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.image_generation;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfMcp
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.mcp;
  server_label: string;
  name?: string | null;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfProgrammaticToolCalling
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.programmatic_tool_calling;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfShell
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.shell;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfWebSearchPreview
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: getResponse_response_200_object_ToolChoice_union_discriminatedObject_discriminator.web_search_preview;
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator {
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

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.apply_patch;
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum {
  string,
  direct: "direct",
  programmatic: "programmatic",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.code_interpreter;
  container: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union;
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
}

@oneOf
union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union {
  string,
  getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject,
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_discriminator {
  string,
  `auto`: "auto",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_typeOfAuto
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_discriminator.`auto`;
  file_ids?: string[];
  memory_limit?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputer
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.computer;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.computer_use_preview;
  display_height: integer;
  display_width: integer;
  environment: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum {
  string,
  browser: "browser",
  linux: "linux",
  mac: "mac",
  ubuntu: "ubuntu",
  windows: "windows",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.custom;
  name: string;
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string;
  format?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject;
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator {
  string,
  grammar: "grammar",
  text: "text",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator.grammar;
  definition: string;
  syntax: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum {
  string,
  lark: "lark",
  regex: "regex",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfText
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator.text;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.file_search;
  vector_store_ids: string[];
  filters?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary
    | null;
  max_num_results?: integer;
  ranking_options?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary {
  ...Record<unknown>;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object {
  hybrid_search?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_HybridSearch_object;
  ranker?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_Ranker_enum;
  score_threshold?: numeric;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_HybridSearch_object {
  embedding_weight: numeric;
  text_weight: numeric;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_Ranker_enum {
  string,
  auto: "auto",
  `default-2024-11-15`: "default-2024-11-15",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.function;
  name: string;
  parameters:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
  strict: boolean | null;
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string | null;
  output_schema?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary {
  ...Record<unknown>;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.image_generation;
  action?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum;
  background?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum;
  input_fidelity?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputFidelity_enum
    | null;
  input_image_mask?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputImageMask_object;
  `model`?:
    | string
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Model_enum;
  moderation?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Moderation_enum;
  output_compression?: integer;
  output_format?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum;
  partial_images?: integer;
  quality?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum;
  size?:
    | string
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Size_enum;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputFidelity_enum {
  string,
  high: "high",
  low: "low",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputImageMask_object {
  file_id?: string;
  image_url?: string;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Model_enum {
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

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Moderation_enum {
  string,
  auto: "auto",
  low: "low",
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Size_enum {
  string,
  `1024x1024`: "1024x1024",
  `1024x1536`: "1024x1536",
  `1536x1024`: "1536x1024",
  auto: "auto",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfLocalShell
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.local_shell;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.mcp;
  server_label: string;
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  allowed_tools?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union
    | null;
  authorization?: string;
  connector_id?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_ConnectorId_enum;
  defer_loading?: boolean;
  headers?: getResponse_response_200_object_Metadata_dictionary | null;
  require_approval?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union
    | null;
  server_description?: string;
  server_url?: url;
  tunnel_id?: string;
}

@oneOf
union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union {
  string[],
  getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object {
  read_only?: boolean;
  tool_names?: string[];
}

#deprecated "deprecated"
union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_ConnectorId_enum {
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
union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union {
  getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_object,
  getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_enum,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_object {
  always?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object;
  `never`?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_enum {
  string,
  always: "always",
  `never`: "never",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.`namespace`;
  description: string;
  name: string;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject[];
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator {
  string,
  custom: "custom",
  function: "function",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_typeOfCustom
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator.custom;
  name: string;
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string;
  format?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_typeOfFunction
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator.function;
  name: string;
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string | null;
  output_schema?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
  parameters?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object
    | null;
  strict?: boolean | null;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfProgrammaticToolCalling
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.programmatic_tool_calling;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.shell;
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  environment?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject
    | null;
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator {
  string,
  container_auto: "container_auto",
  container_reference: "container_reference",
  local: "local",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator.container_auto;
  file_ids?: string[];
  memory_limit?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
  skills?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject[];
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum {
  string,
  `16g`: "16g",
  `1g`: "1g",
  `4g`: "4g",
  `64g`: "64g",
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator {
  string,
  allowlist: "allowlist",
  disabled: "disabled",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator.allowlist;
  allowed_domains: string[];
  domain_secrets?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist_DomainSecrets_array_item_object[];
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist_DomainSecrets_array_item_object {
  domain: string;
  name: string;
  value: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfDisabled
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator.disabled;
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator {
  string,
  inline: "inline",
  skill_reference: "skill_reference",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator.inline;
  description: string;
  name: string;
  source: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject;
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_discriminator {
  string,
  base64: "base64",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_discriminator.base64;
  data: string;
  media_type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum {
  string,
  `application/zip`: "application/zip",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfSkillReference
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator.skill_reference;
  skill_id: string;
  version?: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerReference
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator.container_reference;
  container_id: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator.local;
  skills?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object {
  description: string;
  name: string;
  path: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.tool_search;
  description?: string | null;
  execution?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  parameters?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object
    | null;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object {}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.web_search;
  external_web_access?: boolean;
  filters?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_Filters_object
    | null;
  search_context_size?: getResponse_response_200_object_Text_object_Verbosity_enum;
  user_location?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject
    | null;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_Filters_object {
  allowed_domains?: string[] | null;
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_discriminator {
  string,
  approximate: "approximate",
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_typeOfApproximate
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_discriminator.approximate;
  city?: string | null;
  country?: string | null;
  region?: string | null;
  timezone?: string | null;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: getResponse_response_200_object_Tools_array_item_discriminatedObject_discriminator.web_search_preview;
  search_content_types?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum[];
  search_context_size?: getResponse_response_200_object_Text_object_Verbosity_enum;
  user_location?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject
    | null;
}

union getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum {
  string,
  image: "image",
  text: "text",
}

model getResponse_response_200_object_Conversation_object {
  id: string;
}

model getResponse_response_200_object_Moderation_object {
  input: getResponse_response_200_object_Moderation_object_Input_discriminatedObject;
  output: getResponse_response_200_object_Moderation_object_Input_discriminatedObject;
}

@discriminator("type")
model getResponse_response_200_object_Moderation_object_Input_discriminatedObject {
  type: getResponse_response_200_object_Moderation_object_Input_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Moderation_object_Input_discriminatedObject_discriminator {
  string,
  error: "error",
  moderation_result: "moderation_result",
}

model getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfError
  extends getResponse_response_200_object_Moderation_object_Input_discriminatedObject {
  type: getResponse_response_200_object_Moderation_object_Input_discriminatedObject_discriminator.error;
  code: string;
  message: string;
}

model getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult
  extends getResponse_response_200_object_Moderation_object_Input_discriminatedObject {
  type: getResponse_response_200_object_Moderation_object_Input_discriminatedObject_discriminator.moderation_result;
  categories: getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_Categories_dictionary;
  category_applied_input_types: getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_CategoryAppliedInputTypes_dictionary;
  category_scores: getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_CategoryScores_dictionary;
  flagged: boolean;
  `model`: string;
}

model getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_Categories_dictionary {
  ...Record<boolean>;
}

model getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_CategoryAppliedInputTypes_dictionary {
  ...Record<getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum[]>;
}

model getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult_CategoryScores_dictionary {
  ...Record<numeric>;
}

model getResponse_response_200_object_Prompt_object {
  id: string;
  variables?: getResponse_response_200_object_Prompt_object_Variables_dictionary | null;
  version?: string | null;
}

model getResponse_response_200_object_Prompt_object_Variables_dictionary {
  ...Record<getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union>;
}

@oneOf
union getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union {
  string,
  getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject,
}

@discriminator("type")
model getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator {
  string,
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
}

model getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile
  extends getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator.input_file;
  detail?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

union getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
}

model getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object {
  mode: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum;
  ttl?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum;
}

union getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum {
  string,
  explicit: "explicit",
}

union getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum {
  string,
  `12h`: "12h",
  `30m`: "30m",
}

model getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage
  extends getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator.input_image;
  detail: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

union getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
  original: "original",
}

model getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputText
  extends getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

@discriminator("type")
model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator;
}

union getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator {
  string,
  cache_hit: "cache_hit",
  cache_miss: "cache_miss",
  comparison_response_not_found: "comparison_response_not_found",
  unavailable: "unavailable",
}

model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheHit
  extends getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator.cache_hit;
}

model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheMiss
  extends getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator.cache_miss;
  cache_missed_tokens: integer;
  reason: getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheMiss_Reason_enum;
  comparison_reusable_tokens?: integer;
}

union getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheMiss_Reason_enum {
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

model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfComparisonResponseNotFound
  extends getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator.comparison_response_not_found;
}

model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfUnavailable
  extends getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_discriminator.unavailable;
}

model getResponse_response_200_object_PromptCacheOptions_object {
  mode: getResponse_response_200_object_PromptCacheOptions_object_Mode_enum;
  ttl: getResponse_response_200_object_PromptCacheOptions_object_Ttl_enum;
  comparison_response_id?: string | null;
}

union getResponse_response_200_object_PromptCacheOptions_object_Mode_enum {
  string,
  explicit: "explicit",
  implicit: "implicit",
}

union getResponse_response_200_object_PromptCacheOptions_object_Ttl_enum {
  string,
  `30m`: "30m",
}

union getResponse_response_200_object_PromptCacheRetention_enum {
  string,
  `24h`: "24h",
  in_memory: "in_memory",
}

model getResponse_response_200_object_Reasoning_object {
  context?: getResponse_response_200_object_Reasoning_object_Context_enum | null;
  effort?: getResponse_response_200_object_Reasoning_object_Effort_enum | null;
  generate_summary?: getResponse_response_200_object_Reasoning_object_GenerateSummary_enum | null;
  mode?: string | getResponse_response_200_object_Reasoning_object_Mode_enum;
  summary?: getResponse_response_200_object_Reasoning_object_Summary_enum | null;
}

union getResponse_response_200_object_Reasoning_object_Context_enum {
  string,
  all_turns: "all_turns",
  auto: "auto",
  current_turn: "current_turn",
}

union getResponse_response_200_object_Reasoning_object_Effort_enum {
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
union getResponse_response_200_object_Reasoning_object_GenerateSummary_enum {
  string,
  auto: "auto",
  concise: "concise",
  detailed: "detailed",
}

union getResponse_response_200_object_Reasoning_object_Mode_enum {
  string,
  pro: "pro",
  standard: "standard",
}

union getResponse_response_200_object_Reasoning_object_Summary_enum {
  string,
  auto: "auto",
  concise: "concise",
  detailed: "detailed",
}

union getResponse_response_200_object_ServiceTier_enum {
  string,
  auto: "auto",
  default: "default",
  fast: "fast",
  flex: "flex",
  priority: "priority",
  scale: "scale",
  ultrafast: "ultrafast",
}

union getResponse_response_200_object_Status_enum {
  string,
  cancelled: "cancelled",
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  queued: "queued",
}

model getResponse_response_200_object_Text_object {
  format?: getResponse_response_200_object_Text_object_Format_discriminatedObject;
  verbosity?: getResponse_response_200_object_Text_object_Verbosity_enum | null;
}

@discriminator("type")
model getResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: getResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator;
}

union getResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator {
  string,
  json_object: "json_object",
  json_schema: "json_schema",
  text: "text",
}

model getResponse_response_200_object_Text_object_Format_discriminatedObject_typeOfJsonObject
  extends getResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: getResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator.json_object;
}

model getResponse_response_200_object_Text_object_Format_discriminatedObject_typeOfJsonSchema
  extends getResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: getResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator.json_schema;
  name: string;
  schema: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary;
  description?: string;
  strict?: boolean | null;
}

model getResponse_response_200_object_Text_object_Format_discriminatedObject_typeOfText
  extends getResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: getResponse_response_200_object_Text_object_Format_discriminatedObject_discriminator.text;
}

union getResponse_response_200_object_Text_object_Verbosity_enum {
  string,
  high: "high",
  low: "low",
  medium: "medium",
}

model getResponse_response_200_object_ToolUsage_object {
  image_gen: getResponse_response_200_object_ToolUsage_object_ImageGen_object;
  web_search: getResponse_response_200_object_ToolUsage_object_WebSearch_object;
}

model getResponse_response_200_object_ToolUsage_object_ImageGen_object {
  input_tokens: integer;
  input_tokens_details: getResponse_response_200_object_ToolUsage_object_ImageGen_object_InputTokensDetails_object;
  output_tokens: integer;
  total_tokens: integer;
  cached_tokens?: integer;
  cached_tokens_details?: getResponse_response_200_object_ToolUsage_object_ImageGen_object_CachedTokensDetails_object;
  output_tokens_details?: getResponse_response_200_object_ToolUsage_object_ImageGen_object_InputTokensDetails_object;
}

model getResponse_response_200_object_ToolUsage_object_ImageGen_object_InputTokensDetails_object {
  image_tokens: integer;
  text_tokens: integer;
}

model getResponse_response_200_object_ToolUsage_object_ImageGen_object_CachedTokensDetails_object {
  cached_image_tokens: integer;
  cached_text_tokens: integer;
}

model getResponse_response_200_object_ToolUsage_object_WebSearch_object {
  num_requests: integer;
}

union getResponse_response_200_object_Truncation_enum {
  string,
  auto: "auto",
  disabled: "disabled",
}

model getResponse_response_200_object_Usage_object {
  input_tokens: integer;
  input_tokens_details: getResponse_response_200_object_Usage_object_InputTokensDetails_object;
  output_tokens: integer;
  output_tokens_details: getResponse_response_200_object_Usage_object_OutputTokensDetails_object;
  total_tokens: integer;
}

model getResponse_response_200_object_Usage_object_InputTokensDetails_object {
  cache_write_tokens: integer;
  cached_tokens: integer;
}

model getResponse_response_200_object_Usage_object_OutputTokensDetails_object {
  reasoning_tokens: integer;
}

@discriminator("type")
model getResponse_response_200_discriminatedObject {
  type: getResponse_response_200_discriminatedObject_discriminator;
}

union getResponse_response_200_discriminatedObject_discriminator {
  string,
  `response.audio.delta`: "response.audio.delta",
  `response.audio.done`: "response.audio.done",
}

model getResponse_response_200_discriminatedObject_typeOfResponseAudioDelta
  extends getResponse_response_200_discriminatedObject {
  type: getResponse_response_200_discriminatedObject_discriminator.`response.audio.delta`;
  delta: string;
  sequence_number: integer;
}

model getResponse_response_200_discriminatedObject_typeOfResponseAudioDone
  extends getResponse_response_200_discriminatedObject {
  type: getResponse_response_200_discriminatedObject_discriminator.`response.audio.done`;
  sequence_number: integer;
}

@error
model getResponse_response_404_object {
  error: getResponse_response_404_object_Error_object;
}

model getResponse_response_404_object_Error_object {
  type: string;
  code: string | null;
  message: string;
  param: string | null;
  misalignment?: getResponse_response_200_object_Error_object_Misalignment_object;
}

@tag("Responses")
@route("/responses/{response_id}")
@get
@summary("Get a model response")
op getResponse(
  @path response_id: string,
  @query(#{ explode: true }) include?: getResponse_queryParameter_Include_array_item_enum[],
  @query(#{ explode: true }) stream?: boolean,
  @query(#{ explode: true }) starting_after?: integer,
  @query(#{ explode: true }) include_obfuscation?: boolean,
):
  | getResponse_response_200_object
  | {
      @header contentType: "text/event-stream";
      @body body: getResponse_response_200_discriminatedObject;
    }
  | (NotFoundResponse & getResponse_response_404_object)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: getResponse_response_404_object;
    };
