// 文件 performance_monitor_screen.dart
// 版本: 1.0.14
// 更新日期: 2025-12-20
// 作者: Sut
// 描述: 性能监控屏幕组件，用于显示实时系统性能数据

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/modules/performance_monitor.dart';
import 'package:sysmaster_pro/models/performance_data.dart';
import 'package:sysmaster_pro/widgets/card_widget.dart';

/// 性能监控屏幕
class PerformanceMonitorScreen extends StatefulWidget {
  const PerformanceMonitorScreen({Key? key}) : super(key: key);

  @override
  PerformanceMonitorScreenState createState() => PerformanceMonitorScreenState();
}

class PerformanceMonitorScreenState extends State<PerformanceMonitorScreen> {
  /// 性能监控服务实例
  final PerformanceMonitor _performanceMonitor = PerformanceMonitor();

  /// 当前性能数据
  CpuPerformanceData? _currentCpuData;
  MemoryPerformanceData? _currentMemoryData;
  DiskPerformanceData? _currentDiskData;
  NetworkPerformanceData? _currentNetworkData;

  @override
  void initState() {
    super.initState();
    _initializePerformanceMonitor();
  }

  @override
  void dispose() {
    _disposePerformanceMonitor();
    super.dispose();
  }

  /// 初始化性能监控服务
  Future<void> _initializePerformanceMonitor() async {
    try {
      // 初始化性能监控
      await _performanceMonitor.initialize();

      // 监听 CPU 数据
      _performanceMonitor.cpuDataStream.listen((data) {
        setState(() {
          _currentCpuData = data;
        });
      });

      // 监听内存数据
      _performanceMonitor.memoryDataStream.listen((data) {
        setState(() {
          _currentMemoryData = data;
        });
      });

      // 监听磁盘数据
      _performanceMonitor.diskDataStream.listen((data) {
        setState(() {
          _currentDiskData = data;
        });
      });

      // 监听网络数据
      _performanceMonitor.networkDataStream.listen((data) {
        setState(() {
          _currentNetworkData = data;
        });
      });
    } catch (e) {
      // 处理初始化失败
      print('性能监控初始化失败: $e');
    }
  }

  /// 释放性能监控服务
  Future<void> _disposePerformanceMonitor() async {
    await _performanceMonitor.close();
  }

  /// 格式化字节数
  String _formatBytes(int bytes, {int decimals = 2}) {
    if (bytes == 0) return '0 B';

    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];

    final i = (log(bytes.abs().toDouble()) / log(k)).floor();

    return '${(bytes.abs() / pow(k, i).toDouble()).toStringAsFixed(decimals)} ${sizes[i]}';
  }

  /// 格式化速率
  String _formatRate(double bytesPerSec) {
    if (bytesPerSec == 0) return '0 B/s';

    const k = 1024;
    const sizes = ['B/s', 'KB/s', 'MB/s', 'GB/s', 'TB/s'];

    final i = (log(bytesPerSec.abs()) / log(k)).floor();

    return '${(bytesPerSec.abs() / pow(k, i).toDouble()).toStringAsFixed(2)} ${sizes[i]}';
  }

  /// 格式化频率
  String _formatFrequency(int hertz) {
    if (hertz == 0) return '0 Hz';

    if (hertz < 1000) {
      return '$hertz Hz';
    } else if (hertz < 1000000) {
      return '${(hertz / 1000).toStringAsFixed(2)} MHz';
    } else {
      return '${(hertz / 1000000).toStringAsFixed(2)} GHz';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('性能监控'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 顶部概览卡片
            CardWidget(
              title: '系统概览',
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16.0,
                crossAxisSpacing: 16.0,
                children: [
                  // CPU 使用率卡片
                  _buildMetricCard(
                    title: 'CPU 使用率',
                    value: '${_currentCpuData?.usage.toStringAsFixed(1) ?? 0.0}%',
                    icon: Icons.memory,
                    color: Colors.blue,
                    progress: (_currentCpuData?.usage ?? 0) / 100,
                    details: [
                      '频率: ${_formatFrequency(_currentCpuData?.frequency ?? 0)}',
                      '温度: ${_currentCpuData?.temperature.toStringAsFixed(1) ?? 0.0}°C',
                    ],
                  ),
                  // 内存使用率卡片
                  _buildMetricCard(
                    title: '内存使用率',
                    value: '${_currentMemoryData?.usage.toStringAsFixed(1) ?? 0.0}%',
                    icon: Icons.sd_storage,
                    color: Colors.green,
                    progress: (_currentMemoryData?.usage ?? 0) / 100,
                    details: [
                      '已用: ${_formatBytes(_currentMemoryData?.usedPhysical ?? 0)}',
                      '可用: ${_formatBytes(_currentMemoryData?.availablePhysical ?? 0)}',
                    ],
                  ),
                  // 磁盘使用率卡片
                  _buildMetricCard(
                    title: '磁盘使用率',
                    value: '${_currentDiskData?.utilization.toStringAsFixed(1) ?? 0.0}%',
                    icon: Icons.drive_eta,
                    color: Colors.orange,
                    progress: (_currentDiskData?.utilization ?? 0) / 100,
                    details: [
                      '读取: ${_formatRate(_currentDiskData?.readSpeed ?? 0)}',
                      '写入: ${_formatRate(_currentDiskData?.writeSpeed ?? 0)}',
                    ],
                  ),
                  // 网络使用率卡片
                  _buildMetricCard(
                    title: '网络使用率',
                    value: '${_currentNetworkData?.utilization.toStringAsFixed(1) ?? 0.0}%',
                    icon: Icons.network_check,
                    color: Colors.purple,
                    progress: (_currentNetworkData?.utilization ?? 0) / 100,
                    details: [
                      '下载: ${_formatRate(_currentNetworkData?.downloadSpeed ?? 0)}',
                      '上传: ${_formatRate(_currentNetworkData?.uploadSpeed ?? 0)}',
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // CPU 详细监控卡片
            CardWidget(
              title: 'CPU 详情',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: _buildCircularProgress(
                          value: (_currentCpuData?.usage ?? 0) / 100,
                          label: '使用率',
                          color: Colors.blue,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              '${_formatFrequency(_currentCpuData?.frequency ?? 0)}',
                              style: const TextStyle(
                                fontSize: 24.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('当前频率'),
                            const SizedBox(height: 16.0),
                            Text(
                              '${_currentCpuData?.temperature.toStringAsFixed(1) ?? 0.0}°C',
                              style: const TextStyle(
                                fontSize: 24.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('当前温度'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 内存详细监控卡片
            CardWidget(
              title: '内存详情',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: _buildCircularProgress(
                          value: (_currentMemoryData?.usage ?? 0) / 100,
                          label: '使用率',
                          color: Colors.green,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              _formatBytes(_currentMemoryData?.usedPhysical ?? 0),
                              style: const TextStyle(
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('已用内存'),
                            const SizedBox(height: 16.0),
                            Text(
                              _formatBytes(_currentMemoryData?.availablePhysical ?? 0),
                              style: const TextStyle(
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('可用内存'),
                            const SizedBox(height: 16.0),
                            Text(
                              _formatBytes(_currentMemoryData?.totalPhysical ?? 0),
                              style: const TextStyle(
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('总内存'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 磁盘和网络监控卡片
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CardWidget(
                    title: '磁盘详情',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCircularProgress(
                          value: (_currentDiskData?.utilization ?? 0) / 100,
                          label: '使用率',
                          color: Colors.orange,
                          size: 120,
                        ),
                        const SizedBox(height: 16.0),
                        Text(
                          '读取速度: ${_formatRate(_currentDiskData?.readSpeed ?? 0)}',
                          style: const TextStyle(fontSize: 16.0),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          '写入速度: ${_formatRate(_currentDiskData?.writeSpeed ?? 0)}',
                          style: const TextStyle(fontSize: 16.0),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: CardWidget(
                    title: '网络详情',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCircularProgress(
                          value: (_currentNetworkData?.utilization ?? 0) / 100,
                          label: '使用率',
                          color: Colors.purple,
                          size: 120,
                        ),
                        const SizedBox(height: 16.0),
                        Text(
                          '接口: ${_currentNetworkData?.interfaceName ?? '未知'}',
                          style: const TextStyle(fontSize: 16.0),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          '下载速度: ${_formatRate(_currentNetworkData?.downloadSpeed ?? 0)}',
                          style: const TextStyle(fontSize: 16.0),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          '上传速度: ${_formatRate(_currentNetworkData?.uploadSpeed ?? 0)}',
                          style: const TextStyle(fontSize: 16.0),
                        ),
                      ],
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

  /// 构建指标卡片
  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required double progress,
    required List<String> details,
  }) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8.0),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
            Text(
              value,
              style: const TextStyle(
                fontSize: 28.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8.0),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
            const SizedBox(height: 12.0),
            ...details.map((detail) => Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Text(
                detail,
                style: TextStyle(
                  fontSize: 14.0,
                  color: Colors.grey[600],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  /// 构建圆形进度指示器
  Widget _buildCircularProgress({
    required double value,
    required String label,
    required Color color,
    double size = 150,
  }) {
    return Column(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: value,
                strokeWidth: 12.0,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(value * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: size * 0.25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: size * 0.15,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
