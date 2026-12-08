<#
.SYNOPSIS
    Finalizes an inherited feature-area OpenAPI document.

.DESCRIPTION
    Reads the feature alias by default, validates the optional manually
    maintained policy component map, regenerates the complete default component
    map, applies the resolved maps, retains the deduplicated document as numbered
    artifact 18, and atomically republishes it to the feature alias. The artifact,
    alias, and default map are written to the output directory.

    The optional <FeatureArea>.component-policy-map.json is read from that same
    directory, even when InputPath points elsewhere. Finalization does not copy
    a policy map from the input directory or modify it.

.PARAMETER FeatureArea
    Lowercase kebab-case feature name used as the artifact prefix. Also names the
    subdirectory under OutputRoot.

.PARAMETER InputPath
    Inherited and sorted OpenAPI input. Defaults to the feature alias in the
    output directory. Supply InputPath when reading inheritance output from
    another directory or reapplying maps to the retained stage 17 artifact.

.PARAMETER OutputRoot
    Root directory beneath which the feature-area directory is created. Defaults
    to specification/openapi when neither output option is supplied.

.PARAMETER OutputDirectory
    Exact directory for all generated files. No feature subdirectory is appended.
    Relative paths use the current PowerShell location. Cannot be combined with
    OutputRoot.

.EXAMPLE
    ./scripts/specification/Finalize-OpenApi.ps1 -FeatureArea responses

.EXAMPLE
    ./scripts/specification/Finalize-OpenApi.ps1 `
        -FeatureArea responses `
        -OutputRoot ./artifacts/openapi

.EXAMPLE
    ./scripts/specification/Finalize-OpenApi.ps1 `
        -FeatureArea responses `
        -OutputDirectory "./artifacts/responses export"

    Reads the inherited alias and writes stage 18, the default map, and the
    final alias directly in the directory used by the previous phases.

.EXAMPLE
    ./scripts/specification/Finalize-OpenApi.ps1 `
        -FeatureArea responses `
        -InputPath ./artifacts/inherited/responses.17.inherited-document-sorted.openapi.json `
        -OutputDirectory ./artifacts/final

    Reads the retained inherited artifact and writes the finalization outputs
    directly to ./artifacts/final. Place any policy to apply in that directory.
#>

#Requires -Version 7.0

[CmdletBinding(DefaultParameterSetName = "Root")]
param(
    [Parameter()]
    [string]$FeatureArea,

    [Parameter()]
    [string]$InputPath,

    [Parameter(ParameterSetName = "Root")]
    [string]$OutputRoot,

    [Parameter(Mandatory = $true, ParameterSetName = "Directory")]
    [string]$OutputDirectory
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

. (Join-Path $PSScriptRoot "pipeline" "_OpenApiPipeline.Helpers.ps1")

$script:RepositoryRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".." ".."))
$script:PipelineDirectory = Join-Path $PSScriptRoot "pipeline"
$script:DefaultOutputRoot = Join-Path $script:RepositoryRoot "specification" "openapi"

function Invoke-OpenApiFinalization {
    [CmdletBinding(DefaultParameterSetName = "Root")]
    param(
        [Parameter(Mandatory = $true)]
        [string]$FeatureArea,

        [Parameter()]
        [string]$InputPath,

        [Parameter(Mandatory = $true, ParameterSetName = "Root")]
        [string]$OutputRoot,

        [Parameter(Mandatory = $true, ParameterSetName = "Directory")]
        [string]$OutputDirectory
    )

    $destination = if ($PSCmdlet.ParameterSetName -eq "Directory") {
        @{ OutputDirectory = $OutputDirectory }
    }
    else {
        @{ OutputRoot = $OutputRoot }
    }
    $paths = Get-OpenApiArtifactPaths -FeatureArea $FeatureArea @destination
    if ([string]::IsNullOrWhiteSpace($InputPath)) {
        $InputPath = $paths.Final
    }
    $resolvedInputPath = (Resolve-Path -LiteralPath $InputPath -ErrorAction Stop).ProviderPath
    if (-not [System.IO.File]::Exists($resolvedInputPath)) {
        throw "The inherited '$FeatureArea' OpenAPI input path is not a file: $resolvedInputPath"
    }

    $stageScriptNames = @(
        "Generate-OpenApiComponentDefaultMap.ps1"
        "Deduplicate-OpenApiComponents.ps1"
    )
    $stageScriptPaths = [ordered]@{}
    foreach ($stageScriptName in $stageScriptNames) {
        $stageScriptPath = Join-Path $script:PipelineDirectory $stageScriptName
        if (-not (Test-Path -LiteralPath $stageScriptPath -PathType Leaf)) {
            throw "The OpenAPI stage script was not found: $stageScriptPath"
        }
        $stageScriptPaths[$stageScriptName] = $stageScriptPath
    }

    if (Test-Path -LiteralPath $paths.PolicyComponentMap -PathType Container) {
        throw "The component policy map path is not a file: $($paths.PolicyComponentMap)"
    }

    $null = & $stageScriptPaths["Generate-OpenApiComponentDefaultMap.ps1"] `
        -InputPath $resolvedInputPath `
        -DefaultMapPath $paths.DefaultComponentMap `
        -PolicyMapPath $paths.PolicyComponentMap
    $null = & $stageScriptPaths["Deduplicate-OpenApiComponents.ps1"] `
        -InputPath $resolvedInputPath `
        -DefaultMapPath $paths.DefaultComponentMap `
        -PolicyMapPath $paths.PolicyComponentMap `
        -OutputPath $paths.Deduplicated

    foreach ($artifactPath in @($paths.DefaultComponentMap, $paths.Deduplicated)) {
        if (-not [System.IO.File]::Exists($artifactPath)) {
            throw "The '$FeatureArea' OpenAPI finalization pipeline did not produce '$artifactPath'."
        }
    }

    $null = Publish-OpenApiArtifact `
        -SourcePath $paths.Deduplicated `
        -DestinationPath $paths.Final

    Write-Host ""
    Write-Host "OpenAPI finalization complete for '$FeatureArea'."
    Write-Host "Input: $resolvedInputPath"
    Write-Host "Policy component map: $(if ([System.IO.File]::Exists($paths.PolicyComponentMap)) { $paths.PolicyComponentMap } else { '<none>' })"
    Write-Host "Default component map: $($paths.DefaultComponentMap)"
    Write-Host "Deduplicated output: $($paths.Deduplicated)"
    Write-Host "Final output: $($paths.Final)"

    return $paths
}

# Dot-sourcing exposes the orchestration functions to tests without running the
# finalization pipeline.
if ($MyInvocation.InvocationName -ne ".") {
    if ([string]::IsNullOrWhiteSpace($FeatureArea)) {
        throw "FeatureArea is required."
    }
    if ($PSCmdlet.ParameterSetName -eq "Root" -and [string]::IsNullOrWhiteSpace($OutputRoot)) {
        $PSBoundParameters["OutputRoot"] = $script:DefaultOutputRoot
    }
    $null = Invoke-OpenApiFinalization @PSBoundParameters
}
