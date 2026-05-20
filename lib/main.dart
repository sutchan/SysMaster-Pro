// lib/main.dart v1.4.0
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/startup_manager_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/performance_monitor_provider.dart';
import 'providers/performance_optimizer_provider.dart';
import 'modules/log_manager.dart';
import 'services/system/performance_optimization_service.dart';
import 'screens/about_screen.dart';
import 'screens/cleanup_history_screen.dart';
import 'screens/c_drive_cleaner_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/disk_management_screen.dart';
import 'screens/log_viewer_screen.dart';
import 'screens/memory_optimizer_screen.dart';
import 'screens/network_monitor_screen.dart';
import 'screens/performance_monitor_screen.dart';
import 'screens/performance_optimizer_screen.dart';
import 'screens/process_manager_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/startup_manager_screen.dart';
import 'screens/system_optimization_screen.dart';
import 'utils/theme_utils.dart';
import 'widgets/main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final logManager = LogManager();
  await logManager.initialize();
  await logManager.logInfo('SysMaster-Pro application started', 'MainApp');
  
  final performanceOptimizationService = PerformanceOptimizationService();
  await performanceOptimizationService.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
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
              appThemeMode = AppThemeMode.light;
              break;
          }
          return MaterialApp(
            title: 'SysMaster-Pro',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getThemeData(AppThemeMode.light),
            darkTheme: AppTheme.getThemeData(AppThemeMode.dark),
            themeMode: appThemeMode == AppThemeMode.light
                ? ThemeMode.light
                : ThemeMode.dark,
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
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
      final logManager = LogManager();
      await logManager.logInfo('Main screen initialized', 'MainScreen');
    } catch (e, stackTrace) {
      final logManager = LogManager();
      await logManager.logError('Main screen initialization failed: $e', 'MainScreen', stackTrace);
    }
  }

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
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
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    final navigationItems = settingsProvider.settings.navigationItems
        .where((item) => item.visible)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    if (_selectedIndex < 0 || _selectedIndex >= navigationItems.length) {
      return const DashboardScreen();
    }

    final route = navigationItems[_selectedIndex].route;
    switch (route) {
      case '/dashboard':
        return const DashboardScreen();
      case '/performance-monitor':
        return const PerformanceMonitorScreen();
      case '/memory-optimizer':
        return const MemoryOptimizerScreen();
      case '/disk-management':
        return const DiskManagementScreen();
      case '/process-manager':
        return const ProcessManagerScreen();
      case '/network-monitor':
        return const NetworkMonitorScreen();
      case '/startup-manager':
        return const StartupManagerScreen();
      case '/system-optimization':
        return const SystemOptimizationScreen();
      case '/performance-optimizer':
        return const PerformanceOptimizerScreen();
      case '/cleanup-history':
        return const CleanupHistoryScreen();
      case '/c-drive-cleaner':
        return const CDriveCleanerScreen();
      case '/log-viewer':
        return const LogViewerScreen();
      case '/settings':
        return const SettingsScreen();
      case '/about':
        return const AboutScreen();
      default:
        return const DashboardScreen();
    }
  }
}
