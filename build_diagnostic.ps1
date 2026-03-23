# Comprehensive build script with detailed diagnostics
$ErrorActionPreference = 'Continue'

# Dynamic detection of Visual Studio installation
function Get-VisualStudioPath {
    # Method 1: Check VSINSTALLDIR environment variable
    if ($env:VSINSTALLDIR) {
        $vsPath = $env:VSINSTALLDIR
        if (Test-Path $vsPath) {
            return $vsPath
        }
    }
    
    # Method 2: Check VS*COMNTOOLS environment variables (VS 2017+)
    $comnTools = Get-ChildItem Env: | Where-Object { $_.Name -match '^VS\d+COMNTOOLS$' }
    foreach ($tool in $comnTools) {
        $vsPath = Join-Path $tool.Value "..\.."
        if (Test-Path $vsPath) {
            return (Resolve-Path $vsPath).Path
        }
    }
    
    # Method 3: Use vswhere.exe to find VS installation
    $vswherePath = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path $vswherePath) {
        $latestVs = & $vswherePath -latest -property installationPath -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64
        if ($latestVs -and (Test-Path $latestVs)) {
            return $latestVs
        }
    }
    
    # Method 4: Check common installation paths
    $commonPaths = @(
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Enterprise",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Professional",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community",
        "${env:ProgramFiles}\Microsoft Visual Studio\2019\Enterprise",
        "${env:ProgramFiles}\Microsoft Visual Studio\2019\Professional",
        "${env:ProgramFiles}\Microsoft Visual Studio\2019\Community",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\Enterprise",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\Professional",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\Community",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2019\Enterprise",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2019\Professional",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2019\Community"
    )
    
    foreach ($path in $commonPaths) {
        if (Test-Path $path) {
            return $path
        }
    }
    
    return $null
}

# Dynamic detection of MSVC version
function Get-MSVCPath {
    param([string]$vsPath)
    
    $vcToolsPath = Join-Path $vsPath 'VC\Tools\MSVC'
    if (-not (Test-Path $vcToolsPath)) {
        return $null
    }
    
    # Get all MSVC versions and sort by version number (descending)
    $msvcVersions = Get-ChildItem $vcToolsPath -Directory | Sort-Object { [version]$_.Name } -Descending
    if ($msvcVersions.Count -eq 0) {
        return $null
    }
    
    # Return the latest version path
    $latestMsvc = $msvcVersions[0].Name
    Write-Host "  Using latest MSVC version: $latestMsvc" -ForegroundColor Cyan
    
    return @{
        Version = $latestMsvc
        BasePath = Join-Path $vcToolsPath $latestMsvc
    }
}

# Dynamic detection of compiler
function Get-CompilerPath {
    param([string]$msvcBasePath)
    
    $architectures = @('Hostx64\x64', 'Hostx64\x86', 'Hostx86\x64', 'Hostx86\x86')
    
    foreach ($arch in $architectures) {
        $clPath = Join-Path $msvcBasePath "bin\$arch\cl.exe"
        if (Test-Path $clPath) {
            return @{
                Path = (Split-Path $clPath -Parent)
                Architecture = $arch
            }
        }
    }
    
    return $null
}

# Detect VS installation
$vsPath = Get-VisualStudioPath

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SysMaster-Pro C Drive Cleaner Build" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Check VS Installation
Write-Host "[1/5] Checking Visual Studio installation..." -ForegroundColor Yellow
if ($vsPath) {
    Write-Host "  Found VS at: $vsPath" -ForegroundColor Green
    
    $vcToolsPath = Join-Path $vsPath 'VC\Tools\MSVC'
    if (Test-Path $vcToolsPath) {
        $msvcVersions = Get-ChildItem $vcToolsPath -Directory
        Write-Host "  MSVC versions found:" -ForegroundColor Green
        $msvcVersions | ForEach-Object { Write-Host "    - $($_.Name)" }
    }
} else {
    Write-Host "  ERROR: Visual Studio not found!" -ForegroundColor Red
    Write-Host "  Please install Visual Studio with C++ desktop development workload" -ForegroundColor Red
    exit 1
}

# Step 2: Check for compiler (dynamic detection)
Write-Host "`n[2/5] Checking for C++ compiler..." -ForegroundColor Yellow
$msvcInfo = Get-MSVCPath -vsPath $vsPath
if ($msvcInfo) {
    $compilerInfo = Get-CompilerPath -msvcBasePath $msvcInfo.BasePath
    if ($compilerInfo) {
        Write-Host "  Found cl.exe at: $($compilerInfo.Path)" -ForegroundColor Green
        Write-Host "  Architecture: $($compilerInfo.Architecture)" -ForegroundColor Green
    } else {
        Write-Host "  WARNING: cl.exe not found in MSVC $($msvcInfo.Version)" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ERROR: MSVC not found" -ForegroundColor Red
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

# Add MSVC to PATH (dynamic)
if ($compilerInfo) {
    $env:Path = "$($compilerInfo.Path);$env:Path"
    Write-Host "  Added MSVC to PATH" -ForegroundColor Green
} elseif ($msvcInfo) {
    # Try default Hostx64\x64 path
    $defaultMsvcBin = Join-Path $msvcInfo.BasePath 'bin\Hostx64\x64'
    if (Test-Path $defaultMsvcBin) {
        $env:Path = "$defaultMsvcBin;$env:Path"
        Write-Host "  Added MSVC to PATH" -ForegroundColor Green
    }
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
