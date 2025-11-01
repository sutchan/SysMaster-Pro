import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider';

import 'settings_screen.dart';
import '../pages/maintenance_center_page.dart';
import '../screens/performance_monitor_screen.dart';
import '../main.dart'; // 导入_MainNavigatorState
import '../modules/system_maintenance_provider.dart';

// 定义主题颜色
const Color primaryColor = Color(0xFF4A6FFF);
const Color secondaryColor = Color(0xFF43D1AF);
const Color warningColor = Color(0xFFFF9800);
const Color dangerColor = Color(0xFFF44336);
const Color successColor = Color(0xFF4CAF50);

/// 根据当前主题获取相应的颜色
Color getBackgroundColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF121212)
      : const Color(0xFFF5F5F5);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  // 必要的状态字段

  // UI 状态
  Timer? _performanceTimer;
  final String _selectedTab = '性能';
  bool _isLoading = true;

  // 系统优化相关
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    _startPerformanceMonitoring();
    _loadSystemInfo();
  }

  void _initializeAnimation() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
  }

  void _startPerformanceMonitoring() async {
    // 启动性能监控逻辑
    _performanceTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updatePerformanceData();
    });
  }

  void _loadSystemInfo() async {
    try {
      // 加载系统信息
      setState(() {
        _isLoading = false;
        _fadeController.forward();
      });
    } catch (e) {
      // 暂时注释掉日志记录，等待LogManager实现
      // LogManager.logError('加载系统信息失败: $e', 'HomeScreen');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _updatePerformanceData() {
    // 模拟性能数据更新
  }

  Widget _navigateToFeatureScreen() {
    switch (_selectedTab) {
      case '性能':
        return _buildPerformanceScreen();
      case '系统信息':
        return _buildSystemInfoScreen();
      case '维护中心':
        return const MaintenanceCenterPage();
      default:
        return _buildPerformanceScreen();
    }
  }

  Widget _buildPerformanceScreen() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const Text('性能监控', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text('点击下方按钮进入详细性能监控界面', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // 跳转到性能监控界面
                      if (context.mounted) {
                        // 如果在主导航中，设置选中索引为性能监控
                        // 这里假设性能监控在侧边栏中的索引是6
                        // 或者使用导航push
                        final mainNavigatorState = context.findAncestorStateOfType<_MainNavigatorState>();
                        if (mainNavigatorState != null) {
                          mainNavigatorState.setState(() {
                            mainNavigatorState._selectedIndex = 6; // 性能监控的索引
                          });
                        } else {
                          // 如果无法找到MainNavigator，使用普通导航
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const PerformanceMonitorScreen()),
                          );
                        }
                      }
                    },
                    child: const Text('进入性能监控'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemInfoScreen() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: const Column(
        children: [
          Text('系统信息'),
        ],
      ),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SysMaster Pro'),
        backgroundColor: getBackgroundColor(context),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            tooltip: '设置',
          ),
        ],
      ),
      backgroundColor: getBackgroundColor(context),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: DefaultTabController(
                  length: 3,
                  child: Column(
                    children: <Widget>[
                      TabBar(
                        labelColor: primaryColor,
                        unselectedLabelColor: Colors.grey[500],
                        indicatorColor: primaryColor,
                        tabs: const <Tab>[
                          Tab(text: '性能'),
                          Tab(text: '系统信息'),
                          Tab(text: '维护中心'),
                        ],
                        onTap: (index) {
                          setState(() {
                            // 这里暂时不修改 _selectedTab，因为它是 final
                          });
                        },
                      ),
                      Expanded(
                        child: _navigateToFeatureScreen(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _performanceTimer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }
}