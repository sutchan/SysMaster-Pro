import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/services/system_info_service.dart';
import 'package:sysmaster_pro/services/performance_monitor_service.dart';
import '../modules/log_manager.dart';

/// ?/// 
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final SystemInfoService _systemInfoService = SystemInfoService();
  final PerformanceMonitorService _performanceMonitorService = PerformanceMonitorService();
  
  // 
  Map<String, dynamic> _systemOverview = {};
  // 
  Map<String, dynamic> _performanceData = {
    'cpuUsage': 0.0,
    'memoryUsage': 0.0,
    'diskUsage': 0.0,
    'networkUpload': 0.0,
    'networkDownload': 0.0,
  };
  // ?  Map<String, dynamic> _systemHealth = {};
  // 
  Map<String, dynamic> _networkSpeed = {
    'uploadSpeed': 0.0,
    'downloadSpeed': 0.0,
  };
  
  // ?  Timer? _updateTimer;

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

  /// 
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
      await logManager.logError(': $e', 'DashboardPage');
    }
  }

  /// ?  void _startMonitoring() {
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

  /// 
  void _stopMonitoring() {
    _updateTimer?.cancel();
    _performanceMonitorService.stopMonitoring();
  }

  /// 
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
      await logManager.logError(': $e', 'DashboardPage');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('?),
        elevation: 0,
        toolbarHeight: 48,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 
            _buildSystemOverviewCard(),
            const SizedBox(height: 12),
            
            // 
            const Text(
              '',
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
                // CPU?                _buildMetricCard(
                  title: 'CPU?,
                  value: '${_performanceData['cpuUsage'].toStringAsFixed(1)}%',
                  icon: Icons.memory,
                  color: Colors.blue,
                  progress: _performanceData['cpuUsage'] / 100,
                ),
                // ?                _buildMetricCard(
                  title: '?,
                  value: '${_performanceData['memoryUsage'].toStringAsFixed(1)}%',
                  icon: Icons.sd_storage,
                  color: Colors.green,
                  progress: _performanceData['memoryUsage'] / 100,
                ),
                // ?                _buildMetricCard(
                  title: '?(C:)',
                  value: '${_performanceData['diskUsage'].toStringAsFixed(1)}%',
                  icon: Icons.storage,
                  color: Colors.orange,
                  progress: _performanceData['diskUsage'] / 100,
                ),
                // 
                _buildMetricCard(
                  title: '',
                  value: '${(_networkSpeed['uploadSpeed'] / 1024).toStringAsFixed(1)} KB/s',
                  icon: Icons.upload,
                  color: Colors.purple,
                  progress: 0,
                ),
                // 
                _buildMetricCard(
                  title: '',
                  value: '${(_networkSpeed['downloadSpeed'] / 1024).toStringAsFixed(1)} KB/s',
                  icon: Icons.download,
                  color: Colors.teal,
                  progress: 0,
                ),
                // 
                _buildMetricCard(
                  title: '',
                  value: _systemOverview['uptime'] ?? '0h 0m',
                  icon: Icons.timer,
                  color: Colors.red,
                  progress: 0,
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // ?            const Text(
              '?,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildHealthStatusCard(),
          ],
        ),
      ),
    );
  }

  /// 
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
              '',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSystemInfoItem(
                  label: '',
                  value: _systemOverview['osName'] ?? '',
                ),
                _buildSystemInfoItem(
                  label: '',
                  value: _systemOverview['osVersion'] ?? '',
                ),
                _buildSystemInfoItem(
                  label: '',
                  value: _systemOverview['architecture'] ?? '',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// ?  Widget _buildSystemInfoItem({required String label, required String value}) {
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

  /// 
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

  /// ?  Widget _buildHealthStatusCard() {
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
                  '?,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: _systemHealth['status'] == 'healthy' ? Colors.green[100] : Colors.red[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _systemHealth['status'] == 'healthy' ? '' : '',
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
                  label: 'CPU',
                  value: '${_systemHealth['cpuTemperature'] ?? ''}C',
                  status: _systemHealth['cpuTemperatureStatus'] ?? 'normal',
                ),
                _buildHealthItem(
                  label: '?,
                  value: '${_systemHealth['fanSpeed'] ?? ''} RPM',
                  status: _systemHealth['fanSpeedStatus'] ?? 'normal',
                ),
                _buildHealthItem(
                  label: '?,
                  value: _systemHealth['batteryStatus'] ?? '',
                  status: _systemHealth['batteryStatus'] == 'charging' ? 'normal' : 'warning',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 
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
