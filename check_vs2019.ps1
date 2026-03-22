# Check for VS 2019 or try winget install
$ErrorActionPreference = 'Continue'

Write-Host "=== Checking for VS 2019 ===" -ForegroundColor Cyan

$vs2019Paths = @(
    'E:\Program Files\Microsoft Visual Studio\2019\Community',
    'C:\Program Files\Microsoft Visual Studio\2019\Community',
    'E:\Program Files (x86)\Microsoft Visual Studio\2019\Community',
    'C:\Program Files (x86)\Microsoft Visual Studio\2019\Community'
)

foreach ($path in $vs2019Paths) {
    if (Test-Path $path) {
        Write-Host "Found VS 2019 at: $path" -ForegroundColor Green
        
        # Check for VsDevCmd.bat
        $vsDevCmd = Join-Path $path 'Common7\Tools\VsDevCmd.bat'
        if (Test-Path $vsDevCmd) {
            Write-Host "  VsDevCmd.bat found!" -ForegroundColor Green
        }
    }
}

# Check winget availability
Write-Host "`n=== Checking winget ===" -ForegroundColor Cyan
$winget = Get-Command winget -ErrorAction SilentlyContinue
if ($winget) {
    Write-Host "winget is available" -ForegroundColor Green
    
    # Search for Visual Studio 2019 Build Tools
    Write-Host "`nSearching for VS 2019 Build Tools..." -ForegroundColor Yellow
    # Note: This requires user confirmation, so just list the command
    Write-Host "Run this command to install VS 2019:" -ForegroundColor Cyan
    Write-Host "  winget install Microsoft.VisualStudio.2019.BuildTools --silent --accept-source-agreements --accept-package-agreements" -ForegroundColor White
} else {
    Write-Host "winget is NOT available" -ForegroundColor Yellow
}

# Check choco
Write-Host "`n=== Checking Chocolatey ===" -ForegroundColor Cyan
$choco = Get-Command choco -ErrorAction SilentlyContinue
if ($choco) {
    Write-Host "Chocolatey is available" -ForegroundColor Green
    Write-Host "Run this to install VS 2019:" -ForegroundColor Cyan
    Write-Host "  choco install visualstudio2019buildtools -y" -ForegroundColor White
} else {
    Write-Host "Chocolatey is NOT available" -ForegroundColor Yellow
}
