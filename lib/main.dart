/// 文件名: main.dart
/// 版本: 1.0.8
/// 更新日期: 2025-12-01
/// 描述: SysMaster-Pro 应用程序主入口文件，负责应用初始化和页面路由

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'providers/startup_manager_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/performance_monitor_provider.dart';
import 'modules/log_manager.dart';
import 'widgets/side_navigation.dart';
import 'pages/about_page.dart';
import 'pages/cleanup_history_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/disk_management_page.dart';
import 'pages/log_viewer_page.dart';
import 'pages/memory_optimizer_page.dart';
import 'pages/network_monitor_page.dart';
import 'pages/performance_monitor_page.dart';
import 'pages/process_manager_page.dart';
import 'pages/settings_page.dart';
import 'pages/startup_manager_page.dart';
import 'pages/system_optimization_page.dart';

void main() {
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
      ],
      child: MaterialApp(
        title: 'SysMaster-Pro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          brightness: Brightness.light,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const MainScreen(),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('zh', 'CN'),
          Locale('en', 'US'),
        ],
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
  Widget build(BuildContext context) {
    return SideNavigation(
      selectedIndex: _selectedIndex,
      onItemSelected: _onItemSelected,
      showSideNavOnMobile: true,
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
        return ProcessManagerPage();
      case 3:
        return MemoryOptimizerPage();
      case 4:
        return DiskManagementPage();
      case 5:
        return NetworkMonitorPage();
      case 6:
        return StartupManagerPage();
      case 7:
        return SystemOptimizationPage();
      case 8:
        return LogViewerPage();
      case 9:
        return CleanupHistoryPage();
      case 10:
        return SettingsPage();
      case 11:
        return AboutPage();
      default:
        return DashboardPage();
    }
  }
}

