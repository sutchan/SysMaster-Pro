@echo off
REM scripts/build_with_vs2026.bat v1.5.1
REM 构建 SysMaster Pro (Windows)
REM 注意：Flutter 会自动探测已安装的 Visual Studio 工具链，
REM 仅在 Flutter 无法自动定位时手动设置以下变量，并改为本机实际路径。

set VSINSTALLDIR=E:\Program Files\Microsoft Visual Studio\18\Community
if exist "%VSINSTALLDIR%" (
    set VCINSTALLDIR=%VSINSTALLDIR%\VC
    set PATH=%VSINSTALLDIR%\MSBuild\Current\Bin;%VCINSTALLDIR%\Tools\MSVC\14.40.33807\bin\Hostx64\x64;%PATH%
    echo VS environment set: %VSINSTALLDIR%
) else (
    echo 未检测到 VS2026，交由 Flutter 自动探测工具链
)

echo 获取依赖...
flutter pub get
if errorlevel 1 (
    echo 依赖获取失败
    exit /b 1
)

echo 开始构建 SysMaster Pro (Windows)...
REM 使用项目默认入口 lib/main.dart
flutter build windows --release
if errorlevel 1 (
    echo 构建失败，请检查错误信息
    exit /b 1
)

echo 构建成功！
echo 可执行文件位置: build\windows\runner\Release
