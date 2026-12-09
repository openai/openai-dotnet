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

model compactconversation_request_object {
  `model`:
    | string
    | compactconversation_request_object_Model_enum
    | compactconversation_request_object_Model_enum_1
    | string
    | null;
  input?: compactconversation_request_object_Input_union | null;
  instructions?: string | null;
  previous_response_id?: string | null;
  prompt_cache_key?: string | null;
  prompt_cache_options?: compactconversation_request_object_PromptCacheOptions_object | null;
  prompt_cache_retention?: compactconversation_request_object_PromptCacheRetention_enum | null;
  service_tier?: compactconversation_request_object_ServiceTier_enum | null;
}

union compactconversation_request_object_Model_enum {
  string,
  `chatgpt-4o-latest`: "chatgpt-4o-latest",
  `codex-mini-latest`: "codex-mini-latest",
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
  `gpt-5-mini`: "gpt-5-mini",
  `gpt-5-mini-2025-08-07`: "gpt-5-mini-2025-08-07",
  `gpt-5-nano`: "gpt-5-nano",
  `gpt-5-nano-2025-08-07`: "gpt-5-nano-2025-08-07",
  `gpt-5.1`: "gpt-5.1",
  `gpt-5.1-2025-11-13`: "gpt-5.1-2025-11-13",
  `gpt-5.1-chat-latest`: "gpt-5.1-chat-latest",
  `gpt-5.1-codex`: "gpt-5.1-codex",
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
  o1: "o1",
  `o1-2024-12-17`: "o1-2024-12-17",
  `o1-mini`: "o1-mini",
  `o1-mini-2024-09-12`: "o1-mini-2024-09-12",
  `o1-preview`: "o1-preview",
  `o1-preview-2024-09-12`: "o1-preview-2024-09-12",
  o3: "o3",
  `o3-2025-04-16`: "o3-2025-04-16",
  `o3-mini`: "o3-mini",
  `o3-mini-2025-01-31`: "o3-mini-2025-01-31",
  `o4-mini`: "o4-mini",
  `o4-mini-2025-04-16`: "o4-mini-2025-04-16",
}

union compactconversation_request_object_Model_enum_1 {
  string,
  `computer-use-preview`: "computer-use-preview",
  `computer-use-preview-2025-03-11`: "computer-use-preview-2025-03-11",
  `gpt-5-codex`: "gpt-5-codex",
  `gpt-5-pro`: "gpt-5-pro",
  `gpt-5-pro-2025-10-06`: "gpt-5-pro-2025-10-06",
  `gpt-5.1-codex-max`: "gpt-5.1-codex-max",
  `gpt-5.5-pro`: "gpt-5.5-pro",
  `gpt-5.5-pro-2026-04-23`: "gpt-5.5-pro-2026-04-23",
  `gpt-5.6-cyber`: "gpt-5.6-cyber",
  `gpt-daybreak-blue-latest`: "gpt-daybreak-blue-latest",
  `gpt-daybreak-red-latest`: "gpt-daybreak-red-latest",
  `gpt-rosalind-research`: "gpt-rosalind-research",
  `o1-pro`: "o1-pro",
  `o1-pro-2025-03-19`: "o1-pro-2025-03-19",
  `o3-deep-research`: "o3-deep-research",
  `o3-deep-research-2025-06-26`: "o3-deep-research-2025-06-26",
  `o3-pro`: "o3-pro",
  `o3-pro-2025-06-10`: "o3-pro-2025-06-10",
  `o4-mini-deep-research`: "o4-mini-deep-research",
  `o4-mini-deep-research-2025-06-26`: "o4-mini-deep-research-2025-06-26",
}

@oneOf
union compactconversation_request_object_Input_union {
  compactconversation_request_object_Input_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator {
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

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.additional_tools;
  role: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  tools: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject[];
  id?: string | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum {
  string,
  developer: "developer",
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator {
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

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.apply_patch;
  allowed_callers?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum {
  string,
  direct: "direct",
  programmatic: "programmatic",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.code_interpreter;
  container: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union;
  allowed_callers?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
}

@oneOf
union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union {
  string,
  compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject,
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_discriminator {
  string,
  `auto`: "auto",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_typeOfAuto
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCodeInterpreter_Container_union_discriminatedObject_discriminator.`auto`;
  file_ids?: string[];
  memory_limit?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfComputer
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.computer;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfComputerUsePreview
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.computer_use_preview;
  display_height: integer;
  display_width: integer;
  environment: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfComputerUsePreview_Environment_enum {
  string,
  browser: "browser",
  linux: "linux",
  mac: "mac",
  ubuntu: "ubuntu",
  windows: "windows",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.custom;
  name: string;
  allowed_callers?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string;
  format?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator {
  string,
  grammar: "grammar",
  text: "text",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator.grammar;
  definition: string;
  syntax: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfGrammar_Syntax_enum {
  string,
  lark: "lark",
  regex: "regex",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_typeOfText
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject_discriminator.text;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.file_search;
  vector_store_ids: string[];
  filters?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary
    | null;
  max_num_results?: integer;
  ranking_options?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary {
  ...Record<unknown>;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object {
  hybrid_search?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_HybridSearch_object;
  ranker?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_Ranker_enum;
  score_threshold?: numeric;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_HybridSearch_object {
  embedding_weight: numeric;
  text_weight: numeric;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch_RankingOptions_object_Ranker_enum {
  string,
  auto: "auto",
  `default-2024-11-15`: "default-2024-11-15",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFunction
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.function;
  name: string;
  parameters:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
  strict: boolean | null;
  allowed_callers?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string | null;
  output_schema?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary {
  ...Record<unknown>;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.image_generation;
  action?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum;
  background?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum;
  input_fidelity?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputFidelity_enum
    | null;
  input_image_mask?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputImageMask_object;
  `model`?:
    | string
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_Model_enum;
  moderation?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_Moderation_enum;
  output_compression?: integer;
  output_format?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum;
  partial_images?: integer;
  quality?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum;
  size?:
    | string
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_Size_enum;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputFidelity_enum {
  string,
  high: "high",
  low: "low",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_InputImageMask_object {
  file_id?: string;
  image_url?: string;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_Model_enum {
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

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_Moderation_enum {
  string,
  auto: "auto",
  low: "low",
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfImageGeneration_Size_enum {
  string,
  `1024x1024`: "1024x1024",
  `1024x1536`: "1024x1536",
  `1536x1024`: "1536x1024",
  auto: "auto",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfLocalShell
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.local_shell;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.mcp;
  server_label: string;
  allowed_callers?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  allowed_tools?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union
    | null;
  authorization?: string;
  connector_id?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_ConnectorId_enum;
  defer_loading?: boolean;
  headers?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_typeOfExec_Env_dictionary
    | null;
  require_approval?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union
    | null;
  server_description?: string;
  server_url?: url;
  tunnel_id?: string;
}

@oneOf
union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union {
  string[],
  compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object,
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object {
  read_only?: boolean;
  tool_names?: string[];
}

#deprecated "deprecated"
union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_ConnectorId_enum {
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
union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union {
  compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_object,
  compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_enum,
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_object {
  always?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object;
  `never`?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_AllowedTools_union_object;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfMcp_RequireApproval_union_enum {
  string,
  always: "always",
  `never`: "never",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.`namespace`;
  description: string;
  name: string;
  tools: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject[];
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator {
  string,
  custom: "custom",
  function: "function",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_typeOfCustom
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator.custom;
  name: string;
  allowed_callers?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string;
  format?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfCustom_Format_discriminatedObject;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_typeOfFunction
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfNamespace_Tools_array_item_discriminatedObject_discriminator.function;
  name: string;
  allowed_callers?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  async?: boolean;
  defer_loading?: boolean;
  description?: string | null;
  output_schema?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFunction_Parameters_dictionary
    | null;
  parameters?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Arguments_object
    | null;
  strict?: boolean | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfProgrammaticToolCalling
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.programmatic_tool_calling;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.shell;
  allowed_callers?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfApplyPatch_AllowedCallers_array_item_enum[]
    | null;
  environment?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject
    | null;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator {
  string,
  container_auto: "container_auto",
  container_reference: "container_reference",
  local: "local",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator.container_auto;
  file_ids?: string[];
  memory_limit?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum
    | null;
  network_policy?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject;
  skills?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject[];
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_MemoryLimit_enum {
  string,
  `16g`: "16g",
  `1g`: "1g",
  `4g`: "4g",
  `64g`: "64g",
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator {
  string,
  allowlist: "allowlist",
  disabled: "disabled",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator.allowlist;
  allowed_domains: string[];
  domain_secrets?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist_DomainSecrets_array_item_object[];
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfAllowlist_DomainSecrets_array_item_object {
  domain: string;
  name: string;
  value: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_typeOfDisabled
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_NetworkPolicy_discriminatedObject_discriminator.disabled;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator {
  string,
  inline: "inline",
  skill_reference: "skill_reference",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator.inline;
  description: string;
  name: string;
  source: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_discriminator {
  string,
  base64: "base64",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_discriminator.base64;
  data: string;
  media_type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfInline_Source_discriminatedObject_typeOfBase64_MediaType_enum {
  string,
  `application/zip`: "application/zip",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_typeOfSkillReference
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerAuto_Skills_array_item_discriminatedObject_discriminator.skill_reference;
  skill_id: string;
  version?: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfContainerReference
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator.container_reference;
  container_id: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_typeOfLocal
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfShell_Environment_discriminatedObject_discriminator.local;
  skills?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfToolSearch
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.tool_search;
  description?: string | null;
  execution?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  parameters?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Arguments_object
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.web_search;
  external_web_access?: boolean;
  filters?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_Filters_object
    | null;
  search_context_size?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_SearchContextSize_enum;
  user_location?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_Filters_object {
  allowed_domains?: string[] | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_SearchContextSize_enum {
  string,
  high: "high",
  low: "low",
  medium: "medium",
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_discriminator {
  string,
  approximate: "approximate",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_typeOfApproximate
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject_discriminator.approximate;
  city?: string | null;
  country?: string | null;
  region?: string | null;
  timezone?: string | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearchPreview
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_discriminator.web_search_preview;
  search_content_types?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum[];
  search_context_size?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_SearchContextSize_enum;
  user_location?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearch_UserLocation_discriminatedObject
    | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfWebSearchPreview_SearchContentTypes_array_item_enum {
  string,
  image: "image",
  text: "text",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.apply_patch_call;
  call_id: string;
  operation: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator {
  string,
  create_file: "create_file",
  delete_file: "delete_file",
  update_file: "update_file",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfCreateFile
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator.create_file;
  diff: string;
  path: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfDeleteFile
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator.delete_file;
  path: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_typeOfUpdateFile
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject_discriminator.update_file;
  diff: string;
  path: string;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum {
  string,
  completed: "completed",
  in_progress: "in_progress",
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator {
  string,
  direct: "direct",
  program: "program",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfDirect
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator.direct;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_typeOfProgram
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject_discriminator.program;
  caller_id: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCallOutput
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.apply_patch_call_output;
  call_id: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  output?: string | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.code_interpreter_call;
  code: string | null;
  container_id: string;
  id: string;
  outputs:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject[]
    | null;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator {
  string,
  image: "image",
  logs: "logs",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfImage
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator.image;
  url: url;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_typeOfLogs
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject_discriminator.logs;
  logs: string;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  interpreting: "interpreting",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCompaction
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.compaction;
  encrypted_content: string;
  id?: string | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCompactionTrigger
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.compaction_trigger;
  id?: string | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.computer_call;
  call_id: string;
  id: string;
  pending_safety_checks: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  action?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject;
  actions?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject[];
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object {
  id: string;
  code?: string | null;
  message?: string | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum {
  string,
  completed: "completed",
  in_progress: "in_progress",
  incomplete: "incomplete",
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator {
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

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.click;
  button: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfClick_Button_enum {
  string,
  back: "back",
  forward: "forward",
  left: "left",
  right: "right",
  wheel: "wheel",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDoubleClick
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.double_click;
  keys: string[] | null;
  x: integer;
  y: integer;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.drag;
  path: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object[];
  keys?: string[] | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfDrag_Path_array_item_object {
  x: integer;
  y: integer;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfKeypress
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.keypress;
  keys: string[];
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfMove
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.move;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScreenshot
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.screenshot;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfScroll
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.scroll;
  scroll_x: integer;
  scroll_y: integer;
  x: integer;
  y: integer;
  keys?: string[] | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfType
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.type;
  text: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_typeOfWait
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject_discriminator.wait;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.computer_call_output;
  call_id: string;
  output: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject;
  acknowledged_safety_checks?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[]
    | null;
  id?: string | null;
  status?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_discriminator {
  string,
  computer_screenshot: "computer_screenshot",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_typeOfComputerScreenshot
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject_discriminator.computer_screenshot;
  file_id?: string;
  image_url?: url;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.configuration_update;
  id?: string | null;
  reasoning?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object;
  text?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object {
  effort?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object_Effort_enum
    | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Reasoning_object_Effort_enum {
  string,
  high: "high",
  low: "low",
  max: "max",
  medium: "medium",
  minimal: "minimal",
  none: "none",
  xhigh: "xhigh",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object {
  format: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator {
  string,
  json_schema: "json_schema",
  text: "text",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfJsonSchema
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator.json_schema;
  name: string;
  schema: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject_typeOfFileSearch_Filters_dictionary;
  description?: string;
  strict?: boolean | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_typeOfText
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfConfigurationUpdate_Text_object_Format_discriminatedObject_discriminator.text;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.custom_tool_call;
  call_id: string;
  input: string;
  name: string;
  async?: boolean;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.custom_tool_call_output;
  call_id: string;
  output: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
}

@oneOf
union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union {
  compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_discriminator {
  string,
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_typeOfInputFile
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_file;
  detail?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_typeOfInputImage
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_image;
  detail: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_typeOfInputText
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.file_search_call;
  id: string;
  queries: string[];
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  results?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object[]
    | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
  searching: "searching",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object {
  attributes?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary
    | null;
  file_id?: string;
  filename?: string;
  score?: float32;
  text?: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary {
  ...Record<compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary_value_union>;
}

@oneOf
union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object_Attributes_dictionary_value_union {
  boolean,
  numeric,
  string,
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.function_call;
  arguments: string;
  call_id: string;
  name: string;
  async?: boolean;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
  status?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.function_call_output;
  output: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union;
  call_id?: string | null;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  name?: string | null;
  `namespace`?: string | null;
  status?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

@oneOf
union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union {
  compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject[],
  string,
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator {
  string,
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputFile
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_file;
  detail?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string | null;
  file_id?: string | null;
  file_url?: url | null;
  filename?: string | null;
  prompt_cache_breakpoint?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputImage
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_image;
  detail?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum
    | null;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_typeOfInputText
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFunctionCallOutput_Output_union_array_item_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.image_generation_call;
  id: string;
  result: string | null;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum;
  action?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum
    | null;
  background?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum
    | null;
  error?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object;
  output_format?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum
    | null;
  quality?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum
    | null;
  revised_prompt?: string | null;
  size?:
    | string
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum
    | null;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum {
  string,
  completed: "completed",
  failed: "failed",
  generating: "generating",
  in_progress: "in_progress",
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum {
  string,
  auto: "auto",
  edit: "edit",
  generate: "generate",
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum {
  string,
  auto: "auto",
  opaque: "opaque",
  transparent: "transparent",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object {
  type: string;
  code: string | null;
  message: string;
  param: string | null;
  moderation_details?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object {
  categories: string[];
  moderation_stage: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object_ModerationStage_enum;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object_ModerationDetails_object_ModerationStage_enum {
  string,
  input: "input",
  output: "output",
  `unknown`: "unknown",
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum {
  string,
  jpeg: "jpeg",
  png: "png",
  webp: "webp",
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
  max: "max",
  medium: "medium",
  xhigh: "xhigh",
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum {
  string,
  `1024x1024`: "1024x1024",
  `1024x1536`: "1024x1536",
  `1536x1024`: "1536x1024",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfItemReference
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.item_reference;
  id: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.local_shell_call;
  action: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject;
  call_id: string;
  id: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_discriminator {
  string,
  exec: "exec",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_typeOfExec
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_discriminator.exec;
  command: string[];
  env: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_typeOfExec_Env_dictionary;
  timeout_ms?: integer | null;
  user?: string | null;
  working_directory?: string | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject_typeOfExec_Env_dictionary {
  ...Record<string>;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCallOutput
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.local_shell_call_output;
  id: string;
  output: string;
  status?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpApprovalRequest
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.mcp_approval_request;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpApprovalResponse
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.mcp_approval_response;
  approval_request_id: string;
  approve: boolean;
  id?: string | null;
  reason?: string | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.mcp_call;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
  approval_request_id?: string | null;
  error?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject
    | null;
  output?: string | null;
  status?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Status_enum;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator {
  string,
  http_error: "http_error",
  mcp_protocol_error: "mcp_protocol_error",
  mcp_tool_execution_error: "mcp_tool_execution_error",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfHttpError
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator.http_error;
  code: integer;
  message: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpProtocolError
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator.mcp_protocol_error;
  code: integer;
  message: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_typeOfMcpToolExecutionError
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject_discriminator.mcp_tool_execution_error;
  content: unknown;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Status_enum {
  string,
  calling: "calling",
  completed: "completed",
  failed: "failed",
  in_progress: "in_progress",
  incomplete: "incomplete",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.mcp_list_tools;
  id: string;
  server_label: string;
  tools: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object[];
  error?: string | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object {
  input_schema: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object;
  name: string;
  annotations?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object
    | null;
  description?: string | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object_InputSchema_object {}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.message;
  content: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject[];
  role: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Role_enum;
  id?: string;
  phase?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Phase_enum
    | null;
  status?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator {
  string,
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
  output_text: "output_text",
  refusal: "refusal",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_file;
  detail?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_Detail_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object {
  mode: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum;
  ttl?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Mode_enum {
  string,
  explicit: "explicit",
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object_Ttl_enum {
  string,
  `12h`: "12h",
  `30m`: "30m",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_image;
  detail: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum {
  string,
  auto: "auto",
  high: "high",
  low: "low",
  original: "original",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputText
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.output_text;
  annotations: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject[];
  logprobs: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object[];
  text: string;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator {
  string,
  container_file_citation: "container_file_citation",
  file_citation: "file_citation",
  file_path: "file_path",
  url_citation: "url_citation",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfContainerFileCitation
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.container_file_citation;
  container_id: string;
  end_index: integer;
  file_id: string;
  filename: string;
  start_index: integer;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFileCitation
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.file_citation;
  file_id: string;
  filename: string;
  index: integer;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfFilePath
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.file_path;
  file_id: string;
  index: integer;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_typeOfUrlCitation
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject_discriminator.url_citation;
  end_index: integer;
  start_index: integer;
  title: string;
  url: url;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object {
  bytes: integer[];
  logprob: numeric;
  token: string;
  top_logprobs: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object_TopLogprobs_array_item_object[];
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object_TopLogprobs_array_item_object {
  bytes: integer[];
  logprob: numeric;
  token: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfRefusal
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.refusal;
  refusal: string;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Role_enum {
  string,
  assistant: "assistant",
  developer: "developer",
  system: "system",
  user: "user",
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Phase_enum {
  string,
  commentary: "commentary",
  final_answer: "final_answer",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfProgram
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.program;
  call_id: string;
  code: string;
  fingerprint: string;
  id: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfProgramOutput
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.program_output;
  call_id: string;
  id: string;
  result: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfProgramOutput_Status_enum;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfProgramOutput_Status_enum {
  string,
  completed: "completed",
  incomplete: "incomplete",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.reasoning;
  id: string;
  summary: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject[];
  content?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject[];
  encrypted_content?: string | null;
  status?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_discriminator {
  string,
  summary_text: "summary_text",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_typeOfSummaryText
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject_discriminator.summary_text;
  text: string;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_discriminator {
  string,
  reasoning_text: "reasoning_text",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_typeOfReasoningText
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject_discriminator.reasoning_text;
  text: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.shell_call;
  action: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Action_object;
  call_id: string;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  environment?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject
    | null;
  id?: string | null;
  status?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Action_object {
  commands: string[];
  max_output_length?: integer | null;
  timeout_ms?: integer | null;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator {
  string,
  container_reference: "container_reference",
  local: "local",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfContainerReference
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.container_reference;
  container_id: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.local;
  skills?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object[];
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal_Skills_array_item_object {
  description: string;
  name: string;
  path: string;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.shell_call_output;
  call_id: string;
  output: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object[];
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string | null;
  max_output_length?: integer | null;
  status?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object {
  outcome: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject;
  stderr: string;
  stdout: string;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator {
  string,
  exit: "exit",
  timeout: "timeout",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfExit
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator.exit;
  exit_code: integer;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_typeOfTimeout
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject_discriminator.timeout;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.tool_search_call;
  arguments: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Arguments_object;
  call_id?: string | null;
  execution?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id?: string | null;
  status?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Arguments_object {}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum {
  string,
  client: "client",
  server: "server",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchOutput
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.tool_search_output;
  tools: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject[];
  call_id?: string | null;
  execution?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id?: string | null;
  status?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_discriminator.web_search_call;
  id: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  action?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject;
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator {
  string,
  find_in_page: "find_in_page",
  open_page: "open_page",
  search: "search",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfFindInPage
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator.find_in_page;
  pattern: string;
  url?: url | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfOpenPage
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator.open_page;
  url?: url | null;
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_discriminator.search;
  queries?: string[];
  #deprecated "deprecated"
  query?: string;
  sources?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject[];
}

@discriminator("type")
model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_discriminator;
}

union compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_discriminator {
  string,
  url: "url",
}

model compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_typeOfUrl
  extends compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject {
  type: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject_typeOfSearch_Sources_array_item_discriminatedObject_discriminator.url;
  url: url;
}

model compactconversation_request_object_PromptCacheOptions_object {
  mode?: compactconversation_request_object_PromptCacheOptions_object_Mode_enum;
  ttl?: compactconversation_request_object_PromptCacheOptions_object_Ttl_enum;
}

union compactconversation_request_object_PromptCacheOptions_object_Mode_enum {
  string,
  explicit: "explicit",
  implicit: "implicit",
}

union compactconversation_request_object_PromptCacheOptions_object_Ttl_enum {
  string,
  `30m`: "30m",
}

#deprecated "deprecated"
union compactconversation_request_object_PromptCacheRetention_enum {
  string,
  `24h`: "24h",
  in_memory: "in_memory",
}

union compactconversation_request_object_ServiceTier_enum {
  string,
  auto: "auto",
  default: "default",
  fast: "fast",
  flex: "flex",
  priority: "priority",
}

model compactconversation_response_200_object {
  @encode(DateTimeKnownEncoding.unixTimestamp, integer) created_at: utcDateTime;
  id: string;
  object: compactconversation_response_200_object_Object_enum;
  output: compactconversation_response_200_object_Output_array_item_discriminatedObject[];
  usage: compactconversation_response_200_object_Usage_object;
}

union compactconversation_response_200_object_Object_enum {
  string,
  `response.compaction`: "response.compaction",
}

@discriminator("type")
model compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator;
}

union compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator {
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

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.additional_tools;
  id: string;
  role: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  tools: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject[];
}

union compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum {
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

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.apply_patch_call;
  call_id: string;
  id: string;
  operation: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Operation_discriminatedObject;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Status_enum;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfApplyPatchCallOutput
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.apply_patch_call_output;
  call_id: string;
  id: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCallOutput_Status_enum;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
  output?: string | null;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfCodeInterpreterCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.code_interpreter_call;
  code: string | null;
  container_id: string;
  id: string;
  outputs:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Outputs_array_item_discriminatedObject[]
    | null;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCodeInterpreterCall_Status_enum;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfCompaction
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.compaction;
  encrypted_content: string;
  id: string;
  created_by?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.computer_call;
  call_id: string;
  id: string;
  pending_safety_checks: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  action?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject;
  actions?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Action_discriminatedObject[];
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfComputerCallOutput
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.computer_call_output;
  call_id: string;
  id: string;
  output: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCallOutput_Output_discriminatedObject;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfProgramOutput_Status_enum;
  acknowledged_safety_checks?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_PendingSafetyChecks_array_item_object[];
  created_by?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.custom_tool_call;
  call_id: string;
  input: string;
  name: string;
  async?: boolean;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfCustomToolCallOutput
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.custom_tool_call_output;
  call_id: string;
  output: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfFileSearchCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.file_search_call;
  id: string;
  queries: string[];
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  results?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Results_array_item_object[]
    | null;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfFunctionCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.function_call;
  arguments: string;
  call_id: string;
  name: string;
  async?: boolean;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  `namespace`?: string;
  status?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfFunctionCallOutput
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.function_call_output;
  output: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfCustomToolCallOutput_Output_union;
  call_id?: string;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  id?: string;
  name?: string;
  `namespace`?: string;
  status?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfImageGenerationCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.image_generation_call;
  id: string;
  result: string | null;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Status_enum;
  action?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Action_enum
    | null;
  background?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Background_enum
    | null;
  error?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Error_object;
  output_format?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_OutputFormat_enum
    | null;
  quality?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Quality_enum
    | null;
  revised_prompt?: string | null;
  size?:
    | string
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfImageGenerationCall_Size_enum
    | null;
}

#deprecated "deprecated"
model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.local_shell_call;
  action: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfLocalShellCall_Action_discriminatedObject;
  call_id: string;
  id: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

#deprecated "deprecated"
model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfLocalShellCallOutput
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.local_shell_call_output;
  id: string;
  output: string;
  status?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum
    | null;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMcpApprovalRequest
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_approval_request;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMcpApprovalResponse
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_approval_response;
  approval_request_id: string;
  approve: boolean;
  id: string;
  reason?: string | null;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMcpCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_call;
  arguments: string;
  id: string;
  name: string;
  server_label: string;
  approval_request_id?: string | null;
  error?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Error_discriminatedObject
    | null;
  output?: string | null;
  status?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpCall_Status_enum;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMcpListTools
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.mcp_list_tools;
  id: string;
  server_label: string;
  tools: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMcpListTools_Tools_array_item_object[];
  error?: string | null;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.message;
  content: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject[];
  id: string;
  role: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfAdditionalTools_Role_enum;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  phase?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Phase_enum
    | null;
}

@discriminator("type")
model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator;
}

union compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator {
  string,
  computer_screenshot: "computer_screenshot",
  input_file: "input_file",
  input_image: "input_image",
  input_text: "input_text",
  output_text: "output_text",
  reasoning_text: "reasoning_text",
  refusal: "refusal",
  summary_text: "summary_text",
  text: "text",
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfComputerScreenshot
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.computer_screenshot;
  detail: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id: string | null;
  image_url: url | null;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_file;
  detail?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_Detail_enum;
  file_data?: string;
  file_id?: string | null;
  file_url?: url;
  filename?: string;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_image;
  detail: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputImage_Detail_enum;
  file_id?: string | null;
  image_url?: url | null;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputText
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.input_text;
  text: string;
  prompt_cache_breakpoint?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfInputFile_PromptCacheBreakpoint_object;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.output_text;
  annotations: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Annotations_array_item_discriminatedObject[];
  logprobs: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfOutputText_Logprobs_array_item_object[];
  text: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfReasoningText
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.reasoning_text;
  text: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfRefusal
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.refusal;
  refusal: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfSummaryText
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.summary_text;
  text: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_typeOfText
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfMessage_Content_array_item_discriminatedObject_discriminator.text;
  text: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfProgram
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.program;
  call_id: string;
  code: string;
  fingerprint: string;
  id: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfProgramOutput
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.program_output;
  call_id: string;
  id: string;
  result: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfProgramOutput_Status_enum;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfReasoning
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.reasoning;
  id: string;
  summary: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Summary_array_item_discriminatedObject[];
  content?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfReasoning_Content_array_item_discriminatedObject[];
  encrypted_content?: string | null;
  status?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.shell_call;
  action: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Action_object;
  call_id: string;
  environment:
    | compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject
    | null;
  id: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Action_object {
  commands: string[];
  max_output_length: integer | null;
  timeout_ms: integer | null;
}

@discriminator("type")
model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator;
}

union compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator {
  string,
  container_reference: "container_reference",
  local: "local",
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfContainerReference
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.container_reference;
  container_id: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_typeOfLocal
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCall_Environment_discriminatedObject_discriminator.local;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.shell_call_output;
  call_id: string;
  id: string;
  max_output_length: integer | null;
  output: compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object[];
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  caller?:
    | compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfApplyPatchCall_Caller_discriminatedObject
    | null;
  created_by?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object {
  outcome: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfShellCallOutput_Output_array_item_object_Outcome_discriminatedObject;
  stderr: string;
  stdout: string;
  created_by?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.tool_search_call;
  arguments: unknown;
  call_id: string | null;
  execution: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  created_by?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfToolSearchOutput
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.tool_search_output;
  call_id: string | null;
  execution: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfToolSearchCall_Execution_enum;
  id: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfComputerCall_Status_enum;
  tools: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfAdditionalTools_Tools_array_item_discriminatedObject[];
  created_by?: string;
}

model compactconversation_response_200_object_Output_array_item_discriminatedObject_typeOfWebSearchCall
  extends compactconversation_response_200_object_Output_array_item_discriminatedObject {
  type: compactconversation_response_200_object_Output_array_item_discriminatedObject_discriminator.web_search_call;
  id: string;
  status: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfFileSearchCall_Status_enum;
  action?: compactconversation_request_object_Input_union_array_item_discriminatedObject_typeOfWebSearchCall_Action_discriminatedObject;
}

model compactconversation_response_200_object_Usage_object {
  input_tokens: integer;
  input_tokens_details: compactconversation_response_200_object_Usage_object_InputTokensDetails_object;
  output_tokens: integer;
  output_tokens_details: compactconversation_response_200_object_Usage_object_OutputTokensDetails_object;
  total_tokens: integer;
}

model compactconversation_response_200_object_Usage_object_InputTokensDetails_object {
  cache_write_tokens: integer;
  cached_tokens: integer;
}

model compactconversation_response_200_object_Usage_object_OutputTokensDetails_object {
  reasoning_tokens: integer;
}

@error
model compactconversation_response_400_object {
  error: compactconversation_response_400_object_Error_object;
}

model compactconversation_response_400_object_Error_object {
  type: string;
  code: string | null;
  message: string;
  param: string | null;
  misalignment?: compactconversation_response_400_object_Error_object_Misalignment_object;
}

model compactconversation_response_400_object_Error_object_Misalignment_object {
  detailed_explanation?: string;
  error_type?:
    | string
    | compactconversation_response_400_object_Error_object_Misalignment_object_ErrorType_enum;
  review_target?: string | null;
  steer?: compactconversation_response_400_object_Error_object_Misalignment_object_Steer_object;
}

union compactconversation_response_400_object_Error_object_Misalignment_object_ErrorType_enum {
  string,
  other: "other",
  potentially_unintended_data_access: "potentially_unintended_data_access",
  potentially_unintended_data_transfer: "potentially_unintended_data_transfer",
  potentially_unintended_destructive_activity: "potentially_unintended_destructive_activity",
}

model compactconversation_response_400_object_Error_object_Misalignment_object_Steer_object {
  message: string;
}

@tag("Responses")
@route("/responses/compact")
@post
@summary("Compact conversation")
op Compactconversation(@body body: compactconversation_request_object):
  | compactconversation_response_200_object
  | (BadRequestResponse & compactconversation_response_400_object)
  | {
      @statusCode statusCode: 429;
      @header("Retry-After") RetryAfter?: integer;
      @body body: compactconversation_response_400_object;
    }
  | {
      @statusCode statusCode: 503;
      @header("Retry-After") RetryAfter?: integer;
      @body body: compactconversation_response_400_object;
    };
