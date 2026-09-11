import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

part 'dashboard_suggestions_items.dart';

/// 仪表盘系统建议卡片（待优化提醒）
/// 基于当前系统指标动态生成优化建议，每项带跳转操作，
/// 对齐原型的"系统建议"区域，让用户在仪表盘就能知道该做什么。
class DashboardSuggestions extends StatelessWidget {
  final PerformanceMonitorProvider pm;
  final void Function(String route)? onNavigate;

  const DashboardSuggestions({super.key, required this.pm, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final suggestions = _buildSuggestions(context);

    return SysCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              const Text(
                '系统建议',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                '${suggestions.length} 项可优化',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (suggestions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  const Text('系统状态良好，暂无优化建议', style: TextStyle(fontSize: 13)),
                ],
              ),
            )
          else
            ...suggestions.map(
              (s) =>
                  Padding(padding: const EdgeInsets.only(bottom: 10), child: s),
            ),
        ],
      ),
    );
  }
}
