/// :: maintenance_task.dart
/// : 1.0.6
/// : 2025-11-29
/// : Sut
/// : ?/// 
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

/// ?enum MaintenanceTaskStatus {
  pending,
  running,
  completed,
  failed,
  canceled,
}

/// ?enum MaintenanceTaskPriority {
  low,
  normal,
  high,
}

/// 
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

  /// ?  /// [id]: ID
  /// [name]: 
  /// [type]: 
  /// [status]: ?  /// [priority]: ?  /// [scheduledTime]: 
  /// [startTime]: ?  /// [endTime]: 
  /// [description]: 
  /// [errorMessage]: 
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

  /// 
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

  @override
  String toString() {
    return 'MaintenanceTask(id: $id, name: $name, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MaintenanceTask && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}


