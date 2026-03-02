@echo off

rem 构建 C 盘清理工具独立可执行文件
rem 版本: 1.0.0
rem 日期: 2026-03-02

set OUTPUT_DIR=".\dist\c_drive_cleaner"

rem 检查 Flutter 是否可用
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误: 未找到 Flutter SDK，请确保 Flutter 已安装并添加到系统 PATH
    pause
    exit /b 1
)

rem 创建输出目录
if not exist %OUTPUT_DIR% (
    mkdir %OUTPUT_DIR%
)

echo 开始构建 C 盘清理工具...
echo ============================

rem 切换到项目目录
cd /d %~dp0

rem 使用 Flutter 构建 Windows 应用
flutter build windows --release --target lib\c_drive_cleaner_main.dart

if %errorlevel% neq 0 (
    echo 构建失败！
    pause
    exit /b 1
)

echo 构建成功！

rem 复制构建产物到输出目录
xcopy /E /I /Y "build\windows\runner\Release" "%OUTPUT_DIR%"

echo 构建产物已复制到: %OUTPUT_DIR%
echo ============================
echo C 盘清理工具构建完成！
pause
