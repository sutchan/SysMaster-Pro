// 瀵煎叆蹇呰鐨勫寘
import 'dart:core' as core;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

// 瀵煎叆妯″瀷鍜屾彁渚涜€?import 'models/app_config.dart' as appConfig;
import 'providers/system_maintenance_provider.dart' as smp;
import 'providers/performance_monitor_provider.dart' as pmp;
import 'providers/network_monitor_provider.dart' as nmp;
import 'providers/system_optimizer_provider.dart' as sop;
import 'screens/system_info_screen.dart';
import 'screens/log_viewer_screen.dart';

void main() async {
  // 纭繚Flutter鍒濆鍖栧畬鎴?  WidgetsFlutterBinding.ensureInitialized();

  // 璁板綍骞冲彴淇℃伅锛堢畝鍗曠増鏈級
  debugPrint('骞冲彴: ${kIsWeb ? 'Web' : defaultTargetPlatform}');

  try {
    // 绠€鍖栫殑閰嶇疆鍔犺浇
    // 瀹為檯椤圭洰涓彲鑳介渶瑕佸疄鐜癈onfigManager鎴栦娇鐢ㄥ叾浠栭厤缃柟寮?    final config = appConfig.AppConfig.defaultConfig();
    debugPrint('浣跨敤榛樿搴旂敤閰嶇疆');

    // 鍚姩搴旂敤绋嬪簭
    runApp(
      MultiProvider(
        providers: [
          Provider<appConfig.AppConfig>.value(value: config),
          ChangeNotifierProvider(create: (_) => smp.SystemMaintenanceProvider()),
          ChangeNotifierProvider(create: (_) => pmp.PerformanceMonitorProvider()),
          ChangeNotifierProvider(create: (_) => nmp.NetworkMonitorProvider()),
          ChangeNotifierProvider(create: (_) => sop.SystemOptimizerProvider()),
        ],
        child: SysMasterApp(config: config),
      )
    );
  } catch (e) {
    // 閿欒澶勭悊
    debugPrint('鍒濆鍖栭敊璇? $e');
    runApp(
      MultiProvider(
        providers: [
          Provider<appConfig.AppConfig>.value(value: appConfig.AppConfig.defaultConfig()),
          ChangeNotifierProvider(create: (_) => smp.SystemMaintenanceProvider()),
          ChangeNotifierProvider(create: (_) => pmp.PerformanceMonitorProvider()),
          ChangeNotifierProvider(create: (_) => nmp.NetworkMonitorProvider()),
          ChangeNotifierProvider(create: (_) => sop.SystemOptimizerProvider()),
        ],
        child: SysMasterApp(config: appConfig.AppConfig.defaultConfig()),
      ),
    );
  }
}

// 搴旂敤绋嬪簭绫? 鏀寔鍔ㄦ€佷富棰樺垏鎹?class SysMasterApp extends StatefulWidget {
  final appConfig.AppConfig config;

  const SysMasterApp({super.key, required this.config});

  @override
  State<SysMasterApp> createState() => _SysMasterAppState();
}

class _SysMasterAppState extends State<SysMasterApp> {
  late appConfig.AppConfig _currentConfig;

  @override
  void initState() {
    super.initState();
    _currentConfig = widget.config;
  }

  /// 鏇存柊搴旂敤閰嶇疆锛屼富瑕佺敤浜庝富棰樺垏鎹?  void updateConfig(appConfig.AppConfig newConfig) {
    setState(() {
      _currentConfig = newConfig;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SysMaster Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        colorScheme:
            ColorScheme.fromSwatch(primarySwatch: Colors.blue).copyWith(
          primary: const Color(0xFF1976D2),
          secondary: const Color(0xFF4CAF50),
          error: const Color(0xFFF44336),
          surface: const Color(0xFFFFFFFF),
          onSurface: const Color(0xFF212121),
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
          surface: const Color(0xFF121212),
          onSurface: const Color(0xFFFFFFFF),
        ),
      ),
      themeMode: _currentConfig.themeMode,
      home: const MainNavigator(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// 鍗犱綅绗﹂〉闈紝鐢ㄤ簬鏇挎崲闇€瑕佹潈闄愰厤缃殑椤甸潰
class PlaceholderScreen extends StatelessWidget {
  final core.String title;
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

// 绠€鍗曠殑HomeScreen鏇夸唬
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SysMaster Pro'),
      ),
      body: const Center(
        child: Text('娆㈣繋浣跨敤SysMaster Pro'),
      ),
    );
  }
}

// 绠€鍗曠殑SettingsScreen鏇夸唬
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('璁剧疆'),
      ),
      body: const Center(
        child: Text('璁剧疆椤甸潰'),
      ),
    );
  }
}

// 绠€鍗曠殑鎬ц兘鐩戞帶椤甸潰鏇夸唬
class PerformanceMonitorScreen extends StatelessWidget {
  const PerformanceMonitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('鎬ц兘鐩戞帶'),
      ),
      body: const Center(
        child: Text('鎬ц兘鐩戞帶椤甸潰'),
      ),
    );
  }
}

// 绠€鍗曠殑缁存姢涓績椤甸潰鏇夸唬
class MaintenanceCenterPage extends StatelessWidget {
  const MaintenanceCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('缁存姢涓績'),
      ),
      body: const Center(
        child: Text('缁存姢涓績椤甸潰'),
      ),
    );
  }
}

// 涓诲鑸櫒锛屼娇鐢ㄧ畝鍗曠殑搴曢儴瀵艰埅
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  core.int _selectedIndex = 0; // 褰撳墠閫変腑鐨勯〉闈㈢储寮?  
  // 绠€鍖栫殑椤甸潰鍒楄〃
  final core.List<Widget> _pages = [
    const HomeScreen(),
    const PerformanceMonitorScreen(),
    const LogViewerScreen(),
    const SystemInfoScreen(),
    const SettingsScreen(),
  ];

  // 椤甸潰鏍囬
  final core.List<core.String> _titles = [
    '棣栭〉',
    '鎬ц兘鐩戞帶',
    '鏃ュ織',
    '绯荤粺淇℃伅',
    '璁剧疆',
  ];

  void _onItemSelected(core.int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: '棣栭〉',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: '鎬ц兘',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: '鏃ュ織',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info),
            label: '绯荤粺',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: '璁剧疆',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        onTap: _onItemSelected,
      ),
    );
  }
}