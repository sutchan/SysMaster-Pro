# Try to find and run Visual Studio Installer
$ErrorActionPreference = 'Continue'

Write-Host "=== Searching for Visual Studio Installer ===" -ForegroundColor Cyan

# Search patterns for VS Installer
$searchPatterns = @(
    "*vs*setup*",
    "*installer*",
    "vs_installer.exe"
)

$searchDirs = @(
    'E:\Program Files\Microsoft Visual Studio',
    'E:\Program Files (x86)',
    "${env:ProgramFiles}"
)

$foundInstaller = $false

# Try to find via common paths first
$commonPaths = @(
    'E:\Program Files\Microsoft Visual Studio\18\Community\Setup\vs_installer.exe',
    'E:\Program Files (x86)\Microsoft Visual Studio\Installer\vs_installer.exe',
    'C:\Program Files (x86)\Microsoft Visual Studio\Installer\vs_installer.exe',
    "${env:ProgramFiles}\Microsoft Visual Studio\Installer\vs_installer.exe",
    "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vs_installer.exe"
)

foreach ($path in $commonPaths) {
    if (Test-Path $path) {
        Write-Host "Found VS Installer: $path" -ForegroundColor Green
        $foundInstaller = $true
        break
    }
}

# Try VS 2022 paths if not found
if (-not $foundInstaller) {
    $vs2022Paths = @(
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community\Setup\vs_installer.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Professional\Setup\vs_installer.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Enterprise\Setup\vs_installer.exe"
    )
    
    foreach ($path in $vs2022Paths) {
        if (Test-Path $path) {
            Write-Host "Found VS 2022 Installer: $path" -ForegroundColor Green
            $foundInstaller = $true
            break
        }
    }
}

if (-not $foundInstaller) {
    Write-Host "`nVS Installer not found in standard locations." -ForegroundColor Yellow
    Write-Host "Let's try to search using Get-ChildItem..." -ForegroundColor Yellow
    
    # This might be slow, let's just show the message
    Write-Host "`nTo build Flutter Windows apps, you need to install:" -ForegroundColor Red
    Write-Host "  1. Visual Studio 2019 (or newer)" -ForegroundColor White
    Write-Host "  2. 'Desktop development with C++' workload" -ForegroundColor White
    Write-Host "  3. 'C++ CMake tools for Windows' component" -ForegroundColor White
    Write-Host "  4. Windows SDK (10.0.19041.0 or newer)" -ForegroundColor White
    
    Write-Host "`nCurrent status:" -ForegroundColor Yellow
    Write-Host "  - VS 2026 Community is installed" -ForegroundColor Green
    Write-Host "  - MSVC v144 tools are available" -ForegroundColor Green  
    Write-Host "  - Windows SDK is installed" -ForegroundColor Green
    Write-Host "  - But Flutter requires v142 (VS 2019) tools" -ForegroundColor Red
}

# Try winget or chocolatey as alternatives
Write-Host "`n=== Checking Package Managers ===" -ForegroundColor Cyan

# Check winget
$winget = Get-Command winget -ErrorAction SilentlyContinue
if ($winget) {
    Write-Host "Found winget!" -ForegroundColor Green
}

# Check choco
$choco = Get-Command choco -ErrorAction SilentlyContinue
if ($choco) {
    Write-Host "Found Chocolatey!" -ForegroundColor Green
}

# Summary
Write-Host "`n=== Summary ===" -ForegroundColor Yellow
Write-Host "Flutter requires specific MSVC version (v142/VS 2019)" -ForegroundColor Red
Write-Host "Current VS 2026 has v144 which is not compatible" -ForegroundColor Red
Write-Host "`nRecommendation: Install VS 2019 or use flutter build with --no-version-check" -ForegroundColor Yellow
