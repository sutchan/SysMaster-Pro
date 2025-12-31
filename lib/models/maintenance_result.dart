// 文件名: maintenance_result.dart
// 版本: 1.0.9
// 更新日期: 2025-12-26
// 作者: Sut
// 描述: 维护结果相关数据类型，包括维护状态、任务结果、报告格式等



// 维护状态枚举
enum MaintenanceStatus {
  // 成功
  success,
  // 失败
  failed,
  // 部分成功
  partialSuccess,
}

// 任务状态枚举
enum TaskStatus {
  // 成功
  success,
  // 失败
  failed,
  // 跳过
  skipped,
  // 警告
  warning,
}

// 报告格式枚举
enum ReportFormat {
  // CSV格式
  csv,
  // JSON格式
  json,
  // PDF格式
  pdf,
}

// 任务结果类型
class TaskResult {
  // 任务ID
  final String taskId;
  // 任务名称
  final String taskName;
  // 任务状态
  final TaskStatus status;
  // 执行时长
  final Duration duration;
  // 任务结果数据
  final Map<String, dynamic> resultData;
  // 错误信息（如果执行失败）
  final String errorMessage;

  TaskResult({
    required this.taskId,
    required this.taskName,
    required this.status,
    required this.duration,
    this.resultData = const {},
    this.errorMessage = '',
  });

  // 创建任务结果的副本
  TaskResult copyWith({
    String? taskId,
    String? taskName,
    TaskStatus? status,
    Duration? duration,
    Map<String, dynamic>? resultData,
    String? errorMessage,
  }) {
    return TaskResult(
      taskId: taskId ?? this.taskId,
      taskName: taskName ?? this.taskName,
      status: status ?? this.status,
      duration: duration ?? this.duration,
      resultData: resultData ?? this.resultData,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  String toString() {
    return 'TaskResult(taskId: $taskId, taskName: $taskName, status: $status, duration: $duration)';
  }
}

// 维护结果类型
class MaintenanceResult {
  // 结果ID
  final String id;
  // 执行时间
  final DateTime timestamp;
  // 维护状态
  final MaintenanceStatus status;
  // 任务结果列表
  final List<TaskResult> taskResults;
  // 性能指标对比
  final Map<String, dynamic> performanceMetrics;
  // 报告路径
  final String reportPath;

  MaintenanceResult({
    required this.id,
    required this.timestamp,
    required this.status,
    required this.taskResults,
    required this.performanceMetrics,
    this.reportPath = '',
  });

  // 创建维护结果的副本
  MaintenanceResult copyWith({
    String? id,
    DateTime? timestamp,
    MaintenanceStatus? status,
    List<TaskResult>? taskResults,
    Map<String, dynamic>? performanceMetrics,
    String? reportPath,
  }) {
    return MaintenanceResult(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      taskResults: taskResults ?? this.taskResults,
      performanceMetrics: performanceMetrics ?? this.performanceMetrics,
      reportPath: reportPath ?? this.reportPath,
    );
  }

  @override
  String toString() {
    return 'MaintenanceResult(id: $id, timestamp: $timestamp, status: $status, taskResults: ${taskResults.length})';
  }
}


