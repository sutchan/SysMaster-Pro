@echo off
call "E:\Program Files\Microsoft Visual Studio\18\Community\Common7\Tools\VsDevCmd.bat" -arch=x64
flutter build windows --release --target lib\c_drive_cleaner_main.dart
