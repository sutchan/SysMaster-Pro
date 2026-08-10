# scripts/build_with_vs2026.ps1 v1.5.1

# 设置 VS 2026 环境变量
# 注意：Flutter 会自动探测已安装的 Visual Studio 工具链，
# 以下变量仅作为兜底，路径需与本机实际安装匹配。
$vsInstallDir = "E:\Program Files\Microsoft Visual Studio\18\Community"
if (Test-Path $vsInstallDir) {
    $env:VSINSTALLDIR = $vsInstallDir
    $env:VCINSTALLDIR = "$vsInstallDir\VC"
    $env:MSVC_VER = "14.40.33807"
    $env:WINDOWS_SDK_VERSION = "10.0.22621.0"

    $msvcBinPath = "$env:VCINSTALLDIR\Tools\MSVC\$env:MSVC_VER\bin\Hostx64\x64"
    $msbuildPath = "$vsInstallDir\MSBuild\Current\Bin"
    $windowsSdkBinPath = "C:\Program Files (x86)\Windows Kits\10\bin\$env:WINDOWS_SDK_VERSION\x64"

    $env:PATH = "$msvcBinPath;$msbuildPath;$windowsSdkBinPath;$env:PATH"
    Write-Host "VS environment variables set: $vsInstallDir"
} else {
    Write-Host "未检测到 VS2026，交由 Flutter 自动探测 Visual Studio 工具链"
}

Write-Host "Getting dependencies..."
flutter pub get

if ($LASTEXITCODE -eq 0) {
    Write-Host "Dependencies obtained successfully"
    Write-Host "Building SysMaster Pro (Windows)..."

    # 使用项目默认入口 lib/main.dart
    flutter build windows --release

    if ($LASTEXITCODE -eq 0) {
        Write-Host "Build successful!"
        Write-Host "Executable location: build\windows\runner\Release"
    } else {
        Write-Host "Build failed, please check error messages"
        exit 1
    }
} else {
    Write-Host "Failed to get dependencies"
    exit 1
}
