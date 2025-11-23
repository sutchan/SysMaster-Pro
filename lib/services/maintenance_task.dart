/// 文件名: maintenance_task.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 定义维护任务相关的枚举和类，包括任务类型、状态、优先级和任务模型

/// 维护任务类型枚举
enum MaintenanceTaskType {
  systemCleanup,
  memoryOptimization,
  diskDefragmentation,
  startupOptimization,
  networkOptimization,
  privacyProtection,
  softwareManagement,
  driverManagement,
  registryCleanup,
  securityScan,
  other,
}

/// 维护任务状态枚举
enum MaintenanceTaskStatus {
  pending,
  running,
  completed,
  failed,
  canceled,
}

/// 维护任务优先级枚举
enum MaintenanceTaskPriority {
  low,
  normal,
  high,
}

/// 维护任务模型
class MaintenanceTask {
  final String id;
  final String name;
  final MaintenanceTaskType type;
  final MaintenanceTaskStatus status;
  final MaintenanceTaskPriority priority;
  final DateTime scheduledTime;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? description;
  final String? errorMessage;

  MaintenanceTask({
    required this.id,
    required this.name,
    required this.type,
    this.status = MaintenanceTaskStatus.pending,
    this.priority = MaintenanceTaskPriority.normal,
    required this.scheduledTime,
    this.startTime,
    this.endTime,
    this.description,
    this.errorMessage,
  });

  MaintenanceTask copyWith({
    String? id,
    String? name,
    MaintenanceTaskType? type,
    MaintenanceTaskStatus? status,
    MaintenanceTaskPriority? priority,
    DateTime? scheduledTime,
    DateTime? startTime,
    DateTime? endTime,
    String? description,
    String? errorMessage,
  }) {
    return MaintenanceTask(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      description: description ?? this.description,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
