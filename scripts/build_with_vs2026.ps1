# 设置 VS 2026 环境变量
$env:VSINSTALLDIR = "E:\Program Files\Microsoft Visual Studio\18\Community"
$env:VCINSTALLDIR = "$env:VSINSTALLDIR\VC"
$env:MSVC_VER = "14.40.33807"
$env:WINDOWS_SDK_VERSION = "10.0.22621.0"

# 添加必要的路径到 PATH
$msvcBinPath = "$env:VCINSTALLDIR\Tools\MSVC\$env:MSVC_VER\bin\Hostx64\x64"
$msbuildPath = "$env:VSINSTALLDIR\MSBuild\Current\Bin"
$windowsSdkBinPath = "C:\Program Files (x86)\Windows Kits\10\bin\$env:WINDOWS_SDK_VERSION\x64"

$env:PATH = "$msvcBinPath;$msbuildPath;$windowsSdkBinPath;$env:PATH"

Write-Host "VS 2026 environment variables set"
Write-Host "VSINSTALLDIR: $env:VSINSTALLDIR"
Write-Host "VCINSTALLDIR: $env:VCINSTALLDIR"
Write-Host "MSVC_VER: $env:MSVC_VER"
Write-Host "PATH updated with MSVC and Windows SDK paths"

Write-Host "Cleaning project..."
Remove-Item -Recurse -Force .dart_tool, build, pubspec.lock -ErrorAction SilentlyContinue

Write-Host "Getting dependencies..."
flutter pub get

if ($LASTEXITCODE -eq 0) {
    Write-Host "Dependencies obtained successfully"
    Write-Host "Building C drive cleaner tool..."
    
    # 尝试构建
    flutter build windows --release -t lib/c_drive_cleaner_main.dart
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Build successful!"
        Write-Host "Executable location: build\windows\runner\Release"
    } else {
        Write-Host "Build failed, please check error messages"
    }
} else {
    Write-Host "Failed to get dependencies"
}
