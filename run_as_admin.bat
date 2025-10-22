@echo off
setlocal enabledelayedexpansion

REM Batch script to run Flutter Windows application as administrator
set APP_PATH=e:\Dropbox\GitHub\SysMaster-Pro\build\windows\x64\runner\Release\sysmaster_pro.exe

REM Check if the executable exists
if not exist "%APP_PATH%" (
    echo ERROR: Executable not found at %APP_PATH%
    pause
    exit /b 1
)

REM Check if we are already running as administrator
NET SESSION >nul 2>&1
if %errorLevel% == 0 (
    echo Running with administrator privileges...
    goto :run_app
) else (
    echo Requesting administrator privileges...
    REM Re-launch the script as administrator
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:run_app
REM Change to the application directory
cd /d "%~dp0build\windows\x64\runner\Release"

REM Try to run the application with environment variables set
set PATH=%PATH%;%WINDIR%\System32
set FLUTTER_BUILD_MODE=release
set FLUTTER_WINDOWS_EMBEDDER=flutter_windows.dll

REM Display environment information
echo Application: %APP_PATH%
echo Current directory: %CD%
echo PATH: %PATH%
echo.

REM Try to run the application and wait for it
echo Starting application...
start /wait "SysMaster Pro" "%APP_PATH%"

REM Get the exit code
set EXIT_CODE=%errorlevel%
echo Application exited with code: %EXIT_CODE%

REM Interpret common exit codes
if %EXIT_CODE% EQU -1073741819 (
    echo ERROR: Access violation (0xC0000005) - This usually indicates a memory access error or missing DLL
) else if %EXIT_CODE% EQU 3221225781 (
    echo ERROR: Missing DLL (0xC0000135) - A required DLL file is missing
) else if %EXIT_CODE% EQU 0 (
    echo SUCCESS: Application exited normally
) else (
    echo WARNING: Application exited with unknown error code
)

echo.
echo Possible solutions:
1. Run 'flutter doctor' to check your Flutter environment
2. Try rebuilding with 'flutter clean && flutter build windows'
3. Check for Windows updates
4. Disable antivirus temporarily to see if it's blocking the application

pause
exit /b %EXIT_CODE%