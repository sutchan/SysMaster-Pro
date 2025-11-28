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

/// ά�������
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

  /// ת��ΪMap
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

  /// ��Map����ʵ��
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

  /// ת��ΪJSON�ַ���
  String toJson() => json.encode(toMap());

  /// ��JSON�ַ�������ʵ��
  factory MaintenanceResult.fromJson(String jsonString) {
    return MaintenanceResult.fromMap(json.decode(jsonString));
  }
}
