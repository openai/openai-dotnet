using Microsoft.TypeSpec.Generator.Customizations;

namespace OpenAI.VectorStores;

/// <summary>
/// Represents the configuration that controls when a vector store will be automatically deleted.
/// </summary>
[CodeGenType("VectorStoreExpirationAfter")]
public partial class VectorStoreExpirationPolicy
{
    [CodeGenMember("Anchor")]
    public VectorStoreExpirationAnchor Anchor { get; set; } = VectorStoreExpirationAnchor.LastActiveAt;
}
