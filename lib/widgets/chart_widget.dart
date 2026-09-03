import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

class SimpleLineChart extends StatelessWidget {
  final String title;
  final List<double> dataPoints;
  final double maxY;
  final double height;
  final Color? lineColor;

  const SimpleLineChart({
    super.key,
    required this.title,
    required this.dataPoints,
    required this.maxY,
    this.height = 200,
    this.lineColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('widget-line-chart'),
      height: height,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Expanded(
                child: dataPoints.isEmpty
                    ? Center(
                        child: Text(
                          '暂无数据',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.4),
                          ),
                        ),
                      )
                    : CustomPaint(
                        painter: _LineChartPainter(
                          dataPoints: dataPoints,
                          maxY: maxY,
                          lineColor: lineColor ??
                              Theme.of(context)
                                  .extension<ExtraTokens>()!
                                  .info,
                        ),
                        size: Size.infinite,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> dataPoints;
  final double maxY;
  final Color lineColor;

  _LineChartPainter({
    required this.dataPoints,
    required this.maxY,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = <Offset>[];
    if (dataPoints.length <= 1) {
      if (dataPoints.isNotEmpty) {
        points.add(
          Offset(size.width / 2, size.height * (1 - dataPoints[0] / maxY)),
        );
      }
    } else {
      for (int i = 0; i < dataPoints.length; i++) {
        final x = size.width * i / (dataPoints.length - 1);
        final y = size.height * (1 - dataPoints[i] / maxY);
        points.add(Offset(x.clamp(0, size.width), y.clamp(0, size.height)));
      }
    }

    if (points.length >= 2) {
      final path = Path()..moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    for (final point in points) {
      canvas.drawCircle(point, 3, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return dataPoints != oldDelegate.dataPoints ||
        lineColor != oldDelegate.lineColor ||
        (maxY - oldDelegate.maxY).abs() > 1e-10;
  }
}
