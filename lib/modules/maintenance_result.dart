/// 文件名: maintenance_result.dart
/// 版本: 1.0.6
/// 更新日期: 2024-01-15
/// 作者: Sut
/// 描述: 维护任务结果的定义和处理
import 'package:sysmaster_pro/modules/maintenance_task.dart';
import 'dart:convert';

/// 维护状态枚举
enum MaintenanceStatus {
  success,
  failed,
  partialSuccess
}

/// 维护结果类
/// 表示维护任务执行的结果信息
class MaintenanceResult {
  final String id;
  final DateTime timestamp;
  final List<MaintenanceTask> tasks;
  final MaintenanceStatus status;
  final int processedItems;
  final int removedItems;
  final int bytesFreed;
  final List<String> logs;
  final Map<String, dynamic>? errorInfo;

  MaintenanceResult({
    required this.id,
    required this.timestamp,
    required this.tasks,
    required this.status,
    this.processedItems = 0,
    this.removedItems = 0,
    this.bytesFreed = 0,
    this.logs = const [],
    this.errorInfo,
  });

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'tasks': tasks.map((task) => task.toMap()).toList(),
      'status': status.index,
      'processedItems': processedItems,
      'removedItems': removedItems,
      'bytesFreed': bytesFreed,
      'logs': logs,
      'errorInfo': errorInfo,
    };
  }

  /// 从Map创建实例
  factory MaintenanceResult.fromMap(Map<String, dynamic> map) {
    return MaintenanceResult(
      id: map['id']?.toString() ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? DateTime.now().millisecondsSinceEpoch),
      tasks: (map['tasks'] as List<dynamic>? ?? []).map((taskMap) => MaintenanceTask.fromMap(taskMap)).toList(),
      status: map['status'] != null && map['status'] >= 0 && map['status'] < MaintenanceStatus.values.length
          ? MaintenanceStatus.values[map['status']]
          : MaintenanceStatus.failed,
      processedItems: map['processedItems'] ?? 0,
      removedItems: map['removedItems'] ?? 0,
      bytesFreed: map['bytesFreed'] ?? 0,
      logs: List<String>.from(map['logs'] ?? []),
      errorInfo: map['errorInfo'],
    );
  }

  /// 转换为JSON字符串
  String toJson() => json.encode(toMap());

  /// 从JSON字符串创建实例
  factory MaintenanceResult.fromJson(String jsonString) {
    return MaintenanceResult.fromMap(json.decode(jsonString));
  }

  /// 创建副本
  MaintenanceResult copyWith({
    String? id,
    DateTime? timestamp,
    List<MaintenanceTask>? tasks,
    MaintenanceStatus? status,
    int? processedItems,
    int? removedItems,
    int? bytesFreed,
    List<String>? logs,
    Map<String, dynamic>? errorInfo,
  }) {
    return MaintenanceResult(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      tasks: tasks ?? this.tasks,
      status: status ?? this.status,
      processedItems: processedItems ?? this.processedItems,
      removedItems: removedItems ?? this.removedItems,
      bytesFreed: bytesFreed ?? this.bytesFreed,
      logs: logs ?? this.logs,
      errorInfo: errorInfo ?? this.errorInfo,
    );
  }

  @override
  String toString() {
    return 'MaintenanceResult(id: $id, status: $status, processed: $processedItems, removed: $removedItems, freed: $bytesFreed bytes)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MaintenanceResult && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
