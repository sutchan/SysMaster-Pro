// 文件?chart_widget.dart
// 版本: 1.0.8
// 更新日期: 2025-12-12
// 作? Sut
// 描述: 鍥捐组件锛屾彁渚涚畝鍗曠殑鎶樼嚎鍥惧姛鑳

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// 绠鍗曟姌绾垮浘组?
class SimpleLineChart extends StatelessWidget {
  // 鍥捐鏍囬
  final String title;
  // 数据鐐瑰垪琛
  final List<double> dataPoints;
  // Y杞存渶澶
  final double maxY;
  // 鍥捐楂樺?
  final double height;
  // 鍥捐棰滆?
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
