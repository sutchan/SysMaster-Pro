// lib/main.dart v1.8.21
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/startup_manager_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/performance_monitor_provider.dart';
import 'providers/performance_optimizer_provider.dart';
import 'providers/process_manager_provider.dart';
import 'modules/log_manager.dart';
import 'services/system/performance_optimization_service.dart';
import 'screens/about_screen.dart';
import 'screens/cleanup_history_screen.dart';
import 'screens/c_drive_cleaner_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/system_info_screen.dart';
import 'screens/component_showcase_screen.dart';
import 'screens/scheduled_task_screen.dart';
import 'screens/maintenance_task_screen.dart';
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
import 'l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
        ChangeNotifierProvider(create: (_) => ProcessManagerProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          final themeMode = settingsProvider.settings.themeMode;
          ThemeMode appThemeMode;
          switch (themeMode) {
            case 'light':
              appThemeMode = ThemeMode.light;
              break;
            case 'dark':
              appThemeMode = ThemeMode.dark;
              break;
            case 'system':
            default:
              appThemeMode = ThemeMode.system;
              break;
          }
          final language = settingsProvider.settings.language;
          final locale = language.isEmpty ? const Locale('zh') : Locale(language);
          return MaterialApp(
            title: 'SysMaster-Pro',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getThemeData(AppThemeMode.light),
            darkTheme: AppTheme.getThemeData(AppThemeMode.dark),
            themeMode: appThemeMode,
            locale: locale,
            // gen-l10n：使用生成的 AppLocalizations.delegate（手写版同样暴露该静态成员，故本改写在运行 flutter gen-l10n 前后均可编译）
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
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

  // 使用类级别的 LogManager 引用（SEC-008）
  late final LogManager _logManager;

  @override
  void initState() {
    super.initState();
    // 在类级别初始化 LogManager（SEC-008）
    _logManager = LogManager();
    _initializeApp();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 界面模式切换时，若当前选中项被隐藏（专家版专属）或越界，回退到仪表盘。
    // Provider.of 建立依赖（listen:true），设置变更时此方法会重新触发。
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final filtered = settingsProvider.settings.filteredNavigationItems();
    int targetIndex = _selectedIndex;
    if (_selectedIndex < 0 || _selectedIndex >= filtered.length) {
      // 越界：说明简单版下隐藏了当前专家版专属页
      targetIndex = filtered.indexWhere((item) => item.route == '/dashboard');
      if (targetIndex < 0) targetIndex = 0;
    } else {
      // 索引在范围内，但当前路由可能已因过滤顺序变化而不再是同一项
      final currentRoute = filtered[_selectedIndex].route;
      final sameRouteIndex = filtered.indexWhere((item) => item.route == currentRoute);
      if (sameRouteIndex != _selectedIndex) {
        targetIndex = filtered.indexWhere((item) => item.route == '/dashboard');
        if (targetIndex < 0) targetIndex = 0;
      }
    }
    if (targetIndex != _selectedIndex) {
      _selectedIndex = targetIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _initializeApp() async {
    try {
      await _logManager.logInfo('Main screen initialized', 'MainScreen');
    } on Object catch (e, StackTrace stackTrace) {
      await _logManager.logError('Main screen initialization failed', 'MainScreen', stackTrace);
    }
  }

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    // 不在组件级别 dispose LogManager，保持单例生命周期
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
    // 按界面模式过滤导航项（简单版仅核心功能，专家版全部）
    final navigationItems = settingsProvider.settings.filteredNavigationItems();

    // 简单版下若当前选中项被隐藏（专家版专属页面），回退到仪表盘
    if (_selectedIndex < 0 || _selectedIndex >= navigationItems.length) {
      return const DashboardScreen();
    }

    final route = navigationItems[_selectedIndex].route;
    switch (route) {
      case '/dashboard':
        return const DashboardScreen();
      case '/system-info':
        return const SystemInfoScreen();
      case '/component-showcase':
        return const ComponentShowcaseScreen();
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
      case '/scheduled-task':
        return const ScheduledTaskScreen();
      case '/maintenance-task':
        return const MaintenanceTaskScreen();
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
