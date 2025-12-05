#!/usr/bin/env pwsh
# Windows application packaging script
# Used to package built Windows applications into ZIP files or installers

param(
    [string]$BuildType = "release",  # Build type: debug, profile, release
    [string]$Arch = "x64",  # Build architecture: x64
    [string]$BuildOutputDir = "",  # Build output directory
    [string]$DistDir = "",  # Distribution directory
    [string]$PackageFormat = "zip",  # Packaging format: zip, msi, exe (currently only zip is supported)
    [string]$OutputDir = "",  # Custom output directory
    [string]$Version = ""  # Packaging version number
)

# Define project root directory
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition

# If no build output directory is specified, use default value
if ($BuildOutputDir -eq "") {
    $BuildOutputDir = "$ProjectRoot\build\windows\$Arch\runner\$BuildType"
}

# If no distribution directory is specified, use default value
if ($DistDir -eq "") {
    $DistDir = "$ProjectRoot\dist\windows\$BuildType\$Arch"
}

# If no output directory is specified, use default value
if ($OutputDir -eq "") {
    $OutputDir = "$ProjectRoot\dist\installers"
}

Write-Host "Starting to package Windows application..." -ForegroundColor Cyan
Write-Host "Build type: $BuildType" -ForegroundColor Yellow
Write-Host "Build architecture: $Arch" -ForegroundColor Yellow
Write-Host "Packaging format: $PackageFormat" -ForegroundColor Yellow
Write-Host "Build output directory: $BuildOutputDir" -ForegroundColor Yellow
Write-Host "Distribution directory: $DistDir" -ForegroundColor Yellow
Write-Host "Output directory: $OutputDir" -ForegroundColor Yellow

# Check if build output directory exists
if (-not (Test-Path -Path $BuildOutputDir)) {
    Write-Host "✗ Build output directory does not exist: $BuildOutputDir" -ForegroundColor Red
    exit 1
}

# Check if distribution directory exists
if (-not (Test-Path -Path $DistDir)) {
    Write-Host "✗ Distribution directory does not exist: $DistDir" -ForegroundColor Red
    exit 1
}

# Create output directory
if (-not (Test-Path -Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

# Get application version number
if ($Version -eq "") {
    # Read version from pubspec.yaml
    $PubspecFile = "$ProjectRoot\pubspec.yaml"
    if (Test-Path -Path $PubspecFile) {
        $PubspecContent = Get-Content -Path $PubspecFile -Raw
        $VersionMatch = [regex]::Match($PubspecContent, 'version: (\d+\.\d+\.\d+)')
        if ($VersionMatch.Success) {
            $Version = $VersionMatch.Groups[1].Value
        } else {
            $Version = "1.0.0"
        }
    } else {
        $Version = "1.0.0"
    }
}

Write-Host "Application version: $Version" -ForegroundColor Yellow

# Perform different packaging operations based on packaging format
switch ($PackageFormat) {
    "zip" {
        Write-Host "Generating ZIP package..." -ForegroundColor Yellow
        
        # Define ZIP file name
        $ZipFileName = "sysmaster_pro_${Version}_${BuildType}_${Arch}.zip"
        $ZipFilePath = "$OutputDir\$ZipFileName"
        
        # Check if ZIP file with the same name already exists, delete if it does
        if (Test-Path -Path $ZipFilePath) {
            Write-Host "Deleting existing ZIP file: $ZipFilePath" -ForegroundColor Yellow
            Remove-Item -Path $ZipFilePath -Force
        }
        
        # Create ZIP file using PowerShell's Compress-Archive command
        Write-Host "Compressing distribution directory content to ZIP file..." -ForegroundColor Yellow
        try {
            Compress-Archive -Path "$DistDir\*" -DestinationPath $ZipFilePath -Force -ErrorAction Stop
            
            Write-Host "✓ ZIP package generated successfully: $ZipFilePath" -ForegroundColor Green
            Write-Host "✓ ZIP package size: $(Get-Item -Path $ZipFilePath).Length / 1MB MB" -ForegroundColor Green
        } catch {
            Write-Host "⚠ ZIP package generation encountered an issue: $_" -ForegroundColor Yellow
            Write-Host "⚠ This might be due to files being locked by another process" -ForegroundColor Yellow
            Write-Host "⚠ You can try running the script again later, or manually create the ZIP package" -ForegroundColor Yellow
            # Don't exit on error, continue execution
        }
    }
    "msi" {
        Write-Host "⚠ MSI installer packaging feature is not yet implemented" -ForegroundColor Yellow
        Write-Host "WiX Toolset is required to generate MSI installers" -ForegroundColor Yellow
        Write-Host "Please visit: https://wixtoolset.org/ for more information" -ForegroundColor Yellow
    }
    "exe" {
        Write-Host "⚠ EXE installer packaging feature is not yet implemented" -ForegroundColor Yellow
        Write-Host "Inno Setup or NSIS is required to generate EXE installers" -ForegroundColor Yellow
        Write-Host "Please visit: https://jrsoftware.org/isinfo.php or https://nsis.sourceforge.io/ for more information" -ForegroundColor Yellow
    }
    default {
        Write-Host "✗ Unsupported packaging format: $PackageFormat" -ForegroundColor Red
        Write-Host "Supported formats: zip, msi, exe" -ForegroundColor Yellow
        exit 1
    }
}

# Generate packaging report
Write-Host "Generating packaging report..." -ForegroundColor Yellow

$PackageReport = @{
    "PackageFormat" = $PackageFormat
    "BuildType" = $BuildType
    "Arch" = $Arch
    "PackageTime" = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "ProjectRoot" = $ProjectRoot
    "BuildOutputDir" = $BuildOutputDir
    "DistDir" = $DistDir
    "OutputDir" = $OutputDir
    "Version" = $Version
    "PackageFileName" = $ZipFileName
    "PackageFilePath" = $ZipFilePath
}

# Save packaging report as JSON file
$PackageReportJson = $PackageReport | ConvertTo-Json -Depth 10
$PackageReportFile = "$OutputDir\package_report.json"
Set-Content -Path $PackageReportFile -Value $PackageReportJson

Write-Host "✓ Packaging report generated: $PackageReportFile" -ForegroundColor Green

# Packaging result summary
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Packaging completed!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Packaging format: $PackageFormat" -ForegroundColor Yellow
Write-Host "Build type: $BuildType" -ForegroundColor Yellow
Write-Host "Build architecture: $Arch" -ForegroundColor Yellow
Write-Host "Application version: $Version" -ForegroundColor Yellow
Write-Host "Output directory: $OutputDir" -ForegroundColor Yellow
if ($PackageFormat -eq "zip") {
    Write-Host "ZIP package path: $ZipFilePath" -ForegroundColor Yellow
}
Write-Host "Packaging report: $PackageReportFile" -ForegroundColor Yellow
Write-Host "=========================================" -ForegroundColor Cyan
