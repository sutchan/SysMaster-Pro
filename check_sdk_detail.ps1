# Detailed Windows SDK check
$ErrorActionPreference = 'Continue'

Write-Host "=== Detailed Windows SDK Check ===" -ForegroundColor Cyan

$sdkRoot = 'E:\Windows Kits\10'
Write-Host "SDK Root: $sdkRoot" -ForegroundColor Yellow

if (Test-Path $sdkRoot) {
    Write-Host "`nSDK directories:" -ForegroundColor Yellow
    Get-ChildItem $sdkRoot -Directory | ForEach-Object { 
        Write-Host "  - $($_.Name)" 
    }
    
    # Check each SDK version
    $sdkDirs = Get-ChildItem $sdkRoot -Directory | Where-Object { $_.Name -match '^\d+\.' }
    foreach ($sdk in $sdkDirs) {
        Write-Host "`n=== SDK: $($sdk.Name) ===" -ForegroundColor Green
        
        # Check bin directory
        $binX64 = Join-Path $sdk.FullName 'bin\x64'
        if (Test-Path $binX64) {
            Write-Host "  bin\x64 exists" -ForegroundColor Green
            
            # Check for cmake
            $cmakePath = Join-Path $binX64 'cmake.exe'
            if (Test-Path $cmakePath) {
                Write-Host "    cmake.exe: FOUND" -ForegroundColor Green
            } else {
                # List files
                $files = Get-ChildItem $binX64 -File -ErrorAction SilentlyContinue | Select-Object -First 10
                if ($files) {
                    Write-Host "    Files in bin\x64:"
                    $files | ForEach-Object { Write-Host "      - $($_.Name)" }
                } else {
                    Write-Host "    bin\x64 is empty" -ForegroundColor Yellow
                }
            }
        }
        
        # Check include
        $includePath = Join-Path $sdk.FullName 'include'
        if (Test-Path $includePath) {
            Write-Host "  include exists" -ForegroundColor Green
            Get-ChildItem $includePath -Directory | ForEach-Object {
                Write-Host "    - $($_.Name)"
            }
        }
    }
} else {
    Write-Host "SDK root not found!" -ForegroundColor Red
}

# Also check registry for SDK versions
Write-Host "`n=== Registry SDK Info ===" -ForegroundColor Cyan
$regPath = 'HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots'
if (Test-Path $regPath) {
    $kitsRoot = Get-ItemProperty -Name KitsRoot10 -Path $regPath -ErrorAction SilentlyContinue
    if ($kitsRoot) {
        Write-Host "KitsRoot10: $($kitsRoot.KitsRoot10)" -ForegroundColor Green
    }
}
