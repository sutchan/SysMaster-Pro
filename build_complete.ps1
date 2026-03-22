# Build script with complete environment setup
$ErrorActionPreference = 'Continue'
$vsPath = 'E:\Program Files\Microsoft Visual Studio\18\Community'

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SysMaster-Pro C Drive Cleaner Build" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Get Windows SDK path from registry
$windowsSdkRoot = 'E:\Windows Kits\10'
Write-Host "[1/4] Windows SDK root: $windowsSdkRoot" -ForegroundColor Yellow

# Find the latest SDK version
$latestSdk = '10.0.22621.0'
if (Test-Path $windowsSdkRoot) {
    $sdkVersions = Get-ChildItem $windowsSdkRoot -Directory -ErrorAction SilentlyContinue | 
        Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+$' } | 
        Sort-Object Name -Descending
    if ($sdkVersions) {
        $latestSdk = $sdkVersions[0].Name
        Write-Host "    Found SDK version: $latestSdk" -ForegroundColor Green
    }
}

# Add SDK to PATH
$windowsSdkBin = Join-Path $windowsSdkRoot "bin\$latestSdk\x64"
if (Test-Path $windowsSdkBin) {
    $env:Path = "$windowsSdkBin;$env:Path"
    Write-Host "[2/4] Added SDK bin to PATH: $windowsSdkBin" -ForegroundColor Green
}

# Add MSVC to PATH
$msvcBin = 'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x64'
if (Test-Path $msvcBin) {
    $env:Path = "$msvcBin;$env:Path"
    Write-Host "[3/4] Added MSVC to PATH: $msvcBin" -ForegroundColor Green
}

# Set ALL environment variables Flutter might look for
$env:VSINSTALLDIR = $vsPath
$env:VCINSTALLDIR = Join-Path $vsPath 'VC'
$env:WindowsSdkDir = $windowsSdkRoot
$env:WindowsSdkDir_10_0_22621_0 = $windowsSdkRoot
$env:WindowsSDKDir = $windowsSdkRoot
$env:VisualStudioEdition = 'Microsoft Visual Studio Community 2026'
$env:VS170COMNTOOLS = 'E:\Program Files\Microsoft Visual Studio\18\Common7\Tools'

Write-Host "[4/4] Environment variables set" -ForegroundColor Green

# Verify cl.exe is in PATH
$clPath = Get-Command cl.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if ($clPath) {
    Write-Host "`n    Found cl.exe: $clPath" -ForegroundColor Green
} else {
    Write-Host "`n    WARNING: cl.exe not found in PATH!" -ForegroundColor Yellow
}

# Verify cmake (optional but helpful)
$cmakePath = Get-Command cmake.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if ($cmakePath) {
    Write-Host "    Found cmake: $cmakePath" -ForegroundColor Green
} else {
    Write-Host "    Note: cmake not found (optional)" -ForegroundColor Yellow
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Running Flutter Build..." -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Run flutter build
flutter build windows --release --target lib\c_drive_cleaner_main.dart 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "BUILD SUCCESSFUL!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    
    $outputPath = 'E:\Github\SysMaster-Pro\build\windows\x64\runner\Release'
    if (Test-Path $outputPath) {
        $exeFiles = Get-ChildItem $outputPath -Filter '*.exe'
        Write-Host "`nOutput files:" -ForegroundColor Cyan
        $exeFiles | ForEach-Object { Write-Host "  - $($_.FullName)" }
    }
} else {
    Write-Host "`n========================================" -ForegroundColor Red
    Write-Host "BUILD FAILED (exit code: $LASTEXITCODE)" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    
    Write-Host "`n--- Flutter Doctor Output ---" -ForegroundColor Yellow
    flutter doctor -v
}
