@echo off

:: 设置 VS 2026 环境变量
set VSINSTALLDIR=E:\Program Files\Microsoft Visual Studio\18\Community
set VCINSTALLDIR=%VSINSTALLDIR%\VC
set MSBuildSDKsPath=%VSINSTALLDIR%\MSBuild\Current\Bin\SdkResolvers\Microsoft.Build.Sdk.WindowsDesktop\1.0.0\tools\net472\x64

:: 添加必要的路径到 PATH
sets PATH=%VSINSTALLDIR%\MSBuild\Current\Bin;%VCINSTALLDIR%\Tools\MSVC\14.40.33807\bin\Hostx64\x64;%PATH%

echo VS 2026 环境变量已设置
echo VSINSTALLDIR: %VSINSTALLDIR%
echo VCINSTALLDIR: %VCINSTALLDIR%

echo 开始构建 C 盘清理工具...
flutter build windows --release -t lib/c_drive_cleaner_main.dart

if %errorlevel% equ 0 (
    echo 构建成功！
    echo 可执行文件位置: build\windows\runner\Release
) else (
    echo 构建失败，请检查错误信息
)

pause