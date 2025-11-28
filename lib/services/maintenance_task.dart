// 锟侥硷拷锟斤拷: maintenance_task.dart
// 锟芥本: 1.0.6
// 锟斤拷锟斤拷锟斤拷锟斤拷: 2024-01-15
// 锟斤拷锟斤拷: Sut
// 锟斤拷锟斤拷: 锟斤拷锟斤拷维锟斤拷锟斤拷锟斤拷锟斤拷氐锟矫讹拷俸锟斤拷啵拷锟斤拷锟斤拷锟斤拷锟斤拷锟斤拷汀锟阶刺拷锟斤拷锟斤拷燃锟斤拷锟斤拷锟斤拷锟侥ｏ拷锟?
/// 维锟斤拷锟斤拷锟斤拷锟斤拷锟斤拷枚锟斤拷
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

/// 维锟斤拷锟斤拷锟斤拷状态枚锟斤拷
enum MaintenanceTaskStatus {
  pending,
  running,
  completed,
  failed,
  canceled,
}

/// 维锟斤拷锟斤拷锟斤拷锟斤拷锟饺硷拷枚锟斤拷
enum MaintenanceTaskPriority {
  low,
  normal,
  high,
}

/// 维锟斤拷锟斤拷锟斤拷模锟斤拷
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
