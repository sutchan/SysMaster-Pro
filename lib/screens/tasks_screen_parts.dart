// lib/screens/tasks_screen_parts.dart v1.8.142
// tasks_screen 子部件：空闲感知触发卡片、维护计划卡片（从 tasks_screen.dart 抽离）。
import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

/// 智能空闲感知触发设置卡片。
class IdleTriggerCard extends StatelessWidget {
  final bool enabled;
  final int idleMinutes;
  final String lastTriggerText;
  final double cpuLimitPercent;
  final ValueChanged<bool> onChanged;

  const IdleTriggerCard({
    super.key,
    required this.enabled,
    required this.idleMinutes,
    required this.lastTriggerText,
    required this.cpuLimitPercent,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.nightlight_outlined, size: 20, color: AppTheme.accentCyan),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('智能空闲感知触发 (Smart Idle Trigger)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                Text(
                  '当检测到键盘/鼠标无操作且 CPU 负载低于 '
                  '${cpuLimitPercent.toStringAsFixed(0)}% 持续 $idleMinutes 分钟后，'
                  '自动触发已启用的静默维护任务',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
                Text(lastTriggerText, style: TextStyle(fontSize: 11, color: muted)),
              ],
            ),
          ),
          Switch(
            value: enabled,
            activeThumbColor: AppTheme.primaryBlue,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// 单个维护计划卡片：状态 + 周期/上次运行 + 维护目标 + 启停开关。
class MaintenancePlanCard extends StatelessWidget {
  final MaintenanceTask task;
  final ValueChanged<bool> onToggle;

  const MaintenancePlanCard({super.key, required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.alarm, size: 20, color: task.isEnabled ? AppTheme.primaryLight : muted),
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
                      color: task.isEnabled ? AppTheme.successGreen : muted,
                    ),
                  ],
                ),
                Text('执行周期: ${task.schedule}  ·  上次运行: ${task.lastRun}',
                    style: TextStyle(fontSize: 12, color: muted)),
                Text('维护目标: ${task.target}', style: TextStyle(fontSize: 11, color: muted)),
              ],
            ),
          ),
          Switch(
            value: task.isEnabled,
            activeThumbColor: AppTheme.primaryBlue,
            onChanged: onToggle,
          ),
        ],
      ),
    );
  }
}
