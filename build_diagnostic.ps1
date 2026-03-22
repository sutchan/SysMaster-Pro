# Comprehensive build script with detailed diagnostics
$ErrorActionPreference = 'Continue'
$vsPath = 'E:\Program Files\Microsoft Visual Studio\18\Community'

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SysMaster-Pro C Drive Cleaner Build" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Check VS Installation
Write-Host "[1/5] Checking Visual Studio installation..." -ForegroundColor Yellow
if (Test-Path $vsPath) {
    Write-Host "  Found VS at: $vsPath" -ForegroundColor Green
    
    $vcToolsPath = Join-Path $vsPath 'VC\Tools\MSVC'
    if (Test-Path $vcToolsPath) {
        $msvcVersions = Get-ChildItem $vcToolsPath -Directory
        Write-Host "  MSVC versions found:" -ForegroundColor Green
        $msvcVersions | ForEach-Object { Write-Host "    - $($_.Name)" }
    }
} else {
    Write-Host "  ERROR: VS not found at $vsPath" -ForegroundColor Red
    exit 1
}

# Step 2: Check for compiler
Write-Host "`n[2/5] Checking for C++ compiler..." -ForegroundColor Yellow
$clPaths = @(
    'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x64\cl.exe',
    'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx86\x86\cl.exe'
)
$clFound = $false
foreach ($clPath in $clPaths) {
    if (Test-Path $clPath) {
        Write-Host "  Found cl.exe at: $clPath" -ForegroundColor Green
        $clFound = $true
        break
    }
}
if (-not $clFound) {
    Write-Host "  WARNING: cl.exe not found" -ForegroundColor Yellow
}

# Step 3: Check Windows SDK
Write-Host "`n[3/5] Checking Windows SDK..." -ForegroundColor Yellow
$sdkPaths = @(
    'E:\Program Files (x86)\Windows Kits\10',
    'C:\Program Files (x86)\Windows Kits\10'
)
$sdkFound = $false
foreach ($sdkPath in $sdkPaths) {
    if (Test-Path $sdkPath) {
        Write-Host "  Found Windows SDK at: $sdkPath" -ForegroundColor Green
        $sdkVersions = Get-ChildItem $sdkPath -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+$' }
        if ($sdkVersions) {
            Write-Host "  Available SDK versions:" -ForegroundColor Green
            $sdkVersions | ForEach-Object { Write-Host "    - $($_.Name)" }
        }
        $sdkFound = $true
        break
    }
}
if (-not $sdkFound) {
    Write-Host "  ERROR: Windows SDK not found!" -ForegroundColor Red
    Write-Host "  This is required for Flutter Windows builds" -ForegroundColor Red
}

# Step 4: Setup environment
Write-Host "`n[4/5] Setting up build environment..." -ForegroundColor Yellow
$env:VSINSTALLDIR = $vsPath
$env:VCINSTALLDIR = Join-Path $vsPath 'VC'

# Add MSVC to PATH
$msvcBin = 'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x64'
if (Test-Path $msvcBin) {
    $env:Path = "$msvcBin;$env:Path"
    Write-Host "  Added MSVC to PATH" -ForegroundColor Green
}

# Step 5: Run Flutter build
Write-Host "`n[5/5] Building Flutter Windows app..." -ForegroundColor Yellow

# Try running with verbose flutter output
$flutterOutput = flutter build windows --release --target lib\c_drive_cleaner_main.dart 2>&1 | Out-String

Write-Host "`n--- Flutter Build Output ---" -ForegroundColor Cyan
Write-Host $flutterOutput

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
    
    Write-Host "`nPossible solutions:" -ForegroundColor Yellow
    Write-Host "1. Install Windows SDK via Visual Studio Installer" -ForegroundColor White
    Write-Host "2. Install 'Desktop development with C++' workload" -ForegroundColor White
}
