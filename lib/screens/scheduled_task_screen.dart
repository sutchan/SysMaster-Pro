// lib/screens/scheduled_task_screen.dart v1.8.21
// 计划任务 screen：对齐原型「计划任务」侧栏项。复用 ScheduledTaskService（schtasks 集成 + 降级）。
// 子部件见 scheduled_task_parts.dart。
import 'package:flutter/material.dart';
import '../models/scheduled_task.dart';
import '../modules/scheduled_task_service.dart';
import '../widgets/sysmaster_widgets.dart';
import 'scheduled_task_parts.dart';

class ScheduledTaskScreen extends StatefulWidget {
  const ScheduledTaskScreen({super.key});

  @override
  State<ScheduledTaskScreen> createState() => _ScheduledTaskScreenState();
}

class _ScheduledTaskScreenState extends State<ScheduledTaskScreen> {
  final _service = ScheduledTaskService();
  List<ScheduledTask> _tasks = const [];
  bool _loading = true;
  String? _error;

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
    final ok = await _service.setEnabled(task.name, enabled);
    if (!ok && mounted) {
      SysToast.show(context, message: '操作失败：${task.name}', type: SysToastType.error);
      return;
    }
    if (mounted) setState(() => _tasks = _tasks.map((t) => t.name == task.name ? t.copyWith(enabled: enabled) : t).toList());
    if (mounted) SysToast.show(context, message: '${task.name} 已${enabled ? '启用' : '禁用'}', type: SysToastType.success);
  }

  Future<void> _create() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => NewScheduledTaskDialog(onCreate: (name: n, schedule: s, time: t, command: c) async =>
          _service.createTask(name: n, schedule: s, time: t, command: c)),
    );
    if (created == true) {
      SysToast.show(context, message: '任务已创建', type: SysToastType.success);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('计划任务'),
        backgroundColor:  cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: SysEmptyState(icon: const Icon(Icons.error_outline), title: '加载失败', description: _error))
              : ListView(
                  key: const Key('screen-scheduled-task'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text('周期性的自动扫描、清理、备份与健康检查。',
                              style: TextStyle(color: cs.onSurfaceVariant)),
                        ),
                        SysButton(
                          leadingIcon: const Icon(Icons.add, size: 16),
                          label: '新任务',
                          variant: SysButtonVariant.primary,
                          onPressed: _create,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ..._tasks.map((t) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ScheduledTaskRow(
                            task: t,
                            onToggle: (v) => _toggle(t, v),
                            onSettings: () => SysToast.show(context, message: '${t.name} 设置', type: SysToastType.info),
                          ),
                        )),
                  ],
                ),
    );
  }
}
