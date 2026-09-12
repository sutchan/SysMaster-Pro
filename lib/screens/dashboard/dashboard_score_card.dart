import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/utils/health_score_calculator.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

part 'dashboard_score_card_painter.dart';

/// 仪表盘综合健康评分卡片
/// 基于 CPU/内存/磁盘实时数据计算综合健康分，环形进度可视化，
/// 对齐原型的首屏核心概览（健康评分 + 状态 + 元数据 + 立即优化 CTA）。
class DashboardScoreCard extends StatelessWidget {
  final PerformanceMonitorProvider pm;
  final VoidCallback? onOptimize;

  const DashboardScoreCard({super.key, required this.pm, this.onOptimize});

  /// 根据健康等级获取对应的颜色和图标（Widget 层映射）
  (Color, IconData) _levelVisual(HealthLevel level) {
    switch (level) {
      case HealthLevel.excellent:
        return (const Color(0xFF22C55E), Icons.check_circle);
      case HealthLevel.good:
        return (const Color(0xFFF59E0B), Icons.info_outline);
      case HealthLevel.attention:
        return (const Color(0xFFEF4444), Icons.warning_amber_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cpu = pm.cpuData?.usage ?? 0;
    final mem = pm.memoryData?.usage ?? 0;
    final disk = pm.diskData?.utilization ?? 0;
    final result = HealthScoreCalculator.evaluate(cpu, mem, disk);
    final (statusColor, statusIcon) = _levelVisual(result.level);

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
                score: result.score,
                color: statusColor,
                trackColor: theme.colorScheme.surfaceContainerHighest,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${result.score}',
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
                      result.statusText,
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
