import 'package:flutter/material.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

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

  List<Widget> _buildSuggestions(BuildContext context) {
    final cpu = pm.cpuData?.usage ?? 0;
    final mem = pm.memoryData?.usage ?? 0;
    final disk = pm.diskData?.utilization ?? 0;
    final suggestions = <Widget>[];

    // 磁盘空间不足（最高优先级）
    if (disk >= 85) {
      suggestions.add(
        _suggestionItem(
          context,
          icon: Icons.storage,
          severity: _Severity.destructive,
          title: 'C 盘空间不足（${disk.toStringAsFixed(0)}%）',
          desc: '剩余空间紧张，建议清理临时文件与系统缓存',
          actionLabel: '去清理',
          onAction: () => onNavigate?.call('/disk-management'),
        ),
      );
    }

    // 内存占用偏高
    if (mem >= 70) {
      suggestions.add(
        _suggestionItem(
          context,
          icon: Icons.memory,
          severity: _Severity.info,
          title: '内存占用偏高（${mem.toStringAsFixed(0)}%）',
          desc: '后台进程占用较多内存，建议清理或结束高内存进程',
          actionLabel: '一键清理',
          onAction: () => onNavigate?.call('/memory-optimizer'),
        ),
      );
    }

    // CPU 占用过高
    if (cpu >= 80) {
      suggestions.add(
        _suggestionItem(
          context,
          icon: Icons.developer_board,
          severity: _Severity.destructive,
          title: 'CPU 占用过高（${cpu.toStringAsFixed(0)}%）',
          desc: '有进程持续占用 CPU，建议检查并结束异常进程',
          actionLabel: '查看进程',
          onAction: () => onNavigate?.call('/process-manager'),
        ),
      );
    }

    // 启动项过多（固定建议，演示数据）
    suggestions.add(
      _suggestionItem(
        context,
        icon: Icons.rocket_launch_outlined,
        severity: _Severity.warning,
        title: '启动项较多（18 项）',
        desc: '建议禁用非必要启动项，可缩短开机时间',
        actionLabel: '去管理',
        onAction: () => onNavigate?.call('/startup-manager'),
      ),
    );

    return suggestions.take(3).toList();
  }

  Widget _suggestionItem(
    BuildContext context, {
    required IconData icon,
    required _Severity severity,
    required String title,
    required String desc,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final (bgColor, fgColor) = _severityColors(severity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: bgColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 17, color: fgColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SysButton(
            label: actionLabel,
            size: SysButtonSize.sm,
            variant: SysButtonVariant.outline,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }

  (Color, Color) _severityColors(_Severity s) {
    switch (s) {
      case _Severity.destructive:
        return (const Color(0xFFEF4444), const Color(0xFFEF4444));
      case _Severity.warning:
        return (const Color(0xFFF59E0B), const Color(0xFFF59E0B));
      case _Severity.info:
        return (const Color(0xFF3B82F6), const Color(0xFF3B82F6));
    }
  }
}

enum _Severity { destructive, warning, info }
