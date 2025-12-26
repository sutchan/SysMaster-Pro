// 文件 main.dart
// 版本: 1.0.14
// 更新日期: 2025-12-21
// 描述: SysMaster-Pro 应用程序主入口文件，负责应用初始化和页面路由
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/startup_manager_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/performance_monitor_provider.dart';
import 'providers/performance_optimizer_provider.dart';
import 'modules/log_manager.dart';
import 'services/performance_optimization_service.dart';
import 'pages/about_page.dart';
import 'pages/cleanup_history_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/disk_management_page.dart';
import 'pages/log_viewer_page.dart';
import 'pages/memory_optimizer_page.dart';
import 'pages/network_monitor_page.dart';
import 'pages/performance_monitor_page.dart';
import 'pages/performance_optimizer_page.dart';

import 'pages/process_manager_page.dart';
import 'pages/settings_page.dart';
import 'pages/startup_manager_page.dart';
import 'pages/system_optimization_page.dart';
import 'utils/theme_utils.dart';
import 'widgets/main_layout.dart';

void main() async {
  // 初始化性能优化服务
  final performanceOptimizationService = PerformanceOptimizationService();
  await performanceOptimizationService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StartupManagerProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => PerformanceMonitorProvider()),
        ChangeNotifierProvider(create: (_) => PerformanceOptimizerProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          // 根据设置获取主题模式
          final themeMode = settingsProvider.settings.themeMode;
          AppThemeMode appThemeMode;
          switch (themeMode) {
            case 'light':
              appThemeMode = AppThemeMode.light;
              break;
            case 'dark':
              appThemeMode = AppThemeMode.dark;
              break;
            case 'system':
            default:
              appThemeMode = PlatformDispatcher.instance.platformBrightness ==
                      Brightness.dark
                  ? AppThemeMode.dark
                  : AppThemeMode.light;
              break;
          }
          return MaterialApp(
            title: 'SysMaster-Pro',
            debugShowCheckedModeBanner: false,
            // 使用自定义主题
            theme: AppTheme.getThemeData(AppThemeMode.light),
            darkTheme: AppTheme.getThemeData(AppThemeMode.dark),
            themeMode: appThemeMode == AppThemeMode.light
                ? ThemeMode.light
                : ThemeMode.dark,
            home: const MainScreen(),
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [
              Locale('zh', 'CN'),
              Locale('en', 'US'),
            ],
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // 初始化日志管理器
      final logManager = LogManager();
      await logManager.initialize();
      await logManager.logInfo('SysMaster-Pro 应用程序启动', 'MainApp');
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('应用程序初始化失败: $e', 'MainApp');
    }
  }

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    // 释放日志管理器资源，取消定时器
    final logManager = LogManager();
    logManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      selectedIndex: _selectedIndex,
      onItemSelected: _onItemSelected,
      child: _getSelectedScreen(),
    );
  }

  Widget _getSelectedScreen() {
    switch (_selectedIndex) {
      case 0:
        return const DashboardPage();
      case 1:
        return const PerformanceMonitorPage();
      case 2:
        return const ProcessManagerPage();
      case 3:
        return const MemoryOptimizerPage();
      case 4:
        return const DiskManagementPage();
      case 5:
        return const NetworkMonitorPage();
      case 6:
        return const StartupManagerPage();
      case 7:
        return const SystemOptimizationPage();
      case 8:
        return const PerformanceOptimizerPage();
      case 9:
        return const CleanupHistoryPage();
      case 10:
        return const LogViewerPage();
      case 11:
        return const SettingsPage();
      case 12:
        return const AboutPage();
      default:
        return const DashboardPage();
    }
  }
}
