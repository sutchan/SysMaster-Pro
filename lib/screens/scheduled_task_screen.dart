// lib/screens/scheduled_task_screen.dart v1.8.52
// 计划任务 screen：对齐原型「计划任务」侧栏项。复用 ScheduledTaskService（schtasks 集成 + 降级）。
// 子部件见 scheduled_task_parts.dart。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/scheduled_task.dart';
import 'package:sysmaster_pro/modules/scheduled_task_service.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/screens/scheduled_task_parts.dart';

class ScheduledTaskScreen extends StatefulWidget {
  const ScheduledTaskScreen({super.key});

  @override
  State<ScheduledTaskScreen> createState() => _ScheduledTaskScreenState();
}

class _ScheduledTaskScreenState extends State<ScheduledTaskScreen> {
  final _service = ScheduledTaskService();
  List<ScheduledTask> _tasks = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final tasks = await _service.listTasks();
    if (mounted) setState(() => _tasks = tasks);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggle(ScheduledTask task, bool enabled) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await _service.setEnabled(task.name, enabled);
    if (!ok && mounted) {
      SysToast.show(
        context,
        '${l10n.operationFailed}：${task.name}',
        type: SysToastType.error,
      );
      return;
    }
    if (mounted) {
      setState(
        () => _tasks = _tasks
            .map((t) => t.name == task.name ? t.copyWith(enabled: enabled) : t)
            .toList(),
      );
    }
    if (mounted) {
      SysToast.show(
        context,
        '${task.name} ${enabled ? l10n.taskEnabledHint : l10n.taskDisabledHint}',
        type: SysToastType.success,
      );
    }
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context)!;
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => NewScheduledTaskDialog(
        onCreate:
            ({
              required String name,
              required String schedule,
              required String time,
              required String command,
            }) async => _service.createTask(
              name: name,
              schedule: schedule,
              time: time,
              command: command,
            ),
      ),
    );
    if (created == true) {
      if (!mounted) return;
      SysToast.show(context, l10n.taskCreated, type: SysToastType.success);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scheduledTask),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              key: const Key('screen-scheduled-task'),
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.scheduledTaskDesc,
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    ),
                    SysButton(
                      leadingIcon: const Icon(Icons.add, size: 16),
                      label: l10n.newTaskTitle,
                      variant: SysButtonVariant.primary,
                      onPressed: _create,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ..._tasks.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ScheduledTaskRow(
                      task: t,
                      onToggle: (v) => _toggle(t, v),
                      onSettings: () => SysToast.show(
                        context,
                        '${t.name} ${l10n.taskSettings}',
                        type: SysToastType.info,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
