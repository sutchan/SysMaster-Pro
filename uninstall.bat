@echo off
setlocal enabledelayedexpansion

REM 设置变量
set APP_NAME=SysMaster Pro
set INSTALL_DIR=%ProgramFiles%\%APP_NAME%
set SHORTCUT_NAME=%APP_NAME%.lnk
set DESKTOP=%USERPROFILE%\Desktop
set START_MENU=%APPDATA%\Microsoft\Windows\Start Menu\Programs\%APP_NAME%

REM 检查是否以管理员权限运行
NET SESSION >nul 2>&1
if %errorLevel% neq 0 (
    echo 请以管理员权限运行此脚本！
    pause
    exit /b 1
)

REM 确认卸载
choice /C YN /M "确定要卸载 %APP_NAME% 吗？"
if %errorLevel% neq 1 (
    echo 卸载已取消。
    pause
    exit /b 0
)

REM 删除快捷方式
del /F /Q "%START_MENU%\%SHORTCUT_NAME%"
del /F /Q "%DESKTOP%\%SHORTCUT_NAME%"

REM 删除开始菜单文件夹
rmdir /S /Q "%START_MENU%"

REM 删除安装目录
rmdir /S /Q "%INSTALL_DIR%"

REM 显示完成消息
echo.
echo 卸载已完成！
echo %APP_NAME% 已从系统中移除。
echo.
pause
exit /b 0