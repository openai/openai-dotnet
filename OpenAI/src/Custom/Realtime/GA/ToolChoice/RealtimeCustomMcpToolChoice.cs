using Microsoft.TypeSpec.Generator.Customizations;

namespace OpenAI.Realtime;

// CUSTOM: Renamed.
/// <summary>
/// A tool choice that forces the model to call a specific tool on an MCP server.
/// </summary>
[CodeGenType("ToolChoiceMCPGA")]
public partial class RealtimeCustomMcpToolChoice
{
    // CUSTOM: Renamed.
    /// <summary>
    /// The name of the tool to call on the MCP server identified by <see cref="ServerLabel"/>.
    /// </summary>
    [CodeGenMember("Name")]
    public string McpToolName { get; set; }
}