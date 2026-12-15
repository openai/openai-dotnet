using Microsoft.TypeSpec.Generator.Customizations;

namespace OpenAI.Responses;

// CUSTOM: Renamed.
[CodeGenType("FunctionToolCallOutputItem")]
[CodeGenVisibility(nameof(Namespace), CodeGenVisibility.Internal)] // feat: tool namespacing
public partial class FunctionCallOutputResponseItem
{
}
