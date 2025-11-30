/// 文件名: dashboard_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-29
/// 描述: 仪表盘页面，展示系统概览信息
/// 作者: Sut

import 'dart:async';
import 'dart:io'; // 导入Platform
import 'package:flutter/material.dart';
import '../modules/log_manager.dart';
import '../services/system_info_service.dart';
import '../services/network_monitor_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final SystemInfoService _systemInfoService = SystemInfoService();
  final NetworkMonitorService _networkMonitorService = NetworkMonitorService();
  Map<String, dynamic> _systemOverview = {
    'cpuUsage': 0.0,
    'memoryUsage': {
      'total': 0,
      'free': 0,
      'used': 0,
      'usedPercent': 0.0,
    },
    'diskUsage': [],
    'networkUsage': {
      'connections': 0,
    },
    'systemInfo': {
      'osVersion': '未知',
      'cpuName': '未知',
      'uptime': '未知',
      'hostname': '',
    },
    'processCount': 0,
  };
  Map<String, dynamic> _networkSpeed = {
    'uploadSpeed': 0.0,
    'downloadSpeed': 0.0,
  };
  Map<String, dynamic> _systemHealth = {
    'healthScore': 0,
    'healthStatus': '未知',
    'healthTips': [],
    'hardwareHealth': '未知',
    'softwareUpdateStatus': '未知',
    'securityStatus': '未知',
  };
  bool _isLoading = true;
  StreamSubscription? _systemOverviewSubscription;
  StreamSubscription? _networkSpeedSubscription;

  @override
  void initState() {
    super.initState();
    _loadSystemOverview();
    _startRealTimeUpdates();
    _startNetworkSpeedUpdates();
  }

  @override
  void dispose() {
    // 取消流订阅，防止内存泄漏和setState() called after dispose()错误
    _systemOverviewSubscription?.cancel();
    _networkSpeedSubscription?.cancel();
    super.dispose();
  }

  /// 加载系统概览数据
  Future<void> _loadSystemOverview() async {
    try {
      setState(() {
        _isLoading = true;
      });
      final data = await _systemInfoService.getSystemOverview();
      final healthStatus = await _systemInfoService.getSystemHealthStatus();
      setState(() {
        _systemOverview = data;
        _systemHealth = healthStatus;
        _isLoading = false;
      });
    } catch (e) {
      LogManager.logError('加载系统概览数据失败: $e', 'DashboardPage');
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 加载系统健康状态
  Future<void> _loadSystemHealthStatus() async {
    try {
      final healthStatus = await _systemInfoService.getSystemHealthStatus();
      setState(() {
        _systemHealth = healthStatus;
      });
    } catch (e) {
      LogManager.logError('加载系统健康状态失败: $e', 'DashboardPage');
    }
  }

  /// 启动实时更新
  void _startRealTimeUpdates() {
    _systemOverviewSubscription = _systemInfoService.listenSystemOverview(interval: const Duration(seconds: 2))
      .listen((data) {
        if (mounted) {
          setState(() {
            _systemOverview = data;
          });
        }
      });
  }

  /// 启动网络速度更新
  void _startNetworkSpeedUpdates() {
    _networkSpeedSubscription = _networkMonitorService.networkSpeedStream
      .listen((speed) {
        if (mounted) {
          setState(() {
            _networkSpeed = {
              'uploadSpeed': speed.uploadSpeed,
              'downloadSpeed': speed.downloadSpeed,
            };
          });
        }
      });
  }

  /// 格式化字节数
  String _formatBytes(int bytes, int decimals) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
    var i = 0;
    var size = bytes.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return "${size.toStringAsFixed(decimals)} ${suffixes[i]}";
  }

  /// 格式化网络速度
  String _formatNetworkSpeed(double speed) {
    if (speed <= 0) return "0 KB/s";
    if (speed < 1024) {
      return "${speed.toStringAsFixed(1)} KB/s";
    } else {
      return "${(speed / 1024).toStringAsFixed(1)} MB/s";
    }
  }

  /// 根据健康评分获取颜色
  Color _getHealthScoreColor(int score) {
    if (score >= 80) {
      return Colors.green;
    } else if (score >= 60) {
      return Colors.yellow;
    } else if (score >= 40) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('仪表盘'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 系统基本信息
                  Card(
                    elevation: 2.0,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '系统信息',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('CPU型号: ${_systemOverview['systemInfo']['cpuName']}'),
                              Text('进程数量: ${_systemOverview['processCount']}'),
                            ],
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('操作系统: ${_systemOverview['systemInfo']['osVersion']}'),
                              Text('启动时间: ${_systemOverview['systemInfo']['uptime']}'),
                            ],
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('计算机名: ${_systemOverview['systemInfo']['hostname']}'),
                              Text('用户: ${Platform.environment['USERNAME'] ?? '未知'}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  
                  // 系统健康状态
                  Card(
                    elevation: 2.0,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '系统健康状态',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16.0),
                          
                          // 健康评分
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('健康评分'),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                decoration: BoxDecoration(
                                  color: _getHealthScoreColor(_systemHealth['healthScore']),
                                  borderRadius: BorderRadius.circular(20.0),
                                ),
                                child: Text(
                                  '${_systemHealth['healthScore']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12.0),
                          
                          // 健康状态
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('健康状态'),
                              Text(
                                _systemHealth['healthStatus'],
                                style: TextStyle(
                                  color: _getHealthScoreColor(_systemHealth['healthScore']),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12.0),
                          
                          // 健康详情
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('硬件健康'),
                              Text(_systemHealth['hardwareHealth']),
                            ],
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('软件更新'),
                              Text(_systemHealth['softwareUpdateStatus']),
                            ],
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('安全状态'),
                              Text(_systemHealth['securityStatus']),
                            ],
                          ),
                          const SizedBox(height: 16.0),
                          
                          // 健康建议
                          Text(
                            '健康建议',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8.0),
                          ...(_systemHealth['healthTips'] as List<String>).map((tip) => 
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_outline, size: 16.0, color: Colors.blue),
                                  const SizedBox(width: 8.0),
                                  Expanded(
                                    child: Text(tip),
                                  ),
                                ],
                              ),
                            )
                          ).toList(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  
                  // 系统资源使用情况
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      // CPU使用率
                      _buildResourceCard(
                        context,
                        icon: Icons.memory,
                        title: 'CPU使用率',
                        value: '${_systemOverview['cpuUsage'].toStringAsFixed(1)}%',
                        progress: _systemOverview['cpuUsage'] / 100,
                        color: Colors.blue,
                      ),
                       
                      // 内存使用率
                      _buildResourceCard(
                        context,
                        icon: Icons.sd_storage,
                        title: '内存使用率',
                        value: '${_systemOverview['memoryUsage']['usedPercent'].toStringAsFixed(1)}%',
                        subtitle: '${_formatBytes(_systemOverview['memoryUsage']['used'], 2)} / ${_formatBytes(_systemOverview['memoryUsage']['total'], 2)}',
                        progress: _systemOverview['memoryUsage']['usedPercent'] / 100,
                        color: Colors.green,
                      ),
                       
                      // 磁盘使用率
                      _buildDiskCard(context),
                       
                      // 网络连接数
                      _buildResourceCard(
                        context,
                        icon: Icons.network_check,
                        title: '网络连接',
                        value: '${_systemOverview['networkUsage']['connections']}',
                        progress: 0.0,
                        color: Colors.purple,
                        showProgress: false,
                      ),
                      
                      // 网络上传速度
                      _buildResourceCard(
                        context,
                        icon: Icons.upload,
                        title: '上传速度',
                        value: _formatNetworkSpeed(_networkSpeed['uploadSpeed']),
                        progress: 0.0,
                        color: Colors.orange,
                        showProgress: false,
                      ),
                      
                      // 网络下载速度
                      _buildResourceCard(
                        context,
                        icon: Icons.download,
                        title: '下载速度',
                        value: _formatNetworkSpeed(_networkSpeed['downloadSpeed']),
                        progress: 0.0,
                        color: Colors.red,
                        showProgress: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  /// 构建资源卡片
  Widget _buildResourceCard(
    BuildContext context,
    {required IconData icon,
    required String title,
    required String value,
    String? subtitle,
    required double progress,
    required Color color,
    bool showProgress = true}) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Icon(icon, color: color, size: 24.0),
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ),
            if (showProgress)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 8.0,
                  borderRadius: BorderRadius.circular(4.0),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 构建磁盘卡片
  Widget _buildDiskCard(BuildContext context) {
    final disks = _systemOverview['diskUsage'] as List<dynamic>;
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Icon(Icons.storage, color: Colors.orange, size: 24.0),
                ),
                const SizedBox(width: 8.0),
                Text(
                  '磁盘使用率',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
            if (disks.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: disks.length,
                  itemBuilder: (context, index) {
                    final disk = disks[index] as Map<String, dynamic>;
                    final usedPercent = disk['usedPercent'] as double;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                disk['deviceId'],
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${usedPercent.toStringAsFixed(1)}%',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: _getDiskUsageColor(usedPercent),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6.0),
                          LinearProgressIndicator(
                            value: usedPercent / 100,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(_getDiskUsageColor(usedPercent)),
                            minHeight: 8.0,
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            '${_formatBytes(disk['usedSpace'], 1)} / ${_formatBytes(disk['size'], 1)}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              )
            else
              const Center(
                child: Text(
                  '未检测到磁盘',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 根据磁盘使用率获取颜色
  Color _getDiskUsageColor(double usage) {
    if (usage < 60) {
      return Colors.green;
    } else if (usage < 80) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }
}
