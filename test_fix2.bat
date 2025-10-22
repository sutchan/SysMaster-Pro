@echo off
REM 简单的测试脚本，启动修复后的SysMaster Pro应用程序
cd /d e:\Dropbox\GitHub\SysMaster-Pro\build\windows\x64\runner\Release
echo 正在启动SysMaster Pro应用程序...
sysmaster_pro.exe
if %errorlevel% neq 0 (
echo 应用程序启动失败，错误码: %errorlevel%
pause
)