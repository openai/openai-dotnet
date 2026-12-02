using Microsoft.TypeSpec.Generator.Customizations;
using System;

namespace OpenAI.Responses;

// CUSTOM: Renamed.
[CodeGenType("FunctionToolCallItemResource")]
public partial class FunctionCallResponseItem
{
    public FunctionCallResponseItem(string callId, string functionName, BinaryData functionArguments)
        : this(callId, functionName, functionArguments, @async: false)
    {
    }
}