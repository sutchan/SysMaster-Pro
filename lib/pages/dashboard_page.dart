import 'dart:async';
import 'package:flutter/material.dart';
import '../services/system_info_service.dart';
import '../services/performance_monitor_service.dart';
import '../modules/log_manager.dart';

/// 仪表盘页面
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final SystemInfoService _systemInfoService = SystemInfoService();
  final PerformanceMonitorService _performanceMonitorService = PerformanceMonitorService();
  
  // 系统概览数据
  Map<String, dynamic> _systemOverview = {};
  // 性能数据
  Map<String, dynamic> _performanceData = {
    'cpuUsage': 0.0,
    'memoryUsage': 0.0,
    'diskUsage': 0.0,
    'networkUpload': 0.0,
    'networkDownload': 0.0,
  };
  // 系统健康状态
  Map<String, dynamic> _systemHealth = {};
  // 网络速度
  Map<String, dynamic> _networkSpeed = {
    'uploadSpeed': 0.0,
    'downloadSpeed': 0.0,
  };
  
  // 更新定时器
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _startMonitoring();
  }

  @override
  void dispose() {
    _stopMonitoring();
    super.dispose();
  }

  /// 加载初始数据
  Future<void> _loadInitialData() async {
    try {
      final systemOverview = await _systemInfoService.getSystemOverview();
      final systemHealth = await _systemInfoService.getSystemHealth();
      
      setState(() {
        _systemOverview = systemOverview;
        _systemHealth = systemHealth;
      });
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('加载初始数据失败: $e', 'DashboardPage');
    }
  }

  /// 开始监控
  void _startMonitoring() {
    _updateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updatePerformanceData();
    });
    
    _performanceMonitorService.startMonitoring();
    _performanceMonitorService.performanceStream.listen((data) {
      setState(() {
        if (data.containsKey('cpuUsage')) {
          _performanceData['cpuUsage'] = data['cpuUsage'];
        }
        if (data.containsKey('memoryUsage')) {
          _performanceData['memoryUsage'] = data['memoryUsage'];
        }
        if (data.containsKey('diskUsage')) {
          _performanceData['diskUsage'] = data['diskUsage'];
        }
        if (data.containsKey('uploadSpeed')) {
          _networkSpeed['uploadSpeed'] = data['uploadSpeed'];
        }
        if (data.containsKey('downloadSpeed')) {
          _networkSpeed['downloadSpeed'] = data['downloadSpeed'];
        }
      });
    });
  }

  /// 停止监控
  void _stopMonitoring() {
    _updateTimer?.cancel();
    _performanceMonitorService.stopMonitoring();
  }

  /// 更新性能数据
  Future<void> _updatePerformanceData() async {
    try {
      // 这里应该调用实际的系统API获取性能数据
      // 目前使用模拟数据
      setState(() {
        _performanceData['cpuUsage'] = _generateRandomValue(0, 100);
        _performanceData['memoryUsage'] = _generateRandomValue(0, 100);
        _performanceData['diskUsage'] = _generateRandomValue(0, 100);
      });
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('更新性能数据失败: $e', 'DashboardPage');
    }
  }

  /// 生成随机值
  double _generateRandomValue(double min, double max) {
    return min + (max - min) * (DateTime.now().millisecond / 1000);
  }

  /// 构建系统概览卡片
  Widget _buildSystemOverviewCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '系统概览',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                  title: '运行时间',
                  value: _systemOverview['uptime'] ?? '0h 0m',
                  icon: Icons.timer,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 构建概览项
  Widget _buildOverviewItem({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue, size: 24),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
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
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Icon(icon, color: color, size: 16),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (progress > 0) LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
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
        title: const Text('仪表盘'),
        elevation: 0,
        toolbarHeight: 48,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 系统概览
            _buildSystemOverviewCard(),
            const SizedBox(height: 12),
            
            // 性能指标
            const Text(
              '性能指标',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.8,
              children: [
                // CPU使用率
                _buildMetricCard(
                  title: 'CPU使用率',
                  value: '${_performanceData['cpuUsage'].toStringAsFixed(1)}%',
                  icon: Icons.memory,
                  color: Colors.blue,
                  progress: _performanceData['cpuUsage'] / 100,
                ),
                // 内存使用率
                _buildMetricCard(
                  title: '内存使用率',
                  value: '${_performanceData['memoryUsage'].toStringAsFixed(1)}%',
                  icon: Icons.sd_storage,
                  color: Colors.green,
                  progress: _performanceData['memoryUsage'] / 100,
                ),
                // 磁盘使用率
                _buildMetricCard(
                  title: '磁盘使用率(C:)',
                  value: '${_performanceData['diskUsage'].toStringAsFixed(1)}%',
                  icon: Icons.storage,
                  color: Colors.orange,
                  progress: _performanceData['diskUsage'] / 100,
                ),
                // 上传速度
                _buildMetricCard(
                  title: '上传速度',
                  value: '${(_networkSpeed['uploadSpeed'] / 1024).toStringAsFixed(1)} KB/s',
                  icon: Icons.upload,
                  color: Colors.purple,
                  progress: 0,
                ),
                // 下载速度
                _buildMetricCard(
                  title: '下载速度',
                  value: '${(_networkSpeed['downloadSpeed'] / 1024).toStringAsFixed(1)} KB/s',
                  icon: Icons.download,
                  color: Colors.teal,
                  progress: 0,
                ),
                // 运行时间
                _buildMetricCard(
                  title: '运行时间',
                  value: _systemOverview['uptime'] ?? '0h 0m',
                  icon: Icons.timer,
                  color: Colors.red,
                  progress: 0,
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // 系统健康状态
            const Text(
              '系统健康状态',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.all(12),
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
            ),
          ],
        ),
      ),
    );
  }

  /// 构建健康状态项
  Widget _buildHealthItem({
    required String title,
    required String value,
    required String status,
  }) {
    Color statusColor = Colors.green;
    if (status == 'warning') {
      statusColor = Colors.orange;
    } else if (status == 'error') {
      statusColor = Colors.red;
    }

    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: statusColor),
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