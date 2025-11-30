/// 文件: maintenance_task.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-29
/// 作者: Sut
/// 描述: 维护任务服务，提供系统维护任务的定义和管理功能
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

  /// 构造函数
  /// [id]: 任务ID
  /// [name]: 任务名称
  /// [type]: 任务类型
  /// [status]: 任务状态
  /// [priority]: 任务优先级
  /// [scheduledTime]: 计划执行时间
  /// [startTime]: 实际开始时间
  /// [endTime]: 实际结束时间
  /// [description]: 任务描述
  /// [errorMessage]: 错误信息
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

  /// 创建任务副本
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

