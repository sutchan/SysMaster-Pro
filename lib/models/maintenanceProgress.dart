/// 文件名: maintenanceProgress.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 维护进度模型，用于表示和更新系统维护任务的进度信息
import '../services/maintenance_task.dart';
import 'dart:core';

/// `MaintenanceProgress` 类用于表示系统维护任务的进度信息。
///
/// 它包含了任务的唯一标识、名称、类型、当前进度百分比、状态消息、
/// 时间戳以及已处理和总共的项目数，以及已释放的字节数。
/// 这个类是不可变的，任何更新都会返回一个新的 `MaintenanceProgress` 实例。
class MaintenanceProgress {
  final String taskId;
  final String taskName;
  final MaintenanceTaskType taskType;
  final double progress;
  final String statusMessage;
  final DateTime timestamp;
  final int processedItems;
  final int totalItems;
  final int bytesFreed;

  MaintenanceProgress({
    required this.taskId,
    required this.taskName,
    required this.taskType,
    this.progress = 0.0,
    this.statusMessage = '',
    DateTime? timestamp,
    this.processedItems = 0,
    this.totalItems = 0,
    this.bytesFreed = 0,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Update maintenance progress
  /// 更新维护任务的进度信息。
  ///
  /// 此方法返回一个新的 `MaintenanceProgress` 实例，其中包含更新后的字段值。
  /// 未提供的字段将保留当前实例的值。`timestamp` 字段会自动更新为当前时间。
  ///
  /// [progress]：可选参数，更新任务的进度百分比 (0.0 - 1.0)。
  /// [statusMessage]：可选参数，更新任务的状态消息。
  /// [processedItems]：可选参数，更新已处理的项目数量。
  /// [totalItems]：可选参数，更新总共的项目数量。
  /// [bytesFreed]：可选参数，更新已释放的字节数。
  ///
  /// 返回值：一个新的 `MaintenanceProgress` 实例，包含更新后的信息。
  MaintenanceProgress update({
    double? progress,
    String? statusMessage,
    int? processedItems,
    int? totalItems,
    int? bytesFreed,
  }) {
    return MaintenanceProgress(
      taskId: taskId,
      taskName: taskName,
      taskType: taskType,
      progress: progress ?? this.progress,
      statusMessage: statusMessage ?? this.statusMessage,
      timestamp: DateTime.now(),
      processedItems: processedItems ?? this.processedItems,
      totalItems: totalItems ?? this.totalItems,
      bytesFreed: bytesFreed ?? this.bytesFreed,
    );
  }
}
