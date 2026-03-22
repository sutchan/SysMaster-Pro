$env:VSINSTALLDIR = 'E:\Program Files\Microsoft Visual Studio\18\Community'
$env:VCINSTALLDIR = 'E:\Program Files\Microsoft Visual Studio\18\Community\VC'
$env:VisualStudioEdition = 'Microsoft Visual Studio Community 2026'
$env:VS170COMNTOOLS = 'E:\Program Files\Microsoft Visual Studio\18\Common7\Tools'

$msvcPath = 'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x64'
if (Test-Path $msvcPath) {
    $env:Path = "$msvcPath;$env:Path"
    Write-Host "Added MSVC to PATH: $msvcPath" -ForegroundColor Green
}

$windowsSdkPath = 'E:\Program Files (x86)\Windows Kits\10\bin\10.0.22621.0\x64'
if (Test-Path $windowsSdkPath) {
    $env:Path = "$windowsSdkPath;$env:Path"
    Write-Host "Added Windows SDK to PATH: $windowsSdkPath" -ForegroundColor Green
} else {
    Write-Host "Windows SDK not found at $windowsSdkPath" -ForegroundColor Yellow
    $sdkPaths = Get-ChildItem 'E:\Program Files (x86)\Windows Kits' -Directory -ErrorAction SilentlyContinue
    if ($sdkPaths) {
        Write-Host "Available Windows SDKs:" -ForegroundColor Yellow
        $sdkPaths | ForEach-Object { Write-Host "  - $($_.FullName)" }
    }
}

Write-Host "`n=== Flutter Build Windows ===" -ForegroundColor Cyan
flutter build windows --release --target lib\c_drive_cleaner_main.dart
