/// 文件名: performance_gauge.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-02

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

import 'package:flutter/material.dart';

import 'dart:math';

/// Performance gauge painter

class PerformanceGaugePainter extends CustomPainter {

  final double angle;

  final double sweepAngle;

  final double strokeWidth;

  final Color color;

  final Color backgroundColor;

  final double value;

  final String label;

  const PerformanceGaugePainter({

    required this.angle,

    required this.sweepAngle,

    required this.strokeWidth,

    required this.color,

    required this.backgroundColor,

    required this.value,

    required this.label,

  });

  @override

  void paint(Canvas canvas, Size size) {

    final center = Offset(size.width / 2, size.height / 2);

    final radius = min(size.width, size.height) / 2 - strokeWidth / 2;

    // Draw background arc

    final backgroundPaint = Paint()

      ..color = backgroundColor

      ..style = PaintingStyle.stroke

      ..strokeWidth = strokeWidth

      ..strokeCap = StrokeCap.round;

    canvas.drawArc(

      Rect.fromCircle(center: center, radius: radius),

      angle,

      sweepAngle,

      false,

      backgroundPaint,

    );

    // Draw progress arc

    final progressPaint = Paint()

      ..color = color

      ..style = PaintingStyle.stroke

      ..strokeWidth = strokeWidth

      ..strokeCap = StrokeCap.round;

    final progressSweepAngle = sweepAngle * value;

    canvas.drawArc(

      Rect.fromCircle(center: center, radius: radius),

      angle,

      progressSweepAngle,

      false,

      progressPaint,

    );

    // Draw text

    final textPainter = TextPainter(

      text: TextSpan(

        children: [

          TextSpan(

            text: '${(value * 100).toStringAsFixed(0)}%\n',

            style: TextStyle(

              fontSize: 24,

              fontWeight: FontWeight.bold,

              color: color,

            ),

          ),

          TextSpan(

            text: label,

            style: const TextStyle(

              fontSize: 14,

              color: Colors.grey,

            ),

          ),

        ],

      ),

      textAlign: TextAlign.center,

      textDirection: TextDirection.ltr,

    );

    textPainter.layout(minWidth: 0, maxWidth: size.width * 0.8);

    textPainter.paint(

      canvas,

      Offset(

        center.dx - textPainter.width / 2,

        center.dy - textPainter.height / 2,

      ),

    );

  }

  @override

  bool shouldRepaint(covariant CustomPainter oldDelegate) {

    if (oldDelegate is! PerformanceGaugePainter) return true;

    return oldDelegate.angle != angle ||

        oldDelegate.sweepAngle != sweepAngle ||

        oldDelegate.strokeWidth != strokeWidth ||

        oldDelegate.color != color ||

        oldDelegate.backgroundColor != backgroundColor ||

        oldDelegate.value != value ||

        oldDelegate.label != label;

  }

}

/// Performance gauge widget

class PerformanceGauge extends StatelessWidget {

  final double value; // Value between 0.0 and 1.0

  final String label;

  final double strokeWidth;

  final Color? color;

  final Color? backgroundColor;

  final double size;

  final Color? textColor;

  const PerformanceGauge({

    super.key,

    required this.value,

    required this.label,

    this.strokeWidth = 12.0,

    this.color,

    this.backgroundColor,

    this.size = 150.0,

    this.textColor,

  });

  @override

  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    final effectiveColor = color ?? theme.primaryColor;

    final effectiveBackgroundColor =

        backgroundColor ?? Colors.grey.withValues(alpha: 0.2);

    // Ensure value is between 0.0 and 1.0

    final clampedValue = value.clamp(0.0, 1.0);

    return SizedBox(

      width: size,

      height: size,

      child: CustomPaint(

        painter: PerformanceGaugePainter(

          angle: 5 * pi / 6, // 150 degrees

          sweepAngle: 7 * pi / 6, // 210 degrees

          strokeWidth: strokeWidth,

          color: effectiveColor,

          backgroundColor: effectiveBackgroundColor,

          value: clampedValue,

          label: label,

        ),

      ),

    );

  }

}
