@echo off
setlocal

REM Simple batch script to debug Flutter Windows application
set APP_PATH=e:\Dropbox\GitHub\SysMaster-Pro\build\windows\x64\runner\Release\sysmaster_pro.exe
set LOG_FILE=e:\Dropbox\GitHub\SysMaster-Pro\app_debug.log

REM Check if the executable exists
if not exist "%APP_PATH%" (
    echo ERROR: Executable not found at %APP_PATH%
    pause
    exit /b 1
)

REM Display file information
echo Checking application: %APP_PATH%
dir "%APP_PATH%"
echo.

REM Check critical files
cd /d "%~dp0build\windows\x64\runner\Release"
echo Checking critical files in Release directory:
dir

REM Check Flutter assets
echo.
echo Checking Flutter assets:
if exist "data\flutter_assets" (
    echo Flutter assets directory exists
    dir "data\flutter_assets"
) else (
    echo ERROR: Flutter assets directory not found!
)

echo.
echo Press any key to start the application...
pause >nul

REM Try to start the application and capture exit code
start "SysMaster Pro" "%APP_PATH%"
set EXIT_CODE=%errorlevel%

REM Wait a moment and check if the process is running
tasklist | findstr "sysmaster_pro.exe"
if %errorlevel% EQU 0 (
    echo SUCCESS: Application is running!
) else (
    echo WARNING: Application might have exited immediately with code %EXIT_CODE%
    echo Common error codes:
    echo - -1073741819 (0xC0000005): Access violation (memory error)
    echo - 3221225781 (0xC0000135): Missing DLL
)

echo.
echo Debug completed. Please check if the application window appears.
echo If not, try these solutions:
echo 1. Run 'flutter doctor' to check your environment
2. Recompile the application with 'flutter build windows'
3. Check for missing DLL files

pause
endlocal