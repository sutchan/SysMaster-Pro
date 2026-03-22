# Build script with correct Windows SDK path from registry
$ErrorActionPreference = 'Continue'
$vsPath = 'E:\Program Files\Microsoft Visual Studio\18\Community'

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SysMaster-Pro C Drive Cleaner Build" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Get Windows SDK path from registry
$windowsSdkRoot = 'E:\Windows Kits\10'
Write-Host "[Setup] Windows SDK found at: $windowsSdkRoot" -ForegroundColor Green

# Find the latest SDK version
if (Test-Path $windowsSdkRoot) {
    $sdkVersions = Get-ChildItem $windowsSdkRoot -Directory | Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+$' } | Sort-Object Name -Descending
    if ($sdkVersions) {
        $latestSdk = $sdkVersions[0].Name
        $windowsSdkBin = Join-Path $windowsSdkRoot "bin\$latestSdk\x64"
        Write-Host "[Setup] Using SDK version: $latestSdk" -ForegroundColor Green
        Write-Host "[Setup] SDK bin path: $windowsSdkBin" -ForegroundColor Green
        
        if (Test-Path $windowsSdkBin) {
            $env:Path = "$windowsSdkBin;$env:Path"
            Write-Host "[Setup] Added SDK to PATH" -ForegroundColor Green
        }
    }
}

# Add MSVC to PATH
$msvcBin = 'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x64'
if (Test-Path $msvcBin) {
    $env:Path = "$msvcBin;$env:Path"
    Write-Host "[Setup] Added MSVC to PATH: $msvcBin" -ForegroundColor Green
}

# Set environment variables for Flutter
$env:VSINSTALLDIR = $vsPath
$env:VCINSTALLDIR = Join-Path $vsPath 'VC'
$env:WindowsSdkDir = $windowsSdkRoot

Write-Host "`n[Build] Starting Flutter Windows build..." -ForegroundColor Yellow
flutter build windows --release --target lib\c_drive_cleaner_main.dart

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "BUILD SUCCESSFUL!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    
    # Check for output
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
}
