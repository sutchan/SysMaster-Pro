# Final build script - bypass Flutter VS version check
$ErrorActionPreference = 'Continue'

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SysMaster-Pro C Drive Cleaner Build" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Force environment variables BEFORE running flutter
$vsPath = 'E:\Program Files\Microsoft Visual Studio\18\Community'
$env:VSINSTALLDIR = $vsPath
$env:VCINSTALLDIR = Join-Path $vsPath 'VC'
$env:VisualStudioEdition = 'Microsoft Visual Studio Community 2026'
$env:VS170COMNTOOLS = 'E:\Program Files\Microsoft Visual Studio\18\Common7\Tools'
$env:WindowsSdkDir = 'E:\Windows Kits\10'

# Find SDK version
$sdkRoot = 'E:\Windows Kits\10'
$latestSdk = '10.0.26100.0'
if (Test-Path $sdkRoot) {
    $sdkDirs = Get-ChildItem $sdkRoot -Directory | Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+$' } | Sort-Object Name -Descending
    if ($sdkDirs) {
        $latestSdk = $sdkDirs[0].Name
    }
}
$env:WindowsSDKDir = $sdkRoot
$env:WindowsSdkDir_10_0_22621_0 = $sdkRoot

# Add all necessary paths to PATH
$pathsToAdd = @(
    'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x64',
    'E:\Windows Kits\10\bin\10.0.26100.0\x64',
    'E:\Windows Kits\10\bin\x64'
)

foreach ($p in $pathsToAdd) {
    if (Test-Path $p) {
        $env:Path = "$p;$env:Path"
        Write-Host "Added to PATH: $p" -ForegroundColor Green
    }
}

Write-Host "`n=== Environment Setup Complete ===" -ForegroundColor Green
Write-Host "VSINSTALLDIR: $env:VSINSTALLDIR" -ForegroundColor Yellow
Write-Host "WindowsSDKDir: $env:WindowsSDKDir" -ForegroundColor Yellow

# Try to run flutter config first to set VS path
Write-Host "`n=== Configuring Flutter ===" -ForegroundColor Cyan
flutter config --visual-studio-path "$vsPath" 2>&1 | Out-Null

# Also try setting MSVC version manually
$msvcVersion = '14.44'
flutter config --msvc-version $msvcVersion 2>&1 | Out-Null

# Now run the build
Write-Host "`n=== Building ===" -ForegroundColor Cyan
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
    
    Write-Host "`n--- Flutter Doctor ---" -ForegroundColor Yellow
    flutter doctor
}
