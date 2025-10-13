import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'performance_monitor.dart';

/// 性能曲线图组件，参考Windows任务管理器样式
class PerformanceChart extends StatelessWidget {
  final PerformanceMonitor performanceMonitor;
  final ChartType chartType;
  final double width;
  final double height;
  final bool isCompact;

  const PerformanceChart({
    super.key,
    required this.performanceMonitor,
    required this.chartType,
    this.width = 300,
    this.height = 100,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final historyData = performanceMonitor.getPerformanceHistory();

    // 生成图表数据
    final spots = historyData.asMap().entries.map((entry) {
      final index = entry.key.toDouble();
      final data = entry.value;

      double value = 0.0;
      switch (chartType) {
        case ChartType.cpu:
          value = data.cpuUsage;
          break;
        case ChartType.memory:
          value = (data.usedMemory / data.totalMemory * 100).clamp(0.0, 100.0);
          break;
        case ChartType.disk:
          value = data.diskUsage;
          break;
        case ChartType.network:
          // 网络图表使用相对值，因为绝对值可能很大
          final totalNetwork = data.networkSent + data.networkReceived;
          value = totalNetwork > 0 ? (totalNetwork % 100).toDouble() : 0.0;
          break;
      }

      return FlSpot(index, value);
    }).toList();

    // 获取图表颜色
    final Color lineColor;
    final Color areaColor;
    switch (chartType) {
      case ChartType.cpu:
        lineColor = Colors.blue;
        areaColor = Colors.blue.withValues(alpha: 0.2);
        break;
      case ChartType.memory:
        lineColor = Colors.green;
        areaColor = Colors.green.withValues(alpha: 0.2);
        break;
      case ChartType.disk:
        lineColor = Colors.purple;
        areaColor = Colors.purple.withValues(alpha: 0.2);
        break;
      case ChartType.network:
        lineColor = Colors.orange;
        areaColor = Colors.orange.withValues(alpha: 0.2);
        break;
    }

    // 紧凑模式下调整样式
    final double gridOpacity = isCompact ? 0.05 : 0.1;
    final double borderOpacity = isCompact ? 0.1 : 0.2;
    final double lineWidth = isCompact ? 1.5 : 2;
    final double horizontalInterval = isCompact ? 50 : 25;
    final bool showArea = !isCompact; // 紧凑模式下不显示填充区域

    return SizedBox(
      width: width,
      height: height,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: !isCompact, // 紧凑模式下隐藏网格线
            drawVerticalLine: false,
            horizontalInterval: horizontalInterval,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withValues(alpha: gridOpacity),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: false, // 隐藏坐标轴标签
          ),
          borderData: FlBorderData(
            show: !isCompact, // 紧凑模式下隐藏边框
            border: Border.all(
              color: Colors.grey.withValues(alpha: borderOpacity),
              width: 1,
            ),
          ),
          minX: 0,
          maxX: spots.isNotEmpty ? spots.last.x : 0,
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: lineColor,
              barWidth: lineWidth,
              dotData: FlDotData(show: false),
              belowBarData: showArea
                  ? BarAreaData(
                      show: true,
                      color: areaColor,
                    )
                  : null,
            ),
          ],
          // 添加Windows任务管理器风格的指示器
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: 0,
                color: Colors.transparent,
              ),
              HorizontalLine(
                y: 100,
                color: Colors.transparent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 图表类型枚举
enum ChartType {
  cpu,
  memory,
  disk,
  network,
}
