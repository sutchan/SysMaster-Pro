/// 鏂囦欢鍚? main.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-07-25
/// 鎻忚堪: SysMaster-Pro 搴旂敤绋嬪簭涓诲叆鍙ｆ枃浠讹紝璐熻矗搴旂敤鍒濆鍖栧拰鐣岄潰娓叉煋

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'providers/startup_manager_provider.dart';
import 'providers/settings_provider.dart';
import 'modules/log_manager.dart' as log;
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
      log.LogManager.logInfo('SysMaster-Pro 搴旂敤绋嬪簭鍚姩', 'MainApp');
    } catch (e) {
      log.LogManager.logError('搴旂敤绋嬪簭鍒濆鍖栧け璐? $e', 'MainApp');
    }
  }

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SideNavigation(
            selectedIndex: _selectedIndex,
            onItemSelected: _onItemSelected,
          ),
          Expanded(
            child: _getSelectedScreen(),
          ),
        ],
      ),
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
