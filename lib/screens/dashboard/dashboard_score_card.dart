import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 仪表盘综合健康评分卡片
/// 基于 CPU/内存/磁盘实时数据计算综合健康分，环形进度可视化，
/// 对齐原型的首屏核心概览（健康评分 + 状态 + 元数据 + 立即优化 CTA）。
class DashboardScoreCard extends StatelessWidget {
  final PerformanceMonitorProvider pm;
  final VoidCallback? onOptimize;

  const DashboardScoreCard({super.key, required this.pm, this.onOptimize});

  /// 综合健康分：CPU 25% + 内存 25% + 磁盘 50% 权重，
  /// 使用率越低得分越高，磁盘权重最高（空间不足影响最大）。
  int _calcScore(double cpu, double mem, double disk) {
    final weighted = cpu * 0.25 + mem * 0.25 + disk * 0.50;
    final score = (100 - weighted).clamp(0, 100).round();
    return score;
  }

  (String, Color, IconData) _statusOf(int score) {
    if (score >= 85) {
      return ('优秀，系统运行流畅', const Color(0xFF22C55E), Icons.check_circle);
    }
    if (score >= 70) {
      return ('良好，有优化空间', const Color(0xFFF59E0B), Icons.info_outline);
    }
    return ('需关注，建议立即优化', const Color(0xFFEF4444), Icons.warning_amber_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cpu = pm.cpuData?.usage ?? 0;
    final mem = pm.memoryData?.usage ?? 0;
    final disk = pm.diskData?.utilization ?? 0;
    final score = _calcScore(cpu, mem, disk);
    final (statusText, statusColor, statusIcon) = _statusOf(score);

    return SysCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // 环形评分
          SizedBox(
            width: 88,
            height: 88,
            child: CustomPaint(
              painter: _ScoreRingPainter(
                score: score,
                color: statusColor,
                trackColor: theme.colorScheme.surfaceContainerHighest,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$score',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '健康分',
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          // 状态与元数据
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(statusIcon, size: 16, color: statusColor),
                    const SizedBox(width: 6),
                    Text(
                      statusText,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '基于 CPU、内存、磁盘实时状态综合评估，磁盘权重最高。',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    _metaItem(context, 'CPU', '${cpu.toStringAsFixed(0)}%'),
                    _metaItem(context, '内存', '${mem.toStringAsFixed(0)}%'),
                    _metaItem(context, '磁盘', '${disk.toStringAsFixed(0)}%'),
                    _metaItem(context, '启动项', '18 项'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // CTA
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SysButton(
                label: '立即优化',
                leadingIcon: const Icon(Icons.bolt, size: 16),
                onPressed: onOptimize,
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  SysToast.show(
                    context,
                    '已生成系统健康报告（演示）',
                    type: SysToastType.info,
                  );
                },
                icon: const Icon(Icons.description_outlined, size: 14),
                label: const Text('导出报告', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaItem(BuildContext context, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ',
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// 环形评分进度条绘制
class _ScoreRingPainter extends CustomPainter {
  final int score;
  final Color color;
  final Color trackColor;

  _ScoreRingPainter({
    required this.score,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 8) / 2;
    const strokeWidth = 7.0;

    // 背景轨道
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    // 进度弧
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final sweepAngle = 2 * 3.14159265 * (score / 100);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159265 / 2, // 从顶部开始
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) {
    return oldDelegate.score != score || oldDelegate.color != color;
  }
}
