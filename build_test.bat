@echo off
REM Direct build using vcvarsall.bat

echo Setting up Visual Studio environment...
call "E:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvarsall.bat" x64

echo.
echo Environment setup complete. PATH includes:
where cl.exe

echo.
echo Starting Flutter build...
flutter build windows --release --target lib\c_drive_cleaner_main.dart
