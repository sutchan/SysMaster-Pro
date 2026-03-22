# Check all available MSVC toolset versions
$ErrorActionPreference = 'Continue'

Write-Host "=== MSVC Toolset Versions ===" -ForegroundColor Cyan

$vcPath = 'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC'
if (Test-Path $vcPath) {
    $versions = Get-ChildItem $vcPath -Directory
    foreach ($v in $versions) {
        Write-Host "`nToolset: $($v.Name)" -ForegroundColor Green
        
        $hostPaths = @('Hostx64\x64', 'Hostx86\x86', 'Hostx64\x86')
        foreach ($hostPath in $hostPaths) {
            $binPath = Join-Path $v.FullName "bin\$hostPath"
            if (Test-Path $binPath) {
                $files = Get-ChildItem $binPath -Filter '*.exe' -ErrorAction SilentlyContinue | Select-Object -First 5
                Write-Host "  $hostPath :"
                if ($files) {
                    $files | ForEach-Object { Write-Host "    - $($_.Name)" }
                } else {
                    Write-Host "    (empty)"
                }
            }
        }
    }
}

# Check Windows SDK versions
Write-Host "`n=== Windows SDK Versions ===" -ForegroundColor Cyan
$sdkRoot = 'E:\Windows Kits\10'
if (Test-Path $sdkRoot) {
    $sdkVersions = Get-ChildItem $sdkRoot -Directory | Where-Object { $_.Name -match '^\d+\.' }
    foreach ($sdk in $sdkVersions) {
        Write-Host "`nSDK: $($sdk.Name)" -ForegroundColor Green
        $binPath = Join-Path $sdk.FullName 'bin\x64'
        if (Test-Path $binPath) {
            $cmake = Get-ChildItem $binPath -Filter 'cmake.exe' -ErrorAction SilentlyContinue
            if ($cmake) {
                Write-Host "  cmake.exe: FOUND" -ForegroundColor Green
            } else {
                Write-Host "  cmake.exe: NOT FOUND" -ForegroundColor Yellow
            }
        }
    }
} else {
    Write-Host "Windows SDK root not found at $sdkRoot" -ForegroundColor Red
}
