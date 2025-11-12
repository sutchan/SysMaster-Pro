import 'dart:core' as core;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/models/app_config.dart';
import 'package:sysmaster_pro/providers/app_config_provider.dart';
import 'package:sysmaster_pro/providers/system_maintenance_provider.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';

void main() async {
  // 鍒濆鍖朏lutter
  WidgetsFlutterBinding.ensureInitialized();
  
  // 璁板綍骞冲彴淇℃伅
  debugPrint('Running on: ${ThemeMode.system.name}');
  
  // 鍔犺浇閰嶇疆
  final appConfigProvider = AppConfigProvider();
  await appConfigProvider.loadConfig();
  
  // 鍚姩搴旂敤
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => appConfigProvider),
        ChangeNotifierProvider(create: (context) => SystemMaintenanceProvider()),
        ChangeNotifierProvider(create: (context) => PerformanceMonitorProvider()),
      ],
      child: const SysMasterApp(),
    ),
  );
}

// 涓诲簲鐢ㄧ被
class SysMasterApp extends StatefulWidget {
  const SysMasterApp({super.key});

  @override
  _SysMasterAppState createState() => _SysMasterAppState();
}

class _SysMasterAppState extends State<SysMasterApp> {
  @override
  void initState() {
    super.initState();
    // 搴旂敤鍒濆鍖栭€昏緫
    updateConfig();
  }

  void updateConfig() {
    // 閰嶇疆鏇存柊閫昏緫
    final config = Provider.of<AppConfigProvider>(context, listen: false);
    // 鍙互鍦ㄨ繖閲屾坊鍔犻厤缃洿鏂扮殑閫昏緫
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SysMaster Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      themeMode: Provider.of<AppConfigProvider>(context).themeMode,
      home: const MainNavigator(),
    );
  }
}

// 鍗犱綅灞忓箷锛屽綋娌℃湁瀹為檯椤甸潰鏃舵樉绀?class PlaceholderScreen extends StatelessWidget {
  final core.String title;
  const PlaceholderScreen(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title 寮€鍙戜腑...')),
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

// 绠€鍗曠殑PerformanceMonitorScreen鏇夸唬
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

// 绠€鍗曠殑MaintenanceCenterPage鏇夸唬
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

// 涓诲鑸櫒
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
    const SettingsScreen(),
    const PerformanceMonitorScreen(),
    const MaintenanceCenterPage(),
  ];
  
  // 椤甸潰鏍囬鍒楄〃
  final core.List<core.String> _titles = [
    '棣栭〉',
    '璁剧疆',
    '鎬ц兘鐩戞帶',
    '缁存姢涓績',
  ];
  
  // 瀵艰埅椤归€夋嫨澶勭悊鍑芥暟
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
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: '棣栭〉',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: '璁剧疆',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.speed),
            label: '鎬ц兘',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build),
            label: '缁存姢',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemSelected,
      ),
    );
  }
}