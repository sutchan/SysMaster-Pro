// 文件鍚? main.dart
// 版本: 1.0.10
// 更新日期: 2025-12-05
// 描述: SysMaster-Pro 搴旂敤绋嬪簭涓诲叆鍙ｆ枃浠讹紝璐熻矗搴旂敤鍒濆鍖栧拰页面璺敱
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/startup_manager_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/performance_monitor_provider.dart';
import 'modules/log_manager.dart';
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
import 'utils/theme_utils.dart';
import 'widgets/main_layout.dart';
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
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          // 鏍规嵁设置鑾峰彇涓婚妯″紡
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
            // 浣跨敤鑷畾涔変富棰?
            theme: AppTheme.getThemeData(AppThemeMode.light),
            darkTheme: AppTheme.getThemeData(AppThemeMode.dark),
            themeMode: appThemeMode == AppThemeMode.light
                ? ThemeMode.light
                : ThemeMode.dark,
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
      // 鍒濆鍖栨棩蹇楃鐞嗗櫒
      final logManager = LogManager();
      await logManager.initialize();
      await logManager.logInfo('SysMaster-Pro 搴旂敤绋嬪簭启动', 'MainApp');
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('搴旂敤绋嬪簭鍒濆鍖栧け璐? $e', 'MainApp');
    }
  }
  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  @override
  void dispose() {
    // 释放鏃ュ織绠＄悊鍣ㄨ祫婧愶紝取消瀹氭椂器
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
        return const LogViewerPage();
      case 9:
        return const CleanupHistoryPage();
      case 10:
        return const SettingsPage();
      case 11:
        return const AboutPage();
      default:
        return const DashboardPage();
    }
  }
}
