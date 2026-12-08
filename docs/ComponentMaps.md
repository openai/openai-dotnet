# Component maps

OpenAPI finalization uses two feature-scoped component maps. For the `responses`
feature these are:

- `responses.component-default-map.json` is generated from scratch on every finalization.
- `responses.component-policy-map.json` is optional, maintained manually, and never modified by tooling.

To apply a policy, put it in the directory where finalization writes the default
map. For Responses, that directory is normally `specification/openapi/responses/`.
After running generation and inheritance, finalize the inherited document to
apply the maps and publish the deduplicated OpenAPI document:

```powershell
./scripts/specification/Finalize-OpenApi.ps1 -FeatureArea responses
```

For command options and examples, run
`Get-Help ./scripts/specification/Finalize-OpenApi.ps1 -Full`.

For stage-by-stage behavior and implementation details, see
[OpenAPI Pipeline Design](OpenApiPipelineDesign.md). This guide focuses on
creating, reviewing, and maintaining component maps.

## Default map

Every component not claimed by policy appears exactly once in the default map. This includes components without duplicates, which appear as one-member groups.

```json
{
  "version": 1,
  "groups": [
    {
      "id": "LeafA",
      "type": "duplicate",
      "representative": "LeafA",
      "fingerprint": "sha256:...",
      "members": ["LeafA", "LeafB"]
    }
  ]
}
```

Manual changes to this file are discarded by the next finalization. To preserve a decision, copy the relevant group into the policy map.

## Policy map

The policy map has the same root shape but supports duplicate and override groups. All IDs, including IDs nested under overrides, are globally unique. Every group has at least one member, and its representative must be one of those members.

### Duplicate groups

A duplicate group preserves a reviewed structural grouping and output name:

```json
{
  "id": "ReviewedLeaf",
  "type": "duplicate",
  "representative": "LeafA",
  "fingerprint": "sha256:...",
  "members": ["LeafA", "LeafB"]
}
```

Every member must match the recorded fingerprint. If another component later matches exactly one policy duplicate group, the generated default map contains an `is_partial: true` companion with the same ID and only the new members. If it matches multiple policy targets, generation fails and asks for manual promotion.

### Override groups

An override intentionally replaces structurally different component groups with the parent representative schema:

```json
{
  "id": "CountOverride",
  "type": "override",
  "representative": "IntegerCount",
  "fingerprint": "sha256:...",
  "members": ["IntegerCount", "OtherIntegerCount"],
  "overrides": [
    {
      "id": "NumberCountOverrides",
      "type": "duplicate",
      "representative": "NumberCount",
      "fingerprint": "sha256:...",
      "members": ["NumberCount", "OtherNumberCount"]
    }
  ]
}
```

The parent members match the parent fingerprint. Each nested group is a complete duplicate group whose fingerprint differs from the parent fingerprint. All parent and nested members collapse to `CountOverride`, using the `IntegerCount` schema.

New components may produce partial companions for either the override's primary fingerprint or a nested group fingerprint. Both ultimately collapse to the parent override output. Nested representatives validate their structural partitions; they are not emitted as separate output components.

## Validation

Finalization fails without modifying policy when:

- a group has an unknown type, empty members, duplicate members, or a representative outside its members;
- an ID or component member is claimed more than once in policy;
- a policy component is missing from the componentized document;
- members do not match their recorded fingerprint;
- an override has no nested groups or a nested fingerprint equals its parent fingerprint;
- a new component matches multiple policy targets;
- the source graph, or policy normalization, contains cycle-dependent components;
- the generated default map is stale or manually edited when passed directly to the deduplicator.

Policy fingerprints are strict. Schema evolution requires manually updating the affected policy groups from a newly generated default-map view.

## Pipeline errors

The full Generate phase normalizes schema type arrays automatically. If you run
the componentizer directly and it reports an unnormalized type array, first run
`Normalize-OpenApiTypeArrays.ps1` from `scripts/specification/pipeline/` and use
its output as the componentizer input. Nullable object properties should refer
to a non-null object component with nullability kept at the property.

If generation or inheritance fails before finalization, correct or review the
source schema named in the error. A component policy map controls grouping and
output names; it does not repair invalid references, discriminator mappings, or
unsupported inheritance structures.

Nested discriminator bases must have one inheritance parent. Cycles, shared
nested bases, and unsupported intermediate payload constraints require source
review rather than a policy-map override. Some unsupported shapes are valid
OpenAPI but cannot be converted into the pipeline's supported model hierarchy.
See the [discriminator validation reference](OpenApiPipelineDesign.md#discriminator-validation)
for the exact conditions and which stages remove metadata versus fail.

For a missing or changed policy member or fingerprint, review the regenerated
default map alongside the schema change and update the affected policy groups
manually. Do not edit the generated default map to bypass validation; the next
finalization replaces it. If multiple policy targets match a new component,
resolve the ambiguity in the policy map before rerunning finalization.
