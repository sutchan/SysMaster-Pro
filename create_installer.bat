@echo off
setlocal enabledelayedexpansion

REM 设置变量
set APP_NAME=SysMaster Pro
set APP_EXE=SysMasterPro.exe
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

REM 创建安装目录
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"

REM 创建语言目录
if not exist "%INSTALL_DIR%\languages" mkdir "%INSTALL_DIR%\languages"

REM 复制文件
copy /Y "%~dp0%APP_EXE%" "%INSTALL_DIR%"
if exist "%~dp0config.json" copy /Y "%~dp0config.json" "%INSTALL_DIR%"
if exist "%~dp0languages\strings.pot" copy /Y "%~dp0languages\strings.pot" "%INSTALL_DIR%\languages"
if exist "%~dp0languages\strings.en.po" copy /Y "%~dp0languages\strings.en.po" "%INSTALL_DIR%\languages"

REM 创建开始菜单快捷方式
if not exist "%START_MENU%" mkdir "%START_MENU%"
set SHORTCUT_PATH="%START_MENU%\%SHORTCUT_NAME%"
call :CreateShortcut %SHORTCUT_PATH% "%INSTALL_DIR%\%APP_EXE%"

REM 创建桌面快捷方式
set SHORTCUT_PATH="%DESKTOP%\%SHORTCUT_NAME%"
call :CreateShortcut %SHORTCUT_PATH% "%INSTALL_DIR%\%APP_EXE%"

REM 显示完成消息
echo.
echo 安装已完成！
echo 应用程序已安装到：%INSTALL_DIR%
echo 桌面和开始菜单中已创建快捷方式。
echo.
pause
exit /b 0

:CreateShortcut
set SHORTCUT=%~1
set TARGET=%~2

REM 使用PowerShell创建快捷方式
powershell -Command "$WshShell = New-Object -ComObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%SHORTCUT%'); $Shortcut.TargetPath = '%TARGET%'; $Shortcut.WorkingDirectory = '%INSTALL_DIR%'; $Shortcut.Save()"

exit /b 0