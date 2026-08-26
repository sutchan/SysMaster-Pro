// lib/screens/scheduled_task_parts.dart v1.8.50
// 计划任务 screen 子部件：任务行、新任务对话框（从 scheduled_task_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/scheduled_task.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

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

// 新任务对话框：名称 / 周期 / 时间 / 命令。
class NewScheduledTaskDialog extends StatefulWidget {
  final Future<bool> Function({
    required String name,
    required String schedule,
    required String time,
    required String command,
  })
  onCreate;

  const NewScheduledTaskDialog({super.key, required this.onCreate});

  @override
  State<NewScheduledTaskDialog> createState() => _NewScheduledTaskDialogState();
}

class _NewScheduledTaskDialogState extends State<NewScheduledTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _timeCtrl = TextEditingController(text: '02:00');
  final _cmdCtrl = TextEditingController();
  String _schedule = 'DAILY';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _timeCtrl.dispose();
    _cmdCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await widget.onCreate(
      name: _nameCtrl.text.trim(),
      schedule: _schedule,
      time: _timeCtrl.text.trim(),
      command: _cmdCtrl.text.trim().isEmpty
          ? 'echo SysMaster task'
          : _cmdCtrl.text.trim(),
    );
    if (mounted) Navigator.of(context).pop(ok);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.newTaskTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: l10n.newTaskName),
              validator: (v) => v!.trim().isEmpty ? l10n.requiredField : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _schedule,
              decoration: InputDecoration(labelText: l10n.taskSchedule),
              items: [
                DropdownMenuItem(
                  value: 'DAILY',
                  child: Text(l10n.scheduleDaily),
                ),
                DropdownMenuItem(
                  value: 'WEEKLY',
                  child: Text(l10n.scheduleWeekly),
                ),
                DropdownMenuItem(
                  value: 'MONTHLY',
                  child: Text(l10n.scheduleMonthly),
                ),
                DropdownMenuItem(
                  value: 'ONLOGON',
                  child: Text(l10n.scheduleOnLogon),
                ),
              ],
              onChanged: (v) => setState(() => _schedule = v!),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _timeCtrl,
              decoration: InputDecoration(labelText: l10n.execTime),
              validator: (v) =>
                  RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(v!.trim())
                  ? null
                  : l10n.timeFormatError,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _cmdCtrl,
              decoration: InputDecoration(labelText: l10n.commandOptional),
            ),
          ],
        ),
      ),
      actions: [
        SysButton(
          label: l10n.cancel,
          variant: SysButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        SysButton(
          label: l10n.createTask,
          variant: SysButtonVariant.primary,
          onPressed: _submit,
        ),
      ],
    );
  }
}
