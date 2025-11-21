/// 文件名: main.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'dart:async';

// 应用配置
import 'package:sysmaster_pro/config/appConfig.dart';

// 提供者
import 'package:sysmaster_pro/providers/systemMaintenanceProvider.dart';
import 'package:sysmaster_pro/providers/performanceMonitorProvider.dart';
import 'package:sysmaster_pro/providers/networkMonitorProvider.dart';
import 'package:sysmaster_pro/providers/systemOptimizerProvider.dart';

// 页面组件
import 'package:sysmaster_pro/screens/systemInfoScreen.dart';
import 'package:sysmaster_pro/screens/logViewerScreen.dart';

void main() async {
  // 确保Flutter初始化完成
  WidgetsFlutterBinding.ensureInitialized();

  // 记录平台信息和版本号
  debugPrint('平台: ${kIsWeb ? 'Web' : defaultTargetPlatform}');

  try {
    // 加载应用配置
    // 实际项目中可能需要实现ConfigManager并使用类似以下方式
    final config = AppConfig.defaultConfig();
    debugPrint('使用默认应用配置');

    // 启动应用
    runApp(
      MultiProvider(
        providers: [
          Provider<AppConfig>.value(value: config),
          // 系统维护提供者
          ChangeNotifierProvider(
            create: (_) => SystemMaintenanceProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) {
              final provider = PerformanceMonitorProvider();
              provider.initialize();
              return provider;
            },
          ),
          ChangeNotifierProvider(create: (_) => NetworkMonitorProvider()),
          ChangeNotifierProvider(
            create: (_) {
              final provider = SystemOptimizerProvider();
              provider.initialize();
              return provider;
            },
          ),
        ],
        child: SysMasterApp(config: config),
      ),
    );
  } catch (e) {
    // 初始化失败
    debugPrint('初始化失败: $e');
    runApp(
      MultiProvider(
        providers: [
          Provider<AppConfig>.value(
            value: AppConfig.defaultConfig(),
          ),
          // 系统维护提供者
          ChangeNotifierProvider(
            create: (_) => SystemMaintenanceProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) {
              final provider = PerformanceMonitorProvider();
              provider.initialize();
              return provider;
            },
          ),
          ChangeNotifierProvider(create: (_) => NetworkMonitorProvider()),
          ChangeNotifierProvider(
            create: (_) {
              final provider = SystemOptimizerProvider();
              provider.initialize();
              return provider;
            },
          ),
        ],
        child: SysMasterApp(config: AppConfig.defaultConfig()),
      ),
    );
  }
}

// 应用主类，支持动态主题切换
class SysMasterApp extends StatefulWidget {
  final AppConfig config;

  const SysMasterApp({super.key, required this.config});

  @override
  State<SysMasterApp> createState() => _SysMasterAppState();
}

class _SysMasterAppState extends State<SysMasterApp> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    // 从配置加载主题设置
    _isDarkMode = widget.config.darkTheme;
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SysMaster Pro',
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: const HomePage(),
    );
  }
}

// 首页组件
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // 页面标题
  final List<String> _titles = ['首页', '日志', '功能模块', '系统信息', '设置'];

  // 页面列表
  final List<Widget> _pages = [
    const SystemInfoScreen(),
    const LogViewerScreen(),
    const Center(child: Text('功能模块')),
    const Center(child: Text('系统信息')),
    const Center(child: Text('设置')),
  ];

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: '日志'),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: '功能模块'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: '系统信息'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: '设置'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        onTap: _onItemSelected,
      ),
    );
  }
}
