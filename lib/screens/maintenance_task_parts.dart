// lib/screens/maintenance_task_parts.dart v1.8.50
// 维护任务 screen 子部件：任务卡片、执行结果对话框（从 maintenance_task_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/maintenance_task.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';

// 维护任务卡片：图标 + 名称/描述/备注 + 执行按钮。
class MaintenanceTaskCard extends StatelessWidget {
  final MaintenanceTask task;
  final VoidCallback onRun;

  const MaintenanceTaskCard({
    super.key,
    required this.task,
    required this.onRun,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final l10n = AppLocalizations.of(context)!;
    final dotColor = _accentColor(extra, cs, task.accent);
    return SysCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              SysButton(
                label: l10n.run,
                size: SysButtonSize.sm,
                variant: SysButtonVariant.primary,
                onPressed: onRun,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            task.name,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            task.description,
            style: TextStyle(
              fontSize: 12,
              color: extra.mutedForeground,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            task.note,
            style: TextStyle(fontSize: 12, color: extra.mutedForeground),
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

// 执行结果对话框：展示命令输出与耗时。
class MaintenanceResultDialog extends StatelessWidget {
  final MaintenanceTask task;
  final MaintenanceRunResult result;

  const MaintenanceResultDialog({
    super.key,
    required this.task,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            result.success ? Icons.check_circle : Icons.error,
            color: result.success
                ? Theme.of(context).extension<ExtraTokens>()!.success
                : cs.error,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.runComplete(task.name))),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.duration}: ${result.elapsed.inSeconds}.${result.elapsed.inMilliseconds % 1000 ~/ 100}s',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              constraints: const BoxConstraints(maxHeight: 240),
              child: SingleChildScrollView(
                child: Text(
                  result.output,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        SysButton(
          label: l10n.close,
          variant: SysButtonVariant.primary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
