// 性能监控图表：基于历史统计数据绘制 CPU/内存/磁盘 折线图。
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 性能监控图表组件。
class PerformanceCharts extends StatelessWidget {
  /// 性能优化状态数据。
  final PerformanceOptimizerState state;

  const PerformanceCharts({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ExtraTokens>()!;

    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _LineChart(
              title: 'CPU使用率趋势图',
              data: state.statisticsHistory.map((s) => s.cpuUsage).toList(),
              color: tokens.info,
              maxY: 100,
              unit: '%',
            ),
            const SizedBox(height: 24),
            _LineChart(
              title: '内存使用率趋势图',
              data: state.statisticsHistory
                  .map((s) => s.memoryUsage.usagePercentage)
                  .toList(),
              color: tokens.success,
              maxY: 100,
              unit: '%',
            ),
            const SizedBox(height: 24),
            _LineChart(
              title: '磁盘使用率趋势图',
              data: state.statisticsHistory.map((s) => s.diskUsage).toList(),
              color: tokens.warning,
              maxY: 100,
              unit: '%',
            ),
          ],
        ),
      ),
    );
  }
}

/// 单个指标折线图。
class _LineChart extends StatelessWidget {
  final String title;
  final List<double> data;
  final Color color;
  final double maxY;
  final String unit;

  const _LineChart({
    required this.title,
    required this.data,
    required this.color,
    required this.maxY,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                drawHorizontalLine: true,
                getDrawingHorizontalLine: (value) =>
                    FlLine(color: Theme.of(context).colorScheme.outlineVariant, strokeWidth: 1),
                getDrawingVerticalLine: (value) =>
                    FlLine(color: Theme.of(context).colorScheme.outlineVariant, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        '${value.toInt()}$unit',
                        style: const TextStyle(fontSize: 12),
                      );
                    },
                  ),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              minX: 0,
              maxX: data.length.toDouble() - 1,
              minY: 0,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: List.generate(data.length, (index) {
                    return FlSpot(index.toDouble(), data[index]);
                  }),
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: color,
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: color.withAlpha(26),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}