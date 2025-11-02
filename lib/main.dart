// 导入必要的包
import 'package:flutter/material.dart';
import 'utils/custom_provider.dart'; // 使用自定义的Provider
import 'screens/home_screen.dart';
import 'screens/log_viewer_screen.dart';
import 'screens/process_manager_screen.dart';
import 'screens/memory_optimizer_screen.dart';
import 'screens/disk_manager_screen.dart';
import 'screens/system_optimizer_screen.dart';
import 'screens/network_monitor_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/performance_monitor_screen.dart';
import 'modules/log_manager.dart';
import 'modules/system_maintenance_provider.dart';
import 'providers/network_monitor_provider.dart';
import 'providers/performance_monitor_provider.dart';
import 'utils/config_manager.dart';
import 'utils/system_optimizer_util.dart';
import 'models/app_config.dart';

void main() async {
  // 确保Flutter初始化完成
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化日志管理器
  LogManager.init();

  try {
    // 加载应用配置
    final config = await ConfigManager.loadConfig();
    LogManager.logInfo('应用配置加载成功', 'main');

    // 创建系统维护提供者
    final maintenanceProvider = SystemMaintenanceProvider(config);

    // 创建网络监控提供者
    final networkMonitorProvider = NetworkMonitorProvider();

    // 创建性能监控提供者
    final performanceMonitorProvider = PerformanceMonitorProvider();

    // 从应用配置加载性能监控告警阈值
    performanceMonitorProvider.loadAlertThresholdsFromAppConfig(config);

    // 初始化系统优化工具（包括清理任务调度器）
    SystemOptimizerUtil.initialize();

    // 启动应用程序并应用主题配置
    runApp(
      Provider<SystemMaintenanceProvider>(
        create: (_) => maintenanceProvider,
        child: Provider<NetworkMonitorProvider>(
          create: (_) => networkMonitorProvider,
          child: Provider<PerformanceMonitorProvider>(
            create: (_) => performanceMonitorProvider,
            child: SysMasterApp(config: config),
          ),
        ),
      ),
    );
  } catch (e) {
    // 如果加载配置失败，使用默认配置
    LogManager.logError('加载配置失败，使用默认配置: $e', 'main');
    // 创建系统维护提供者
    final maintenanceProvider =
        SystemMaintenanceProvider(AppConfig.defaultConfig());
    final networkMonitorProvider = NetworkMonitorProvider();
    final performanceMonitorProvider = PerformanceMonitorProvider();

    runApp(
      Provider<SystemMaintenanceProvider>(
        create: (_) => maintenanceProvider,
        child: Provider<NetworkMonitorProvider>(
          create: (_) => networkMonitorProvider,
          child: Provider<PerformanceMonitorProvider>(
            create: (_) => performanceMonitorProvider,
            child: SysMasterApp(config: AppConfig.defaultConfig()),
          ),
        ),
      ),
    );
  }
}

// 应用程序类 - 支持动态主题切换
class SysMasterApp extends StatefulWidget {
  final AppConfig config;

  const SysMasterApp({super.key, required this.config});

  @override
  State<SysMasterApp> createState() => _SysMasterAppState();
}

class _SysMasterAppState extends State<SysMasterApp> {
  late AppConfig _currentConfig;

  @override
  void initState() {
    super.initState();
    _currentConfig = widget.config;
  }

  /// 更新应用配置，主要用于主题切换
  void updateConfig(AppConfig newConfig) {
    setState(() {
      _currentConfig = newConfig;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 注册全局主题更新回调
    // 注意：在实际应用中，推荐使用Provider或其他状态管理方案
    // 这里使用一个简单的方法，通过配置管理器的静态方法更新主题
    ConfigManager.onThemeChanged = (newConfig) {
      if (mounted) {
        updateConfig(newConfig);
      }
    };

    return MaterialApp(
      title: 'SysMaster Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        colorScheme:
            ColorScheme.fromSwatch(primarySwatch: Colors.blue).copyWith(
          primary: const Color(0xFF1976D2),
          secondary: const Color(0xFF4CAF50),
          error: const Color(0xFFF44336),
          background: const Color(0xFFFFFFFF),
          surface: const Color(0xFFF5F5F5),
          onBackground: const Color(0xFF212121),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          displayMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          displaySmall: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(fontSize: 16),
          bodyMedium: TextStyle(fontSize: 14),
          bodySmall: TextStyle(fontSize: 12),
        ),
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSwatch(
                primarySwatch: Colors.blue, brightness: Brightness.dark)
            .copyWith(
          primary: const Color(0xFF90CAF9),
          secondary: const Color(0xFF81C784),
          error: const Color(0xFFEF5350),
          background: const Color(0xFF121212),
          surface: const Color(0xFF1E1E1E),
          onBackground: const Color(0xFFFFFFFF),
        ),
      ),
      themeMode: _currentConfig.themeMode,
      home: MainNavigator(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// 占位符页面，用于代替需要复杂配置的页面
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(title),
      ),
    );
  }
}

// 主导航器，包含侧边栏和页面切换
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0; // 底部导航栏对应的页面
  final List<Widget> _pages = [
    HomeScreen(),
    ProcessManagerScreen(),
    MemoryOptimizerScreen(),
    DiskManagerScreen(),
    SystemOptimizerScreen(),
    NetworkMonitorScreen(),
    PerformanceMonitorScreen(),
    LogViewerScreen(),
    SettingsScreen(),
  ];
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // 侧边栏导航
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onItemTapped,
            labelType: NavigationRailLabelType.selected,
            backgroundColor: Theme.of(context).colorScheme.surface,
            indicatorColor:
                Theme.of(context).colorScheme.primary.withOpacity(0.1),
            destinations: const <NavigationRailDestination>[
              const NavigationRailDestination(
                icon: const Icon(Icons.home),
                label: const Text('首页'),
              ),
              const NavigationRailDestination(
                icon: const Icon(Icons.memory),
                label: const Text('进程管理'),
              ),
              const NavigationRailDestination(
                icon: const Icon(Icons.sd_storage),
                label: const Text('内存优化'),
              ),
              const NavigationRailDestination(
                icon: const Icon(Icons.storage),
                label: const Text('磁盘管理'),
              ),
              const NavigationRailDestination(
                icon: const Icon(Icons.auto_awesome),
                label: const Text('系统优化'),
              ),
              const NavigationRailDestination(
                icon: const Icon(Icons.network_check),
                label: const Text('网络监控'),
              ),
              const NavigationRailDestination(
                icon: const Icon(Icons.show_chart),
                label: const Text('性能监控'),
              ),
              const NavigationRailDestination(
                icon: const Icon(Icons.history),
                label: const Text('日志查看'),
              ),
              const NavigationRailDestination(
                icon: const Icon(Icons.settings),
                label: const Text('设置'),
              )
            ],
          ),
          // 主内容区域
          Expanded(
            child: _pages[_selectedIndex],
          ),
        ],
      ),
    );
  }
}
