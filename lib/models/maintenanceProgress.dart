import '../modules/maintenance_task.dart';
import 'dart:core';

/// Maintenance progress class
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
