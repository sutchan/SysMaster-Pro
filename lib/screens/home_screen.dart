import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'settings_screen.dart';
import 'disk_manager_screen.dart';
import 'network_monitor_screen.dart';
import 'process_manager_screen.dart';
import 'memory_optimizer_screen.dart';
import 'system_optimizer_screen.dart';
import '../pages/maintenance_center_page.dart';
import '../modules/performance_monitor.dart';
import '../modules/memory_cleaner.dart';
import '../modules/log_manager.dart';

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

  // 系统优化相关
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  
  // 性能监控和内存清理模块
  late PerformanceMonitor _performanceMonitor;
  late MemoryCleaner _memoryCleaner;

  @override
  void initState() {
    super.initState();
    // 初始化模块
      _performanceMonitor = PerformanceMonitor();
      _memoryCleaner = MemoryCleaner();
      
      // 初始化日志管理器
      LogManager.init();
    
    // 配置定时清理 - 每小时检查一次，当内存使用超过3GB时自动清理
    _memoryCleaner.configureScheduledCleanup(ScheduledCleanupConfig(
      enabled: true,
      interval: Duration(hours: 1),
      level: MemoryCleanLevel.normal,
      cleanupTypes: [
        CleanupType.fileSystemCache,
        CleanupType.systemServicesCache,
        CleanupType.tempFiles,
        CleanupType.processWorkingSet
      ],
      memoryThresholdMB: 3072, // 3GB
      autoCleanWhenThresholdExceeded: true,
    ));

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
    
    // 释放性能监控和内存清理模块
    _performanceMonitor.dispose();
    _memoryCleaner.dispose();
    
    super.dispose();
  }

  Future<void> _initializeData() async {
    // 模拟初始化延迟，提升用户体验
    await Future.delayed(const Duration(milliseconds: 500));

    // 初始化性能监控器
    _performanceMonitor.initialize(
      samplingInterval: 1,
      enableCpuMonitoring: true,
      enableMemoryMonitoring: true,
      enableDiskMonitoring: true,
      enableNetworkMonitoring: true,
      enableGpuMonitoring: true,
    );

    // 加载系统信息
    await _loadSystemInfo();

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

  Future<void> _loadSystemInfo() async {
    try {
      // 使用DeviceUtils获取系统信息
      final computerName = await DeviceUtils.getComputerName();
      final osVersion = await DeviceUtils.getOsVersion();
      final cpuInfo = await DeviceUtils.getCpuInfo();
      
      setState(() {
        _computerName = computerName ?? 'Unknown';
        _osVersion = osVersion ?? 'Unknown OS';
        _cpuName = cpuInfo ?? 'Unknown CPU';
        _gpuName = 'GPU信息获取中...'; // 实际项目中可以从专门的GPU信息获取方法获取
        
        // 获取内存信息
        _totalMemory = await DeviceUtils.getTotalMemory() ?? 0;
        
        // 获取磁盘信息
        final diskInfo = _performanceMonitor.getCurrentPerformanceData();
        if (diskInfo != null) {
          _diskTotal = '${(diskInfo.diskTotal / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
          _diskUsed = '${(diskInfo.diskUsed / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
        } else {
          _diskTotal = '获取中...';
          _diskUsed = '获取中...';
        }
        
        _ipAddress = await DeviceUtils.getLocalIpAddress() ?? 'Unknown';
        _runningProcessCount = 0; // 实际项目中可以从专门的进程监控方法获取
      });
    } catch (e) {
      LogManager.error('加载系统信息失败: $e', 'HomeScreen');
      
      // 加载失败时使用默认值
      setState(() {
        _computerName = 'Unknown';
        _osVersion = 'Unknown OS';
        _cpuName = 'Unknown CPU';
        _gpuName = 'Unknown GPU';
        _totalMemory = 0;
        _diskTotal = 'Unknown';
        _diskUsed = 'Unknown';
        _ipAddress = 'Unknown';
        _runningProcessCount = 0;
      });
    }
  }

  void _startPerformanceMonitoring() {
    // 启动定时器，每1秒更新一次性能数据
    _performanceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updatePerformanceData();
    });
  }

  void _updatePerformanceData() {
    try {
      // 从性能监控器获取真实性能数据
      final performanceData = _performanceMonitor.getCurrentPerformanceData();
      
      if (performanceData != null) {
        setState(() {
          _currentCpuUsage = performanceData.cpuUsage;
          _currentMemoryUsage = performanceData.totalMemory > 0 
              ? (performanceData.usedMemory / performanceData.totalMemory) * 100
              : 0;
          _currentGpuUsage = performanceData.gpuUsage;
          _currentDiskReadSpeed = performanceData.diskReadSpeed;
          _currentDiskWriteSpeed = performanceData.diskWriteSpeed;
          _usedMemory = performanceData.usedMemory;
          
          // 更新图表数据
          _updateChartData();
          
          // 更新系统状态消息
          _updateStatusMessage();
        });
      }
    } catch (e) {
      LogManager.error('更新性能数据失败: $e', 'HomeScreen');
    }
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
    // 防止重复清理
    if (_isCleaningMemory) return;

    setState(() {
      _isCleaningMemory = true;
      _statusMessage = '正在清理内存...';
      _statusColor = primaryColor;
    });

    try {
      // 执行智能清理，根据系统状态自动决定清理策略
      final result = await _memoryCleaner.performSmartCleanup();
      
      // 强制更新性能数据以显示清理效果
      _updatePerformanceData();
      
      setState(() {
        _statusMessage = result.message;
        _statusColor = result.success ? successColor : dangerColor;
      });

      // 显示反馈
      _showFeedbackSnackbar(result.success 
          ? '内存清理成功完成，释放了${result.freedMemoryMB}MB内存'
          : '内存清理失败: ${result.message}'
      );
    } catch (e) {
      LogManager.error('执行内存清理失败: $e', 'HomeScreen');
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
    // 防止重复优化
    if (_isOptimizing) return;

    setState(() {
      _isOptimizing = true;
      _statusMessage = '正在优化系统...';
      _statusColor = primaryColor;
    });

    try {
      // 执行激进级别的内存清理作为系统优化的一部分
      final result = await _memoryCleaner.cleanMemoryAsync(
        MemoryCleanLevel.aggressive,
        [
          CleanupType.fileSystemCache,
          CleanupType.systemServicesCache,
          CleanupType.tempFiles,
          CleanupType.processWorkingSet,
        ],
      );
      
      // 强制更新性能数据
      _updatePerformanceData();
      
      // 模拟其他系统优化操作
      await Future.delayed(const Duration(seconds: 1));
      
      setState(() {
        _statusMessage = '系统优化完成';
        _statusColor = successColor;
      });

      // 显示反馈
      _showFeedbackSnackbar('系统优化成功完成，释放了${result.freedMemoryMB}MB内存');
    } catch (e) {
      LogManager.error('系统优化失败: $e', 'HomeScreen');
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
      case '维护中心':
        return const MaintenanceCenterPage();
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
                  length: 3,
                  child: Column(
                    children: [
                      TabBar(
                        labelColor: primaryColor,
                        unselectedLabelColor: Colors.grey[500],
                        indicatorColor: primaryColor,
                        tabs: const [
                          Tab(text: '性能'),
                          Tab(text: '系统信息'),
                          Tab(text: '维护中心'),
                        ],
                        onTap: (index) {
                          setState(() {
                            if (index == 0) {
                              _selectedTab = '性能';
                            } else if (index == 1) {
                              _selectedTab = '系统信息';
                            } else if (index == 2) {
                              _selectedTab = '维护中心';
                            }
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
