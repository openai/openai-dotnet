using System;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Linq;
using Microsoft.TypeSpec.Generator.ClientModel;
using Microsoft.TypeSpec.Generator.ClientModel.Providers;
using Microsoft.TypeSpec.Generator.Providers;

namespace OpenAILibraryPlugin.Visitors;

/// <summary>
/// Requires explicit arguments and standardizes the requestOptions parameter name on generated
/// protocol operations in opted-in namespaces.
/// </summary>
public class ProtocolMethodVisitor : ScmLibraryVisitor
{
    private static readonly HashSet<string> _protocolMethodNamespaces = new(StringComparer.OrdinalIgnoreCase)
    {
        "OpenAI.Responses",
    };

    protected override ScmMethodProvider? VisitMethod(ScmMethodProvider method)
    {
        if (method.Kind != ScmMethodKind.Protocol
            || method.IsPartialMethod
            || !_protocolMethodNamespaces.Contains(method.EnclosingType.Type.Namespace))
        {
            return method;
        }

        IReadOnlyList<ParameterProvider> parameters = method.Signature.Parameters;
        ParameterProvider? requestOptions = parameters.FirstOrDefault(parameter => parameter.Type.Equals(typeof(RequestOptions)));
        if (requestOptions is null)
        {
            return method;
        }

        foreach (ParameterProvider parameter in parameters)
        {
            parameter.DefaultValue = null;
        }

        requestOptions.Update(name: "requestOptions");
        return method;
    }
}
