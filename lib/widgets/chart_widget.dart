// 文件: chart_widget.dart
// 版本: 1.0.9
// 更新日期: 2026-01-02
// 作者: Sut
// 描述: 图表组件，提供简单的折线图功能

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// 简单折线图组件
class SimpleLineChart extends StatelessWidget {
  // 图表标题
  final String title;
  // 数据点列表
  final List<double> dataPoints;
  // Y轴最大值
  final double maxY;
  // 图表高度
  final double height;
  // 线条颜色
  final Color lineColor;

  const SimpleLineChart({
    super.key,
    required this.title,
    required this.dataPoints,
    required this.maxY,
    this.height = 200,
    this.lineColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: true),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: const AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          interval: 1,
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          interval: maxY / 5,
                        ),
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                    ),
                    minX: 0,
                    maxX: dataPoints.length.toDouble(),
                    minY: 0,
                    maxY: maxY,
                    lineBarsData: [
                      LineChartBarData(
                        spots: dataPoints
                            .asMap()
                            .entries
                            .map((entry) =>
                                FlSpot(entry.key.toDouble(), entry.value))
                            .toList(),
                        isCurved: true,
                        color: lineColor,
                        barWidth: 2,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(show: false),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
