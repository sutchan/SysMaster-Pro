/// 文件名: chart_widget.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-01

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

import 'package:flutter/material.dart';

import 'package:fl_chart/fl_chart.dart';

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

///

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

///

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

                            1.2, // ?                  color: Colors.grey.withAlpha(51), // 0.2 opacity as alpha value (0-255)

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

                      '${data[group.x.toInt()].label}\n',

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

///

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

          margin: const EdgeInsets.only(right: 4.0),

        ),

        const SizedBox(width: 8),

        Text(label),

      ],

    );

  }

}

///

class SimpleLineChart extends StatelessWidget {

  final List<double> data;

  final String? title;

  final bool animate;

  final Color lineColor;

  final double maxY;

  const SimpleLineChart({

    super.key,

    required this.data,

    this.title,

    this.animate = true,

    this.lineColor = Colors.blue,

    this.maxY = 100.0,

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

          child: LineChart(

            LineChartData(

              gridData: const FlGridData(show: true),

              titlesData: FlTitlesData(

                show: true,

                bottomTitles: const AxisTitles(

                  sideTitles: SideTitles(showTitles: false),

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

              minX: 0,

              maxX: data.length.toDouble() - 1,

              minY: 0,

              maxY: maxY,

              lineBarsData: [

                LineChartBarData(

                  spots: data.asMap().entries.map((entry) {

                    return FlSpot(entry.key.toDouble(), entry.value);

                  }).toList(),

                  isCurved: true,

                  color: lineColor,

                  barWidth: 2,

                  isStrokeCapRound: true,

                  dotData: const FlDotData(show: false),

                  belowBarData: BarAreaData(

                    show: true,

                    color: lineColor

                        .withAlpha(77), // 0.3 opacity as alpha value (0-255)

                  ),

                ),

              ],

            ),

          ),

        ),

      ],

    );

  }

}
