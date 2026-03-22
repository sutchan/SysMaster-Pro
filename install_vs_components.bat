@echo off
echo ============================================
echo   C盘清理工具 - Visual Studio 组件安装
echo ============================================
echo.
echo 当前缺少以下组件:
echo   1. C++ CMake tools for Windows
echo   2. Windows 10 SDK
echo.
echo 请按照以下步骤安装:
echo.
echo 方法1: 通过Visual Studio Installer
echo   1. 打开 "Visual Studio Installer"
echo   2. 点击 "修改" 针对 Visual Studio Community 2026
echo   3. 切换到 "单个组件" 标签
echo   4. 搜索并勾选:
echo      - "C++ CMake tools for Windows"
echo      - "Windows 10 SDK (10.0.19041.0)" 或更高版本
echo   5. 点击 "修改" 按钮
echo.
echo 方法2: 直接下载安装
echo   1. 下载 Windows SDK:
echo      https://developer.microsoft.com/en-us/windows/downloads/windows-sdk/
echo   2. 下载 CMake:
echo      https://cmake.org/download/
echo.
echo 安装完成后，请重新运行此窗口并执行:
echo   flutter build windows --release --target lib\c_drive_cleaner_main.dart
echo.
pause
