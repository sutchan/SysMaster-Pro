$env:VSINSTALLDIR = 'E:\Program Files\Microsoft Visual Studio\18\Community'
$env:VCINSTALLDIR = 'E:\Program Files\Microsoft Visual Studio\18\Community\VC'
$env:VisualStudioEdition = 'Microsoft Visual Studio Community 2026'
$env:VS170COMNTOOLS = 'E:\Program Files\Microsoft Visual Studio\18\Common7\Tools'

$msvcPath = 'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x64'
if (Test-Path $msvcPath) {
    $env:Path = "$msvcPath;$env:Path"
    Write-Host "Added MSVC to PATH: $msvcPath"
}

$windowsSdkPath = 'E:\Program Files (x86)\Windows Kits\10\bin\10.0.22621.0\x64'
if (Test-Path $windowsSdkPath) {
    $env:Path = "$windowsSdkPath;$env:Path"
    Write-Host "Added Windows SDK to PATH: $windowsSdkPath"
}

Write-Host "`n=== Flutter Doctor ===" -ForegroundColor Cyan
flutter doctor -v
