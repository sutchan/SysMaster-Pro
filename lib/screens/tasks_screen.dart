// lib/screens/tasks_screen.dart v1.8.142
// 自动化维护计划 screen：对齐 T-13。智能空闲感知触发器已接入真实调度（见 IdleTriggerService）。
// 子部件见 tasks_screen_parts.dart。
import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';
import 'tasks_screen_parts.dart';
import 'tasks_screen_dialog.dart';

class TasksScreen extends StatefulWidget {
  final List<MaintenanceTask> tasks;
  final Function(String id, bool enabled) onToggle;
  final Function(MaintenanceTask newTask)? onAddTask;

  /// 智能空闲感知触发开关状态（由宿主 MainShell 持有真实服务状态）。
  final bool idleTriggerEnabled;

  /// 空闲阈值（分钟）。
  final int idleMinutes;

  /// 允许触发空闲维护的 CPU 占用率上限（%）。
  final double cpuLimitPercent;

  /// 上次空闲触发时间文案（未触发过为占位说明）。
  final String lastIdleTriggerText;

  /// 开关变更回调（宿主负责真实启停调度服务）。
  final ValueChanged<bool> onIdleTriggerChanged;

  const TasksScreen({
    super.key,
    required this.tasks,
    required this.onToggle,
    this.onAddTask,
    this.idleTriggerEnabled = true,
    this.idleMinutes = 15,
    this.cpuLimitPercent = 10,
    this.lastIdleTriggerText = '尚未触发过空闲维护',
    required this.onIdleTriggerChanged,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (ctx) => NewMaintenanceTaskDialog(
        onCreate: (task) {
          if (widget.onAddTask != null) {
            widget.onAddTask!(task);
          } else {
            setState(() => widget.tasks.add(task));
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('已添加维护任务: ${task.name}')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(muted),
          const SizedBox(height: 14),

          // 系统空闲触发设置卡片（真实调度：见 IdleTriggerService）
          IdleTriggerCard(
            enabled: widget.idleTriggerEnabled,
            idleMinutes: widget.idleMinutes,
            lastTriggerText: widget.lastIdleTriggerText,
            cpuLimitPercent: widget.cpuLimitPercent,
            onChanged: widget.onIdleTriggerChanged,
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('已配置计划任务 (${widget.tasks.length})', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              // 本轮审查修复：原为硬编码「上次执行状态: 正常全部就绪」。
              // 该文本与 [widget.lastIdleTriggerText]（真实值）并存于同一行，
              // 构成矛盾：一处显示真实触发时间，另一处断言「全部就绪」。
              // 且「就绪」无任何判定来源——计划任务从未被调度器校验过
              // （空闲触发器只执行 MaintenanceAction，不校验任务本身可执行性）。
              // 改为只陈述可由列表直接算出的事实。
              Text(
                '已启用 ${widget.tasks.where((MaintenanceTask t) => t.isEnabled).length} 项 / '
                '共 ${widget.tasks.length} 项',
                style: TextStyle(fontSize: 11, color: muted),
              ),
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
              return MaintenancePlanCard(
                task: task,
                onToggle: (val) {
                  widget.onToggle(task.id, val);
                  setState(() {});
                },
              );
            },
          ),
        ],
      ),
    );
  }

  /// 顶部介绍卡片：模块图标 + 说明 + 新建入口。
  Widget _buildHeader(Color muted) {
    return GlassCard(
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
                const Text('自动化定时维护与健康计划',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  '在系统空闲或指定时间段自动执行静默垃圾清理、内存深度整理、'
                  '自启项健康巡检与日志归档，无需人工干预。',
                  style: TextStyle(fontSize: 12, color: muted),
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
    );
  }
}
