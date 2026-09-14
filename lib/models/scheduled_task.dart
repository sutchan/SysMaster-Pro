// 计划任务数据模型：对应 Windows 任务计划程序中的一条任务。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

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
class ScheduledTask with ValueEquality {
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

  @override
  List<Object?> get props => [
    name,
    trigger,
    enabled,
    consecutiveSuccesses,
    lastResult,
    icon,
    accent,
  ];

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
      name: (row['TaskName'] ?? '').replaceAll(RegExp(r'\+'), ' ').trim(),
      trigger: row['Schedule Type']?.trim() ?? '手动',
      enabled: enabled,
      consecutiveSuccesses: 0,
      lastResult: lastCode == 0
          ? ScheduledTaskResult.success
          : ScheduledTaskResult.error,
      icon: Icons.schedule,
      accent: enabled ? 'success' : 'muted',
    );
  }

}
