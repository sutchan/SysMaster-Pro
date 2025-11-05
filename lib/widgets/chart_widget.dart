import 'package:flutter/material.dart';
import '../models/cleanup_history.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';

class ChartWidget extends StatelessWidget {
  final List<CleanupHistoryItem> data;
  final Function(int)? onDataPointTap;
  final bool showLegend;

  const ChartWidget({
    Key? key,
    required this.data,
    this.onDataPointTap,
    this.showLegend = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Center(child: Text('暂无数据'));
    }

    return Column(
      children: [
        Expanded(
          child: LineChart(
            _createChartData(),
            swapAnimationDuration: Duration(milliseconds: 500),
          ),
        ),
        if (showLegend)
          SizedBox(
            height: 40,
            child: _buildLegend(),
          ),
      ],
    );
  }

  LineChartData _createChartData() {
    // 准备数据点
    List<FlSpot> diskSpaceSpots = [];
    List<FlSpot> memorySpots = [];

    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      // 将字节转换为GB以便更好地显示
      final diskSpaceGB = item.diskSpaceFreed / (1024 * 1024 * 1024);
      final memoryGB = item.memoryFreed / (1024 * 1024 * 1024);

      diskSpaceSpots.add(FlSpot(i.toDouble(), diskSpaceGB));
      memorySpots.add(FlSpot(i.toDouble(), memoryGB));
    }

    return LineChartData(
      gridData: FlGridData(
        show: true,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey.withOpacity(0.2),
            strokeWidth: 1,
          );
        },
        getDrawingVerticalLine: (value) {
          return FlLine(
            color: Colors.grey.withOpacity(0.2),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < data.length) {
                final date = data[index].timestamp;
                return Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    '${date.month}/${date.day}',
                    style: TextStyle(fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text('${value.toStringAsFixed(1)} GB');
            },
          ),
        ),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      minX: 0,
      maxX: (data.length - 1).toDouble(),
      minY: 0,
      maxY: _calculateMaxY(),
      lineBarsData: [
        _createLineChartBarData(diskSpaceSpots, Colors.blue, Colors.blue.withOpacity(0.1)),
        _createLineChartBarData(memorySpots, Colors.green, Colors.green.withOpacity(0.1)),
      ],
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: Colors.blueGrey.withOpacity(0.8),
          getTooltipItems: (List<LineBarSpot> touchedSpots) {
            return touchedSpots.map((spot) {
              String title = spot.barIndex == 0 ? '磁盘空间 (GB)' : '内存 (GB)';
              return LineTooltipItem(
                '$title: ${spot.y.toStringAsFixed(2)}',
                TextStyle(color: spot.barIndex == 0 ? Colors.blue : Colors.green),
              );
            }).toList();
          },
        ),
        handleBuiltInTouches: true,
        touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
          if (event.isInterestedForInteractions && touchResponse != null && touchResponse.lineBarSpots != null) {
            final spotIndex = touchResponse.lineBarSpots![0].x.toInt();
            if (onDataPointTap != null) {
              onDataPointTap!(spotIndex);
            }
          }
        },
      ),
    );
  }

  LineChartBarData _createLineChartBarData(
    List<FlSpot> spots,
    Color color,
    Color gradientColor,
  ) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      curveSmoothness: 0.3,
      preventCurveOverShooting: true,
      color: color,
      strokeWidth: 2,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          return FlDotCirclePainter(
            radius: 4,
            color: color,
            strokeColor: Colors.white,
          );
        },
      ),
      belowBarData: BarAreaData(
        show: true,
        color: gradientColor,
      ),
    );
  }

  double _calculateMaxY() {
    if (data.isEmpty) return 1.0;

    double maxDiskSpace = 0;
    double maxMemory = 0;

    for (var item in data) {
      final diskSpaceGB = item.diskSpaceFreed / (1024 * 1024 * 1024);
      final memoryGB = item.memoryFreed / (1024 * 1024 * 1024);
      maxDiskSpace = max(maxDiskSpace, diskSpaceGB);
      maxMemory = max(maxMemory, memoryGB);
    }

    // 添加一些额外的空间以避免数据点过于接近图表顶部
    return max(maxDiskSpace, maxMemory) * 1.1;
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(Colors.blue, '磁盘空间'),
        SizedBox(width: 24),
        _buildLegendItem(Colors.green, '内存'),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}