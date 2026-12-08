<#
.SYNOPSIS
    Refactors one feature-area OpenAPI document into discriminator inheritance.

.DESCRIPTION
    Reads the feature alias by default, refactors componentized discriminator
    oneOf schemas into base/derived allOf inheritance, canonically sorts the
    result, and writes numbered stage artifacts 16 and 17 to the output directory.
    Artifact 17 is atomically republished to the feature alias in that directory.

.PARAMETER FeatureArea
    Lowercase kebab-case feature name used as the artifact prefix. Also names the
    subdirectory under OutputRoot.

.PARAMETER InputPath
    Componentized OpenAPI input. Defaults to the feature alias in the output
    directory. Supply InputPath when reading generation output from another
    directory; it does not change where inheritance writes its files.

.PARAMETER OutputRoot
    Root directory beneath which the feature-area directory is created. Defaults
    to specification/openapi when neither output option is supplied.

.PARAMETER OutputDirectory
    Exact directory for all generated files. No feature subdirectory is appended.
    Relative paths use the current PowerShell location. Cannot be combined with
    OutputRoot.

.EXAMPLE
    ./scripts/specification/Inherit-OpenApi.ps1 -FeatureArea responses

.EXAMPLE
    ./scripts/specification/Inherit-OpenApi.ps1 `
        -FeatureArea responses `
        -InputPath ./artifacts/source/responses.openapi.json `
        -OutputRoot ./artifacts/openapi

.EXAMPLE
    ./scripts/specification/Inherit-OpenApi.ps1 `
        -FeatureArea responses `
        -OutputDirectory "./artifacts/responses export"

    Reads the componentized alias from the directory used by Generate-OpenApi.ps1,
    writes stages 16 and 17 directly there, and republishes the alias.

.EXAMPLE
    ./scripts/specification/Inherit-OpenApi.ps1 `
        -FeatureArea responses `
        -InputPath "./artifacts/responses export/responses.15.schemas-componentized.openapi.json" `
        -OutputDirectory ./artifacts/inherited

    Reads the retained componentized artifact from a different directory and
    writes the inheritance outputs directly to ./artifacts/inherited.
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

function Invoke-OpenApiInheritance {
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
        throw "The componentized '$FeatureArea' OpenAPI input path is not a file: $resolvedInputPath"
    }

    $stageScriptNames = @(
        "Refactor-OpenApiDiscriminatedInheritance.ps1"
        "Sort-OpenApiDocument.ps1"
    )
    $stageScriptPaths = [ordered]@{}
    foreach ($stageScriptName in $stageScriptNames) {
        $stageScriptPath = Join-Path $script:PipelineDirectory $stageScriptName
        if (-not (Test-Path -LiteralPath $stageScriptPath -PathType Leaf)) {
            throw "The OpenAPI stage script was not found: $stageScriptPath"
        }
        $stageScriptPaths[$stageScriptName] = $stageScriptPath
    }

    $null = & $stageScriptPaths["Refactor-OpenApiDiscriminatedInheritance.ps1"] `
        -InputPath $resolvedInputPath `
        -OutputPath $paths.DiscriminatorInherited
    $null = & $stageScriptPaths["Sort-OpenApiDocument.ps1"] `
        -InputPath $paths.DiscriminatorInherited `
        -OutputPath $paths.DiscriminatorInheritedSorted

    foreach ($artifactPath in @($paths.DiscriminatorInherited, $paths.DiscriminatorInheritedSorted)) {
        if (-not [System.IO.File]::Exists($artifactPath)) {
            throw "The '$FeatureArea' OpenAPI inheritance pipeline did not produce '$artifactPath'."
        }
    }
    $null = Publish-OpenApiArtifact `
        -SourcePath $paths.DiscriminatorInheritedSorted `
        -DestinationPath $paths.Final

    Write-Host ""
    Write-Host "OpenAPI inheritance complete for '$FeatureArea'."
    Write-Host "Input: $resolvedInputPath"
    Write-Host "Inherited output: $($paths.DiscriminatorInherited)"
    Write-Host "Inherited sorted output: $($paths.DiscriminatorInheritedSorted)"
    Write-Host "Published output: $($paths.Final)"

    return $paths
}

if ($MyInvocation.InvocationName -ne ".") {
    if ([string]::IsNullOrWhiteSpace($FeatureArea)) {
        throw "FeatureArea is required."
    }
    if ($PSCmdlet.ParameterSetName -eq "Root" -and [string]::IsNullOrWhiteSpace($OutputRoot)) {
        $PSBoundParameters["OutputRoot"] = $script:DefaultOutputRoot
    }
    $null = Invoke-OpenApiInheritance @PSBoundParameters
}
