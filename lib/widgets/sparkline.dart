// lib/widgets/sparkline.dart v1.8.149
// 迷你趋势曲线绘制器：用于指标卡右下角的 54x14 内嵌趋势图。
import 'package:flutter/material.dart';

/// 迷你折线图绘制器。数据点少于 2 个时不绘制。
class MiniSparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;

  MiniSparklinePainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    final stepX = (size.width / (data.length - 1)).toDouble();
    for (int i = 0; i < data.length; i++) {
      final x = (i * stepX).toDouble();
      final val = data[i].clamp(0.0, 100.0).toDouble();
      final y = (size.height - (val / 100.0 * size.height)).toDouble();
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant MiniSparklinePainter oldDelegate) => true;
}
