#!/usr/bin/env pwsh
# Windows application main build script
# Used to coordinate the entire Windows application build process

param(
    [string]$BuildType = "release",  # Build type: debug, profile, release
    [string]$Arch = "x64",  # Build architecture: x64 (Flutter Windows currently only supports x64)
    [switch]$Clean = $false,  # Whether to clean cache before building
    [string]$Test = "true",  # Whether to run tests before building (true/false)
    [string]$Analyze = "false",  # Whether to run static code analysis before building (true/false)
    [switch]$Package = $false,  # Whether to package the application after building
    [string]$Version = ""  # Specify build version number
)

# Define project root directory
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Define build output directory structure
$BuildOutputDir = "$ProjectRoot\build\windows\$Arch\runner\$BuildType"
$DistDir = "$ProjectRoot\dist\windows\$BuildType\$Arch"

Write-Host "Starting to build Windows application..." -ForegroundColor Cyan
Write-Host "Build type: $BuildType" -ForegroundColor Yellow
Write-Host "Build architecture: $Arch" -ForegroundColor Yellow
Write-Host "Project root directory: $ProjectRoot" -ForegroundColor Yellow

# 1. Check build environment
Write-Host "Checking build environment..." -ForegroundColor Yellow

# Check if Flutter is installed
if (-not (Get-Command "flutter" -ErrorAction SilentlyContinue)) {
    Write-Host "✗ Flutter not installed, please install Flutter SDK first" -ForegroundColor Red
    exit 1
}

# Check if Dart is installed
if (-not (Get-Command "dart" -ErrorAction SilentlyContinue)) {
    Write-Host "✗ Dart not installed, please install Dart SDK first" -ForegroundColor Red
    exit 1
}

# Check if Visual Studio is installed (by checking if MSBuild exists)
if (-not (Get-Command "MSBuild" -ErrorAction SilentlyContinue)) {
    Write-Host "⚠ MSBuild not found, but Flutter build may still work" -ForegroundColor Yellow
    Write-Host "It's recommended to install Visual Studio 2022+ for better build support" -ForegroundColor Yellow
}

Write-Host "✓ Build environment check passed" -ForegroundColor Green

# 2. Clean cache (if specified)
if ($Clean) {
    Write-Host "Cleaning build cache..." -ForegroundColor Yellow
    & "$ProjectRoot\build-clean.ps1" -BuildType $BuildType
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Cache cleaning failed" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Cache cleaning completed" -ForegroundColor Green
}

# 3. Dependency management
Write-Host "Installing dependencies..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Flutter dependencies installation failed" -ForegroundColor Red
    exit 1
}

dart pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Dart dependencies installation failed" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Dependencies installation completed" -ForegroundColor Green

# 4. Code checking and testing
if ($Test -eq "true") {
    Write-Host "Running project tests..." -ForegroundColor Yellow
    
    # Build test script arguments
    $TestArgs = @()
    if ($Analyze -eq "true") {
        $TestArgs += "-Analyze"
    }
    # Don't pass -UnitTest, let it use the default value
    
    & "$ProjectRoot\build-test.ps1" $TestArgs
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Project tests failed" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Project tests passed" -ForegroundColor Green
}

# 5. Build execution
Write-Host "Executing build..." -ForegroundColor Yellow

# Define Flutter build command
$BuildCommand = "flutter build windows"

# Add build type parameter
$BuildCommand += " --$BuildType"

# Flutter Windows currently only supports x64, so no need for target-platform parameter

# If version is specified, update version in pubspec.yaml
if ($Version -ne "") {
    Write-Host "Updating project version to: $Version" -ForegroundColor Yellow
    $PubspecFile = "$ProjectRoot\pubspec.yaml"
    $PubspecContent = Get-Content -Path $PubspecFile -Raw
    $PubspecContent = $PubspecContent -replace 'version: \d+\.\d+\.\d+', "version: $Version"
    Set-Content -Path $PubspecFile -Value $PubspecContent -NoNewline
    Write-Host "✓ Version update completed" -ForegroundColor Green
}

# Execute build command
Write-Host "Executing build command: $BuildCommand" -ForegroundColor Yellow
Invoke-Expression $BuildCommand

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Build execution successful" -ForegroundColor Green
} else {
    Write-Host "✗ Build execution failed" -ForegroundColor Red
    exit 1
}

# 6. Build output processing
Write-Host "Processing build output..." -ForegroundColor Yellow

# Create output directory
if (-not (Test-Path -Path $DistDir)) {
    New-Item -Path $DistDir -ItemType Directory -Force | Out-Null
}

# Copy build output to dist directory
Write-Host "Copying build output to dist directory..." -ForegroundColor Yellow

# Define files to copy
$FilesToCopy = @(
    "$BuildOutputDir\sysmaster_pro.exe",
    "$BuildOutputDir\flutter_windows.dll",
    "$BuildOutputDir\*.dll",
    "$BuildOutputDir\data\*"
)

foreach ($FilePattern in $FilesToCopy) {
    $Files = Get-ChildItem -Path $FilePattern -Recurse
    foreach ($File in $Files) {
        $RelativePath = $File.FullName.Replace($BuildOutputDir, "")
        $DestPath = "$DistDir$RelativePath"
        
        # Create destination directory if it doesn't exist
        $DestDir = Split-Path -Parent $DestPath
        if (-not (Test-Path -Path $DestDir)) {
            New-Item -Path $DestDir -ItemType Directory -Force | Out-Null
        }
        
        # Copy file
        Copy-Item -Path $File.FullName -Destination $DestPath -Force
    }
}

Write-Host "✓ Build output copied to: $DistDir" -ForegroundColor Green

# 7. Generate build report
Write-Host "Generating build report..." -ForegroundColor Yellow

$BuildReport = @{
    "BuildType" = $BuildType
    "Arch" = $Arch
    "BuildTime" = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "ProjectRoot" = $ProjectRoot
    "BuildOutputDir" = $BuildOutputDir
    "DistDir" = $DistDir
    "Version" = $Version
    "BuildCommand" = $BuildCommand
}

# Save build report as JSON file
$BuildReportJson = $BuildReport | ConvertTo-Json -Depth 10
$BuildReportFile = "$DistDir\build_report.json"
Set-Content -Path $BuildReportFile -Value $BuildReportJson

Write-Host "✓ Build report generated: $BuildReportFile" -ForegroundColor Green

# 8. Post-build packaging (if specified)
if ($Package) {
    Write-Host "Packaging application..." -ForegroundColor Yellow
    & "$ProjectRoot\build-package.ps1" -BuildType $BuildType -Arch $Arch -BuildOutputDir $BuildOutputDir -DistDir $DistDir
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Application packaging completed" -ForegroundColor Green
    } else {
        Write-Host "✗ Application packaging failed" -ForegroundColor Red
    }
}

# 9. Build result summary
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Build completed!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Build type: $BuildType" -ForegroundColor Yellow
Write-Host "Build architecture: $Arch" -ForegroundColor Yellow
Write-Host "Build output directory: $DistDir" -ForegroundColor Yellow
Write-Host "Build report: $BuildReportFile" -ForegroundColor Yellow
Write-Host "=========================================" -ForegroundColor Cyan

if ($BuildType -eq "release") {
    Write-Host "You can run the application directly with the following command:" -ForegroundColor Yellow
    Write-Host "$DistDir\sysmaster_pro.exe" -ForegroundColor Green
}
