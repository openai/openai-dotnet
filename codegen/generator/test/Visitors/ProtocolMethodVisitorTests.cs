using System.ClientModel.Primitives;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.TypeSpec.Generator.ClientModel.Providers;
using Microsoft.TypeSpec.Generator.Primitives;
using Microsoft.TypeSpec.Generator.Providers;
using Microsoft.TypeSpec.Generator.Snippets;
using Microsoft.TypeSpec.Generator.Statements;
using NUnit.Framework;
using OpenAILibraryPlugin.Tests.TestHelpers;
using OpenAILibraryPlugin.Visitors;

namespace OpenAILibraryPlugin.Tests.Visitors;

[Category("Visitor")]
public class ProtocolMethodVisitorTests
{
    [SetUp]
    public void Setup() =>
        MockHelpers.LoadMockGenerator(configurationJson: "{ \"package-name\": \"TestLibrary\" }");

    [TestCase(false, "options")]
    [TestCase(true, "options")]
    [TestCase(false, "requestOptions")]
    public void VisitMethod_RequiresEveryArgumentAndRenamesRequestOptions(bool isAsync, string originalOptionsName)
    {
        var client = new TestClientProvider("OpenAI.Responses");
        var responseId = new ParameterProvider("responseId", $"The response ID.", typeof(string),
            validation: ParameterValidationType.AssertNotNullOrEmpty);
        var limit = new ParameterProvider("limit", $"The page size.", typeof(int?), defaultValue: Snippet.Literal(10));
        var requestOptions = new ParameterProvider(originalOptionsName, $"The request options.",
            new CSharpType(typeof(RequestOptions)).WithNullable(true), defaultValue: Snippet.Null);
        var method = new ScmMethodProvider(
            new MethodSignature(isAsync ? "SendAsync" : "Send", $"Sends a request.",
                MethodSignatureModifiers.Public | (isAsync ? MethodSignatureModifiers.Async : MethodSignatureModifiers.None),
                isAsync ? typeof(Task<RequestOptions>) : typeof(RequestOptions), $"The options used.",
                [responseId, limit, requestOptions]),
            Snippet.Return(requestOptions.AsVariable()), client, ScmMethodKind.Protocol);
        client.Update(methods: [method]);

        new TestProtocolMethodVisitor().Apply(method);

        Assert.That(method.Signature.Parameters.Select(parameter => parameter.Name),
            Is.EqualTo(new[] { "responseId", "limit", "requestOptions" }));
        Assert.That(method.Signature.Parameters.All(parameter => parameter.DefaultValue is null), Is.True);
        Assert.That(responseId.Validation, Is.EqualTo(ParameterValidationType.AssertNotNullOrEmpty));
        Assert.That(limit.Type.IsNullable, Is.True);
        Assert.That(requestOptions.Type.IsNullable, Is.True);

        string source = new TypeProviderWriter(client).Write().Content;
        Assert.That(source, Does.Contain("return requestOptions;"));
        Assert.That(source, Does.Contain("<param name=\"requestOptions\">"));
        Assert.That(source, Does.Not.Contain("<param name=\"options\">"));
    }

    [TestCase("OpenAI.Chat", ScmMethodKind.Protocol, false)]
    [TestCase("OpenAI.Responses", ScmMethodKind.CreateRequest, false)]
    [TestCase("OpenAI.Responses", ScmMethodKind.Convenience, false)]
    [TestCase("OpenAI.Responses", ScmMethodKind.Protocol, true)]
    public void VisitMethod_PreservesMethodsOutsideScope(string clientNamespace, ScmMethodKind kind, bool isPartial)
    {
        var requestOptions = new ParameterProvider("options", $"The request options.", typeof(RequestOptions),
            defaultValue: Snippet.Null);
        var method = new ScmMethodProvider(
            new MethodSignature("Send", $"Sends a request.",
                MethodSignatureModifiers.Public | (isPartial ? MethodSignatureModifiers.Partial : MethodSignatureModifiers.None),
                null, $"", [requestOptions]),
            MethodBodyStatement.Empty, new TestClientProvider(clientNamespace), kind);

        new TestProtocolMethodVisitor().Apply(method);

        Assert.That(requestOptions.Name, Is.EqualTo("options"));
        Assert.That(requestOptions.DefaultValue, Is.SameAs(Snippet.Null));
    }

    private sealed class TestProtocolMethodVisitor : ProtocolMethodVisitor
    {
        public void Apply(ScmMethodProvider method) => VisitMethod(method);
    }

    private sealed class TestClientProvider(string clientNamespace) : TypeProvider
    {
        protected override string BuildName() => "TestClient";
        protected override string BuildNamespace() => clientNamespace;
        protected override string BuildRelativeFilePath() => $"{Name}.cs";
    }
}
