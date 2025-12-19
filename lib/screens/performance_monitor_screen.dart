// 文件 performance_monitor_screen.dart
// 版本: 1.0.0
// 更新日期: 2025-12-18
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CPU 监控卡片
            CardWidget(
              title: 'CPU 监控',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('使用率: ${_currentCpuData?.usage.toStringAsFixed(1) ?? 0.0}%'),
                      Text('频率: ${_formatFrequency(_currentCpuData?.frequency ?? 0)}'),
                      Text('温度: ${_currentCpuData?.temperature.toStringAsFixed(1) ?? 0.0}°C'),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  LinearProgressIndicator(
                    value: (_currentCpuData?.usage ?? 0) / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 内存监控卡片
            CardWidget(
              title: '内存监控',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('使用率: ${_currentMemoryData?.usage.toStringAsFixed(1) ?? 0.0}%'),
                      Text('已用: ${_formatBytes(_currentMemoryData?.usedPhysical ?? 0)}'),
                      Text('可用: ${_formatBytes(_currentMemoryData?.availablePhysical ?? 0)}'),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  LinearProgressIndicator(
                    value: (_currentMemoryData?.usage ?? 0) / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('物理内存总量: ${_formatBytes(_currentMemoryData?.totalPhysical ?? 0)}'),
                      Text('虚拟内存总量: ${_formatBytes(_currentMemoryData?.totalVirtual ?? 0)}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 磁盘监控卡片
            CardWidget(
              title: '磁盘监控',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('使用率: ${_currentDiskData?.utilization.toStringAsFixed(1) ?? 0.0}%'),
                      Text('读取: ${_formatRate(_currentDiskData?.readSpeed ?? 0)}'),
                      Text('写入: ${_formatRate(_currentDiskData?.writeSpeed ?? 0)}'),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  LinearProgressIndicator(
                    value: (_currentDiskData?.utilization ?? 0) / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 网络监控卡片
            CardWidget(
              title: '网络监控',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('接口: ${_currentNetworkData?.interfaceName ?? '未知'}'),
                      Text('下载: ${_formatRate(_currentNetworkData?.downloadSpeed ?? 0)}'),
                      Text('上传: ${_formatRate(_currentNetworkData?.uploadSpeed ?? 0)}'),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  LinearProgressIndicator(
                    value: (_currentNetworkData?.utilization ?? 0) / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.purple),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
