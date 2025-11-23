/// 文件名: chart_widget.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 图表组件，提供饼图和柱状图的可视化功能

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// 图表数据模型
class ChartData {
  final String label;
  final double value;
  final Color color;

  ChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

/// 简单饼图组件
class SimplePieChart extends StatelessWidget {
  final List<ChartData> data;
  final String? title;
  final bool animate;
  final double radius;

  const SimplePieChart({
    super.key,
    required this.data,
    this.title,
    this.animate = true,
    this.radius = 80.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              title!,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        SizedBox(
          height: radius * 2,
          width: radius * 2,
          child: PieChart(
            PieChartData(
              sections: data.asMap().entries.map((entry) {
                final item = entry.value;
                return PieChartSectionData(
                  color: item.color,
                  value: item.value,
                  title: '${item.value.toStringAsFixed(1)}%',
                  radius: radius * 0.4,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
              sectionsSpace: 2,
              centerSpaceRadius: radius * 0.2,
              borderData: FlBorderData(show: false),
              // Fl_chart does not have direct animation control like charts_flutter,
              // animation is usually handled by the parent widget or implicitly.
              // For now, we'll omit explicit animation settings here.
            ),
            swapAnimationDuration:
                animate ? const Duration(milliseconds: 800) : Duration.zero,
            swapAnimationCurve: Curves.easeInOutQuad,
          ),
        ),
      ],
    );
  }
}

/// 简单柱状图组件
class SimpleBarChart extends StatelessWidget {
  final List<ChartData> data;
  final String? title;
  final String? xAxisLabel;
  final String? yAxisLabel;
  final bool animate;
  final double barGroupSpace;

  const SimpleBarChart({
    super.key,
    required this.data,
    this.title,
    this.xAxisLabel,
    this.yAxisLabel,
    this.animate = true,
    this.barGroupSpace = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              title!,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        SizedBox(
          height: 250,
          child: BarChart(
            BarChartData(
              barGroups: data.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: item.value,
                      color: item.color,
                      width: 15,
                      borderRadius: BorderRadius.circular(4),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: data
                                .map((e) => e.value)
                                .reduce((a, b) => a > b ? a : b) *
                            1.2, // 动态设置背景柱的高度
                        color: Colors.grey.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                );
              }).toList(),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          data[value.toInt()].label,
                          style: const TextStyle(fontSize: 10),
                        ),
                      );
                    },
                    reservedSize: 30,
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toInt().toString(),
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(
                show: false,
              ),
              gridData: const FlGridData(show: true),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  tooltipBgColor: Colors.blueGrey,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      data[group.x.toInt()].label + '\n',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: rod.toY.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.yellow,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            swapAnimationDuration:
                animate ? const Duration(milliseconds: 800) : Duration.zero,
            swapAnimationCurve: Curves.easeInOutQuad,
          ),
        ),
        if (xAxisLabel != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              xAxisLabel!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// 图表图例组件
class ChartLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double size;

  const ChartLegendItem({
    super.key,
    required this.color,
    required this.label,
    this.size = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: size,
          height: size,
          color: color,
          margin: EdgeInsets.only(right: 4.0),
        ),
        SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
