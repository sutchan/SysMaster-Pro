/// 文件名: dashboard_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-29
/// 描述: 仪表盘页面，展示系统概览信息
/// 作者: Sut

import 'dart:async';
import 'package:flutter/material.dart';
import '../modules/log_manager.dart';
import '../services/system_info_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final SystemInfoService _systemInfoService = SystemInfoService();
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
  bool _isLoading = true;
  StreamSubscription? _systemOverviewSubscription;

  @override
  void initState() {
    super.initState();
    _loadSystemOverview();
    _startRealTimeUpdates();
  }

  @override
  void dispose() {
    // 取消流订阅，防止内存泄漏和setState() called after dispose()错误
    _systemOverviewSubscription?.cancel();
    super.dispose();
  }

  /// 加载系统概览数据
  Future<void> _loadSystemOverview() async {
    try {
      setState(() {
        _isLoading = true;
      });
      final data = await _systemInfoService.getSystemOverview();
      setState(() {
        _systemOverview = data;
        _isLoading = false;
      });
    } catch (e) {
      LogManager.logError('加载系统概览数据失败: $e', 'DashboardPage');
      setState(() {
        _isLoading = false;
      });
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
      elevation: 2.0,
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
                    Icon(icon, color: color, size: 24.0),
                    const SizedBox(width: 8.0),
                    Text(title),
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
                  style: Theme.of(context).textTheme.bodySmall,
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
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.storage, color: Colors.orange, size: 24.0),
                SizedBox(width: 8.0),
                Text('磁盘使用率'),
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
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(disk['deviceId']),
                              Text('${disk['usedPercent'].toStringAsFixed(1)}%'),
                            ],
                          ),
                          const SizedBox(height: 4.0),
                          LinearProgressIndicator(
                            value: disk['usedPercent'] / 100,
                            backgroundColor: Colors.grey[200],
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
                            minHeight: 6.0,
                            borderRadius: BorderRadius.circular(3.0),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            '${_formatBytes(disk['usedSpace'], 1)} / ${_formatBytes(disk['size'], 1)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              )
            else
              const Center(child: Text('未检测到磁盘')),
          ],
        ),
      ),
    );
  }
}
