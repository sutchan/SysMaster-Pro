// 导入必要的包
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'screens/home_screen.dart';
import 'screens/log_viewer_screen.dart';
import 'screens/process_manager_screen.dart';
import 'screens/memory_optimizer_screen.dart';
import 'screens/disk_manager_screen.dart';
import 'screens/system_optimizer_screen.dart';
import 'screens/network_monitor_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/performance_monitor_screen.dart';
import 'screens/cleanup_history_screen.dart';
import 'pages/maintenance_center_page.dart'; // 导入维护中心页面
import 'modules/log_manager.dart' as log;

import 'utils/config_manager.dart';
import 'utils/system_optimizer_util.dart';
import 'package:provider/provider.dart'; // 使用标准Provider
import 'models/app_config.dart';
import 'providers/system_maintenance_provider.dart';
import 'widgets/side_navigation.dart';


void main() async {
  // 确保Flutter初始化完成
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化日志管理器
  log.LogManager.init();
  
  // 记录平台信息
  log.LogManager.logInfo('平台: ${kIsWeb ? 'Web' : defaultTargetPlatform}', 'main');

  try {
    // 加载应用配置
    final config = await ConfigManager.loadConfig();
    log.LogManager.logInfo('应用配置加载成功', 'main');

    // 初始化系统优化工具（包括清理任务调度器）
    // Web平台不执行系统级优化初始化
    if (!kIsWeb) {
      SystemOptimizerUtil.initialize();
    } else {
      log.LogManager.logInfo('Web平台：跳过系统级优化初始化', 'main');
    }

    // 在ProviderScope前初始化性能监控配置
    // 注意：实际配置将在性能监控提供者初始化时加载
    
    // 启动应用程序并应用主题配置
      runApp(
        MultiProvider(
          providers: [
            Provider<AppConfig>.value(value: config),
            ChangeNotifierProvider(create: (_) => SystemMaintenanceProvider()),
          ],
          child: SysMasterApp(config: config),
        ),
      );
  } catch (e) {
    // 如果加载配置失败，使用默认配置
    log.LogManager.logError('加载配置失败，使用默认配置: $e', 'main');
    // 系统工具将在需要时初始化

    runApp(
        MultiProvider(
          providers: [
            Provider<AppConfig>.value(value: AppConfig.defaultConfig()),
            ChangeNotifierProvider(create: (_) => SystemMaintenanceProvider()),
          ],
          child: SysMasterApp(config: AppConfig.defaultConfig()),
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

// 主导航器，使用响应式侧边导航布局
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0; // 当前选中的页面索引
  
  // 页面列表 - 根据平台提供不同的页面
  final List<Widget> _pages = [
    HomeScreen(),
    PerformanceMonitorScreen(),
    // 添加维护中心页面
    MaintenanceCenterPage(),
    // Web平台上显示系统优化功能的占位符
    kIsWeb ? PlaceholderScreen(title: '系统优化 (Web版限制)') : SystemOptimizerScreen(),
    // Web平台上显示磁盘管理功能的占位符
    kIsWeb ? PlaceholderScreen(title: '磁盘管理 (Web版限制)') : DiskManagerScreen(),
    SettingsScreen(),
    // Web平台上显示进程管理功能的占位符
    kIsWeb ? PlaceholderScreen(title: '进程管理 (Web版限制)') : ProcessManagerScreen(),
    // Web平台上显示内存优化功能的占位符
    kIsWeb ? PlaceholderScreen(title: '内存优化 (Web版限制)') : MemoryOptimizerScreen(),
    // Web平台上网络监控功能可以保留，但功能会有限制
    NetworkMonitorScreen(),
    LogViewerScreen(),
    // 清理历史记录页面
    CleanupHistoryScreen(),
  ];

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveSideNavigationLayout(
      selectedIndex: _selectedIndex,
      onItemSelected: _onItemSelected,
      child: Scaffold(
        body: _pages[_selectedIndex],
      ),
    );
  }
}
