#!/usr/bin/env pwsh
# Clean build cache script
# Used to clean cache files and temporary files generated during Flutter build process

param(
    [switch]$All = $false,  # Whether to clean all cache, including dependencies
    [string]$BuildType = "all"  # Clean specific type of build cache (debug, profile, release, all)
)

# Define project root directory
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Define directories to clean
$CleanDirs = @(
    "$ProjectRoot\build",
    "$ProjectRoot\dist",
    "$ProjectRoot\coverage",
    "$ProjectRoot\windows\flutter\ephemeral"
)

# If cleaning all cache including dependencies
if ($All) {
    $CleanDirs += @(
        "$ProjectRoot\.dart_tool",
        "$ProjectRoot\.flutter-plugins",
        "$ProjectRoot\.flutter-plugins-dependencies"
    )
}

# Clean specific type of build cache
if ($BuildType -ne "all") {
    # Remove build directory from clean list as we'll selectively clean based on build type
    $CleanDirs = $CleanDirs | Where-Object { $_ -ne "$ProjectRoot\build" }
    # Add specific build type directory
    $CleanDirs += "$ProjectRoot\build\windows\x64\runner\$BuildType"
}

Write-Host "Starting to clean build cache..." -ForegroundColor Cyan

foreach ($Dir in $CleanDirs) {
    if (Test-Path -Path $Dir) {
        Write-Host "Cleaning: $Dir" -ForegroundColor Yellow
        Remove-Item -Path $Dir -Recurse -Force -ErrorAction SilentlyContinue
        if (-not (Test-Path -Path $Dir)) {
            Write-Host "✓ Clean successful: $Dir" -ForegroundColor Green
        } else {
            Write-Host "✗ Clean failed: $Dir" -ForegroundColor Red
        }
    } else {
        Write-Host "✓ Directory does not exist, skipping: $Dir" -ForegroundColor Green
    }
}

# Run flutter clean command
Write-Host "Running flutter clean..." -ForegroundColor Yellow
flutter clean
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ flutter clean executed successfully" -ForegroundColor Green
} else {
    Write-Host "✗ flutter clean execution failed" -ForegroundColor Red
}

Write-Host "Build cache clean completed!" -ForegroundColor Cyan
