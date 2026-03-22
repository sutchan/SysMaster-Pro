param([string]$VsPath = "E:\Program Files\Microsoft Visual Studio\18\Community", [string]$arch = "x64")
$vsVars = "$VsPath\VC\Auxiliary\Build\Microsoft.VCToolsVersion.default.txt"
if (Test-Path $vsVars) {
    $toolsetVersion = Get-Content $vsVars | Select-Object -First 1
    $vcVars = "$VsPath\VC\Tools\MSVC\$toolsetVersion\bin\Host$($arch)\$arch"
    if (Test-Path $vcVars) {
        $env:Path = "$vcVars;$env:Path"
        Write-Host "Added to PATH: $vcVars"
    }
}
$env:VSINSTALLDIR = $VsPath
$env:VCINSTALLDIR = "$VsPath\VC"
flutter build windows --release --target lib\c_drive_cleaner_main.dart
