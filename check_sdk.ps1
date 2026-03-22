# Check Windows SDK installation via registry
Write-Host "Checking Windows SDK via Registry..." -ForegroundColor Cyan

# Check 64-bit registry
$sdk64 = Get-ItemProperty -Path 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows Kits\Installed Roots' -ErrorAction SilentlyContinue
if ($sdk64) {
    Write-Host "Found Windows SDK (64-bit):" -ForegroundColor Green
    $sdk64 | Get-Member -MemberType NoteProperty | ForEach-Object {
        Write-Host "  $($_.Name): $($sdk64.($_.Name))"
    }
}

# Check 32-bit registry
$sdk32 = Get-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots' -ErrorAction SilentlyContinue
if ($sdk32) {
    Write-Host "Found Windows SDK (32-bit):" -ForegroundColor Green
    $sdk32 | Get-Member -MemberType NoteProperty | ForEach-Object {
        Write-Host "  $($_.Name): $($sdk32.($_.Name))"
    }
}

# Check common SDK paths
Write-Host "`nChecking common SDK paths..." -ForegroundColor Cyan
$paths = @(
    'C:\Program Files (x86)\Windows Kits\10',
    'C:\Program Files\Windows Kits\10',
    'E:\Program Files (x86)\Windows Kits\10',
    'E:\Program Files\Windows Kits\10'
)
foreach ($p in $paths) {
    if (Test-Path $p) {
        Write-Host "Found: $p" -ForegroundColor Green
    }
}

# Try to find cmake via VS where it might be installed
Write-Host "`nSearching for CMake..." -ForegroundColor Cyan
$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if ($cmake) {
    Write-Host "Found CMake: $($cmake.Source)" -ForegroundColor Green
} else {
    Write-Host "CMake not found in PATH" -ForegroundColor Yellow
}
