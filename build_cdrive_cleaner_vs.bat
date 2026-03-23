@echo off
REM Enhanced Visual Studio detection with dynamic path resolution

REM Method 1: Check VSINSTALLDIR environment variable (highest priority)
if defined VSINSTALLDIR (
    if exist "%VSINSTALLDIR%Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=%VSINSTALLDIR%Common7\Tools\VsDevCmd.bat"
        goto :found_vs
    )
)

REM Method 2: Check VS*COMNTOOLS environment variables (VS 2017-2022)
REM Note: VS 2017-2022 all use VS170COMNTOOLS
if defined VS170COMNTOOLS (
    set "VSCMD=%VS170COMNTOOLS%..\..\Common7\Tools\VsDevCmd.bat"
    if exist "%VSCMD%" (
        goto :found_vs
    )
    REM Try alternative path format
    set "VSCMD=%VS170COMNTOOLS%VsDevCmd.bat"
    if exist "%VSCMD%" (
        goto :found_vs
    )
)

REM Method 3: Try vswhere.exe (Visual Studio locator tool)
where vswhere >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Warning: vswhere.exe not found, skipping VS detection method 3
    goto :check_common_paths
)
for /f "delims=" %%i in ('vswhere -latest -property installationPath -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 2^>nul') do (
    if exist "%%i\Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=%%i\Common7\Tools\VsDevCmd.bat"
        goto :found_vs
    )
)

:check_common_paths
REM Method 4: Check common installation paths (fallback)
set "VSCMD="
for %%p in (
    "%ProgramFiles%\Microsoft Visual Studio\2022\Enterprise"
    "%ProgramFiles%\Microsoft Visual Studio\2022\Professional"
    "%ProgramFiles%\Microsoft Visual Studio\2022\Community"
    "%ProgramFiles%\Microsoft Visual Studio\2019\Enterprise"
    "%ProgramFiles%\Microsoft Visual Studio\2019\Professional"
    "%ProgramFiles%\Microsoft Visual Studio\2019\Community"
    "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\Enterprise"
    "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\Professional"
    "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\Community"
    "%ProgramFiles(x86)%\Microsoft Visual Studio\2019\Enterprise"
    "%ProgramFiles(x86)%\Microsoft Visual Studio\2019\Professional"
    "%ProgramFiles(x86)%\Microsoft Visual Studio\2019\Community"
    "E:\Program Files\Microsoft Visual Studio\2022\Enterprise"
    "E:\Program Files\Microsoft Visual Studio\2022\Professional"
    "E:\Program Files\Microsoft Visual Studio\2022\Community"
    "E:\Program Files\Microsoft Visual Studio\2019\Community"
    "E:\Program Files (x86)\Microsoft Visual Studio\2022\Community"
    "E:\Program Files (x86)\Microsoft Visual Studio\2019\Community"
) do (
    if exist "%%p\Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=%%p\Common7\Tools\VsDevCmd.bat"
        goto :found_vs
    )
)

REM No Visual Studio found
echo Error: Cannot find Visual Studio installation
echo Please ensure Visual Studio is installed with C++ desktop development workload
exit /b 1

:found_vs
echo Found Visual Studio at: %VSCMD%

call "%VSCMD%" -arch=x64
flutter build windows --release --target lib\c_drive_cleaner_main.dart
