import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/services/system_info_service.dart';
import 'package:sysmaster_pro/services/performance_monitor_service.dart';
import '../modules/log_manager.dart';

/// 仪表盘页面
/// 显示系统概览、性能监控、系统健康状态和网络速度监控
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
  // 网络速度数据
  Map<String, dynamic> _networkSpeed = {
    'uploadSpeed': 0.0,
    'downloadSpeed': 0.0,
  };
  
  // 定时器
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
      final systemHealth = await _systemInfoService.getSystemHealthStatus();
      
      setState(() {
        _systemOverview = systemOverview;
        _systemHealth = systemHealth;
      });
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('加载初始数据失败: $e', 'DashboardPage');
    }
  }

  /// 开始监控数据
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

  /// 停止监控数据
  void _stopMonitoring() {
    _updateTimer?.cancel();
    _performanceMonitorService.stopMonitoring();
  }

  /// 更新性能数据
  Future<void> _updatePerformanceData() async {
    try {
      final cpuUsage = await _systemInfoService.getCpuUsage();
      final memoryUsage = await _systemInfoService.getMemoryUsage();
      final diskUsage = await _systemInfoService.getDiskUsage('C:');
      
      setState(() {
        _performanceData['cpuUsage'] = cpuUsage;
        _performanceData['memoryUsage'] = memoryUsage;
        _performanceData['diskUsage'] = diskUsage;
      });
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('更新性能数据失败: $e', 'DashboardPage');
    }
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
            // 系统概览卡片
            _buildSystemOverviewCard(),
            const SizedBox(height: 12),
            
            // 性能监控网格
            const Text(
              '性能监控',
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
                  title: '磁盘使用率 (C:)',
                  value: '${_performanceData['diskUsage'].toStringAsFixed(1)}%',
                  icon: Icons.storage,
                  color: Colors.orange,
                  progress: _performanceData['diskUsage'] / 100,
                ),
                // 网络上传速度
                _buildMetricCard(
                  title: '上传速度',
                  value: '${(_networkSpeed['uploadSpeed'] / 1024).toStringAsFixed(1)} KB/s',
                  icon: Icons.upload,
                  color: Colors.purple,
                  progress: 0,
                ),
                // 网络下载速度
                _buildMetricCard(
                  title: '下载速度',
                  value: '${(_networkSpeed['downloadSpeed'] / 1024).toStringAsFixed(1)} KB/s',
                  icon: Icons.download,
                  color: Colors.teal,
                  progress: 0,
                ),
                // 系统运行时间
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
            _buildHealthStatusCard(),
          ],
        ),
      ),
    );
  }

  /// 构建系统概览卡片
  Widget _buildSystemOverviewCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '系统概览',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSystemInfoItem(
                  label: '操作系统',
                  value: _systemOverview['osName'] ?? '未知',
                ),
                _buildSystemInfoItem(
                  label: '版本',
                  value: _systemOverview['osVersion'] ?? '未知',
                ),
                _buildSystemInfoItem(
                  label: '架构',
                  value: _systemOverview['architecture'] ?? '未知',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 构建系统信息项
  Widget _buildSystemInfoItem({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Icon(icon, color: color, size: 16),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (progress > 0) ...[
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 4,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 构建健康状态卡片
  Widget _buildHealthStatusCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '系统健康状态',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: _systemHealth['status'] == 'healthy' ? Colors.green[100] : Colors.red[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _systemHealth['status'] == 'healthy' ? '健康' : '异常',
                    style: TextStyle(
                      fontSize: 11,
                      color: _systemHealth['status'] == 'healthy' ? Colors.green[800] : Colors.red[800],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.2,
              children: [
                _buildHealthItem(
                  label: 'CPU温度',
                  value: '${_systemHealth['cpuTemperature'] ?? '未知'}°C',
                  status: _systemHealth['cpuTemperatureStatus'] ?? 'normal',
                ),
                _buildHealthItem(
                  label: '风扇转速',
                  value: '${_systemHealth['fanSpeed'] ?? '未知'} RPM',
                  status: _systemHealth['fanSpeedStatus'] ?? 'normal',
                ),
                _buildHealthItem(
                  label: '电池状态',
                  value: _systemHealth['batteryStatus'] ?? '未知',
                  status: _systemHealth['batteryStatus'] == 'charging' ? 'normal' : 'warning',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 构建健康状态项
  Widget _buildHealthItem({required String label, required String value, required String status}) {
    Color statusColor;
    switch (status) {
      case 'healthy':
        statusColor = Colors.green;
        break;
      case 'warning':
        statusColor = Colors.orange;
        break;
      case 'critical':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: statusColor),
        ),
      ],
    );
  }
}