@echo off
REM 使用环境变量查找Visual Studio
if defined VSINSTALLDIR (
    set "VSCMD=%VSINSTALLDIR%Common7\Tools\VsDevCmd.bat"
) else if defined VS170COMNTOOLS (
    set "VSCMD=%VS170COMNTOOLS%..\..\Common7\Tools\VsDevCmd.bat"
) else (
    REM 尝试常见安装路径
    if exist "E:\Program Files\Microsoft Visual Studio\18\Community\Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=E:\Program Files\Microsoft Visual Studio\18\Community\Common7\Tools\VsDevCmd.bat"
    ) else if exist "E:\Program Files\Microsoft Visual Studio\2022\Community\Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=E:\Program Files\Microsoft Visual Studio\2022\Community\Common7\Tools\VsDevCmd.bat"
    ) else if exist "E:\Program Files\Microsoft Visual Studio\2022\Professional\Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=E:\Program Files\Microsoft Visual Studio\2022\Professional\Common7\Tools\VsDevCmd.bat"
    ) else if exist "E:\Program Files\Microsoft Visual Studio\2022\Enterprise\Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=E:\Program Files\Microsoft Visual Studio\2022\Enterprise\Common7\Tools\VsDevCmd.bat"
    ) else if exist "E:\Program Files (x86)\Microsoft Visual Studio\2022\Community\Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=E:\Program Files (x86)\Microsoft Visual Studio\2022\Community\Common7\Tools\VsDevCmd.bat"
    ) else if exist "E:\Program Files\Microsoft Visual Studio\2019\Community\Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=E:\Program Files\Microsoft Visual Studio\2019\Community\Common7\Tools\VsDevCmd.bat"
    ) else if exist "E:\Program Files (x86)\Microsoft Visual Studio\2019\Community\Common7\Tools\VsDevCmd.bat" (
        set "VSCMD=E:\Program Files (x86)\Microsoft Visual Studio\2019\Community\Common7\Tools\VsDevCmd.bat"
    ) else (
        echo Error: Cannot find Visual Studio installation
        exit /b 1
    )
)

call "%VSCMD%" -arch=x64
flutter build windows --release --target lib\c_drive_cleaner_main.dart
