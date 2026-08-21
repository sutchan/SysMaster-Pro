// lib/screens/maintenance_task_screen.dart v1.8.21
// 维护任务 screen：对齐原型「维护任务」侧栏项。复用 MaintenanceTaskService 执行真实只读命令。
// 子部件见 maintenance_task_parts.dart。
import 'package:flutter/material.dart';
import '../models/maintenance_task.dart';
import '../modules/maintenance_task_service.dart';
import '../widgets/sysmaster_widgets.dart';
import 'maintenance_task_parts.dart';

class MaintenanceTaskScreen extends StatefulWidget {
  const MaintenanceTaskScreen({super.key});

  @override
  State<MaintenanceTaskScreen> createState() => _MaintenanceTaskScreenState();
}

class _MaintenanceTaskScreenState extends State<MaintenanceTaskScreen> {
  final _service = MaintenanceTaskService();
  List<MaintenanceTask> _tasks = MaintenanceTask.defaults;
  final Map<String, bool> _running = {};

  Future<void> _run(MaintenanceTask task) async {
    if (_running[task.id] == true) return;
    setState(() => _running[task.id] = true);
    SysToast.show(context, message: '正在执行 ${task.name}…', type: SysToastType.info);
    final result = await _service.runTask(task);
    if (!mounted) return;
    setState(() => _running[task.id] = false);
    final updatedNote = '上次: ${DateTime.now().toString().substring(0, 16)} · ${result.success ? '成功' : '失败'}';
    setState(() => _tasks = _tasks.map((t) => t.id == task.id ? t.copyWith(note: updatedNote) : t).toList());
    await showDialog<void>(
      context: context,
      builder: (_) => MaintenanceResultDialog(task: task, result: result),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('维护任务'),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
      ),
      body: ListView(
        key: const Key('screen-maintenance-task'),
        padding: const EdgeInsets.all(16),
        children: [
          Text('磁盘检查、系统文件校验、碎片整理等系统级维护。',
              style: TextStyle(color: cs.onSurfaceVariant)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.35,
            children: _tasks
                .map((t) => _running[t.id] == true
                    ? const Center(child: CircularProgressIndicator())
                    : MaintenanceTaskCard(task: t, onRun: () => _run(t)))
                .toList(),
          ),
        ],
      ),
    );
  }
}
