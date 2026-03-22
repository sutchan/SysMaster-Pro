# Find Visual Studio Installer
Write-Host "=== Searching for Visual Studio Installer ===" -ForegroundColor Cyan

# Search in common locations
$searchPaths = @(
    'E:\Program Files\Microsoft Visual Studio',
    'E:\Program Files (x86)\Microsoft Visual Studio',
    'C:\Program Files\Microsoft Visual Studio',
    "${env:LocalAppData}\Microsoft\VisualStudio"
)

foreach ($searchPath in $searchPaths) {
    if (Test-Path $searchPath) {
        Write-Host "`nSearching in: $searchPath" -ForegroundColor Yellow
        $result = Get-ChildItem -Path $searchPath -Recurse -Filter "vs_*_setup.exe" -ErrorAction SilentlyContinue | Select-Object -First 3
        if ($result) {
            $result | ForEach-Object { Write-Host "  Found: $($_.FullName)" -ForegroundColor Green }
        }
        
        # Also check for vs_installer
        $installer = Get-ChildItem -Path $searchPath -Recurse -Filter "*installer*.exe" -ErrorAction SilentlyContinue | Select-Object -First 5
        if ($installer) {
            Write-Host "  Installer candidates:" -ForegroundColor Yellow
            $installer | ForEach-Object { Write-Host "    - $($_.Name)" }
        }
    }
}

# Search registry for installer location
Write-Host "`n=== Registry Search ===" -ForegroundColor Cyan
$regPaths = @(
    'HKLM:\SOFTWARE\Microsoft\VisualStudio\SxS\VS7',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\VisualStudio\SxS\VS7'
)
foreach ($regPath in $regPaths) {
    if (Test-Path $regPath) {
        Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue | Get-Member -MemberType NoteProperty | ForEach-Object {
            $name = $_.Name
            if ($name -notlike 'PS*') {
                $value = (Get-ItemProperty -Path $regPath -Name $name -ErrorAction SilentlyContinue).$name
                Write-Host "$name = $value" -ForegroundColor Green
            }
        }
    }
}
