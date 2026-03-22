# Create symlinks to make v142 tools available
$ErrorActionPreference = 'Continue'

$vsPath = 'E:\Program Files\Microsoft Visual Studio\18\Community'
$vcToolsPath = Join-Path $vsPath 'VC\Tools\MSVC'

Write-Host "=== Creating MSVC v142 Simulation ===" -ForegroundColor Cyan

# Create v142 directory that points to v144
$v142Path = Join-Path $vcToolsPath '14.29.30133'
$v144Path = Join-Path $vcToolsPath '14.44.35207'

if (Test-Path $v144Path) {
    Write-Host "Source (v144): $v144Path" -ForegroundColor Green
    
    # Instead of symlink, let's create a batch file that sets up the environment
    $batchContent = @"
@echo off
REM Simulate MSVC v142 (VS 2019) using v144 tools
set VCToolsVersion=14.44.35207
set MSVC_Dir=$v144Path
set Include=$v144Path\include\windows.sdk.inc;$v144Path\include\windows.ucrt.inc;$v144Path\include\um;$v144Path\include\shared
set Lib=$v144Path\lib\x64;sdk
echo Using MSVC v144 as v142 simulation
"@
    
    $batchPath = Join-Path $vcToolsPath 'v142_setup.bat'
    Set-Content -Path $batchPath -Value $batchContent -Encoding ASCII
    Write-Host "Created setup batch: $batchPath" -ForegroundColor Green
}

# Check what's in the SDK include
Write-Host "`n=== Checking SDK Include ===" -ForegroundColor Cyan
$sdkInclude = 'E:\Windows Kits\10\Include'
if (Test-Path $sdkInclude) {
    Get-ChildItem $sdkInclude -Directory | ForEach-Object {
        Write-Host "  - $($_.Name)"
    }
}

# Check if um/Windows.h exists
$windowsH = 'E:\Windows Kits\10\Include\10.0.26100.0\um\Windows.h'
if (Test-Path $windowsH) {
    Write-Host "`nWindows.h found: $windowsH" -ForegroundColor Green
} else {
    # Try other versions
    $sdkIncludeDirs = Get-ChildItem $sdkInclude -Directory
    foreach ($dir in $sdkIncludeDirs) {
        $testPath = Join-Path $dir.FullName 'um\Windows.h'
        if (Test-Path $testPath) {
            Write-Host "Windows.h found: $testPath" -ForegroundColor Green
            break
        }
    }
}

Write-Host "`n=== Summary ===" -ForegroundColor Cyan
Write-Host "VS Path: $vsPath" -ForegroundColor Yellow
Write-Host "VC Tools: $vcToolsPath" -ForegroundColor Yellow
Write-Host "SDK Root: E:\Windows Kits\10" -ForegroundColor Yellow

# List what's available in MSVC
Write-Host "`nAvailable MSVC versions:" -ForegroundColor Yellow
Get-ChildItem $vcToolsPath -Directory | ForEach-Object {
    Write-Host "  - $($_.Name)"
}
