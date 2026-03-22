@echo off
REM Direct build using vcvarsall.bat for VS 18

call "E:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvarsall.bat" x64

flutter build windows --release --target lib\c_drive_cleaner_main.dart
