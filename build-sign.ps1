#!/usr/bin/env pwsh
# Windows application code signing script
# Used to sign Windows applications

param(
    [string]$BuildType = "release",  # Build type: debug, profile, release
    [string]$Arch = "x64",  # Build architecture: x64
    [string]$BuildOutputDir = "",  # Build output directory
    [string]$DistDir = "",  # Distribution directory
    [string]$CertThumbprint = "",  # Certificate thumbprint
    [string]$CertFile = "",  # Certificate file path
    [string]$CertPassword = "",  # Certificate password
    [string]$TimestampServer = "http://timestamp.digicert.com",  # Timestamp server
    [string]$SignToolPath = "",  # signtool.exe path
    [string]$FilesToSign = "*.exe,*.dll"  # File types to sign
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

Write-Host "Starting to sign Windows application..." -ForegroundColor Cyan
Write-Host "Build type: $BuildType" -ForegroundColor Yellow
Write-Host "Build architecture: $Arch" -ForegroundColor Yellow
Write-Host "Build output directory: $BuildOutputDir" -ForegroundColor Yellow
Write-Host "Distribution directory: $DistDir" -ForegroundColor Yellow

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

# Find signtool.exe
if ($SignToolPath -eq "") {
    # Try to find signtool.exe from Windows SDK paths
    $PossiblePaths = @(
        "C:\Program Files (x86)\Windows Kits\10\bin\*\x64\signtool.exe",
        "C:\Program Files (x86)\Windows Kits\11\bin\*\x64\signtool.exe",
        "C:\Program Files\Windows Kits\10\bin\*\x64\signtool.exe",
        "C:\Program Files\Windows Kits\11\bin\*\x64\signtool.exe"
    )
    
    foreach ($Path in $PossiblePaths) {
        $Files = Get-ChildItem -Path $Path -ErrorAction SilentlyContinue
        if ($Files.Count -gt 0) {
            $SignToolPath = $Files[0].FullName
            break
        }
    }
}

# Check if signtool.exe is available
if (-not (Test-Path -Path $SignToolPath)) {
    Write-Host "⚠ signtool.exe not found, cannot sign code" -ForegroundColor Yellow
    Write-Host "Please install Windows SDK or specify the full path to signtool.exe" -ForegroundColor Yellow
    Write-Host "Windows SDK download URL: https://developer.microsoft.com/en-us/windows/downloads/windows-sdk/" -ForegroundColor Yellow
    return
}

Write-Host "Using signtool.exe: $SignToolPath" -ForegroundColor Green

# Check certificate configuration
if ($CertThumbprint -eq "" -and $CertFile -eq "") {
    Write-Host "⚠ No certificate specified, cannot sign code" -ForegroundColor Yellow
    Write-Host "Please use -CertThumbprint or -CertFile parameter to specify a certificate" -ForegroundColor Yellow
    return
}

# Prepare signing command
$SignCommand = "$SignToolPath sign /tr $TimestampServer /td sha256"

# Add certificate parameters
if ($CertThumbprint -ne "") {
    $SignCommand += " /sha1 $CertThumbprint"
} elseif ($CertFile -ne "") {
    $SignCommand += " /f $CertFile"
    if ($CertPassword -ne "") {
        $SignCommand += " /p $CertPassword"
    }
}

# Add other signing options
$SignCommand += " /v"

# Get list of files to sign
$FileTypes = $FilesToSign -split ","
$FilesToSignList = @()

foreach ($FileType in $FileTypes) {
    $Files = Get-ChildItem -Path "$DistDir\$FileType" -Recurse
    $FilesToSignList += $Files
}

if ($FilesToSignList.Count -eq 0) {
    Write-Host "✓ No files found to sign" -ForegroundColor Green
    return
}

Write-Host "Found $($FilesToSignList.Count) files to sign" -ForegroundColor Yellow

# Execute signing command
$SuccessCount = 0
$FailedCount = 0

foreach ($File in $FilesToSignList) {
    Write-Host "Signing: $($File.FullName)" -ForegroundColor Yellow
    
    $CurrentSignCommand = "$SignCommand $($File.FullName)"
    Invoke-Expression $CurrentSignCommand
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Signing successful: $($File.Name)" -ForegroundColor Green
        $SuccessCount++
    } else {
        Write-Host "✗ Signing failed: $($File.Name)" -ForegroundColor Red
        $FailedCount++
    }
}

# Signing result summary
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Code signing completed!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Total files: $($FilesToSignList.Count)" -ForegroundColor Yellow
Write-Host "Successfully signed: $SuccessCount" -ForegroundColor Green
Write-Host "Failed to sign: $FailedCount" -ForegroundColor Red
Write-Host "=========================================" -ForegroundColor Cyan

if ($FailedCount -eq 0) {
    Write-Host "✓ All files signed successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Some files failed to sign, please check logs" -ForegroundColor Red
    exit 1
}
