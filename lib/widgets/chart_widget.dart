// 鏂囦欢: chart_widget.dart
// 鐗堟湰: 1.0.9
// 鏇存柊鏃ユ湡: 2026-01-02
// 浣滆€? Sut
// 鎻忚堪: 鍥捐〃缁勪欢锛屾彁渚涚畝鍗曠殑鎶樼嚎鍥惧姛鑳?

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// 绠€鍗曟姌绾垮浘缁勪欢
class SimpleLineChart extends StatelessWidget {
  // 鍥捐〃鏍囬
  final String title;
  // 鏁版嵁鐐瑰垪琛?
  final List<double> dataPoints;
  // Y杞存渶澶у€?
  final double maxY;
  // 鍥捐〃楂樺害
  final double height;
  // 绾挎潯棰滆壊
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

