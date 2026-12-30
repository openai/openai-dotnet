# OpenAI with .NET - Getting Started Guide

This readme shows you how to run each OpenAI based sample (.cs) file in this folder directly without a project or additional setup using file-based apps.

## Prerequisites

### 1. Install the .NET SDK

This repository pins its required .NET SDK version in [`global.json`](../global.json) (currently .NET 11, `11.0.100` or later in the `11.0.*` series).

#### Option A: Using package manager - Recommended

- Windows

    ```powershell
    # Install the .NET 11 SDK
    winget install --id Microsoft.DotNet.SDK.11 --exact
    ```

- macOS

    ```bash
    # Install the .NET SDK
    brew install --cask dotnet-sdk
    ```

    If Homebrew installs a different major version than the one required by [`global.json`](../global.json), use the manual download option below.

#### Option B: Manual download

1. Visit the [.NET 11 Download Page](https://dotnet.microsoft.com/download/dotnet/11.0)
1. Download and install the **.NET SDK** version required by [`global.json`](../global.json) (currently **.NET SDK 11.0**, required for development and `dotnet run`)

### 2. Verify installation

After installation, verify that the required SDK is installed and selected from the repository checkout:

```powershell
# Check installed SDKs
dotnet --list-sdks

# Verify SDK resolution against global.json from the checkout
dotnet --version
```

`dotnet --list-sdks` lists each installed SDK and its installation path. `dotnet --version` confirms that a compatible SDK for [`global.json`](../global.json) is selected (currently `11.0.100` or later in the `11.0.*` series), for example:

```text
11.0.100
```

## Setup

### 1. Clone the repository

```powershell
git clone https://github.com/openai/openai-dotnet.git
cd openai-dotnet
```

### 2. Set your OpenAI API key

You need an OpenAI API key to run the samples. Get one from [OpenAI's API platform](https://platform.openai.com/api-keys).

#### Temporary (Current session only)

```bash
# bash/zsh
export OPENAI_API_KEY="your-api-key-here"
```

```powershell
# PowerShell
$env:OPENAI_API_KEY = "your-api-key-here"
```

#### Permanent options

**Option A: Using System Properties (GUI)**

1. Press `Win + R`, type `sysdm.cpl`, press Enter
2. Click "Environment Variables"
3. Under "User variables", click "New"
4. Variable name: `OPENAI_API_KEY`
5. Variable value: Your API key

**Option B: Using PowerShell (Permanent)**

```powershell
[Environment]::SetEnvironmentVariable("OPENAI_API_KEY", "your-api-key-here", "User")
```

**Option C: Using Command Prompt as Administrator**

```cmd
setx OPENAI_API_KEY "your-api-key-here"
```

**Option D: Using bash/zsh**

```bash
# bash
echo 'export OPENAI_API_KEY=\"your-api-key-here\"' >> ~/.bashrc
source ~/.bashrc
```

```bash
# zsh
echo 'export OPENAI_API_KEY=\"your-api-key-here\"' >> ~/.zshrc
source ~/.zshrc
```

### 3. Verify environment variable

```bash
# bash/zsh
echo $OPENAI_API_KEY
```

```powershell
# PowerShell
echo $env:OPENAI_API_KEY
```

## Running the samples

The samples use .NET's file-based apps feature (introduced in .NET 10), which runs a C# file without a project file. Each `.cs` file under the `docs` folder is a standalone application.

### 1. Navigate to the docs directory

```powershell
cd docs
```

### 2. Run a sample

This repository uses central package management, while the standalone samples specify their own package versions. Disable central package management for the file-based app when running a sample:

```powershell
# Example: Run the simple chat prompt sample
dotnet run -p:ManagePackageVersionsCentrally=false quickstart/responses/developer_quickstart.cs

# Run other samples
dotnet run -p:ManagePackageVersionsCentrally=false guides/text/responses/responses_simpleprompt.cs
dotnet run -p:ManagePackageVersionsCentrally=false guides/text/responses/responses_roles.cs
```

### 3. Expected output

When you run `developer_quickstart.cs`, you should see output similar to:

```text
Under a velvet-purple sky, a gentle unicorn named Luna sprinkled stardust over the dreaming forest, filling every heart with peaceful, magical dreams.
```

## Sample file structure

The sample directories are organized as follows:

```text
docs/
├── README.md                           # Basic usage instructions
├── guides/
│   ├── images-vision/
│   ├── mcp/
│   ├── streaming-responses/
│   ├── text/
│   │   ├── chat/
│   │   │   └── ...                     # Chat handling samples
│   │   └── responses/
│   │       └── ...                     # Response handling samples
│   ├── tools/
│   ├── tools-connectors-mcp/
│   └── tools-web-search/
├── overview/
│   └── responses/
└── quickstart/
    └── responses/
        └── ...                         # Response handling samples
```

## Understanding the file-based app format

Each sample file contains special directives at the top:

```csharp
// SAMPLE: Description of what this sample does
#:package OpenAI@2.*             // NuGet package reference
#:property PublishAot=false      // Build properties

using OpenAI.Responses;          // Regular C# code follows

// Your application code here...
```

## Troubleshooting

### Problem: `dotnet --version` fails with "A compatible .NET SDK was not found"

- **Solution**: Install the .NET **SDK** (not just the runtime) matching [`global.json`](../global.json) in the repository root (currently `11.0.100` or a compatible later `11.0.*` SDK), then run `dotnet --version` from the repository checkout to confirm SDK selection.

### Problem: "Couldn't find a project to run"

- **Solution**: Make sure you're running the command from the `docs` directory and providing the correct path to the `.cs` file.

### Problem: "The property directive needs to have two parts"

- **Solution**: The property directive format should be `#:property PropertyName=PropertyValue`, using an equals sign.

### Problem: API errors

- **Solution**:
  - Verify your `OPENAI_API_KEY` environment variable is set correctly
  - Check that your API key is valid and has sufficient credits
  - Ensure the model used by the sample is supported and available to your account

### Problem: Build errors about missing packages

- **Solution**: The package directives restore dependencies automatically when you run a sample. If restore fails, verify that you can access the NuGet sources configured by the repository and retry the same `dotnet run` command.

## Additional resources

- [OpenAI .NET SDK Documentation](https://github.com/openai/openai-dotnet)
- [.NET 11 Documentation](https://learn.microsoft.com/dotnet/core/whats-new/dotnet-11/overview)
- [OpenAI API Documentation](https://platform.openai.com/docs)
- [File-based apps in .NET](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps)

## Next steps

Once you have the basic samples working, you can:

1. **Explore other samples** in the `guides/text/` directory
2. **Modify the prompts** in the sample files to experiment with different outputs
3. **Create your own samples** following the same file-based app format
4. **Integrate the OpenAI SDK** into your own .NET applications

Happy coding with OpenAI and .NET! 🚀
