/// 文件名: maintenanceResult.dart
import 'package:sysmaster_pro/modules/maintenanceTask.dart';
import 'dart:convert';

/// 维护状态枚举
enum MaintenanceStatus {
  success,
  failed,
  partialSuccess
}

/// 维护结果类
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
      id: map['id'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      tasks: (map['tasks'] as List<dynamic>).map((taskMap) => MaintenanceTask.fromMap(taskMap)).toList(),
      status: MaintenanceStatus.values[map['status']],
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
}
