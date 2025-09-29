@echo off
cd /d "%~dp0"
dotnet run -c Release --project SysMasterPro.csproj
echo 按任意键退出...
pause > nul