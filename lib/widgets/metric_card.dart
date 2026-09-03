import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/card.dart';
import 'package:sysmaster_pro/widgets/skeleton.dart';

/// 指标健康状态，决定 chip / 数值指示色
enum SysMetricStatus { normal, warning, danger }

/// Dashboard / 监控页核心指标卡（与原型 .metric-ring + sparkline 对齐）。
///
/// 结构：icon chip → 大号数值 + 单位 → 可选迷你 sparkline；hover 抬升。
/// 加载中显示骨架占位（SysSkeleton），避免数值区跳变。
class SysMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final String? unit;
  final IconData icon;
  final SysMetricStatus status;
  final List<double>? sparkline;
  final Widget? trailing;
  final bool isLoading;

  const SysMetricCard({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.unit,
    required this.icon,
    this.status = SysMetricStatus.normal,
    this.sparkline,
    this.trailing,
    this.isLoading = false,
  });

  Color _statusColor(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    switch (status) {
      case SysMetricStatus.warning:
        return extra.warning;
      case SysMetricStatus.danger:
        return cs.error;
      case SysMetricStatus.normal:
        return extra.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final statusColor = _statusColor(context);

    return SysCard(
      hoverable: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Semantics(
                identifier: 'metric_card_icon_chip',
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(
                      SysMasterTokens.radiusSm,
                    ),
                  ),
                  child: Icon(icon, size: 18, color: statusColor),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 13, color: extra.mutedForeground),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          if (isLoading) ...[
            const SysSkeleton(width: 64, height: 28, borderRadius: 6),
            const SizedBox(height: 8),
            const SysSkeleton(width: 96, height: 12, borderRadius: 4),
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    unit!,
                    style: TextStyle(
                      fontSize: 13,
                      color: extra.mutedForeground,
                    ),
                  ),
                ],
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                style: TextStyle(fontSize: 12, color: extra.mutedForeground),
              ),
            ],
          ],
          if (!isLoading && sparkline != null && sparkline!.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: _Sparkline(data: sparkline!, color: statusColor),
            ),
          ],
        ],
      ),
    );
  }
}

/// 纯 CustomPaint 实现的迷你 sparkline（无额外依赖）。
class _Sparkline extends StatelessWidget {
  final List<double> data;
  final Color color;

  const _Sparkline({required this.data, required this.color});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _SparklinePainter(data, color), size: Size.infinite);
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;

  _SparklinePainter(this.data, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final max = data.reduce((a, b) => a > b ? a : b);
    final min = data.reduce((a, b) => a < b ? a : b);
    final range = (max - min) == 0 ? 1.0 : (max - min);
    final stepX = size.width / (data.length - 1);
    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = size.height - ((data[i] - min) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter old) =>
      old.data != data || old.color != color;
}
