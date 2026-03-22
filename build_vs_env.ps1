# Build script with full VS environment setup
$ErrorActionPreference = 'Continue'

Write-Host "=== Setting up Visual Studio Environment ===" -ForegroundColor Cyan

$vsPath = 'E:\Program Files\Microsoft Visual Studio\18\Community'
$vcVarsAll = Join-Path $vsPath 'VC\Auxiliary\Build\vcvarsall.bat'

if (Test-Path $vcVarsAll) {
    Write-Host "Found vcvarsall.bat: $vcVarsAll" -ForegroundColor Green
    
    # Call vcvarsall.bat to set up the environment
    $envCmd = "& `"$vcVarsAll`" x64 > `$null 2>&1"
    Invoke-Expression $envCmd
    
    # Add MSVC to PATH
    $msvcBin = 'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x64'
    if (Test-Path $msvcBin) {
        $env:Path = "$msvcBin;$env:Path"
        Write-Host "Added MSVC to PATH" -ForegroundColor Green
    }
    
    # Check for cl.exe
    $clPath = Get-Command cl.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
    if ($clPath) {
        Write-Host "Found cl.exe at: $clPath" -ForegroundColor Green
    } else {
        Write-Host "Warning: cl.exe not found in PATH" -ForegroundColor Yellow
    }
} else {
    Write-Host "vcvarsall.bat not found at: $vcVarsAll" -ForegroundColor Red
    exit 1
}

Write-Host "`n=== Building Flutter Windows App ===" -ForegroundColor Cyan
flutter build windows --release --target lib\c_drive_cleaner_main.dart

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n=== Build Successful! ===" -ForegroundColor Green
} else {
    Write-Host "`n=== Build Failed with exit code: $LASTEXITCODE ===" -ForegroundColor Red
}
