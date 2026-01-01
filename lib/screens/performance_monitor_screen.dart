// 文件 performance_monitor_screen.dart
// 版本: 1.0.15
// 更新日期: 2026-01-01 12:00
// 作者: Sut
// 描述: 性能监控屏幕组件，用于显示实时系统性能数据

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/modules/performance_monitor.dart';
import 'package:sysmaster_pro/models/performance_data.dart';

/// 性能监控屏幕
class PerformanceMonitorScreen extends StatefulWidget {
  const PerformanceMonitorScreen({Key? key}) : super(key: key);

  @override
  PerformanceMonitorScreenState createState() =>
      PerformanceMonitorScreenState();
}

class PerformanceMonitorScreenState extends State<PerformanceMonitorScreen> {
  /// 性能监控服务实例
  final PerformanceMonitor _performanceMonitor = PerformanceMonitor();

  /// 当前性能数据
  CpuPerformanceData? _currentCpuData;
  MemoryPerformanceData? _currentMemoryData;

  /// 历史数据点，用于绘制图表
  List<double> _cpuHistory = [];
  List<double> _memoryHistory = [];

  /// 最大历史数据点数
  static const int _maxHistoryPoints = 120;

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
          _cpuHistory.add(data.usage);
          if (_cpuHistory.length > _maxHistoryPoints) {
            _cpuHistory.removeAt(0);
          }
        });
      });

      // 监听内存数据
      _performanceMonitor.memoryDataStream.listen((data) {
        setState(() {
          _currentMemoryData = data;
          _memoryHistory.add(data.usage);
          if (_memoryHistory.length > _maxHistoryPoints) {
            _memoryHistory.removeAt(0);
          }
        });
      });

      // 监听磁盘数据
      _performanceMonitor.diskDataStream.listen((data) {
        setState(() {
          _currentDiskData = data;
          _diskHistory.add(data.utilization);
          if (_diskHistory.length > _maxHistoryPoints) {
            _diskHistory.removeAt(0);
          }
        });
      });

      // 监听网络数据
      _performanceMonitor.networkDataStream.listen((data) {
        setState(() {
          _currentNetworkData = data;
          _networkHistory.add(data.utilization);
          if (_networkHistory.length > _maxHistoryPoints) {
            _networkHistory.removeAt(0);
          }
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

  /// 构建性能卡片
    Widget _buildPerformanceCard({
    required String title,
    required String value,
    required List<double> chartData,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2D2D30),
          borderRadius: BorderRadius.circular(8.0),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFFB0B0B0),
                fontSize: 14.0,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12.0),
            // 简单的文本显示，不使用图表
            Text(
              '最近数据: ${chartData.isEmpty ? 0.0 : chartData.last.toStringAsFixed(1)}%',
              style: TextStyle(
                color: color,
                fontSize: 14.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  dget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1E1E),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            const Text(
              '性能监控',
              style: TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16.0),

            // 顶部概览卡片
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // CPU 使用率卡片
                _buildPerformanceCard(
                  title: 'CPU',
                  value: '${_currentCpuData?.usage.toStringAsFixed(1) ?? 0.0}%',
                  chartData: _cpuHistory,
                  color: Colors.lightBlue,
                ),
                const SizedBox(width: 16.0),
                // 内存使用率卡片
                _buildPerformanceCard(
                  title: '内存',
                  value: '${_currentMemoryData?.usage.toStringAsFixed(1) ?? 0.0}%',
                  chartData: _memoryHistory,
                  color: Colors.lightGreen,
                ),
                const SizedBox(width: 16.0),
                // 磁盘使用率卡片
                _buildPerformanceCard(
                  title: '磁盘',
                  value: '${_currentDiskData?.utilization.toStringAsFixed(1) ?? 0.0}%',
                  chartData: _diskHistory,
                  color: Colors.orange,
                ),
                const SizedBox(width: 16.0),
                // 网络使用率卡片
                _buildPerformanceCard(
                  title: '网络',
                  value: '${_currentNetworkData?.utilization.toStringAsFixed(1) ?? 0.0}%',
                  chartData: _networkHistory,
                  color: Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 16.0),

            // CPU 详细监控卡片
            _buildDetailCard(
              title: 'CPU',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CPU 使用率历史图表
                  SizedBox(
                    height: 200,
                    child: _buildLineChart(
                      data: _cpuHistory,
                      color: const Color(0xFF4A90E2),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_currentCpuData?.usage.toStringAsFixed(1) ?? 0.0}% 使用率',
                        style: const TextStyle(
                          fontSize: 14.0,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${_formatFrequency(_currentCpuData?.frequency ?? 0)}',
                        style: const TextStyle(
                          fontSize: 14.0,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '温度: ${_currentCpuData?.temperature.toStringAsFixed(1) ?? 0.0}°C',
                        style: const TextStyle(
                          fontSize: 14.0,
                          color: Color(0xFFB0B0B0),
                        ),
                      ),
                      Text(
                        '${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}',
                        style: const TextStyle(
                          fontSize: 14.0,
                          color: Color(0xFFB0B0B0),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 内存和磁盘详细监控卡片
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildDetailCard(
                    title: '内存',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 内存使用率历史图表
                        SizedBox(
                          height: 150,
                          child: _buildLineChart(
                            data: _memoryHistory,
                            color: Colors.lightGreen,
                          ),
                        ),
                        const SizedBox(height: 16.0),
                        Text(
                          '${_currentMemoryData?.usage.toStringAsFixed(1) ?? 0.0}% 使用率',
                          style: const TextStyle(
                            fontSize: 14.0,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          '已用: ${_formatBytes(_currentMemoryData?.usedPhysical ?? 0)} / 可用: ${_formatBytes(_currentMemoryData?.availablePhysical ?? 0)}',
                          style: const TextStyle(
                            fontSize: 14.0,
                            color: Color(0xFFB0B0B0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: _buildDetailCard(
                    title: '磁盘',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 磁盘使用率历史图表
                        SizedBox(
                          height: 150,
                          child: _buildLineChart(
                            data: _diskHistory,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 16.0),
                        Text(
                          '${_currentDiskData?.utilization.toStringAsFixed(1) ?? 0.0}% 使用率',
                          style: const TextStyle(
                            fontSize: 14.0,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          '读取: ${_formatRate(_currentDiskData?.readSpeed ?? 0)} / 写入: ${_formatRate(_currentDiskData?.writeSpeed ?? 0)}',
                          style: const TextStyle(
                            fontSize: 14.0,
                            color: Color(0xFFB0B0B0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),

            // 网络详细监控卡片
            _buildDetailCard(
              title: '网络',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 网络使用率历史图表
                  SizedBox(
                    height: 150,
                    child: _buildLineChart(
                      data: _networkHistory,
                      color: Colors.purple,
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Text(
                    '${_currentNetworkData?.utilization.toStringAsFixed(1) ?? 0.0}% 使用率',
                    style: const TextStyle(
                      fontSize: 14.0,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '下载: ${_formatRate(_currentNetworkData?.downloadSpeed ?? 0)}',
                        style: const TextStyle(
                          fontSize: 14.0,
                          color: Color(0xFFB0B0B0),
                        ),
                      ),
                      Text(
                        '上传: ${_formatRate(_currentNetworkData?.uploadSpeed ?? 0)}',
                        style: const TextStyle(
                          fontSize: 14.0,
                          color: Color(0xFFB0B0B0),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建性能卡片
  Widget _buildPerformanceCard({
    required String title,
    required String value,
    required List<double> chartData,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: const Color(0xFF2D2D2D),
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: const Color(0xFF444444)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            SizedBox(
              height: 40,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: const FlBorderData(show: false),
                  minX: 0,
                  maxX: chartData.length.toDouble() - 1,
                  minY: 0,
                  maxY: 100,
                  lineBarsData: [
                    LineChartBarData(
                      spots: chartData.asMap().entries.map((entry) {
                        return FlSpot(entry.key.toDouble(), entry.value);
                      }).toList(),
                      isCurved: true,
                      barWidth: 2,
                      color: color,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withValues(alpha: 51), // 0.2 opacity
                      ),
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

  /// 构建详细信息卡片
  Widget _buildDetailCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFF444444)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16.0),
          child,
        ],
      ),
    );
  }

  /// 构建折线图
  Widget _buildLineChart({
    required List<double> data,
    required Color color,
  }) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: true,
          horizontalInterval: 20,
          verticalInterval: 20,
          getDrawingHorizontalLine: (value) {
            return const FlLine(
              color: Color(0xFF333333),
              strokeWidth: 1,
            );
          },
          getDrawingVerticalLine: (value) {
            return const FlLine(
              color: Color(0xFF333333),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 20,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}%',
                  style: const TextStyle(
                    color: Color(0xFFB0B0B0),
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: const Color(0xFF444444)),
        ),
        minX: 0,
        maxX: (data.length - 1).toDouble(),
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: data.asMap().entries.map((entry) {
              return FlSpot(entry.key.toDouble(), entry.value);
            }).toList(),
            isCurved: true,
            barWidth: 2,
            color: color,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 51), // 0.2 opacity
            ),
          ),
        ],
      ),
    );
  }
}
