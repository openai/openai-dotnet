using Microsoft.TypeSpec.Generator.Customizations;

namespace OpenAI.Responses;

// CUSTOM: Renamed.
[CodeGenType("FunctionToolCallItemResource")]
[CodeGenVisibility(nameof(Namespace), CodeGenVisibility.Internal)] // feat: tool namespacing
public partial class FunctionCallResponseItem
{
}