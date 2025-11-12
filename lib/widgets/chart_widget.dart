import 'package:flutter/material.dart';
import 'package:charts_flutter/flutter.dart' as charts;

/// 图表数据模型
class ChartData {
  final String label;
  final double value;
  final charts.Color color;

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
    final chartData = data.map((item) =>
      charts.Series<ChartData, String>(
        id: item.label,
        data: [item],
        domainFn: (datum, index) => datum.label,
        measureFn: (datum, index) => datum.value,
        colorFn: (datum, index) => datum.color,
      )
    ).toList();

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
          child: charts.PieChart(
            chartData,
            animate: animate,
            animationDuration: const Duration(milliseconds: 800),
            defaultRenderer: charts.ArcRendererConfig(
              arcWidth: radius * 0.4,
              startAngle: 4 / 5 * 3.14,
              arcLength: 7 / 5 * 3.14,
            ),
            layoutConfig: charts.LayoutConfig(
              leftMarginSpec: charts.MarginSpec.fixedPixel(0),
              topMarginSpec: charts.MarginSpec.fixedPixel(0),
              rightMarginSpec: charts.MarginSpec.fixedPixel(0),
              bottomMarginSpec: charts.MarginSpec.fixedPixel(0),
            ),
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
    final chartData = [
      charts.Series<ChartData, String>(
        id: 'Data',
        data: data,
        domainFn: (datum, index) => datum.label,
        measureFn: (datum, index) => datum.value,
        colorFn: (datum, index) => datum.color,
        labelAccessorFn: (datum, index) => '${datum.value.toStringAsFixed(1)}',
      ),
    ];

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
          child: charts.BarChart(
            chartData,
            animate: animate,
            animationDuration: const Duration(milliseconds: 800),
            barGroupingType: charts.BarGroupingType.grouped,
            barRendererDecorator: charts.BarLabelDecorator<String>(),
            domainAxis: charts.OrdinalAxisSpec(
              renderSpec: charts.SmallTickRendererSpec(
                labelRotation: 0,
                labelStyle: const charts.TextStyleSpec(
                  fontSize: 10,
                ),
              ),
            ),
            primaryMeasureAxis: charts.NumericAxisSpec(
              renderSpec: charts.GridlineRendererSpec(
                labelStyle: const charts.TextStyleSpec(
                  fontSize: 10,
                ),
              ),
            ),
            barGroupInnerPadding: barGroupSpace / 100,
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
