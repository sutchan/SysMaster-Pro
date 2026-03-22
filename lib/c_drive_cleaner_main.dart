// lib/c_drive_cleaner_main.dart v1.3.0
import 'package:flutter/material.dart';
import 'services/c_drive_cleaner_service.dart';
import 'pages/c_drive_cleaner_page.dart';
import 'utils/theme_utils.dart';

void main() async {
  final cDriveCleanerService = CDriveCleanerService();
  await cDriveCleanerService.initialize();
  runApp(const CDriveCleanerApp());
}

class CDriveCleanerApp extends StatelessWidget {
  const CDriveCleanerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'C盘清理工具',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getThemeData(AppThemeMode.light),
      darkTheme: AppTheme.getThemeData(AppThemeMode.dark),
      themeMode: ThemeMode.light,
      home: const CDriveCleanerPage(),
    );
  }
}
