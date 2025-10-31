import 'package:flutter/material.dart';

/// 性能仪表盘组件
class PerformanceGauge extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  final Color color;
  final double size;
  final bool showPercentage;

  const PerformanceGauge({
    Key? key,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    this.size = 120,
    this.showPercentage = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 确保值在有效范围内
    final displayValue = value < 0 ? 0 : (value > 100 ? 100 : value);
    // 计算角度（从-135度到135度）
    final angle = -135 + (270 * displayValue / 100);
    
    // 根据值获取颜色
    Color gaugeColor;
    if (displayValue < 30) {
      gaugeColor = Colors.green;
    } else if (displayValue < 70) {
      gaugeColor = Colors.orange;
    } else {
      gaugeColor = Colors.red;
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 背景圆弧
              CustomPaint(
                size: Size(size, size),
                painter: _GaugePainter(
                  angle: -135, // 起始角度
                  sweepAngle: 270, // 总角度范围
                  strokeWidth: 12,
                  color: Colors.grey.shade300,
                ),
              ),
              // 进度圆弧
              CustomPaint(
                size: Size(size, size),
                painter: _GaugePainter(
                  angle: -135,
                  sweepAngle: 270 * displayValue / 100,
                  strokeWidth: 12,
                  color: gaugeColor,
                ),
              ),
              // 数值显示
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${displayValue.toStringAsFixed(unit == '%' ? 1 : 0)}',
                    style: TextStyle(
                      fontSize: size * 0.22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: size * 0.14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}

/// 仪表盘绘制器
class _GaugePainter extends CustomPainter {
  final double angle;
  final double sweepAngle;
  final double strokeWidth;
  final Color color;

  _GaugePainter({
    required this.angle,
    required this.sweepAngle,
    required this.strokeWidth,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 绘制圆弧
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      angle * (3.141592653589793 / 180), // 转换为弧度
      sweepAngle * (3.141592653589793 / 180), // 转换为弧度
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.angle != angle ||
           oldDelegate.sweepAngle != sweepAngle ||
           oldDelegate.strokeWidth != strokeWidth ||
           oldDelegate.color != color;
  }
}
