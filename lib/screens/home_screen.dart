import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'settings_screen.dart';
import 'disk_manager_screen.dart';
import 'network_monitor_screen.dart';
import 'process_manager_screen.dart';
import 'memory_optimizer_screen.dart';
import 'system_optimizer_screen.dart';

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

Color getCardBackgroundColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF1E1E1E)
      : const Color(0xFFFFFFFF);
}

Color getLightCardBackgroundColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF2C2C2C)
      : const Color(0xFFF8F9FA);
}

// 为DateTime添加格式化方法的扩展
extension DateTimeExtensions on DateTime {
  String formatTime() {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:${second.toString().padLeft(2, '0')}';
  }
}

/// 系统主页面
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  // 模块实例 - 如果需要性能监控和系统优化功能，可以取消注释以下行
  // late PerformanceMonitor _performanceMonitor;
  // late SystemOptimizer _systemOptimizer;

  // 性能数据
  final List<FlSpot> _cpuUsageData = [];
  final List<FlSpot> _memoryUsageData = [];
  final List<FlSpot> _gpuUsageData = [];
  final List<FlSpot> _diskReadSpeedData = [];
  final List<FlSpot> _diskWriteSpeedData = [];
  int _runningProcessCount = 0;
  int _dataCounter = 0;

  // 当前性能数据
  double _currentCpuUsage = 0.0;
  double _currentMemoryUsage = 0.0;
  double _currentGpuUsage = 0.0;
  double _currentDiskReadSpeed = 0.0;
  double _currentDiskWriteSpeed = 0.0;
  int _totalMemory = 0;
  int _usedMemory = 0;

  // 系统信息
  String _computerName = '未知';
  String _osVersion = '未知';
  String _cpuName = '未知';
  String _gpuName = '未知';
  String _diskTotal = '未知';
  String _diskUsed = '未知';
  String _ipAddress = '未知';

  // UI 状态
  bool _isOptimizing = false;
  bool _isCleaningMemory = false;
  String _statusMessage = '系统状态正常';
  Color _statusColor = successColor;
  Timer? _performanceTimer;
  String _selectedTab = '性能'; // 默认选中性能标签
  bool _isLoading = true;

  // 动画控制器
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    // 初始化模块 - 如果需要性能监控和系统优化功能，可以取消注释以下行
    // _performanceMonitor = PerformanceMonitor();
    // _systemOptimizer = SystemOptimizer();

    // 初始化动画控制器
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    // 异步初始化
    _initializeData();
  }

  @override
  void dispose() {
    // 清理定时器和动画控制器
    if (_performanceTimer != null) {
      _performanceTimer!.cancel();
      _performanceTimer = null;
    }
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    // 模拟初始化延迟，提升用户体验
    await Future.delayed(const Duration(milliseconds: 500));

    // 加载系统信息
    // 这里应该调用性能监控模块获取实时数据
    // 为了演示，我们使用模拟数据
    _loadSystemInfo();

    // 启动性能监控定时器
    _startPerformanceMonitoring();

    // 启动动画
    _fadeController.forward();
    _slideController.forward();

    // 更新加载状态
    setState(() {
      _isLoading = false;
    });
  }

  void _loadSystemInfo() {
    // 模拟加载系统信息
    // 实际应用中应该调用系统API获取真实信息
    setState(() {
      _computerName = 'DESKTOP-ABC123';
      _osVersion = 'Windows 11 Pro 22H2';
      _cpuName = 'Intel Core i7-12700K';
      _gpuName = 'NVIDIA GeForce RTX 4070';
      _totalMemory = 32 * 1024 * 1024 * 1024; // 32GB
      _diskTotal = '1.0 TB';
      _diskUsed = '450 GB';
      _ipAddress = '192.168.1.100';
      _runningProcessCount = 86;
    });
  }

  void _startPerformanceMonitoring() {
    // 启动定时器，每1秒更新一次性能数据
    _performanceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updatePerformanceData();
    });
  }

  void _updatePerformanceData() {
    // 模拟更新性能数据
    // 实际应用中应该调用系统API获取真实数据
    final random = Random();

    setState(() {
      // 生成随机的性能数据，模拟真实系统波动
      _currentCpuUsage = 20 + random.nextDouble() * 60; // 20%-80%
      _currentMemoryUsage = 30 + random.nextDouble() * 50; // 30%-80%
      _currentGpuUsage = 10 + random.nextDouble() * 70; // 10%-80%
      _currentDiskReadSpeed = random.nextDouble() * 100; // 0-100 MB/s
      _currentDiskWriteSpeed = random.nextDouble() * 50; // 0-50 MB/s
      _usedMemory = (_totalMemory * _currentMemoryUsage / 100).floor();

      // 更新图表数据
      _updateChartData();

      // 更新系统状态消息
      _updateStatusMessage();
    });
  }

  void _updateChartData() {
    // 限制数据点数量，保持图表流畅
    const maxDataPoints = 60;

    // 添加新数据点
    _cpuUsageData.add(FlSpot(_dataCounter.toDouble(), _currentCpuUsage));
    _memoryUsageData.add(FlSpot(_dataCounter.toDouble(), _currentMemoryUsage));
    _gpuUsageData.add(FlSpot(_dataCounter.toDouble(), _currentGpuUsage));
    _diskReadSpeedData
        .add(FlSpot(_dataCounter.toDouble(), _currentDiskReadSpeed));
    _diskWriteSpeedData
        .add(FlSpot(_dataCounter.toDouble(), _currentDiskWriteSpeed));

    // 移除旧数据点
    if (_cpuUsageData.length > maxDataPoints) {
      _cpuUsageData.removeAt(0);
      _memoryUsageData.removeAt(0);
      _gpuUsageData.removeAt(0);
      _diskReadSpeedData.removeAt(0);
      _diskWriteSpeedData.removeAt(0);
    }

    // 更新计数器
    _dataCounter++;
  }

  void _updateStatusMessage() {
    // 根据性能数据更新系统状态消息
    if (_currentCpuUsage > 90 || _currentMemoryUsage > 90) {
      _statusMessage = '系统负载过高';
      _statusColor = dangerColor;
    } else if (_currentCpuUsage > 70 || _currentMemoryUsage > 70) {
      _statusMessage = '系统负载较高';
      _statusColor = warningColor;
    } else {
      _statusMessage = '系统状态正常';
      _statusColor = successColor;
    }
  }

  Future<void> _cleanMemory() async {
    // 模拟内存清理过程
    if (_isCleaningMemory) return;

    setState(() {
      _isCleaningMemory = true;
      _statusMessage = '正在清理内存...';
      _statusColor = primaryColor;
    });

    try {
      // 这里应该调用内存清理模块的实际方法
      // 模拟清理延迟
      await Future.delayed(const Duration(seconds: 2));

      // 模拟清理效果
      final random = Random();
      setState(() {
        _currentMemoryUsage = 20 + random.nextDouble() * 20; // 20%-40%
        _usedMemory = (_totalMemory * _currentMemoryUsage / 100).floor();
        _statusMessage = '内存清理完成';
        _statusColor = successColor;
      });

      // 显示反馈
      _showFeedbackSnackbar('内存清理成功完成');
    } catch (e) {
      setState(() {
        _statusMessage = '内存清理失败';
        _statusColor = dangerColor;
      });
    } finally {
      setState(() {
        _isCleaningMemory = false;
      });
    }
  }

  Future<void> _optimizeSystem() async {
    // 模拟系统优化过程
    if (_isOptimizing) return;

    setState(() {
      _isOptimizing = true;
      _statusMessage = '正在优化系统...';
      _statusColor = primaryColor;
    });

    try {
      // 这里应该调用系统优化模块的实际方法
      // 模拟优化延迟
      await Future.delayed(const Duration(seconds: 3));

      setState(() {
        _statusMessage = '系统优化完成';
        _statusColor = successColor;
      });

      // 显示反馈
      _showFeedbackSnackbar('系统优化成功完成');
    } catch (e) {
      setState(() {
        _statusMessage = '系统优化失败';
        _statusColor = dangerColor;
      });
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  void _showFeedbackSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: successColor,
      ),
    );
  }

  // 构建性能指标卡片
  Widget _buildDiskMetricCard() {
    return Container(
      color: getLightCardBackgroundColor(context),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.all(2.0),
      height: 75,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 磁盘读写速度显示
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '磁盘读写',
                style: TextStyle(
                  color: Colors.grey[300],
                  fontSize: 12,
                ),
              ),
              Text(
                '${_currentDiskReadSpeed.toStringAsFixed(1)} / ${_currentDiskWriteSpeed.toStringAsFixed(1)} MB/s',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          // 磁盘读写速度图表
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minX: max(0, _dataCounter - 30).toDouble(),
                maxX: _dataCounter.toDouble(),
                minY: 0,
                maxY: 100,
                lineBarsData: [
                  LineChartBarData(
                    spots: _diskReadSpeedData,
                    isCurved: true,
                    color: primaryColor,
                    barWidth: 2,
                    dotData: FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: _diskWriteSpeedData,
                    isCurved: true,
                    color: secondaryColor,
                    barWidth: 2,
                    dotData: FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 构建区域标题
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    );
  }

  // 构建状态卡片
  Widget _buildStatusCard() {
    return Card(
      color: getCardBackgroundColor(context),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // 减小内边距
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 32, // 减小图标容器大小
                  height: 32, // 减小图标容器大小
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _statusColor.withOpacity(0.2),
                  ),
                  child: Center(
                    child: Icon(
                      _currentCpuUsage > 90 || _currentMemoryUsage > 90
                          ? Icons.warning_amber
                          : Icons.check_circle,
                      color: _statusColor,
                      size: 16, // 减小图标大小
                    ),
                  ),
                ),
                const SizedBox(width: 12), // 减小间距
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusMessage,
                      style: TextStyle(
                        color: _statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14, // 减小字体大小
                      ),
                    ),
                    Text(
                      '最后更新: ${DateTime.now().formatTime()}',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 10, // 减小字体大小
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Text(
              '进程数: $_runningProcessCount',
              style: TextStyle(
                color: Colors.grey[300],
                fontSize: 12, // 减小字体大小
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 根据内存使用率获取颜色
  Color _getMemoryColor(double usage) {
    if (usage > 90) return dangerColor;
    if (usage > 70) return warningColor;
    return successColor;
  }

  Widget _buildSystemInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12.0), // 减小整体内边距
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('系统信息'),
          const SizedBox(height: 12),

          // 计算机基本信息卡片
          Card(
            color: getCardBackgroundColor(context),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0), // 减小内边距
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '计算机基本信息',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildSystemInfoItem('计算机名称', _computerName),
                      _buildSystemInfoItem('操作系统', _osVersion),
                      _buildSystemInfoItem('CPU', _cpuName),
                      _buildSystemInfoItem('GPU', _gpuName),
                      _buildSystemInfoItem('内存',
                          '${(_totalMemory / 1024 / 1024 / 1024).toStringAsFixed(0)} GB'),
                      _buildSystemInfoItem('IP地址', _ipAddress),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 存储信息卡片
          Card(
            color: getCardBackgroundColor(context),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0), // 减小内边距
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '存储信息',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '主磁盘 (C:)',
                        style: TextStyle(
                          color: Colors.grey[300],
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '$_diskUsed / $_diskTotal',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  // 磁盘使用率进度条
                  SizedBox(
                    height: 8,
                    child: LinearProgressIndicator(
                      value: 0.45, // 示例值：45%
                      backgroundColor: Colors.grey[700],
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '45% 已使用',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 11,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// 根据选中的标签导航到相应的功能屏幕
  Widget _navigateToFeatureScreen() {
    switch (_selectedTab) {
      case '性能':
        return _buildPerformanceTab();
      case '系统信息':
        return _buildSystemInfoTab();
      case '磁盘管理':
        return const DiskManagerScreen();
      case '网络监控':
        return const NetworkMonitorScreen();
      case '进程管理':
        return const ProcessManagerScreen();
      case '内存优化':
        return const MemoryOptimizerScreen();
      case '系统优化':
        return const SystemOptimizerScreen();
      default:
        return _buildEmptyTab();
    }
  }

  /// 构建性能监控页面
  Widget _buildPerformanceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12.0),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('实时性能'),
          const SizedBox(height: 12),
          _buildStatusCard(),
          const SizedBox(height: 16),

          // 主要性能指标卡片
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildMetricCard(
                  'CPU使用率',
                  '${_currentCpuUsage.toStringAsFixed(1)}%',
                  _getMemoryColor(_currentCpuUsage),
                  Icons.memory),
              _buildMetricCard(
                  '内存使用率',
                  '${_currentMemoryUsage.toStringAsFixed(1)}%',
                  _getMemoryColor(_currentMemoryUsage),
                  Icons.storage),
              _buildMetricCard(
                  'GPU使用率',
                  '${_currentGpuUsage.toStringAsFixed(1)}%',
                  _getMemoryColor(_currentGpuUsage),
                  Icons.smartphone),
              _buildMetricCard(
                  '已用内存',
                  '${(_usedMemory / 1024 / 1024 / 1024).toStringAsFixed(1)} GB',
                  _getMemoryColor(_currentMemoryUsage),
                  Icons.memory_rounded),
            ],
          ),

          const SizedBox(height: 16),
          _buildSectionTitle('磁盘性能'),
          const SizedBox(height: 12),
          _buildDiskMetricCard(),

          const SizedBox(height: 20),
          _buildQuickActions(),
        ],
      ),
    );
  }

  /// 构建性能指标卡片
  Widget _buildMetricCard(
      String title, String value, Color indicatorColor, IconData icon) {
    return Card(
      color: getCardBackgroundColor(context),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 12,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: indicatorColor.withOpacity(0.2),
                  ),
                  child: Icon(
                    icon,
                    size: 16,
                    color: indicatorColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建快速操作按钮区域
  Widget _buildQuickActions() {
    return Card(
      color: getCardBackgroundColor(context),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '快速操作',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _cleanMemory,
                    icon: Icon(
                      Icons.cleaning_services,
                      color: Colors.white,
                    ),
                    label: Text(
                      _isCleaningMemory ? '清理中...' : '清理内存',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _optimizeSystem,
                    icon: Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                    ),
                    label: Text(
                      _isOptimizing ? '优化中...' : '优化系统',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: secondaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 显示功能未实现的占位符界面
  Widget _buildEmptyTab() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32.0),
        decoration: BoxDecoration(
          color: getCardBackgroundColor(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[700]!, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.install_desktop_outlined,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              '此功能正在积极开发中，请稍后再试',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SysMaster Pro'),
        backgroundColor: getBackgroundColor(context),
        actions: [
          // 添加设置按钮到AppBar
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
                  length: 2,
                  child: Column(
                    children: [
                      TabBar(
                        labelColor: primaryColor,
                        unselectedLabelColor: Colors.grey[500],
                        indicatorColor: primaryColor,
                        tabs: const [
                          Tab(text: '性能'),
                          Tab(text: '系统信息'),
                        ],
                        onTap: (index) {
                          setState(() {
                            _selectedTab = index == 0 ? '性能' : '系统信息';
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

  /// 打开设置页面
  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SettingsScreen()),
    );
  }
}
