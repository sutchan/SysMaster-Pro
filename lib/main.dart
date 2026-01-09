// 鏂囦欢 main.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 15:00
// 鎻忚堪: SysMaster-Pro 搴旂敤绋嬪簭涓诲叆鍙ｆ枃浠讹紝璐熻矗搴旂敤鍒濆鍖栧拰椤甸潰璺敱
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
  // 鍒濆鍖栨€ц兘浼樺寲鏈嶅姟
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
          // 鏍规嵁璁剧疆鑾峰彇涓婚妯″紡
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
      // 鍒濆鍖栨棩蹇楃鐞嗗櫒
      final logManager = LogManager();
      await logManager.initialize();
      await logManager.logInfo('SysMaster-Pro 搴旂敤绋嬪簭鍚姩', 'MainApp');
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
    // 閲婃斁鏃ュ織绠＄悊鍣ㄨ祫婧愶紝鍙栨秷瀹氭椂鍣?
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
    // 鑾峰彇褰撳墠閫変腑鐨勫鑸」璺敱
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final navigationItems = settingsProvider.settings.navigationItems
        .where((item) => item.visible)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    // 纭繚绱㈠紩鍦ㄦ湁鏁堣寖鍥村唴
    if (_selectedIndex < 0 || _selectedIndex >= navigationItems.length) {
      return const DashboardPage();
    }

    // 鏍规嵁璺敱杩斿洖瀵瑰簲鐨勯〉闈?
    final route = navigationItems[_selectedIndex].route;
    switch (route) {
      case '/dashboard':
        return const DashboardPage();
      case '/performance-monitor':
        return const PerformanceMonitorPage();
      case '/memory-optimizer':
        return const MemoryOptimizerPage();
      case '/disk-management':
        return const DiskManagementPage();
      case '/process-manager':
        return const ProcessManagerPage();
      case '/network-monitor':
        return const NetworkMonitorPage();
      case '/startup-manager':
        return const StartupManagerPage();
      case '/system-optimization':
        return const SystemOptimizationPage();
      case '/performance-optimizer':
        return const PerformanceOptimizerPage();
      case '/cleanup-history':
        return const CleanupHistoryPage();
      case '/log-viewer':
        return const LogViewerPage();
      case '/settings':
        return const SettingsPage();
      case '/about':
        return const AboutPage();
      default:
        return const DashboardPage();
    }
  }
}

