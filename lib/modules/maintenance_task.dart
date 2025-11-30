/// 文件名: maintenance_task.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-28
/// 作者: Sut
/// 描述: 维护任务的定义和处理

import 'dart:convert';

/// 维护任务类型枚举
enum MaintenanceTaskType {
  /// 系统清理
  systemCleanup,
  
  /// 磁盘优化
  diskOptimization,
  
  /// 内存优化
  memoryOptimization,
  
  /// 注册表清理
  registryCleanup,
  
  /// 启动项管理
  startupManagement,
  
  /// 其他类型
  other
}

/// 维护任务类
class MaintenanceTask {
  /// 任务ID
  final String id;
  
  /// 任务名称
  final String name;
  
  /// 任务描述
  final String description;
  
  /// 任务类型
  final MaintenanceTaskType type;
  
  /// 任务参数
  final Map<String, dynamic> parameters;
  
  /// 是否启用
  final bool isEnabled;
  
  /// 构造函数
  MaintenanceTask({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.parameters = const {},
    this.isEnabled = true,
  });
  
  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.index,
      'parameters': parameters,
      'isEnabled': isEnabled,
    };
  }
  
  /// 从Map创建实例
  factory MaintenanceTask.fromMap(Map<String, dynamic> map) {
    return MaintenanceTask(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      type: map['type'] != null && map['type'] >= 0 && map['type'] < MaintenanceTaskType.values.length
          ? MaintenanceTaskType.values[map['type'] as int]
          : MaintenanceTaskType.other,
      parameters: map['parameters'] as Map<String, dynamic>? ?? {},
      isEnabled: map['isEnabled'] as bool? ?? true,
    );
  }
  
  /// 转换为JSON字符串
  String toJson() => json.encode(toMap());
  
  /// 从JSON字符串创建实例
  factory MaintenanceTask.fromJson(String jsonString) {
    final decoded = json.decode(jsonString);
    return MaintenanceTask.fromMap(decoded as Map<String, dynamic>? ?? {});
  }

  /// 创建副本
  MaintenanceTask copyWith({
    String? id,
    String? name,
    String? description,
    MaintenanceTaskType? type,
    Map<String, dynamic>? parameters,
    bool? isEnabled,
  }) {
    return MaintenanceTask(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      parameters: parameters ?? this.parameters,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  @override
  String toString() {
    return 'MaintenanceTask(id: $id, name: $name, type: $type, isEnabled: $isEnabled)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MaintenanceTask && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
