// 计划任务 screen 子部件：任务行、新任务对话框（从 scheduled_task_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/scheduled_task.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

part 'scheduled_task_parts_dialog.dart';

// 单个计划任务行：图标 + 名称/周期 + 状态徽章 + 开关 + 设置按钮。
class ScheduledTaskRow extends StatelessWidget {
  final ScheduledTask task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onSettings;

  const ScheduledTaskRow({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final l10n = AppLocalizations.of(context)!;
    final dotColor = _accentColor(extra, cs, task.accent);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: cs.outline.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: dotColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(task.icon, size: 18, color: dotColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.nextRun('02:00', task.consecutiveSuccesses.toString()),
                  style: TextStyle(fontSize: 12, color: extra.mutedForeground),
                ),
              ],
            ),
          ),
          SysBadge(
            label: task.enabled ? l10n.taskEnabled : l10n.taskDisabled,
            variant: task.enabled
                ? SysBadgeVariant.success
                : SysBadgeVariant.neutral,
          ),
          const SizedBox(width: 10),
          SysSwitch(
            value: task.enabled,
            semanticLabel: '${task.name} ${l10n.taskEnabled}',
            onChanged: onToggle,
          ),
          const SizedBox(width: 8),
          SysButton(
            size: SysButtonSize.icon,
            variant: SysButtonVariant.ghost,
            leadingIcon: const Icon(Icons.settings, size: 18),
            onPressed: onSettings,
          ),
        ],
      ),
    );
  }

  Color _accentColor(ExtraTokens extra, ColorScheme cs, String accent) {
    return switch (accent) {
      'success' => extra.success,
      'info' => extra.info,
      'warning' => extra.warning,
      'error' => cs.error,
      'primary' => cs.primary,
      _ => extra.mutedForeground,
    };
  }
}
