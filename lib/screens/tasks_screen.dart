import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class TasksScreen extends StatefulWidget {
  final List<MaintenanceTask> tasks;
  final Function(String id, bool enabled) onToggle;
  final Function(MaintenanceTask newTask)? onAddTask;

  const TasksScreen({
    super.key,
    required this.tasks,
    required this.onToggle,
    this.onAddTask,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool _idleTriggerEnabled = true;
  final int _idleMinutes = 15;

  void _showAddTaskDialog() {
    final nameCtrl = TextEditingController(text: '每日定时网络与 DNS 状态巡检');
    final scheduleCtrl = TextEditingController(text: '每日 04:00 (静默运行)');
    final targetCtrl = TextEditingController(text: '网络适配器状态、DNS 解析响应与丢包检测');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.add_task, color: AppTheme.primaryLight),
            SizedBox(width: 8),
            Text('新建自动化维护计划'),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: '任务名称', border: OutlineInputBorder()),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: scheduleCtrl,
                decoration: const InputDecoration(labelText: '触发周期 / 时间', border: OutlineInputBorder()),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: targetCtrl,
                decoration: const InputDecoration(labelText: '维护目标与范围', border: OutlineInputBorder()),
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              final newTask = MaintenanceTask(
                id: 't_${DateTime.now().millisecondsSinceEpoch}',
                name: nameCtrl.text.trim(),
                schedule: scheduleCtrl.text.trim(),
                lastRun: '未运行 (新创建)',
                target: targetCtrl.text.trim(),
                isEnabled: true,
              );
              if (widget.onAddTask != null) {
                widget.onAddTask!(newTask);
              } else {
                setState(() => widget.tasks.add(newTask));
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('已添加维护任务: ${newTask.name}')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: Colors.white),
            child: const Text('创建任务'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部介绍
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.warningAmber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.schedule, size: 28, color: AppTheme.warningAmber),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '自动化定时维护与健康计划',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '在系统空闲或指定时间段自动执行静默垃圾清理、内存深度整理、自启项健康巡检与日志归档，无需人工干预。',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                ElevatedButton.icon(
                  onPressed: _showAddTaskDialog,
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text('新建维护计划'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 系统空闲触发设置卡片
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.nightlight_outlined, size: 20, color: AppTheme.accentCyan),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('智能空闲感知触发 (Smart Idle Trigger)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      Text('当检测到键盘/鼠标无操作且 CPU 负载低于 10% 持续 $_idleMinutes 分钟后，自动触发已启用的静默维护任务', style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted)),
                    ],
                  ),
                ),
                Switch(
                  value: _idleTriggerEnabled,
                  activeThumbColor: AppTheme.primaryBlue,
                  onChanged: (val) => setState(() => _idleTriggerEnabled = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('已配置计划任务 (${widget.tasks.length})', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              Text('上次执行状态: 正常全部就绪', style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted)),
            ],
          ),
          const SizedBox(height: 10),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.tasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final task = widget.tasks[index];
              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: task.isEnabled ? AppTheme.primaryLight.withValues(alpha: 0.15) : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.alarm,
                        size: 20,
                        color: task.isEnabled ? AppTheme.primaryLight : (isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(task.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 8),
                              StatusBadge(
                                text: task.isEnabled ? '已激活' : '已暂停',
                                color: task.isEnabled ? AppTheme.successGreen : (isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '执行周期: ${task.schedule}  ·  上次运行: ${task.lastRun}',
                            style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '维护目标: ${task.target}',
                            style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: task.isEnabled,
                      activeThumbColor: AppTheme.primaryBlue,
                      onChanged: (val) {
                        widget.onToggle(task.id, val);
                        setState(() {});
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
