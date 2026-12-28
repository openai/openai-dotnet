[CmdletBinding(DefaultParameterSetName = 'Default')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'GitHub')]
    [string]$GitHubOwner,

    [Parameter(Mandatory = $true, ParameterSetName = 'GitHub')]
    [string]$GitHubRepository,

    [Parameter(Mandatory = $false, ParameterSetName = 'GitHub')]
    [string]$CommitHash = "706a4fb91ea18b441723f8a57a7e2c67e3061bb6",

    [Parameter(Mandatory = $false, ParameterSetName = 'GitHub')]
    [string]$GitHubToken,

    [Parameter(Mandatory = $true, ParameterSetName = 'Local')]
    [string]$LocalRepositoryPath,

    [Parameter(Mandatory = $false)]
    [switch]$Force,

    [Parameter(Mandatory = $false)]
    [switch]$Clean,

    [Parameter(Mandatory = $false)]
    [switch]$SkipExperimentalValidation
)

function Invoke-ScriptWithLogging {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [scriptblock]$Script
    )

    $scriptString = $Script | Out-String
    Write-Host "--------------------------------------------------------------------------------`n> $scriptString"
    & $Script
    $exitCode = $LASTEXITCODE
    Write-Host ""

    if ($exitCode -ne 0) {
        throw "Command failed with exit code $exitCode"
    }
}


$script:startTime = Get-Date
$scriptName = $MyInvocation.MyCommand.Name

function Write-ElapsedTime {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message
    )

    $elapsedTime = [math]::Round(((Get-Date) - $script:startTime).TotalSeconds, 1)
    Write-Host "[${scriptName}] ${Message}. Total elapsed time: $elapsedTime seconds."
    Write-Host ""
}

function Get-GitHubApiHeaders {
    param(
        [Parameter(Mandatory = $false)]
        [string]$GitHubToken
    )

    $headers = @{
        'Accept' = 'application/vnd.github+json'
        'X-GitHub-Api-Version' = '2022-11-28'
    }

    if ($GitHubToken) {
        $headers.Authorization = "Bearer $GitHubToken"
    }

    return $headers
}

function Get-TempDownloadPath {
    $tempPath = [System.IO.Path]::GetTempPath()
    return Join-Path $tempPath ([System.IO.Path]::GetRandomFileName())
}

function Test-GitHubRepoExists {
    param(
        [Parameter(Mandatory = $true)]
        [string]$GitHubOwner,

        [Parameter(Mandatory = $true)]
        [string]$GitHubRepository,

        [Parameter(Mandatory = $false)]
        [string]$GitHubToken
    )

    $apiUrl = "https://api.github.com/repos/$GitHubOwner/$GitHubRepository"
    try {
        $headers = Get-GitHubApiHeaders -GitHubToken $GitHubToken
        Invoke-RestMethod -Uri $apiUrl -Method Get -Headers $headers -ErrorAction Stop
        return $true
    }
    catch {
        Write-Warning "Repository check failed: $_"
        return $false
    }
}

function Get-GitHubRepoContent {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$GitHubOwner,

        [Parameter(Mandatory = $true)]
        [string]$GitHubRepository,

        [Parameter(Mandatory = $true)]
        [string]$CommitHash,

        [Parameter(Mandatory = $false)]
        [string]$GitHubToken,

        [Parameter(Mandatory = $true)]
        [string]$SubdirectoryPath,

        [Parameter(Mandatory = $true)]
        [string]$Destination
    )

    # Validate if the repository exists
    if (-not (Test-GitHubRepoExists -GitHubOwner $GitHubOwner -GitHubRepository $GitHubRepository -GitHubToken $GitHubToken)) {
        Write-Error "Repository '$GitHubOwner/$GitHubRepository' does not exist or is not accessible."
        return $false
    }

    # Create temporary directory for download
    $downloadPath = Get-TempDownloadPath
    New-Item -ItemType Directory -Path $downloadPath -Force | Out-Null

    try {
        # Construct the download URL using GitHub API endpoint
        $archiveUrl = "https://api.github.com/repos/$GitHubOwner/$GitHubRepository/zipball/$CommitHash"
        $zipPath = Join-Path $downloadPath "repo.zip"
        
        # Get GitHub API headers with optional token
        $headers = Get-GitHubApiHeaders -GitHubToken $GitHubToken

        # Download the repository
        Write-Host "Downloading repository archive from $GitHubOwner/$GitHubRepository @ $CommitHash..."
        Write-Host ""
        Invoke-WebRequest -Uri $archiveUrl -OutFile $zipPath -Headers $headers

        # Extract the contents
        Write-Host "Extracting repository contents..."
        Write-Host ""
        Expand-Archive -Path $zipPath -DestinationPath $downloadPath

        # Get the extracted folder name (it will be repository-commithash)
        $extractedFolder = Get-ChildItem -Path $downloadPath -Directory | Select-Object -First 1

        # Create the destination directory if it doesn't exist
        New-Item -ItemType Directory -Path $Destination -Force | Out-Null

        $sourcePath = Join-Path $extractedFolder.FullName $SubdirectoryPath
        if (-not (Test-Path $sourcePath)) {
            Write-Error "Specified path '$SubdirectoryPath' does not exist in the repository."
            return $false
        }

        # Copy the contents directly to destination, preserving only the internal structure
        if (Test-Path $sourcePath -PathType Container) {
            Copy-Item -Path "$sourcePath\*" -Destination $Destination -Recurse -Force
        }
        else {
            Copy-Item -Path $sourcePath -Destination $Destination -Force
        }

        Write-Host "Downloaded repository contents to: $Destination"
        Write-Host ""
        return $true
    }
    catch {
        Write-Error "An error occurred: $_"
        return $false
    }
    finally {
        # Cleanup temporary files
        if (Test-Path $downloadPath) {
            Remove-Item -Path $downloadPath -Recurse -Force
        }
    }
}

function Get-LocalRepoContent {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$LocalRepositoryPath,

        [Parameter(Mandatory = $true)]
        [string]$SubdirectoryPath,

        [Parameter(Mandatory = $true)]
        [string]$Destination
    )

    try {
        $sourcePath = Join-Path $LocalRepositoryPath $SubdirectoryPath

        if (-not (Test-Path $sourcePath)) {
            Write-Error "Specified path '$SubdirectoryPath' does not exist in the local repository at: $LocalRepositoryPath"
            return $false
        }

        # Create the destination directory if it doesn't exist
        New-Item -ItemType Directory -Path $Destination -Force | Out-Null

        # Copy the contents directly to destination, preserving only the internal structure
        if (Test-Path $sourcePath -PathType Container) {
            Copy-Item -Path "$sourcePath\*" -Destination $Destination -Recurse -Force
        }
        else {
            Copy-Item -Path $sourcePath -Destination $Destination -Force
        }

        Write-Host "Copied repository contents to: $Destination"
        Write-Host ""
        return $true
    }
    catch {
        Write-Error "An error occurred: $_"
        return $false
    }
}

$repoRootPath = Join-Path $PSScriptRoot .. -Resolve
$specificationFolderPath = Join-Path $repoRootPath "specification"
$baseSpecificationFolderPath = Join-Path $repoRootPath "specification\base"
$codegenFolderPath = Join-Path $repoRootPath "codegen"
$openAICustomFolderPath = Join-Path $repoRootPath "OpenAI" "src" "Custom"
$responsesCustomFolderPath = Join-Path $repoRootPath "OpenAI.Responses" "src" "Custom"
$responsesCustomMirrorPath = Join-Path $openAICustomFolderPath "__OpenAIResponsesCustom"
$specificationNodeModulesLink = Join-Path $specificationFolderPath "node_modules"
$codegenNodeModulesPath = Join-Path $codegenFolderPath "node_modules"

if ($PSCmdlet.ParameterSetName -eq 'Default') {
    if (-not (Test-Path $baseSpecificationFolderPath)) {
        Write-Error "Base specification path does not exist: $baseSpecificationFolderPath"
        throw "Default specification path not found"
    }

    Write-Host "Using existing base specification at: $baseSpecificationFolderPath"
    Write-Host ""
}
else {
    $shouldDownload = $true

    if (Test-Path $baseSpecificationFolderPath) {
        Write-Host "Base specification already exists at: $baseSpecificationFolderPath"
        Write-Host ""

        if ($Force) {
            Write-Host "Overwriting existing base specification..."
            Write-Host ""
            Remove-Item -Path $baseSpecificationFolderPath -Recurse -Force
        }
        else {
            $shouldDownload = $false
        }
    }

    if ($shouldDownload) {
        Write-Host "Retrieving base specification..."
        Write-Host ""

        if ($PSCmdlet.ParameterSetName -eq 'GitHub') {
            $success = Get-GitHubRepoContent -GitHubOwner $GitHubOwner `
                -GitHubRepository $GitHubRepository `
                -CommitHash $CommitHash `
                -GitHubToken $GitHubToken `
                -SubdirectoryPath "openai-in-typespec" `
                -Destination $baseSpecificationFolderPath
        }
        elseif ($PSCmdlet.ParameterSetName -eq 'Local') {
            $success = Get-LocalRepoContent -LocalRepositoryPath $LocalRepositoryPath `
                -SubdirectoryPath "openai-in-typespec" `
                -Destination $baseSpecificationFolderPath
        }

        if (-not $success) {
            Write-Error "Failed to get repository contents."
            throw "Repository content retrieval failed."
        }
    }
}

Write-ElapsedTime "Spec retrieved"

Push-Location $repoRootPath
$createdSpecificationNodeModulesLink = $false

try {
    Invoke-ScriptWithLogging { npm ci }
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    Write-ElapsedTime "npm ci complete"

    if ($Clean) {
        Invoke-ScriptWithLogging { npm run clean -w $codegenFolderPath }
        if ($LASTEXITCODE -ne 0) {
            exit $LASTEXITCODE
        }
        Write-ElapsedTime "npm run clean complete"
    }

    Invoke-ScriptWithLogging { npm run build -w $codegenFolderPath }
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
    Write-ElapsedTime "npm run build complete"

    if (Test-Path $responsesCustomMirrorPath) {
        Remove-Item -Path $responsesCustomMirrorPath -Recurse -Force
    }
    New-Item -ItemType Directory -Path $responsesCustomMirrorPath -Force | Out-Null
    Copy-Item -Path (Join-Path $responsesCustomFolderPath "*") -Destination $responsesCustomMirrorPath -Recurse -Force

    # TypeSpec libraries may be installed under codegen/node_modules instead of the root, so make
    # them resolvable from the specification folder.
    if ((Test-Path $codegenNodeModulesPath) -and -not (Test-Path $specificationNodeModulesLink)) {
        $linkType = if ($IsWindows) { "Junction" } else { "SymbolicLink" }
        New-Item -ItemType $linkType -Path $specificationNodeModulesLink -Target $codegenNodeModulesPath | Out-Null
        $createdSpecificationNodeModulesLink = $true
    }

    Set-Location $specificationFolderPath
    Invoke-ScriptWithLogging { npx tsp compile . --options "@open-ai/plugin.emitter-output-dir={project-root}/../OpenAI/" --stats --trace @typespec/http-client-csharp }

    Write-ElapsedTime "tsp compile complete"

    if (Test-Path $responsesCustomMirrorPath) {
        Remove-Item -Path $responsesCustomMirrorPath -Recurse -Force
    }

    # Validate that all public APIs in stable classes have correct [Experimental] decoration.
    # This catches custom code that bypasses the code generator's ExperimentalAttributeVisitor.
    if ($SkipExperimentalValidation) {
        Write-Host "Skipping experimental attribute validation (-SkipExperimentalValidation)." -ForegroundColor Yellow
    }
    else {
        $validationScript = Join-Path $repoRootPath "scripts" "Test-ExperimentalAttributes.ps1"
        Write-Host "Running experimental attribute validation..." -ForegroundColor Cyan
        Write-Host ""
        & pwsh -NoProfile -File $validationScript
        if ($LASTEXITCODE -ne 0) {
            throw "Experimental attribute validation failed with exit code $LASTEXITCODE"
        }
    }
}
finally {
    if ($createdSpecificationNodeModulesLink) {
        (Get-Item $specificationNodeModulesLink -Force).Delete()
    }

    if (Test-Path $responsesCustomMirrorPath) {
        Remove-Item -Path $responsesCustomMirrorPath -Recurse -Force
    }

    Pop-Location
}

Write-ElapsedTime "Script completed"
