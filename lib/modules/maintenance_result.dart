/// maintenance_result.dart
///
/// 定义了维护任务的结果数据结构。
///
/// 包含 [MaintenanceResult] 类，用于封装维护任务的执行结果，
/// 包括任务ID、名称、类型、执行状态、消息和时间戳。
// 移除不存在的导入，MaintenanceResult 无需依赖 maintenance_task.dart

class MaintenanceResult {
  final String taskId;
  final String taskName;
  final String taskType;
  final bool success;
  final String message;
  final DateTime timestamp;

  MaintenanceResult({
    required this.taskId,
    required this.taskName,
    required this.taskType,
    required this.success,
    this.message = '',
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Creates a copy of this [MaintenanceResult] with the given fields replaced with the new values.
  /// 创建此 [MaintenanceResult] 的副本，并用新值替换给定字段。
  MaintenanceResult copyWith({
    String? taskId,
    String? taskName,
    String? taskType,
    bool? success,
    String? message,
    DateTime? timestamp,
  }) {
    return MaintenanceResult(
      taskId: taskId ?? this.taskId,
      taskName: taskName ?? this.taskName,
      taskType: taskType ?? this.taskType,
      success: success ?? this.success,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'MaintenanceResult(taskId: $taskId, taskName: $taskName, taskType: $taskType, success: $success, message: $message, timestamp: $timestamp)';
  }
}
