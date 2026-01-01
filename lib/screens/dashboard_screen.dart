// 文件 dashboard_screen.dart
// 版本: 1.0.11
// 更新日期: 2025-12-27
// 作者: Sut
// 描述: 仪表盘屏幕组件，用于显示系统概览信息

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
  SystemOverview? _systemInfo;

  /// CPU 使用率
  double _cpuUsage = 0.0;

  /// 内存使用率
  double _memoryUsage = 0.0;

  /// 磁盘使用率
  double _diskUsage = 0.0;

  /// 是否正在加载数据
  bool _isLoading = false;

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
    setState(() {
      _isLoading = true;
    });

    try {
      // 并行加载各种系统信息
      final systemOverviewFuture = _systemInfoMonitor.getSystemOverview();
      final cpuInfoFuture = _systemInfoMonitor.getCpuInfo();
      final memoryInfoFuture = _systemInfoMonitor.getMemoryInfo();
      final diskInfoFuture = _diskSpaceAnalyzer.getDiskInfo();

      final results = await Future.wait([
        systemOverviewFuture,
        cpuInfoFuture,
        memoryInfoFuture,
        diskInfoFuture
      ]);

      setState(() {
        _systemInfo = results[0] as SystemOverview;
        final List<dynamic> disks = results[3] as List;
        if (disks.isNotEmpty) {
          final SystemDiskInfo disk = disks[0] as SystemDiskInfo;
          if (disk.totalSize > 0) {
            _diskUsage = (disk.usedSize / disk.totalSize) * 100;
          }
        }
      });
    } catch (e) {
      await _logManager.logError('加载仪表盘信息失败: $e', 'DashboardScreen');
    } finally {
      setState(() {
        _isLoading = false;
      });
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
        });
      });
    });
  }

  /// 停止监控系统性能
  void _stopMonitoring() {
    _performanceMonitor.close();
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
            chartData: _generateMockChartData(120),
            color: Colors.lightBlue,
          ),
          const SizedBox(height: 16.0),

          // 内存使用率卡片
          _buildPerformanceTile(
            title: '内存',
            usage: _memoryUsage,
            value: '${_memoryUsage.toStringAsFixed(1)}%',
            chartData: _generateMockChartData(120, minValue: 20, maxValue: 80),
            color: Colors.lightGreen,
          ),
          const SizedBox(height: 16.0),

          // 磁盘使用率卡片
          _buildPerformanceTile(
            title: '磁盘',
            usage: _diskUsage,
            value: '${_diskUsage.toStringAsFixed(1)}%',
            chartData: _generateMockChartData(120, minValue: 10, maxValue: 50),
            color: Colors.orange,
          ),
          const SizedBox(height: 16.0),

          // 网络使用率卡片
          _buildPerformanceTile(
            title: '网络',
            usage: 0.0,
            value: '0.0%',
            chartData: _generateMockChartData(120, minValue: 0, maxValue: 30),
            color: Colors.purple,
          ),
          const SizedBox(height: 16.0),

          // GPU 使用率卡片
          _buildPerformanceTile(
            title: 'GPU',
            usage: 0.0,
            value: '0.0%',
            chartData: _generateMockChartData(120, minValue: 0, maxValue: 20),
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
    required List<FlSpot> chartData,
    required Color color,
  }) {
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
                borderData: const FlBorderData(show: false),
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
                      color: color.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
              swapAnimationDuration: const Duration(milliseconds: 250),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建CPU详细图表
  Widget _buildCPUGraph() {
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
              color: const Color(0xFF333333),
              strokeWidth: 1,
            );
          },
          getDrawingVerticalLine: (value) {
            return FlLine(
              color: const Color(0xFF333333),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: const FlTitlesData(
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
                  style: const TextStyle(color: Colors.grey),
                );
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: const Color(0xFF444444)),
        ),
        minX: 0,
        maxX: 119,
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: _generateMockChartData(120),
            isCurved: true,
            barWidth: 2,
            color: const Color(0xFF4A90E2),
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF4A90E233),
            ),
          ),
        ],
      ),
      swapAnimationDuration: const Duration(milliseconds: 250),
    );
  }

  /// 生成模拟图表数据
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

  /// 格式化字节大小
  String _formatBytes(int bytes, {int decimals = 2}) {
    if (bytes == 0) return '0 B';
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    final i = (log(bytes.abs().toDouble()) / log(k)).floor();
    return '${(bytes.abs() / pow(k, i).toDouble()).toStringAsFixed(decimals)} ${sizes[i]}';
  }
}
