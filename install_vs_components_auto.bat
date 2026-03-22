@echo off
REM Auto-install required VS components for Flutter Windows build
REM This script must be run as Administrator

echo ========================================
echo SysMaster-Pro - VS Component Installer
echo ========================================
echo.

set VS_INSTALLER=C:\Program Files (x86)\Microsoft Visual Studio\Installer\vs_installer.exe

if not exist "%VS_INSTALLER%" (
    echo ERROR: Visual Studio Installer not found at:
    echo %VS_INSTALLER%
    echo.
    echo Please install Visual Studio 2019 manually and try again.
    pause
    exit /b 1
)

echo Found Visual Studio Installer
echo.

REM Try to install the required components
echo Attempting to install required components...
echo.

REM These are the components needed for Flutter Windows:
REM - Microsoft.VisualStudio.Workload.VCTools (C++ desktop workload)
REM - Microsoft.VisualStudio.Component.VC.Tools.x86.x64 (MSVC v142)
REM - Microsoft.VisualStudio.Component.Windows11SDK.22621 (Windows SDK)

echo The installer will open. Please complete the following steps:
echo 1. In the Workloads tab, select "Desktop development with C++"
echo 2. In the Individual components tab, ensure these are checked:
echo    - "MSVC v142 - VS 2019 C++ x64/x86 build tools"
echo    - "C++ CMake tools for Windows"
echo    - "Windows 10 SDK (10.0.19041.0 or newer)"
echo 3. Click Modify to install
echo.

echo Press any key to open Visual Studio Installer...
pause > nul

REM Open the installer
start "" "%VS_INSTALLER%" --passive --norestart --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 --add Microsoft.VisualStudio.Component.Windows11SDK.22621

echo.
echo After installation is complete, run:
echo   flutter build windows --release --target lib\c_drive_cleaner_main.dart
echo.

pause
