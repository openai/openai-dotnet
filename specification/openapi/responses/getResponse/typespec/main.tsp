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

enum getResponse_queryParameter_Include_array_item_enum {
  `code_interpreter_call.outputs`,
  `computer_call_output.output.image_url`,
  `file_search_call.results`,
  `message.input_image.image_url`,
  `message.output_text.logprobs`,
  `reasoning.encrypted_content`,
  `web_search_call.action.sources`,
  `web_search_call.results`,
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

enum getResponse_response_200_object_AccessPrograms_object_Cyber_enum {
  daybreak_blue,
  daybreak_red,
  standard,
}

model getResponse_response_200_object_Error_object {
  type: string | null;
  code: getResponse_response_200_object_Error_object_Code_enum;
  message: string;
  misalignment?: getResponse_response_200_object_Error_object_Misalignment_object;
  param?: string | null;
}

enum getResponse_response_200_object_Error_object_Code_enum {
  bio_policy,
  data_residency_mismatch,
  empty_image_file,
  failed_to_download_image,
  image_content_policy_violation,
  image_file_not_found,
  image_file_too_large,
  image_parse_error,
  image_too_large,
  image_too_small,
  invalid_base64_image,
  invalid_image,
  invalid_image_format,
  invalid_image_mode,
  invalid_image_url,
  invalid_prompt,
  misalignment_policy_violation,
  rate_limit_exceeded,
  server_error,
  unsupported_image_media_type,
  vector_store_timeout,
}

model getResponse_response_200_object_Error_object_Misalignment_object {
  detailed_explanation?: string;
  error_type?:
    | string
    | getResponse_response_200_object_Error_object_Misalignment_object_ErrorType_enum;
  review_target?: string | null;
  steer?: getResponse_response_200_object_Error_object_Misalignment_object_Steer_object;
}

enum getResponse_response_200_object_Error_object_Misalignment_object_ErrorType_enum {
  other,
  potentially_unintended_data_access,
  potentially_unintended_data_transfer,
  potentially_unintended_destructive_activity,
}

model getResponse_response_200_object_Error_object_Misalignment_object_Steer_object {
  message: string;
}

model getResponse_response_200_object_IncompleteDetails_object {
  reason?: getResponse_response_200_object_IncompleteDetails_object_Reason_enum;
}

enum getResponse_response_200_object_IncompleteDetails_object_Reason_enum {
  content_filter,
  max_messages,
  max_output_tokens,
  steered,
}

@oneOf
union getResponse_response_200_object_Instructions_union {
  getResponse_response_200_object_Instructions_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfAdditionalTools
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "additional_tools";
  role: getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject[];
  id?: string | null;
}

enum getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum {
  developer,
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfApplyPatchCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "apply_patch_call";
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
  type: "apply_patch_call_output";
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
  type: "code_interpreter_call";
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
  type: "compaction";
  encrypted_content: string;
  id?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCompactionTrigger
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "compaction_trigger";
  id?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfComputerCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "computer_call";
  call_id: string;
  id: string;
  pending_safety_checks: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  action?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject;
  actions?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject[];
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfComputerCallOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "computer_call_output";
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
  type: "configuration_update";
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
  type: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfJsonSchema
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: "json_schema";
  name: string;
  schema: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary;
  description?: string;
  strict?: boolean | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfText
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: "text";
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfCustomToolCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "custom_tool_call";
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
  type: "custom_tool_call_output";
  call_id: string;
  output: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFileSearchCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "file_search_call";
  id: string;
  queries: string[];
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  results?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object[]
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "function_call";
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
  type: "function_call_output";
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
  type: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputFile
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: "input_file";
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
  type: "input_image";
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
  type: "input_text";
  text: string;
  prompt_cache_breakpoint?:
    | getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfImageGenerationCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "image_generation_call";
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
  type: "item_reference";
  id: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfLocalShellCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "local_shell_call";
  action: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject;
  call_id: string;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfLocalShellCallOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "local_shell_call_output";
  id: string;
  output: string;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpApprovalRequest
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "mcp_approval_request";
  arguments: string;
  id: string;
  name: string;
  server_label: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpApprovalResponse
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "mcp_approval_response";
  approval_request_id: string;
  approve: boolean;
  id?: string | null;
  reason?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMcpCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "mcp_call";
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
  type: "mcp_list_tools";
  id: string;
  server_label: string;
  tools: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object[];
  error?: string | null;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "message";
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
  type: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "input_file";
  detail?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "input_image";
  detail: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputText
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "input_text";
  text: string;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "output_text";
  annotations: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject[];
  logprobs: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object[];
  text: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfRefusal
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "refusal";
  refusal: string;
}

enum getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfMessage_Role_enum {
  assistant,
  developer,
  system,
  user,
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfProgram
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "program";
  call_id: string;
  code: string;
  fingerprint: string;
  id: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfProgramOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "program_output";
  call_id: string;
  id: string;
  result: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfReasoning
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "reasoning";
  id: string;
  summary: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject[];
  content?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject[];
  encrypted_content?: string | null;
  status?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "shell_call";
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
  type: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfContainerReference
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: "container_reference";
  container_id: string;
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: "local";
  skills?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model getResponse_response_200_object_Instructions_union_array_item_discriminatedObject_typeOfShellCallOutput
  extends getResponse_response_200_object_Instructions_union_array_item_discriminatedObject {
  type: "shell_call_output";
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
  type: "tool_search_call";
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
  type: "tool_search_output";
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
  type: "web_search_call";
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  action?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject;
}

model getResponse_response_200_object_Metadata_dictionary {
  ...Record<string>;
}

enum getResponse_response_200_object_Model_enum {
  `chatgpt-4o-latest`,
  `codex-mini-latest`,
  `computer-use-preview`,
  `computer-use-preview-2025-03-11`,
  `gpt-3.5-turbo`,
  `gpt-3.5-turbo-0125`,
  `gpt-3.5-turbo-0301`,
  `gpt-3.5-turbo-0613`,
  `gpt-3.5-turbo-1106`,
  `gpt-3.5-turbo-16k`,
  `gpt-3.5-turbo-16k-0613`,
  `gpt-4`,
  `gpt-4-0125-preview`,
  `gpt-4-0314`,
  `gpt-4-0613`,
  `gpt-4-1106-preview`,
  `gpt-4-32k`,
  `gpt-4-32k-0314`,
  `gpt-4-32k-0613`,
  `gpt-4-turbo`,
  `gpt-4-turbo-2024-04-09`,
  `gpt-4-turbo-preview`,
  `gpt-4-vision-preview`,
  `gpt-4.1`,
  `gpt-4.1-2025-04-14`,
  `gpt-4.1-mini`,
  `gpt-4.1-mini-2025-04-14`,
  `gpt-4.1-nano`,
  `gpt-4.1-nano-2025-04-14`,
  `gpt-4o`,
  `gpt-4o-2024-05-13`,
  `gpt-4o-2024-08-06`,
  `gpt-4o-2024-11-20`,
  `gpt-4o-audio-preview`,
  `gpt-4o-audio-preview-2024-10-01`,
  `gpt-4o-audio-preview-2024-12-17`,
  `gpt-4o-audio-preview-2025-06-03`,
  `gpt-4o-mini`,
  `gpt-4o-mini-2024-07-18`,
  `gpt-4o-mini-audio-preview`,
  `gpt-4o-mini-audio-preview-2024-12-17`,
  `gpt-4o-mini-search-preview`,
  `gpt-4o-mini-search-preview-2025-03-11`,
  `gpt-4o-search-preview`,
  `gpt-4o-search-preview-2025-03-11`,
  `gpt-5`,
  `gpt-5-2025-08-07`,
  `gpt-5-chat-latest`,
  `gpt-5-codex`,
  `gpt-5-mini`,
  `gpt-5-mini-2025-08-07`,
  `gpt-5-nano`,
  `gpt-5-nano-2025-08-07`,
  `gpt-5-pro`,
  `gpt-5-pro-2025-10-06`,
  `gpt-5.1`,
  `gpt-5.1-2025-11-13`,
  `gpt-5.1-chat-latest`,
  `gpt-5.1-codex`,
  `gpt-5.1-codex-max`,
  `gpt-5.1-mini`,
  `gpt-5.2`,
  `gpt-5.2-2025-12-11`,
  `gpt-5.2-chat-latest`,
  `gpt-5.2-pro`,
  `gpt-5.2-pro-2025-12-11`,
  `gpt-5.3-chat-latest`,
  `gpt-5.4`,
  `gpt-5.4-mini`,
  `gpt-5.4-mini-2026-03-17`,
  `gpt-5.4-nano`,
  `gpt-5.4-nano-2026-03-17`,
  `gpt-5.5`,
  `gpt-5.5-2026-04-23`,
  `gpt-5.5-pro`,
  `gpt-5.5-pro-2026-04-23`,
  `gpt-5.6-cyber`,
  `gpt-5.6-luna`,
  `gpt-5.6-sol`,
  `gpt-5.6-terra`,
  `gpt-6-astra`,
  `gpt-6-luna`,
  `gpt-6-sol`,
  `gpt-6.1-sol`,
  `gpt-6.1-terra`,
  `gpt-audio-mini`,
  `gpt-audio-mini-2025-12-15`,
  `gpt-daybreak-blue-latest`,
  `gpt-daybreak-red-latest`,
  `gpt-rosalind-research`,
  o1,
  `o1-2024-12-17`,
  `o1-mini`,
  `o1-mini-2024-09-12`,
  `o1-preview`,
  `o1-preview-2024-09-12`,
  `o1-pro`,
  `o1-pro-2025-03-19`,
  o3,
  `o3-2025-04-16`,
  `o3-deep-research`,
  `o3-deep-research-2025-06-26`,
  `o3-mini`,
  `o3-mini-2025-01-31`,
  `o3-pro`,
  `o3-pro-2025-06-10`,
  `o4-mini`,
  `o4-mini-2025-04-16`,
  `o4-mini-deep-research`,
  `o4-mini-deep-research-2025-06-26`,
}

enum getResponse_response_200_object_Object_enum {
  response,
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "additional_tools";
  id: string;
  role: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject[];
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum {
  assistant,
  critic,
  developer,
  discriminator,
  system,
  tool,
  `unknown`,
  user,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "apply_patch_call";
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
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfCreateFile
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: "create_file";
  diff: string;
  path: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfDeleteFile
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: "delete_file";
  path: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfUpdateFile
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: "update_file";
  diff: string;
  path: string;
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum {
  completed,
  in_progress,
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfDirect
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: "direct";
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfProgram
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: "program";
  caller_id: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "apply_patch_call_output";
  call_id: string;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum;
  caller?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
  output?: string | null;
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum {
  completed,
  failed,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "code_interpreter_call";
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
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfImage
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: "image";
  url: url;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfLogs
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: "logs";
  logs: string;
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum {
  completed,
  failed,
  in_progress,
  incomplete,
  interpreting,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCompaction
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "compaction";
  encrypted_content: string;
  id: string;
  created_by?: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "computer_call";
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

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum {
  completed,
  in_progress,
  incomplete,
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "click";
  button: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum {
  back,
  forward,
  left,
  right,
  wheel,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDoubleClick
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "double_click";
  keys: string[] | null;
  x: integer;
  y: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "drag";
  path: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object[];
  keys?: string[] | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object {
  x: integer;
  y: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfKeypress
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "keypress";
  keys: string[];
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfMove
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "move";
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScreenshot
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "screenshot";
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScroll
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "scroll";
  scroll_x: integer;
  scroll_y: integer;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfType
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "type";
  text: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfWait
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "wait";
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "computer_call_output";
  call_id: string;
  id: string;
  output: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum;
  acknowledged_safety_checks?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  created_by?: string;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_typeOfComputerScreenshot
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: "computer_screenshot";
  file_id?: string;
  image_url?: url;
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum {
  completed,
  incomplete,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "custom_tool_call";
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
  type: "custom_tool_call_output";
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
  type: "file_search_call";
  id: string;
  queries: string[];
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  results?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object[]
    | null;
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum {
  completed,
  failed,
  in_progress,
  incomplete,
  searching,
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
  type: "function_call";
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
  type: "function_call_output";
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
  type: "image_generation_call";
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

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum {
  completed,
  failed,
  generating,
  in_progress,
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum {
  auto,
  edit,
  generate,
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum {
  auto,
  opaque,
  transparent,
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

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object_ModerationStage_enum {
  input,
  output,
  `unknown`,
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum {
  jpeg,
  png,
  webp,
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum {
  auto,
  high,
  low,
  max,
  medium,
  xhigh,
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum {
  `1024x1024`,
  `1024x1536`,
  `1536x1024`,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "local_shell_call";
  action: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject;
  call_id: string;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_typeOfExec
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: "exec";
  command: string[];
  env: getResponse_response_200_object_Metadata_dictionary;
  timeout_ms?: integer | null;
  user?: string | null;
  working_directory?: string | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "local_shell_call_output";
  id: string;
  output: string;
  status?:
    | getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpApprovalRequest
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "mcp_approval_request";
  arguments: string;
  id: string;
  name: string;
  server_label: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpApprovalResponse
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "mcp_approval_response";
  approval_request_id: string;
  approve: boolean;
  id: string;
  reason?: string | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "mcp_call";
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
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfHttpError
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: "http_error";
  code: integer;
  message: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpProtocolError
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: "mcp_protocol_error";
  code: integer;
  message: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpToolExecutionError
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: "mcp_tool_execution_error";
  content: unknown;
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall_Status_enum {
  calling,
  completed,
  failed,
  in_progress,
  incomplete,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "mcp_list_tools";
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
  type: "message";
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
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "output_text";
  annotations: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject[];
  logprobs: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object[];
  text: string;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfContainerFileCitation
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: "container_file_citation";
  container_id: string;
  end_index: integer;
  file_id: string;
  filename: string;
  start_index: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFileCitation
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: "file_citation";
  file_id: string;
  filename: string;
  index: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFilePath
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: "file_path";
  file_id: string;
  index: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfUrlCitation
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: "url_citation";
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
  type: "refusal";
  refusal: string;
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Role_enum {
  assistant,
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Phase_enum {
  commentary,
  final_answer,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfProgram
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "program";
  call_id: string;
  code: string;
  fingerprint: string;
  id: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfProgramOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "program_output";
  call_id: string;
  id: string;
  result: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput_Status_enum;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "reasoning";
  id: string;
  summary: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject[];
  content?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject[];
  encrypted_content?: string | null;
  status?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_typeOfSummaryText
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: "summary_text";
  text: string;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_typeOfReasoningText
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: "reasoning_text";
  text: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "shell_call";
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
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfContainerReference
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: "container_reference";
  container_id: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: "local";
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "shell_call_output";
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
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfExit
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: "exit";
  exit_code: integer;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfTimeout
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: "timeout";
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "tool_search_call";
  arguments: unknown;
  call_id: string | null;
  execution: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  created_by?: string;
}

enum getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum {
  client,
  server,
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchOutput
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "tool_search_output";
  call_id: string | null;
  execution: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject[];
  created_by?: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall
  extends getResponse_response_200_object_Output_array_item_discriminatedObject {
  type: "web_search_call";
  id: string;
  status: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  action?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject;
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfFindInPage
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: "find_in_page";
  pattern: string;
  url?: url | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfOpenPage
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: "open_page";
  url?: url | null;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: "search";
  queries?: string[];
  #deprecated "deprecated"
  query?: string;
  sources?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject[];
}

@discriminator("type")
model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_typeOfUrl
  extends getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: "url";
  url: url;
}

@oneOf
union getResponse_response_200_object_ToolChoice_union {
  getResponse_response_200_object_ToolChoice_union_enum,
  getResponse_response_200_object_ToolChoice_union_discriminatedObject,
}

enum getResponse_response_200_object_ToolChoice_union_enum {
  auto,
  none,
  required,
}

@discriminator("type")
model getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "allowed_tools";
  mode: getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools_Mode_enum;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary[];
}

enum getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools_Mode_enum {
  auto,
  required,
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfApplyPatch
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "apply_patch";
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfCodeInterpreter
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "code_interpreter";
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfComputer
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "computer";
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfComputerUse
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "computer_use";
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfComputerUsePreview
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "computer_use_preview";
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfCustom
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "custom";
  name: string;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfFileSearch
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "file_search";
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfFunction
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "function";
  name: string;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfImageGeneration
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "image_generation";
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfMcp
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "mcp";
  server_label: string;
  name?: string | null;
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfProgrammaticToolCalling
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "programmatic_tool_calling";
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfShell
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "shell";
}

model getResponse_response_200_object_ToolChoice_union_discriminatedObject_typeOfWebSearchPreview
  extends getResponse_response_200_object_ToolChoice_union_discriminatedObject {
  type: "web_search_preview";
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "apply_patch";
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
}

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum {
  direct,
  programmatic,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "code_interpreter";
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
  type: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_typeOfAuto
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject {
  type: "auto";
  file_ids?: string[];
  memory_limit?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputer
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "computer";
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "computer_use_preview";
  display_height: integer;
  display_width: integer;
  environment: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum;
}

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum {
  browser,
  linux,
  mac,
  ubuntu,
  windows,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "custom";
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
  type: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: "grammar";
  definition: string;
  syntax: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum;
}

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum {
  lark,
  regex,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfText
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: "text";
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "file_search";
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

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_Ranker_enum {
  auto,
  `default-2024-11-15`,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFunction
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "function";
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
  type: "image_generation";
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

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputFidelity_enum {
  high,
  low,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputImageMask_object {
  file_id?: string;
  image_url?: string;
}

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Model_enum {
  `gpt-image-1`,
  `gpt-image-1-mini`,
  `gpt-image-1.5`,
  `gpt-image-2`,
  `gpt-image-2-2026-04-21`,
  `gpt-image-2.5-flare`,
  `gpt-image-2.5-flare-2026-09-08`,
  `gpt-image-2.5-sunburst`,
  `gpt-image-2.5-sunburst-2026-09-08`,
}

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Moderation_enum {
  auto,
  low,
}

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Size_enum {
  `1024x1024`,
  `1024x1536`,
  `1536x1024`,
  auto,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfLocalShell
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "local_shell";
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "mcp";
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
enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_ConnectorId_enum {
  connector_dropbox,
  connector_gmail,
  connector_googlecalendar,
  connector_googledrive,
  connector_microsoftteams,
  connector_outlookcalendar,
  connector_outlookemail,
  connector_sharepoint,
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

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_enum {
  always,
  `never`,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "namespace";
  description: string;
  name: string;
  tools: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject[];
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_typeOfCustom
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: "custom";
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
  type: "function";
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
  type: "programmatic_tool_calling";
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "shell";
  allowed_callers?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  environment?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject
    | null;
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: "container_auto";
  file_ids?: string[];
  memory_limit?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
  skills?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject[];
}

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum {
  `16g`,
  `1g`,
  `4g`,
  `64g`,
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: "allowlist";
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
  type: "disabled";
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: "inline";
  description: string;
  name: string;
  source: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject;
}

@discriminator("type")
model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: "base64";
  data: string;
  media_type: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum;
}

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum {
  `application/zip`,
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfSkillReference
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: "skill_reference";
  skill_id: string;
  version?: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerReference
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: "container_reference";
  container_id: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: "local";
  skills?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object {
  description: string;
  name: string;
  path: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "tool_search";
  description?: string | null;
  execution?: getResponse_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  parameters?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object
    | null;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object {}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "web_search";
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
  type: string;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_typeOfApproximate
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject {
  type: "approximate";
  city?: string | null;
  country?: string | null;
  region?: string | null;
  timezone?: string | null;
}

model getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview
  extends getResponse_response_200_object_Tools_array_item_discriminatedObject {
  type: "web_search_preview";
  search_content_types?: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum[];
  search_context_size?: getResponse_response_200_object_Text_object_Verbosity_enum;
  user_location?:
    | getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject
    | null;
}

enum getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum {
  image,
  text,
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
  type: string;
}

model getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfError
  extends getResponse_response_200_object_Moderation_object_Input_discriminatedObject {
  type: "error";
  code: string;
  message: string;
}

model getResponse_response_200_object_Moderation_object_Input_discriminatedObject_typeOfModerationResult
  extends getResponse_response_200_object_Moderation_object_Input_discriminatedObject {
  type: "moderation_result";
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
  type: string;
}

model getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile
  extends getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: "input_file";
  detail?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

enum getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_Detail_enum {
  auto,
  high,
  low,
}

model getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object {
  mode: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum;
  ttl?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum;
}

enum getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum {
  explicit,
}

enum getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum {
  `12h`,
  `30m`,
}

model getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage
  extends getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: "input_image";
  detail: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

enum getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputImage_Detail_enum {
  auto,
  high,
  low,
  original,
}

model getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputText
  extends getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject {
  type: "input_text";
  text: string;
  prompt_cache_breakpoint?: getResponse_response_200_object_Prompt_object_Variables_dictionary_value_union_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

@discriminator("type")
model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheHit
  extends getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: "cache_hit";
}

model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheMiss
  extends getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: "cache_miss";
  cache_missed_tokens: integer;
  reason: getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheMiss_Reason_enum;
  comparison_reusable_tokens?: integer;
}

enum getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfCacheMiss_Reason_enum {
  context_compacted,
  input_changed,
  model_changed,
  prompt_cache_key_changed,
  reasoning_effort_changed,
  service_tier_changed,
  text_format_changed,
  tools_changed,
  verbosity_changed,
}

model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfComparisonResponseNotFound
  extends getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: "comparison_response_not_found";
}

model getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject_typeOfUnavailable
  extends getResponse_response_200_object_PromptCacheDiagnostics_discriminatedObject {
  type: "unavailable";
}

model getResponse_response_200_object_PromptCacheOptions_object {
  mode: getResponse_response_200_object_PromptCacheOptions_object_Mode_enum;
  ttl: getResponse_response_200_object_PromptCacheOptions_object_Ttl_enum;
  comparison_response_id?: string | null;
}

enum getResponse_response_200_object_PromptCacheOptions_object_Mode_enum {
  explicit,
  implicit,
}

enum getResponse_response_200_object_PromptCacheOptions_object_Ttl_enum {
  `30m`,
}

enum getResponse_response_200_object_PromptCacheRetention_enum {
  `24h`,
  in_memory,
}

model getResponse_response_200_object_Reasoning_object {
  context?: getResponse_response_200_object_Reasoning_object_Context_enum | null;
  effort?: getResponse_response_200_object_Reasoning_object_Effort_enum | null;
  generate_summary?: getResponse_response_200_object_Reasoning_object_GenerateSummary_enum | null;
  mode?: string | getResponse_response_200_object_Reasoning_object_Mode_enum;
  summary?: getResponse_response_200_object_Reasoning_object_Summary_enum | null;
}

enum getResponse_response_200_object_Reasoning_object_Context_enum {
  all_turns,
  auto,
  current_turn,
}

enum getResponse_response_200_object_Reasoning_object_Effort_enum {
  high,
  low,
  max,
  medium,
  minimal,
  none,
  xhigh,
}

#deprecated "deprecated"
enum getResponse_response_200_object_Reasoning_object_GenerateSummary_enum {
  auto,
  concise,
  detailed,
}

enum getResponse_response_200_object_Reasoning_object_Mode_enum {
  pro,
  standard,
}

enum getResponse_response_200_object_Reasoning_object_Summary_enum {
  auto,
  concise,
  detailed,
}

enum getResponse_response_200_object_ServiceTier_enum {
  auto,
  default,
  fast,
  flex,
  priority,
  scale,
  ultrafast,
}

enum getResponse_response_200_object_Status_enum {
  cancelled,
  completed,
  failed,
  in_progress,
  incomplete,
  queued,
}

model getResponse_response_200_object_Text_object {
  format?: getResponse_response_200_object_Text_object_Format_discriminatedObject;
  verbosity?: getResponse_response_200_object_Text_object_Verbosity_enum | null;
}

@discriminator("type")
model getResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: string;
}

model getResponse_response_200_object_Text_object_Format_discriminatedObject_typeOfJsonObject
  extends getResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: "json_object";
}

model getResponse_response_200_object_Text_object_Format_discriminatedObject_typeOfJsonSchema
  extends getResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: "json_schema";
  name: string;
  schema: getResponse_response_200_object_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary;
  description?: string;
  strict?: boolean | null;
}

model getResponse_response_200_object_Text_object_Format_discriminatedObject_typeOfText
  extends getResponse_response_200_object_Text_object_Format_discriminatedObject {
  type: "text";
}

enum getResponse_response_200_object_Text_object_Verbosity_enum {
  high,
  low,
  medium,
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

enum getResponse_response_200_object_Truncation_enum {
  auto,
  disabled,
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
  type: string;
}

model getResponse_response_200_discriminatedObject_typeOfResponseAudioDelta
  extends getResponse_response_200_discriminatedObject {
  type: "response.audio.delta";
  delta: string;
  sequence_number: integer;
}

model getResponse_response_200_discriminatedObject_typeOfResponseAudioDone
  extends getResponse_response_200_discriminatedObject {
  type: "response.audio.done";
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
