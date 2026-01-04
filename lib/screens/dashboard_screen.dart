// 文件 dashboard_screen.dart
// 版本: 1.0.12
// 更新日期: 2026-01-02
// 作者: Sut
// 描述: 仪表盘屏幕组件，用于显示系统概览信息，包含实时性能曲线图

import 'dart:math';
import 'package:flutter/material.dart';
import '../modules/system_info_monitor.dart';
import '../modules/performance_monitor.dart';
import '../modules/disk_space_analyzer.dart';
import '../modules/log_manager.dart';
import '../models/system_info.dart';
import 'package:fl_chart/fl_chart.dart';

/// 仪表盘屏幕
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  /// 系统信息监控器实例
  final SystemInfoMonitor _systemInfoMonitor = SystemInfoMonitor();

  /// 性能监控器实例
  final PerformanceMonitor _performanceMonitor = PerformanceMonitor();

  /// 磁盘空间分析器实例
  final DiskSpaceAnalyzer _diskSpaceAnalyzer = DiskSpaceAnalyzer();

  /// 日志管理器实例
  final LogManager _logManager = LogManager();

  /// 系统信息
  /// CPU 使用率
  double _cpuUsage = 0.0;

  /// 内存使用率
  double _memoryUsage = 0.0;

  /// 磁盘使用率
  double _diskUsage = 0.0;

  /// 网络使用率
  double _networkUsage = 0.0;

  /// GPU 使用率
  double _gpuUsage = 0.0;

  /// 历史数据列表，用于绘制图表
  List<double> _cpuHistory = [];
  List<double> _memoryHistory = [];
  List<double> _diskHistory = [];
  List<double> _networkHistory = [];
  List<double> _gpuHistory = [];

  /// 最大历史数据点数量
  static const int _maxDataPoints = 120;

  @override
  void initState() {
    super.initState();
    _loadDashboardInfo();
    _startMonitoring();
  }

  @override
  void dispose() {
    _stopMonitoring();
    super.dispose();
  }

  /// 加载仪表盘信息
  Future<void> _loadDashboardInfo() async {
    try {
      // 并行加载各种系统信息
      final systemOverviewFuture = _systemInfoMonitor.getSystemOverview();
      final diskInfoFuture = _diskSpaceAnalyzer.getDiskInfo();

      final results = await Future.wait([systemOverviewFuture, diskInfoFuture]);

      setState(() {
        final List<dynamic> disks = results[1] as List;
        if (disks.isNotEmpty) {
          // 使用正确的类型转换，diskInfo返回的是DiskInfo类型
          final disk = disks[0];
          // 检查disk是否有totalSize和usedSize属性
          if (disk is Map && disk.containsKey('totalSize') && disk.containsKey('usedSize')) {
            final totalSize = disk['totalSize'] as double;
            final usedSize = disk['usedSize'] as double;
            if (totalSize > 0) {
              _diskUsage = (usedSize / totalSize) * 100;
            }
          } else {
            // 直接访问属性，适用于DiskInfo类
            final totalSize = double.tryParse(disk.totalSize.toString()) ?? 0.0;
            final usedSize = double.tryParse(disk.usedSize.toString()) ?? 0.0;
            if (totalSize > 0) {
              _diskUsage = (usedSize / totalSize) * 100;
            }
          }
        }
      });
    } catch (e) {
      await _logManager.logError('加载仪表盘信息失败: $e', 'DashboardScreen');
    }
  }

  /// 开始监控系统性能
  void _startMonitoring() {
    // 初始化性能监控器
    _performanceMonitor.initialize().then((_) {
      // 监听 CPU 使用率变化
      _performanceMonitor.cpuDataStream.listen((data) {
        setState(() {
          _cpuUsage = data.usage;
          _addDataPoint(_cpuHistory, _cpuUsage);
        });
      });

      // 监听内存使用率变化
      _performanceMonitor.memoryDataStream.listen((data) {
        setState(() {
          _memoryUsage = data.usage;
          _addDataPoint(_memoryHistory, _memoryUsage);
        });
      });

      // 监听磁盘使用率变化
      _performanceMonitor.diskDataStream.listen((data) {
        setState(() {
          _diskUsage = data.utilization;
          _addDataPoint(_diskHistory, _diskUsage);
        });
      });

      // 监听网络使用率变化
      _performanceMonitor.networkDataStream.listen((data) {
        setState(() {
          // 简化处理，使用下载速度和上传速度的总和作为网络使用率
          _networkUsage =
              (data.downloadSpeed + data.uploadSpeed) / 100000; // 转换为百分比
          _networkUsage = _networkUsage.clamp(0.0, 100.0);
          _addDataPoint(_networkHistory, _networkUsage);
        });
      });
    });
  }

  /// 停止监控系统性能
  void _stopMonitoring() {
    _performanceMonitor.close();
  }

  /// 添加数据点到历史数据列表，并限制列表大小
  void _addDataPoint(List<double> dataList, double value) {
    dataList.add(value);
    if (dataList.length > _maxDataPoints) {
      dataList.removeAt(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: Row(
        children: [
          // 左侧系统概览面板
          Container(
            width: 280,
            padding: const EdgeInsets.all(16.0),
            color: const Color(0xFF1E1E1E),
            child: _buildLeftPanel(),
          ),
          // 右侧详细图表面板
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16.0),
              color: const Color(0xFF121212),
              child: _buildRightPanel(),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建左侧面板（系统概览）
  Widget _buildLeftPanel() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '性能',
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16.0),

          // CPU 使用率卡片
          _buildPerformanceTile(
            title: 'CPU',
            usage: _cpuUsage,
            value: '${_cpuUsage.toStringAsFixed(1)}%',
            color: Colors.lightBlue,
          ),
          const SizedBox(height: 16.0),

          // 内存使用率卡片
          _buildPerformanceTile(
            title: '内存',
            usage: _memoryUsage,
            value: '${_memoryUsage.toStringAsFixed(1)}%',
            color: Colors.lightGreen,
          ),
          const SizedBox(height: 16.0),

          // 磁盘使用率卡片
          _buildPerformanceTile(
            title: '磁盘',
            usage: _diskUsage,
            value: '${_diskUsage.toStringAsFixed(1)}%',
            color: Colors.orange,
          ),
          const SizedBox(height: 16.0),

          // 网络使用率卡片
          _buildPerformanceTile(
            title: '网络',
            usage: _networkUsage,
            value: '${_networkUsage.toStringAsFixed(1)}%',
            color: Colors.purple,
          ),
          const SizedBox(height: 16.0),

          // GPU 使用率卡片
          _buildPerformanceTile(
            title: 'GPU',
            usage: _gpuUsage,
            value: '${_gpuUsage.toStringAsFixed(1)}%',
            color: Colors.pink,
          ),
        ],
      ),
    );
  }

  /// 构建右侧面板（详细图表）
  Widget _buildRightPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'CPU',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Text(
              '100%',
              style: TextStyle(
                fontSize: 16.0,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8.0),
        Expanded(
          child: Card(
            color: const Color(0xFF1A1A1A),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildCPUGraph(),
            ),
          ),
        ),
        const SizedBox(height: 16.0),

        // CPU 详细信息
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_cpuUsage.toStringAsFixed(1)}% 使用率',
              style: const TextStyle(
                fontSize: 14.0,
                color: Colors.white,
              ),
            ),
            Text(
              '${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}',
              style: const TextStyle(
                fontSize: 14.0,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8.0),
        const Text(
          '3.70 GHz 基准速度',
          style: TextStyle(
            fontSize: 14.0,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  /// 构建性能指标卡片
  Widget _buildPerformanceTile({
    required String title,
    required double usage,
    required String value,
    required Color color,
  }) {
    // 根据标题选择对应的历史数据列表
    List<double> dataList;
    switch (title) {
      case 'CPU':
        dataList = _cpuHistory;
        break;
      case '内存':
        dataList = _memoryHistory;
        break;
      case '磁盘':
        dataList = _diskHistory;
        break;
      case '网络':
        dataList = _networkHistory;
        break;
      case 'GPU':
        dataList = _gpuHistory;
        break;
      default:
        dataList = [];
    }

    // 将历史数据转换为FlSpot列表，用于绘制图表
    List<FlSpot> chartData;
    if (dataList.isNotEmpty) {
      chartData = _convertToFlSpots(dataList);
    } else {
      // 如果还没有真实数据，使用模拟数据
      chartData = _generateMockChartData(30, maxValue: 100);
    }

    return Container(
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
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: chartData.length.toDouble() - 1,
                minY: 0,
                maxY: 100,
                lineBarsData: [
                  LineChartBarData(
                    spots: chartData,
                    isCurved: true,
                    barWidth: 2,
                    color: color,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withValues(alpha: 0.2),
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

  /// 构建CPU详细图表
  Widget _buildCPUGraph() {
    // 使用真实的CPU历史数据，如果没有则使用模拟数据
    List<FlSpot> chartData;
    if (_cpuHistory.isNotEmpty) {
      chartData = _convertToFlSpots(_cpuHistory);
    } else {
      chartData = _generateMockChartData(120);
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: true,
          horizontalInterval: 20,
          verticalInterval: 20,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Color(0xFF333333),
              strokeWidth: 1,
            );
          },
          getDrawingVerticalLine: (value) {
            return FlLine(
              color: Color(0xFF333333),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            axisNameWidget: Text(
              '30秒',
              style: TextStyle(color: Colors.grey),
            ),
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            axisNameWidget: Text(
              '使用率 (%)',
              style: TextStyle(color: Colors.grey),
            ),
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 20,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}%',
                  style: TextStyle(color: Colors.grey),
                );
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Color(0xFF444444)),
        ),
        minX: 0,
        maxX: chartData.length > 119 ? 119 : chartData.length.toDouble() - 1,
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: chartData,
            isCurved: true,
            barWidth: 2,
            color: Color(0xFF4A90E2),
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Color(0xFF4A90E233),
            ),
          ),
        ],
      ),
    );
  }

  /// 将数值列表转换为FlSpot列表，用于绘制图表
  List<FlSpot> _convertToFlSpots(List<double> dataList) {
    final List<FlSpot> spots = [];
    for (int i = 0; i < dataList.length; i++) {
      spots.add(FlSpot(i.toDouble(), dataList[i]));
    }
    return spots;
  }

  /// 生成模拟图表数据（用于初始显示，直到有真实数据）
  List<FlSpot> _generateMockChartData(int count,
      {double minValue = 0, double maxValue = 100}) {
    final List<FlSpot> spots = [];
    final Random random = Random();
    double currentValue = (minValue + maxValue) / 2;

    for (int i = 0; i < count; i++) {
      currentValue += (random.nextDouble() - 0.5) * 10;
      currentValue = currentValue.clamp(minValue, maxValue);
      spots.add(FlSpot(i.toDouble(), currentValue));
    }

    return spots;
  }
}
