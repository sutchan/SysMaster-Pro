// lib/models/scheduled_task.dart v1.8.21
// 计划任务数据模型：对应 Windows 任务计划程序中的一条任务。
import 'dart:convert';
import 'package:flutter/material.dart';

/// 任务启用状态（与 schtasks 的 Enabled/Disabled 映射）。
enum ScheduledTaskStatus {
  enabled('已启用'),
  disabled('已禁用');

  const ScheduledTaskStatus(this.label);
  final String label;
}

/// 单次解析/执行结果的状态。
enum ScheduledTaskResult {
  success('成功'),
  warning('警告'),
  error('错误'),
  info('信息');

  const ScheduledTaskResult(this.label);
  final String label;
}

/// 计划任务实体。
class ScheduledTask {
  final String name;
  final String trigger; // 触发周期描述，如 “每天 02:00”
  final bool enabled;
  final int consecutiveSuccesses; // 连续成功次数
  final ScheduledTaskResult lastResult; // 最近一次结果
  final IconData icon; // 列表左侧图标
  final String accent; // 强调色 token 名称（success/info/warning/primary/error）

  const ScheduledTask({
    required this.name,
    required this.trigger,
    required this.enabled,
    required this.consecutiveSuccesses,
    required this.lastResult,
    required this.icon,
    required this.accent,
  });

  ScheduledTask copyWith({bool? enabled}) => ScheduledTask(
        name: name,
        trigger: trigger,
        enabled: enabled ?? this.enabled,
        consecutiveSuccesses: consecutiveSuccesses,
        lastResult: lastResult,
        icon: icon,
        accent: accent,
      );

  /// 从 schtasks 单行 JSON-like 记录构造（字段名对齐 CSV 表头）。
  factory ScheduledTask.fromCsv(Map<String, String> row) {
    final rawEnabled = (row['Enabled'] ?? '').trim();
    final enabled = rawEnabled == 'true' || rawEnabled == 'TRUE';
    // Last Result 为 0 表示成功，其它为错误码
    final lastCode = int.tryParse(row['Last Result']?.trim() ?? '0') ?? 0;
    return ScheduledTask(
      name: (row['TaskName'] ?? '').replaceAll(RegExp(r'\\+'), ' ').trim(),
      trigger: row['Schedule Type']?.trim() ?? '手动',
      enabled: enabled,
      consecutiveSuccesses: 0,
      lastResult: lastCode == 0 ? ScheduledTaskResult.success : ScheduledTaskResult.error,
      icon: Icons.schedule,
      accent: enabled ? 'success' : 'muted',
    );
  }

  /// 内置默认任务（当 schtasks 查询失败时降级使用，保证 UI 有内容）。
  static List<ScheduledTask> get defaults => const [
        ScheduledTask(
          name: '每日深度清理',
          trigger: '每天 02:00',
          enabled: true,
          consecutiveSuccesses: 12,
          lastResult: ScheduledTaskResult.success,
          icon: Icons.delete_sweep,
          accent: 'success',
        ),
        ScheduledTask(
          name: '每周健康扫描',
          trigger: '周一 01:30',
          enabled: true,
          consecutiveSuccesses: 4,
          lastResult: ScheduledTaskResult.success,
          icon: Icons.health_and_safety,
          accent: 'info',
        ),
        ScheduledTask(
          name: '每月备份配置',
          trigger: '每月 1 日',
          enabled: true,
          consecutiveSuccesses: 1,
          lastResult: ScheduledTaskResult.success,
          icon: Icons.cloud_upload,
          accent: 'primary',
        ),
        ScheduledTask(
          name: 'Windows 更新',
          trigger: '自动维护',
          enabled: true,
          consecutiveSuccesses: 8,
          lastResult: ScheduledTaskResult.warning,
          icon: Icons.system_update,
          accent: 'warning',
        ),
        ScheduledTask(
          name: '系统还原点',
          trigger: '每周二',
          enabled: true,
          consecutiveSuccesses: 2,
          lastResult: ScheduledTaskResult.success,
          icon: Icons.restore,
          accent: 'success',
        ),
        ScheduledTask(
          name: '日志归档',
          trigger: '每 7 天',
          enabled: false,
          consecutiveSuccesses: 0,
          lastResult: ScheduledTaskResult.info,
          icon: Icons.archive,
          accent: 'muted',
        ),
      ];
}
