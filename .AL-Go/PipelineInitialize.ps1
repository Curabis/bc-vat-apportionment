Param([Hashtable] $parameters)

# Downloads the ALCops analyzers matching the BC artifact the pipeline builds against.
# CURABIS rule: code-analyzers-are-the-same-locally-and-in-the-pipeline.
# AL-Go resolves customCodeCops relative to the project folder, so the DLLs go to <project>/.alcops.
if (-not $env:GITHUB_ACTIONS -or $env:GITHUB_ACTIONS -eq 'false') { return }

$ErrorActionPreference = 'Stop'
$projectFolder = if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { (Get-Location).Path }
$outputPath = Join-Path $projectFolder '.alcops'

npx --yes @alcops/core download --output $outputPath --detect-using $env:artifact --detect-from bc-artifact
if ($LASTEXITCODE -ne 0) { throw "ALCops download failed (exit code $LASTEXITCODE)" }
Get-ChildItem -Path $outputPath -Filter '*.dll' | ForEach-Object { Write-Host "ALCops: $($_.Name)" }
