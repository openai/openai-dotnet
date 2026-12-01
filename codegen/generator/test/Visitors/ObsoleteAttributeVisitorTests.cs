using System;
using System.Linq;
using Microsoft.TypeSpec.Generator.ClientModel;
using Microsoft.TypeSpec.Generator.ClientModel.Providers;
using Microsoft.TypeSpec.Generator.Providers;
using Microsoft.TypeSpec.Generator.Snippets;
using Microsoft.TypeSpec.Generator.Statements;
using NUnit.Framework;
using OpenAILibraryPlugin.Tests.Common;
using OpenAILibraryPlugin.Tests.TestHelpers;
using OpenAILibraryPlugin.Visitors;

namespace OpenAILibraryPlugin.Tests.Visitors;

[Category("Visitor")]
public class ObsoleteAttributeVisitorTests
{
    [TestCase("Use the replacement operation.", false)]
    [TestCase("Use the replacement operation.", true)]
    [TestCase("", false)]
    public void VisitMethod_EmitsExactlyOneObsoleteAttribute(string message, bool removeGeneratorAttribute)
    {
        var methods = CreateClientMethods("SampleClient", "Samples", "GetSample", message);
        var visitor = new TestObsoleteAttributeVisitor();
        var expected = new AttributeStatement(typeof(ObsoleteAttribute), Snippet.Literal(message)).ToDisplayString();

        foreach (var method in methods)
        {
            if (removeGeneratorAttribute)
            {
                method.Signature.Update(attributes: [.. method.Signature.Attributes.Where(attribute => !IsObsolete(attribute))]);
            }

            visitor.Apply(method);

            Assert.That(method.Signature.Attributes.Where(IsObsolete).Select(attribute => attribute.ToDisplayString()),
                Is.EqualTo(new[] { expected }), method.Signature.Name);
        }
    }

    [Test]
    public void VisitMethod_DoesNotDeprecateImageVariationsByName()
    {
        var methods = CreateClientMethods("ImageClient", "OpenAI.Images", "GenerateImageVariations");
        var visitor = new TestObsoleteAttributeVisitor();

        foreach (var method in methods)
        {
            visitor.Apply(method);

            Assert.That(method.Signature.Attributes.Where(IsObsolete), Is.Empty, method.Signature.Name);
        }
    }

    private static bool IsObsolete(AttributeStatement attribute) => attribute.Type.Equals(typeof(ObsoleteAttribute));

    private static ScmMethodProvider[] CreateClientMethods(string clientName, string clientNamespace, string methodName, string? message = null)
    {
        var operation = InputFactory.Operation(methodName, deprecated: message);
        var client = InputFactory.Client(clientName, clientNamespace, methods: [InputFactory.BasicServiceMethod(methodName, operation)]);
        MockHelpers.LoadMockGenerator(clients: () => [client], configurationJson: "{ \"package-name\": \"TestLibrary\" }");

        var typeFactory = (ScmTypeFactory)ScmCodeModelGenerator.Instance.TypeFactory;
        var methods = typeFactory.CreateClient(client)!.Methods.OfType<ScmMethodProvider>().ToArray();
        Assert.That(methods.Select(method => method.Signature.Name), Does.Contain(methodName).And.Contain(methodName + "Async"));
        return methods;
    }

    private sealed class TestObsoleteAttributeVisitor : ObsoleteAttributeVisitor
    {
        public MethodProvider? Apply(MethodProvider method) => base.VisitMethod(method);
    }
}
