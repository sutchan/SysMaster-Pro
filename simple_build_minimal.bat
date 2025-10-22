@echo off
setlocal

REM Simple script to build the minimal version of SysMaster Pro

REM Define paths
set PROJECT_DIR=%~dp0
set OUTPUT_EXE=%PROJECT_DIR%build\windows\x64\runner\Release\sysmaster_pro.exe

REM Create a temporary main.dart file with minimal code
echo Creating temporary minimal main.dart...
> "%PROJECT_DIR%lib\main.dart.tmp" (
  echo // Minimal main.dart for testing
  echo import 'package:flutter/material.dart';
  echo import 'package:window_manager/window_manager.dart' as wm;
  echo 
  echo void main() async {
  echo   WidgetsFlutterBinding.ensureInitialized();
  echo   await wm.windowManager.ensureInitialized();
  echo   await wm.windowManager.setMinimumSize(const Size(800, 600));
  echo   await wm.windowManager.setSize(const Size(1024, 768));
  echo   await wm.windowManager.center();
  echo   runApp(const MinimalApp());
  echo }
  echo 
  echo class MinimalApp extends StatelessWidget {
  echo   const MinimalApp({super.key});
  echo   @override
  echo   Widget build(BuildContext context) {
  echo     return MaterialApp(
  echo       title: 'SysMaster Pro Test',
  echo       home: Scaffold(
  echo         appBar: AppBar(title: const Text('SysMaster Pro Test')),
  echo         body: const Center(
  echo           child: Text('Test build successful!', style: TextStyle(fontSize: 24))
  echo         ),
  echo       ),
  echo     );
  echo   }
  echo }
)

REM Back up original main.dart if it exists
if exist "%PROJECT_DIR%lib\main.dart" (
  move /Y "%PROJECT_DIR%lib\main.dart" "%PROJECT_DIR%lib\main.dart.bak"
)

REM Use the temporary minimal main.dart
move /Y "%PROJECT_DIR%lib\main.dart.tmp" "%PROJECT_DIR%lib\main.dart"

REM Build the application
flutter clean
flutter build windows

REM Restore original main.dart
if exist "%PROJECT_DIR%lib\main.dart.bak" (
  move /Y "%PROJECT_DIR%lib\main.dart.bak" "%PROJECT_DIR%lib\main.dart"
)

REM Check if build was successful
if exist "%OUTPUT_EXE%" (
  echo.
  echo SUCCESS: Minimal version built successfully!
  echo You can find the executable at:
  echo %OUTPUT_EXE%
  echo.
  echo Now let's try to run it directly...
  start "" "%OUTPUT_EXE%"
) else (
  echo.
  echo ERROR: Build failed or executable not found at %OUTPUT_EXE%
)

pause
endlocal