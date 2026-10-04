import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class TasksScreen extends StatefulWidget {
  final List<MaintenanceTask> tasks;
  final Function(String id, bool enabled) onToggle;

  const TasksScreen({
    super.key,
    required this.tasks,
    required this.onToggle,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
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
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.warningAmber.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.schedule, size: 32, color: AppTheme.warningAmber),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '自动化定时维护与健康计划',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '在系统空闲或指定时间段自动执行静默垃圾清理、内存深度整理、自启项健康巡检与日志归档，无需人工干预。',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const Text('计划任务列表', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.tasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final task = widget.tasks[index];
              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: task.isEnabled ? AppTheme.primaryLight.withOpacity(0.15) : (isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04)),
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
                      activeColor: AppTheme.primaryBlue,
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
