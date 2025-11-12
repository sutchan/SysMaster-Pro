/// 维护任务类型枚举
enum MaintenanceTaskType {
  memoryCleanup,
  systemOptimization,
  diskCleanup,
  registryCleanup,
  startupOptimization,
  serviceManagement,
  privacyCleanup
}

/// 维护任务类
class MaintenanceTask {
  final String id;
  final String name;
  final MaintenanceTaskType type;
  final bool isEnabled;
  final Map<String, dynamic> parameters;

  MaintenanceTask({
    required this.id,
    required this.name,
    required this.type,
    this.isEnabled = true,
    this.parameters = const {},
  });

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.index,
      'isEnabled': isEnabled,
      'parameters': parameters,
    };
  }

  /// 从Map创建实例
  factory MaintenanceTask.fromMap(Map<String, dynamic> map) {
    return MaintenanceTask(
      id: map['id'],
      name: map['name'],
      type: MaintenanceTaskType.values[map['type']],
      isEnabled: map['isEnabled'] ?? true,
      parameters: Map<String, dynamic>.from(map['parameters'] ?? {}),
    );
  }
}\n\n

