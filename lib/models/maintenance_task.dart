// 维护任务数据模型：磁盘检查、系统文件校验、DISM 修复、碎片整理、WinSxS 清理、SMART 状态。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

/// 维护任务执行结果。
class MaintenanceRunResult with ValueEquality {
  final bool success;
  final String output;
  final Duration elapsed;

  const MaintenanceRunResult({
    required this.success,
    required this.output,
    required this.elapsed,
  });

  @override
  List<Object?> get props => [success, output, elapsed];
}

/// 维护任务实体（预设，对应原型 MAINTENANCE 卡片）。
class MaintenanceTask with ValueEquality {
  final String id;
  final String name;
  final String description;
  final String note; // 上次执行备注
  final IconData icon;
  final String accent; // 强调色 token 名称
  final List<String> command; // 真实执行命令（只读/扫描模式，避免自动破坏）

  const MaintenanceTask({
    required this.id,
    required this.name,
    required this.description,
    required this.note,
    required this.icon,
    required this.accent,
    required this.command,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    note,
    icon,
    accent,
    command,
  ];

  MaintenanceTask copyWith({String? note}) => MaintenanceTask(
    id: id,
    name: name,
    description: description,
    note: note ?? this.note,
    icon: icon,
    accent: accent,
    command: command,
  );

  /// 预设的 6 个系统级维护任务。命令均为只读/分析模式，不自动修改系统。
  static List<MaintenanceTask> get defaults => const [
    MaintenanceTask(
      id: 'chkdsk',
      name: '磁盘检查 (chkdsk)',
      description: '检查驱动器错误并尝试修复',
      note: '上次: 5 天前',
      icon: Icons.check_circle_outline,
      accent: 'success',
      command: ['chkdsk', 'C:'],
    ),
    MaintenanceTask(
      id: 'sfc',
      name: '系统文件检查 (sfc)',
      description: '扫描并修复损坏的系统文件',
      note: '上次: 12 天前',
      icon: Icons.file_copy,
      accent: 'info',
      command: ['sfc', '/verifyonly'],
    ),
    MaintenanceTask(
      id: 'dism',
      name: 'DISM 映像修复',
      description: '清理组件库，修复映像状态',
      note: '上次: 22 天前',
      icon: Icons.build,
      accent: 'warning',
      command: ['dism', '/Online', '/Cleanup-Image', '/CheckHealth'],
    ),
    MaintenanceTask(
      id: 'defrag',
      name: '磁盘碎片整理',
      description: '合并碎片，优化读取性能',
      note: '上次: 3 天前 · 3%',
      icon: Icons.storage,
      accent: 'primary',
      command: ['defrag', 'C:', '/Analyze'],
    ),
    MaintenanceTask(
      id: 'winsxs',
      name: '清理 WinSxS',
      description: '分析旧版本组件，确认可回收空间',
      note: '可回收 2.4 GB',
      icon: Icons.archive,
      accent: 'warning',
      command: ['dism', '/Online', '/Cleanup-Image', '/AnalyzeComponentStore'],
    ),
    MaintenanceTask(
      id: 'smart',
      name: '驱动器状态 (SMART)',
      description: '获取物理磁盘健康报告',
      note: '已启用 · 每周',
      icon: Icons.monitor_heart,
      accent: 'success',
      command: [
        'powershell',
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_DiskDrive | ForEach-Object { "Status=$($_.Status)" }',
      ],
    ),
  ];
}
