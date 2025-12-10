/// 文件名: dashboard_page.dart

/// 版本: 1.0.9

/// 更新日期: 2025-12-05

/// 作者: Sut

/// 描述: SysMaster-Pro 仪表板页面，展示系统概览、性能指标和健康状态

import 'dart:async';

import 'dart:io';

import 'package:flutter/material.dart';

import '../modules/log_manager.dart';

import '../services/performance_monitor_service.dart';

import '../services/network_monitor_service.dart';

import '../services/system_info_service.dart';

import '../widgets/card_widget.dart';

import '../utils/theme_utils.dart';

/// 仪表盘页面

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // 性能数据

  final Map<String, double> _performanceData = {
    'cpuUsage': 0.0,
    'memoryUsage': 0.0,
    'diskUsage': 0.0,
  };

  // 网络速度

  final Map<String, double> _networkSpeed = {
    'uploadSpeed': 0.0,
    'downloadSpeed': 0.0,
  };

  // 系统概览

  final Map<String, String> _systemOverview = {
    'osName': 'Windows 11',
    'osVersion': '23H2',
    'cpuModel': 'Intel Core i7-12700K',
    'uptime': '2h 30m',
  };

  // 系统健康状态

  final Map<String, dynamic> _systemHealth = {
    'cpuTemperature': 45.5,
    'fanSpeed': 1500,
    'batteryLevel': 85,
    'batteryStatus': 'charging',
  };

  // 定时器

  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();

    _initializeData();

    _startUpdateTimer();
  }

  /// 初始化数据

  Future<void> _initializeData() async {
    await _updateSystemOverview();

    await _updateSystemHealth();
  }

  @override
  void dispose() {
    _stopUpdateTimer();

    super.dispose();
  }

  /// 启动更新定时器

  void _startUpdateTimer() {
    _updateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updatePerformanceData();

      _updateNetworkSpeed();
    });
  }

  /// 停止更新定时器

  void _stopUpdateTimer() {
    _updateTimer?.cancel();
  }

  /// 更新系统概览数据

  Future<void> _updateSystemOverview() async {
    try {
      final systemInfoService = SystemInfoService();

      final overview = await systemInfoService.getSystemOverview();

      final bootTime = await systemInfoService.getBootTime();

      final uptime = DateTime.now().difference(bootTime);

      // 获取CPU型号

      final cpuResult =
          await Process.run('wmic', ['cpu', 'get', 'Name', '/format:list']);

      final cpuOutput = cpuResult.stdout.toString();

      String cpuModel = 'Unknown';

      for (final line in cpuOutput.split('\n')) {
        if (line.startsWith('Name')) {
          cpuModel = line.split('=')[1].trim();

          break;
        }
      }

      setState(() {
        _systemOverview['osName'] = overview['osName'];

        _systemOverview['osVersion'] = overview['osVersion'];

        _systemOverview['cpuModel'] = cpuModel;

        _systemOverview['uptime'] =
            '${uptime.inHours}h ${uptime.inMinutes % 60}m';
      });
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('更新系统概览数据失败: $e', 'DashboardPage');
    }
  }

  /// 更新系统健康状态

  Future<void> _updateSystemHealth() async {
    try {
      final systemInfoService = SystemInfoService();

      final health = await systemInfoService.getSystemHealth();

      setState(() {
        _systemHealth['cpuTemperature'] = health['cpuTemperature'];

        _systemHealth['cpuTemperatureStatus'] = health['cpuTemperatureStatus'];

        _systemHealth['fanSpeed'] = health['fanSpeed'];

        _systemHealth['fanSpeedStatus'] = health['fanSpeedStatus'];

        _systemHealth['batteryLevel'] = health['batteryLevel'];

        _systemHealth['batteryStatus'] = health['batteryStatus'];
      });
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('更新系统健康状态失败: $e', 'DashboardPage');
    }
  }

  /// 更新性能数据

  Future<void> _updatePerformanceData() async {
    try {
      final performanceMonitor = PerformanceMonitorService();

      final performanceData = await performanceMonitor.getPerformanceData();

      setState(() {
        _performanceData['cpuUsage'] = performanceData['cpuUsage'] ?? 0.0;

        _performanceData['memoryUsage'] = performanceData['memoryUsage'] ?? 0.0;

        _performanceData['diskUsage'] = performanceData['diskUsage'] ?? 0.0;
      });
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('更新性能数据失败: $e', 'DashboardPage');
    }
  }

  /// 更新网络速度

  Future<void> _updateNetworkSpeed() async {
    try {
      final networkMonitor = NetworkMonitorService();

      final networkSpeed = await networkMonitor.getNetworkSpeed();

      setState(() {
        _networkSpeed['uploadSpeed'] = networkSpeed.uploadSpeed.toDouble();

        _networkSpeed['downloadSpeed'] = networkSpeed.downloadSpeed.toDouble();
      });
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('更新网络速度数据失败: $e', 'DashboardPage');
    }
  }

  /// 构建系统概览卡片

  Widget _buildSystemOverviewCard() {
    return CardWidget(
      title: '系统概览',
      icon: const Icon(Icons.computer, size: 24),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.spaceAround,
        children: [
          _buildOverviewItem(
            title: '操作系统',
            value: _systemOverview['osName'] ?? 'Windows 11',
            icon: Icons.computer,
          ),
          _buildOverviewItem(
            title: '版本',
            value: _systemOverview['osVersion'] ?? '23H2',
            icon: Icons.info_outline,
          ),
          _buildOverviewItem(
            title: 'CPU型号',
            value: _systemOverview['cpuModel'] ?? 'Intel Core i7',
            icon: Icons.memory,
          ),
          _buildOverviewItem(
            title: '运行时间',
            value: _systemOverview['uptime'] ?? '0h 0m',
            icon: Icons.timer,
          ),
        ],
      ),
    );
  }

  /// 构建概览项

  Widget _buildOverviewItem({
    required String title,
    required String value,
    required IconData icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 24),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: isDark
                ? AppTheme.darkSecondaryTextColor
                : AppTheme.lightSecondaryTextColor,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.darkTextColor : AppTheme.lightTextColor,
          ),
        ),
      ],
    );
  }

  /// 构建指标卡片

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required double progress,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CardWidget(
      title: title,
      icon: Icon(icon, color: color, size: 20),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkTextColor : AppTheme.lightTextColor,
            ),
          ),
          const SizedBox(height: 8),
          if (progress > 0)
            LinearProgressIndicator(
              value: progress,
              backgroundColor:
                  isDark ? AppTheme.darkBorderColor : AppTheme.lightBorderColor,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 页面标题

          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              '仪表盘',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),

          // 系统概览

          _buildSystemOverviewCard(),

          const SizedBox(height: 16),

          // 性能指标卡片

          CardWidget(
            title: '性能指标',
            icon: const Icon(Icons.show_chart, size: 24),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.8,
              children: [
                // CPU使用率

                _buildMetricCard(
                  title: 'CPU使用率',
                  value:
                      '${(_performanceData['cpuUsage'] ?? 0.0).toStringAsFixed(1)}%',
                  icon: Icons.memory,
                  color: AppTheme.primaryColor,
                  progress: (_performanceData['cpuUsage'] ?? 0.0) / 100,
                ),

                // 内存使用率

                _buildMetricCard(
                  title: '内存使用率',
                  value:
                      '${(_performanceData['memoryUsage'] ?? 0.0).toStringAsFixed(1)}%',
                  icon: Icons.sd_storage,
                  color: AppTheme.successColor,
                  progress: (_performanceData['memoryUsage'] ?? 0.0) / 100,
                ),

                // 磁盘使用率

                _buildMetricCard(
                  title: '磁盘使用率(C:)',
                  value:
                      '${(_performanceData['diskUsage'] ?? 0.0).toStringAsFixed(1)}%',
                  icon: Icons.storage,
                  color: AppTheme.warningColor,
                  progress: (_performanceData['diskUsage'] ?? 0.0) / 100,
                ),

                // 上传速度

                _buildMetricCard(
                  title: '上传速度',
                  value:
                      '${((_networkSpeed['uploadSpeed'] ?? 0.0) / 1024).toStringAsFixed(1)} KB/s',
                  icon: Icons.upload,
                  color: AppTheme.infoColor,
                  progress: 0,
                ),

                // 下载速度

                _buildMetricCard(
                  title: '下载速度',
                  value:
                      '${((_networkSpeed['downloadSpeed'] ?? 0.0) / 1024).toStringAsFixed(1)} KB/s',
                  icon: Icons.download,
                  color: AppTheme.successColor,
                  progress: 0,
                ),

                // 运行时间

                _buildMetricCard(
                  title: '运行时间',
                  value: _systemOverview['uptime'] ?? '0h 0m',
                  icon: Icons.timer,
                  color: AppTheme.primaryColorVariant2,
                  progress: 0,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 系统健康状态卡片

          CardWidget(
            title: '系统健康状态',
            icon: const Icon(Icons.health_and_safety, size: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildHealthItem(
                  title: 'CPU温度',
                  value: '${_systemHealth['cpuTemperature'] ?? 45.5}°C',
                  status: _systemHealth['cpuTemperatureStatus'] ?? 'normal',
                ),
                _buildHealthItem(
                  title: '风扇转速',
                  value: '${_systemHealth['fanSpeed'] ?? 1500} RPM',
                  status: _systemHealth['fanSpeedStatus'] ?? 'normal',
                ),
                _buildHealthItem(
                  title: '电池状态',
                  value: '${_systemHealth['batteryLevel'] ?? 85}%',
                  status: _systemHealth['batteryStatus'] ?? 'charging',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建健康状态项

  Widget _buildHealthItem({
    required String title,
    required String value,
    required String status,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color statusColor = AppTheme.successColor;

    if (status == 'warning') {
      statusColor = AppTheme.warningColor;
    } else if (status == 'error') {
      statusColor = AppTheme.errorColor;
    }

    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: isDark
                ? AppTheme.darkSecondaryTextColor
                : AppTheme.lightSecondaryTextColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.darkTextColor : AppTheme.lightTextColor,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: statusColor,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}
