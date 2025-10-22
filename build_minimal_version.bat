@echo off
setlocal enabledelayedexpansion

REM Batch script to build the minimal version of SysMaster Pro

REM Define paths
set PROJECT_DIR=%~dp0
set LIB_DIR=%PROJECT_DIR%lib
set ORIG_MAIN=%LIB_DIR%\main.dart
set MINIMAL_MAIN=%LIB_DIR%\minimal_main.dart
set TEMP_MAIN=%LIB_DIR%\main.dart.bak
set BUILD_CMD=flutter build windows

REM Check if the minimal main file exists
if not exist "%MINIMAL_MAIN%" (
    echo ERROR: Minimal main file not found at %MINIMAL_MAIN%
    pause
    exit /b 1
)

REM Check if the original main file exists
if not exist "%ORIG_MAIN%" (
    echo WARNING: Original main file not found at %ORIG_MAIN%
    echo Using minimal main file directly...
    goto :build
)

REM Rename original main.dart to main.dart.bak
ren "%ORIG_MAIN%" "main.dart.bak"
if %errorlevel% neq 0 (
    echo ERROR: Failed to rename original main.dart
    pause
    exit /b 1
)

REM Rename minimal_main.dart to main.dart
ren "%MINIMAL_MAIN%" "main.dart"
if %errorlevel% neq 0 (
    echo ERROR: Failed to rename minimal_main.dart
    REM Restore original file
    ren "%TEMP_MAIN%" "main.dart"
    pause
    exit /b 1
)

:build
REM Clean build directory first
flutter clean

REM Build the application
call %BUILD_CMD%
set BUILD_RESULT=%errorlevel%

REM Restore original files
if exist "%TEMP_MAIN%" (
    REM Delete the minimal main.dart
    del "%ORIG_MAIN%"
    REM Rename the backup back to main.dart
    ren "%TEMP_MAIN%" "main.dart"
)

REM Check build result
if %BUILD_RESULT% equ 0 (
    echo SUCCESS: Minimal version built successfully!
    echo You can find the executable at:
    echo %PROJECT_DIR%build\windows\x64\runner\Release\sysmaster_pro.exe
    echo.
    echo Please test this minimal version to see if it runs without errors.
    echo If it runs, the issue is likely related to system interaction code in the original version.
) else (
    echo ERROR: Build failed with exit code %BUILD_RESULT%
)

pause
endlocal
exit /b %BUILD_RESULT%