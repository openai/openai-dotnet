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

model getinputtokencounts_request_object {
  conversation?: getinputtokencounts_request_object_Conversation_union | null;
  input?: getinputtokencounts_request_object_Input_union | null;
  instructions?: string | null;
  `model`?: string | null;
  parallel_tool_calls?: boolean | null;
  personality?: string | getinputtokencounts_request_object_Personality_enum;
  previous_response_id?: string | null;
  reasoning?: getinputtokencounts_request_object_Reasoning_object | null;
  text?: getinputtokencounts_request_object_Text_object | null;
  tool_choice?: getinputtokencounts_request_object_ToolChoice_union | null;
  tools?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject[] | null;
  truncation?: getinputtokencounts_request_object_Truncation_enum;
}

@oneOf
union getinputtokencounts_request_object_Conversation_union {
  getinputtokencounts_request_object_Conversation_union_object,
  string,
}

model getinputtokencounts_request_object_Conversation_union_object {
  id: string;
}

@oneOf
union getinputtokencounts_request_object_Input_union {
  getinputtokencounts_request_object_Input_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "additional_tools";
  role: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  tools: getinputtokencounts_request_object_Tools_array_item_discriminatedObject[];
  id?: string | null;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum {
  string,
  developer: "developer",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "apply_patch_call";
  call_id: string;
  operation: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject;
  status: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum;
  caller?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfCreateFile
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: "create_file";
  diff: string;
  path: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfDeleteFile
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: "delete_file";
  path: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfUpdateFile
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: "update_file";
  diff: string;
  path: string;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum {
  string,
  completed: "completed",
  in_progress: "in_progress",
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfDirect
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: "direct";
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfProgram
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: "program";
  caller_id: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCallOutput
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "apply_patch_call_output";
  call_id: string;
  status: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum;
  caller?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  output?: string | null;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "code_interpreter_call";
  code: string | null;
  container_id: string;
  id: string;
  outputs:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject[]
    | null;
  status: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfImage
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: "image";
  url: url;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfLogs
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: "logs";
  logs: string;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  interpreting: "interpreting",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCompaction
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "compaction";
  encrypted_content: string;
  id?: string | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCompactionTrigger
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "compaction_trigger";
  id?: string | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "computer_call";
  call_id: string;
  id: string;
  pending_safety_checks: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  status: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  action?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject;
  actions?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject[];
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object {
  id: string;
  code?: string | null;
  message?: string | null;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum {
  string,
  completed: "completed",
  in_progress: "in_progress",
  incomplete: "incomplete",
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "click";
  button: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum {
  string,
  back: "back",
  forward: "forward",
  left: "left",
  right: "right",
  wheel: "wheel",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDoubleClick
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "double_click";
  keys: string[] | null;
  x: integer;
  y: integer;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "drag";
  path: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object[];
  keys?: string[] | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object {
  x: integer;
  y: integer;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfKeypress
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "keypress";
  keys: string[];
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfMove
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "move";
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScreenshot
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "screenshot";
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScroll
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "scroll";
  scroll_x: integer;
  scroll_y: integer;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfType
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "type";
  text: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfWait
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: "wait";
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "computer_call_output";
  call_id: string;
  output: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject;
  acknowledged_safety_checks?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[]
    | null;
  id?: string | null;
  status?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_typeOfComputerScreenshot
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: "computer_screenshot";
  file_id?: string;
  image_url?: url;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "configuration_update";
  id?: string | null;
  reasoning?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object;
  text?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object {
  effort?: getinputtokencounts_request_object_Reasoning_object_Effort_enum | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object {
  format: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfJsonSchema
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: "json_schema";
  name: string;
  schema: getinputtokencounts_request_object_Text_object_Format_discriminatedObject_typeOfJsonSchema_Schema_dictionary;
  description?: string;
  strict?: boolean | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfText
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: "text";
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "custom_tool_call";
  call_id: string;
  input: string;
  name: string;
  async?: boolean;
  caller?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "custom_tool_call_output";
  call_id: string;
  output: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  caller?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
}

@oneOf
union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union {
  getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_typeOfInputFile
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject {
  type: "input_file";
  detail?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_typeOfInputImage
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject {
  type: "input_image";
  detail: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_typeOfInputText
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject {
  type: "input_text";
  text: string;
  prompt_cache_breakpoint?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "file_search_call";
  id: string;
  queries: string[];
  status: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  results?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object[]
    | null;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  searching: "searching",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object {
  attributes?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary
    | null;
  file_id?: string;
  filename?: string;
  score?: float32;
  text?: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary {
  ...Record<getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary_value_union>;
}

@oneOf
union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary_value_union {
  boolean,
  numeric,
  string,
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "function_call";
  arguments: string;
  call_id: string;
  name: string;
  async?: boolean;
  caller?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
  status?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "function_call_output";
  output: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union;
  call_id?: string | null;
  caller?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  name?: string | null;
  `namespace`?: string | null;
  status?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

@oneOf
union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union {
  getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputFile
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: "input_file";
  detail?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string | null;
  file_id?: string | null;
  file_url?: url | null;
  filename?: string | null;
  prompt_cache_breakpoint?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputImage
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: "input_image";
  detail?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum
    | null;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputText
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: "input_text";
  text: string;
  prompt_cache_breakpoint?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "image_generation_call";
  id: string;
  result: string | null;
  status: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum;
  action?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Action_enum
    | null;
  background?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Background_enum
    | null;
  error?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object;
  output_format?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_OutputFormat_enum
    | null;
  quality?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Quality_enum
    | null;
  revised_prompt?: string | null;
  size?:
    | string
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum
    | null;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  generating: "generating",
  in_progress: "in_progress",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object {
  type: string;
  code: string | null;
  message: string;
  param: string | null;
  moderation_details?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object {
  categories: string[];
  moderation_stage: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object_ModerationStage_enum;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object_ModerationStage_enum {
  string,
  input: "input",
  output: "output",
  `unknown`: "unknown",
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum {
  string,
  `1024x1024`: "1024x1024",
  `1024x1536`: "1024x1536",
  `1536x1024`: "1536x1024",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfItemReference
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "item_reference";
  id: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "local_shell_call";
  action: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject;
  call_id: string;
  id: string;
  status: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_typeOfExec
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: "exec";
  command: string[];
  env: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_Headers_dictionary;
  timeout_ms?: integer | null;
  user?: string | null;
  working_directory?: string | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCallOutput
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "local_shell_call_output";
  id: string;
  output: string;
  status?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpApprovalRequest
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "mcp_approval_request";
  arguments: string;
  id: string;
  name: string;
  server_label: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpApprovalResponse
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "mcp_approval_response";
  approval_request_id: string;
  approve: boolean;
  id?: string | null;
  reason?: string | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "mcp_call";
  arguments: string;
  id: string;
  name: string;
  server_label: string;
  approval_request_id?: string | null;
  error?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject
    | null;
  output?: string | null;
  status?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Status_enum;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfHttpError
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: "http_error";
  code: integer;
  message: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpProtocolError
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: "mcp_protocol_error";
  code: integer;
  message: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpToolExecutionError
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: "mcp_tool_execution_error";
  content: unknown;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Status_enum {
  string,
  calling: "calling",
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "mcp_list_tools";
  id: string;
  server_label: string;
  tools: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object[];
  error?: string | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object {
  input_schema: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object;
  name: string;
  annotations?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object
    | null;
  description?: string | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object {}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "message";
  content: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject[];
  role: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Role_enum;
  id?: string;
  phase?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Phase_enum
    | null;
  status?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "input_file";
  detail?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_Detail_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object {
  mode: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum;
  ttl?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum {
  string,
  explicit: "explicit",
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum {
  string,
  `12h`: "12h",
  `30m`: "30m",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "input_image";
  detail: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
  original: "original",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputText
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "input_text";
  text: string;
  prompt_cache_breakpoint?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "output_text";
  annotations: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject[];
  logprobs: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object[];
  text: string;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfContainerFileCitation
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: "container_file_citation";
  container_id: string;
  end_index: integer;
  file_id: string;
  filename: string;
  start_index: integer;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFileCitation
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: "file_citation";
  file_id: string;
  filename: string;
  index: integer;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFilePath
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: "file_path";
  file_id: string;
  index: integer;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfUrlCitation
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: "url_citation";
  end_index: integer;
  start_index: integer;
  title: string;
  url: url;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object {
  bytes: integer[];
  logprob: numeric;
  token: string;
  top_logprobs: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object_TopLogprobs_array_item_object[];
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object_TopLogprobs_array_item_object {
  bytes: integer[];
  logprob: numeric;
  token: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfRefusal
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: "refusal";
  refusal: string;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Role_enum {
  string,
  assistant: "assistant",
  developer: "developer",
  system: "system",
  user: "user",
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Phase_enum {
  string,
  commentary: "commentary",
  final_answer: "final_answer",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfProgram
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "program";
  call_id: string;
  code: string;
  fingerprint: string;
  id: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfProgramOutput
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "program_output";
  call_id: string;
  id: string;
  result: string;
  status: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfProgramOutput_Status_enum;
}

union getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfProgramOutput_Status_enum {
  string,
  completed: "completed",
  incomplete: "incomplete",
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "reasoning";
  id: string;
  summary: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject[];
  content?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject[];
  encrypted_content?: string | null;
  status?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_typeOfSummaryText
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: "summary_text";
  text: string;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_typeOfReasoningText
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: "reasoning_text";
  text: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "shell_call";
  action: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Action_object;
  call_id: string;
  caller?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  environment?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject
    | null;
  id?: string | null;
  status?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Action_object {
  commands: string[];
  max_output_length?: integer | null;
  timeout_ms?: integer | null;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfContainerReference
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: "container_reference";
  container_id: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: "local";
  skills?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "shell_call_output";
  call_id: string;
  output: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object[];
  caller?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  max_output_length?: integer | null;
  status?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object {
  outcome: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject;
  stderr: string;
  stdout: string;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfExit
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: "exit";
  exit_code: integer;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfTimeout
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: "timeout";
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "tool_search_call";
  arguments: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object;
  call_id?: string | null;
  execution?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Execution_enum;
  id?: string | null;
  status?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchOutput
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "tool_search_output";
  tools: getinputtokencounts_request_object_Tools_array_item_discriminatedObject[];
  call_id?: string | null;
  execution?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Execution_enum;
  id?: string | null;
  status?:
    | getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject {
  type: "web_search_call";
  id: string;
  status: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  action?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject;
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfFindInPage
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: "find_in_page";
  pattern: string;
  url?: url | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfOpenPage
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: "open_page";
  url?: url | null;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: "search";
  queries?: string[];
  #deprecated "deprecated"
  query?: string;
  sources?: getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject[];
}

@discriminator("type")
model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_typeOfUrl
  extends getinputtokencounts_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: "url";
  url: url;
}

union getinputtokencounts_request_object_Personality_enum {
  string,
  friendly: "friendly",
  pragmatic: "pragmatic",
}

model getinputtokencounts_request_object_Reasoning_object {
  context?: getinputtokencounts_request_object_Reasoning_object_Context_enum | null;
  effort?: getinputtokencounts_request_object_Reasoning_object_Effort_enum | null;
  generate_summary?:
    | getinputtokencounts_request_object_Reasoning_object_GenerateSummary_enum
    | null;
  mode?: string | getinputtokencounts_request_object_Reasoning_object_Mode_enum;
  summary?: getinputtokencounts_request_object_Reasoning_object_Summary_enum | null;
}

union getinputtokencounts_request_object_Reasoning_object_Context_enum {
  string,
  all_turns: "all_turns",
  auto: "auto",
  current_turn: "current_turn",
}

union getinputtokencounts_request_object_Reasoning_object_Effort_enum {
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
union getinputtokencounts_request_object_Reasoning_object_GenerateSummary_enum {
  string,
  auto: "auto",
  concise: "concise",
  detailed: "detailed",
}

union getinputtokencounts_request_object_Reasoning_object_Mode_enum {
  string,
  pro: "pro",
  standard: "standard",
}

union getinputtokencounts_request_object_Reasoning_object_Summary_enum {
  string,
  auto: "auto",
  concise: "concise",
  detailed: "detailed",
}

model getinputtokencounts_request_object_Text_object {
  format?: getinputtokencounts_request_object_Text_object_Format_discriminatedObject;
  verbosity?: getinputtokencounts_request_object_Text_object_Verbosity_enum | null;
}

@discriminator("type")
model getinputtokencounts_request_object_Text_object_Format_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Text_object_Format_discriminatedObject_typeOfJsonObject
  extends getinputtokencounts_request_object_Text_object_Format_discriminatedObject {
  type: "json_object";
}

model getinputtokencounts_request_object_Text_object_Format_discriminatedObject_typeOfJsonSchema
  extends getinputtokencounts_request_object_Text_object_Format_discriminatedObject {
  type: "json_schema";
  name: string;
  schema: getinputtokencounts_request_object_Text_object_Format_discriminatedObject_typeOfJsonSchema_Schema_dictionary;
  description?: string;
  strict?: boolean | null;
}

model getinputtokencounts_request_object_Text_object_Format_discriminatedObject_typeOfJsonSchema_Schema_dictionary {
  ...Record<unknown>;
}

model getinputtokencounts_request_object_Text_object_Format_discriminatedObject_typeOfText
  extends getinputtokencounts_request_object_Text_object_Format_discriminatedObject {
  type: "text";
}

union getinputtokencounts_request_object_Text_object_Verbosity_enum {
  string,
  high: "high",
  low: "low",
  medium: "medium",
}

@oneOf
union getinputtokencounts_request_object_ToolChoice_union {
  getinputtokencounts_request_object_ToolChoice_union_enum,
  getinputtokencounts_request_object_ToolChoice_union_discriminatedObject,
}

union getinputtokencounts_request_object_ToolChoice_union_enum {
  string,
  auto: "auto",
  none: "none",
  required: "required",
}

@discriminator("type")
model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "allowed_tools";
  mode: getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools_Mode_enum;
  tools: getinputtokencounts_request_object_Text_object_Format_discriminatedObject_typeOfJsonSchema_Schema_dictionary[];
}

union getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfAllowedTools_Mode_enum {
  string,
  auto: "auto",
  required: "required",
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfApplyPatch
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "apply_patch";
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfCodeInterpreter
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "code_interpreter";
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfComputer
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "computer";
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfComputerUse
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "computer_use";
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfComputerUsePreview
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "computer_use_preview";
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfCustom
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "custom";
  name: string;
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfFileSearch
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "file_search";
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfFunction
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "function";
  name: string;
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfImageGeneration
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "image_generation";
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfMcp
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "mcp";
  server_label: string;
  name?: string | null;
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfProgrammaticToolCalling
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "programmatic_tool_calling";
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfShell
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "shell";
}

model getinputtokencounts_request_object_ToolChoice_union_discriminatedObject_typeOfWebSearchPreview
  extends getinputtokencounts_request_object_ToolChoice_union_discriminatedObject {
  type: "web_search_preview";
}

@discriminator("type")
model getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "apply_patch";
  allowed_callers?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum {
  string,
  direct: "direct",
  programmatic: "programmatic",
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "code_interpreter";
  container: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union;
  allowed_callers?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
}

@oneOf
union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union {
  string,
  getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject,
}

@discriminator("type")
model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_typeOfAuto
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject {
  type: "auto";
  file_ids?: string[];
  memory_limit?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfComputer
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "computer";
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "computer_use_preview";
  display_height: integer;
  display_width: integer;
  environment: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum {
  string,
  browser: "browser",
  linux: "linux",
  mac: "mac",
  ubuntu: "ubuntu",
  windows: "windows",
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "custom";
  name: string;
  allowed_callers?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string;
  format?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject;
}

@discriminator("type")
model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: "grammar";
  definition: string;
  syntax: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum {
  string,
  lark: "lark",
  regex: "regex",
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfText
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: "text";
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFileSearch
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "file_search";
  vector_store_ids: string[];
  filters?:
    | getinputtokencounts_request_object_Text_object_Format_discriminatedObject_typeOfJsonSchema_Schema_dictionary
    | null;
  max_num_results?: integer;
  ranking_options?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object {
  hybrid_search?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_HybridSearch_object;
  ranker?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_Ranker_enum;
  score_threshold?: numeric;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_HybridSearch_object {
  embedding_weight: numeric;
  text_weight: numeric;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_Ranker_enum {
  string,
  auto: "auto",
  `default-2024-11-15`: "default-2024-11-15",
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFunction
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "function";
  name: string;
  parameters:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
  strict: boolean | null;
  allowed_callers?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string | null;
  output_schema?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary {
  ...Record<unknown>;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "image_generation";
  action?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Action_enum;
  background?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Background_enum;
  input_fidelity?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputFidelity_enum
    | null;
  input_image_mask?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputImageMask_object;
  `model`?:
    | string
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Model_enum;
  moderation?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Moderation_enum;
  output_compression?: integer;
  output_format?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_OutputFormat_enum;
  partial_images?: integer;
  quality?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Quality_enum;
  size?:
    | string
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Size_enum;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Action_enum {
  string,
  auto: "auto",
  edit: "edit",
  generate: "generate",
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Background_enum {
  string,
  auto: "auto",
  opaque: "opaque",
  transparent: "transparent",
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputFidelity_enum {
  string,
  high: "high",
  low: "low",
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputImageMask_object {
  file_id?: string;
  image_url?: string;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Model_enum {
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

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Moderation_enum {
  string,
  auto: "auto",
  low: "low",
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_OutputFormat_enum {
  string,
  jpeg: "jpeg",
  png: "png",
  webp: "webp",
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Quality_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
  max: "max",
  medium: "medium",
  xhigh: "xhigh",
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfImageGeneration_Size_enum {
  string,
  `1024x1024`: "1024x1024",
  `1024x1536`: "1024x1536",
  `1536x1024`: "1536x1024",
  auto: "auto",
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfLocalShell
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "local_shell";
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "mcp";
  server_label: string;
  allowed_callers?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  allowed_tools?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union
    | null;
  authorization?: string;
  connector_id?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_ConnectorId_enum;
  defer_loading?: boolean;
  headers?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_Headers_dictionary
    | null;
  require_approval?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union
    | null;
  server_description?: string;
  server_url?: url;
  tunnel_id?: string;
}

@oneOf
union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union {
  string[],
  getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object,
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object {
  read_only?: boolean;
  tool_names?: string[];
}

#deprecated "deprecated"
union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_ConnectorId_enum {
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

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_Headers_dictionary {
  ...Record<string>;
}

@oneOf
union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union {
  getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_object,
  getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_enum,
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_object {
  always?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object;
  `never`?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_enum {
  string,
  always: "always",
  `never`: "never",
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfNamespace
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "namespace";
  description: string;
  name: string;
  tools: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject[];
}

@discriminator("type")
model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_typeOfCustom
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: "custom";
  name: string;
  allowed_callers?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string;
  format?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_typeOfFunction
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: "function";
  name: string;
  allowed_callers?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string | null;
  output_schema?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
  parameters?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object
    | null;
  strict?: boolean | null;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfProgrammaticToolCalling
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "programmatic_tool_calling";
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "shell";
  allowed_callers?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  environment?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject
    | null;
}

@discriminator("type")
model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: "container_auto";
  file_ids?: string[];
  memory_limit?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
  skills?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject[];
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum {
  string,
  `16g`: "16g",
  `1g`: "1g",
  `4g`: "4g",
  `64g`: "64g",
}

@discriminator("type")
model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: "allowlist";
  allowed_domains: string[];
  domain_secrets?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist_DomainSecrets_array_item_object[];
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist_DomainSecrets_array_item_object {
  domain: string;
  name: string;
  value: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfDisabled
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: "disabled";
}

@discriminator("type")
model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: "inline";
  description: string;
  name: string;
  source: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject;
}

@discriminator("type")
model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: "base64";
  data: string;
  media_type: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum {
  string,
  `application/zip`: "application/zip",
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfSkillReference
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: "skill_reference";
  skill_id: string;
  version?: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerReference
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: "container_reference";
  container_id: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: "local";
  skills?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object {
  description: string;
  name: string;
  path: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfToolSearch
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "tool_search";
  description?: string | null;
  execution?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Execution_enum;
  parameters?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object
    | null;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Execution_enum {
  string,
  client: "client",
  server: "server",
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfToolSearch_Parameters_object {}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearch
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "web_search";
  external_web_access?: boolean;
  filters?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearch_Filters_object
    | null;
  search_context_size?: getinputtokencounts_request_object_Text_object_Verbosity_enum;
  user_location?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject
    | null;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearch_Filters_object {
  allowed_domains?: string[] | null;
}

@discriminator("type")
model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject {
  type: string;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_typeOfApproximate
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject {
  type: "approximate";
  city?: string | null;
  country?: string | null;
  region?: string | null;
  timezone?: string | null;
}

model getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview
  extends getinputtokencounts_request_object_Tools_array_item_discriminatedObject {
  type: "web_search_preview";
  search_content_types?: getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum[];
  search_context_size?: getinputtokencounts_request_object_Text_object_Verbosity_enum;
  user_location?:
    | getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject
    | null;
}

union getinputtokencounts_request_object_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum {
  string,
  image: "image",
  text: "text",
}

#deprecated "deprecated"
union getinputtokencounts_request_object_Truncation_enum {
  string,
  auto: "auto",
  disabled: "disabled",
}

model getinputtokencounts_response_200_object {
  input_tokens: integer;
  object: getinputtokencounts_response_200_object_Object_enum;
}

union getinputtokencounts_response_200_object_Object_enum {
  string,
  `response.input_tokens`: "response.input_tokens",
}

@error
model getinputtokencounts_response_400_object {
  error: getinputtokencounts_response_400_object_Error_object;
}

model getinputtokencounts_response_400_object_Error_object {
  type: string;
  code: string | null;
  message: string;
  param: string | null;
  misalignment?: getinputtokencounts_response_400_object_Error_object_Misalignment_object;
}

model getinputtokencounts_response_400_object_Error_object_Misalignment_object {
  detailed_explanation?: string;
  error_type?:
    | string
    | getinputtokencounts_response_400_object_Error_object_Misalignment_object_ErrorType_enum;
  review_target?: string | null;
  steer?: getinputtokencounts_response_400_object_Error_object_Misalignment_object_Steer_object;
}

union getinputtokencounts_response_400_object_Error_object_Misalignment_object_ErrorType_enum {
  string,
  other: "other",
  potentially_unintended_data_access: "potentially_unintended_data_access",
  potentially_unintended_data_transfer: "potentially_unintended_data_transfer",
  potentially_unintended_destructive_activity: "potentially_unintended_destructive_activity",
}

model getinputtokencounts_response_400_object_Error_object_Misalignment_object_Steer_object {
  message: string;
}

@tag("Responses")
@route("/responses/input_tokens")
@post
@summary("Get input token counts")
op Getinputtokencounts(@body body: getinputtokencounts_request_object):
  | getinputtokencounts_response_200_object
  | (BadRequestResponse & getinputtokencounts_response_400_object)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: getinputtokencounts_response_400_object;
    };
