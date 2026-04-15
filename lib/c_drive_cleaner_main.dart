// lib/c_drive_cleaner_main.dart v1.3.1
import 'package:flutter/material.dart';
import 'services/file/c_drive_cleaner_service.dart';
import 'screens/c_drive_cleaner_screen.dart';
import 'utils/theme_utils.dart';
import 'services/system/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cDriveCleanerService = CDriveCleanerService();
  await cDriveCleanerService.initialize();
  final settings = await SettingsService().loadSettings();
  runApp(CDriveCleanerApp(initialThemeMode: settings.themeMode));
}

class CDriveCleanerApp extends StatelessWidget {
  final String initialThemeMode;
  
  const CDriveCleanerApp({super.key, required this.initialThemeMode});

  @override
  Widget build(BuildContext context) {
    final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final isDark = brightness == Brightness.dark;
    
    ThemeMode getThemeMode() {
      switch (initialThemeMode) {
        case 'system':
          return isDark ? ThemeMode.dark : ThemeMode.light;
        case 'dark':
          return ThemeMode.dark;
        case 'light':
          return ThemeMode.light;
        default:
          return ThemeMode.light;
      }
    }
    
    return MaterialApp(
      title: 'C盘清理工具',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getThemeData(AppThemeMode.light),
      darkTheme: AppTheme.getThemeData(AppThemeMode.dark),
      themeMode: getThemeMode(),
      home: const CDriveCleanerScreen(),
    );
  }
}
