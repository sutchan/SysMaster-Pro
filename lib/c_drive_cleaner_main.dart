
// 文件名: c_drive_cleaner_main.dart
// 版本: 1.0.0
// 更新日期: 2026-03-02
// 作者: Sut
// 描述: C 盘清理工具独立运行入口点

import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'services/c_drive_cleaner_service.dart';
import 'pages/c_drive_cleaner_page.dart';
import 'utils/theme_utils.dart';

void main() async {
  // 初始化 C 盘清理服务
  final cDriveCleanerService = CDriveCleanerService();
  await cDriveCleanerService.initialize();

  runApp(const CDriveCleanerApp());
}

class CDriveCleanerApp extends StatelessWidget {
  const CDriveCleanerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 获取系统主题模式
    final appThemeMode = PlatformDispatcher.instance.platformBrightness == Brightness.dark
        ? AppThemeMode.dark
        : AppThemeMode.light;

    return MaterialApp(
      title: 'C 盘清理工具',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getThemeData(AppThemeMode.light),
      darkTheme: AppTheme.getThemeData(AppThemeMode.dark),
      themeMode: appThemeMode == AppThemeMode.light
          ? ThemeMode.light
          : ThemeMode.dark,
      home: const CDriveCleanerPage(),
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [Locale('zh', 'CN'), Locale('en', 'US')],
    );
  }
}
