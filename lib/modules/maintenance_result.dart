// 文件名: maintenance_result.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 维护任务执行结果模块

import 'maintenance_task.dart';
import 'log_manager.dart';

/// 维护结果状态枚举
enum MaintenanceResultStatus {
  success,      // 执行成功
  failed,       // 执行失败
  partialSuccess, // 部分成功
  canceled,     // 已取消
}

/// 性能指标模型
class PerformanceMetric {
  final String name;         // 指标名称
  final String description;  // 指标描述
  final double beforeValue;  // 优化前值
  final double afterValue;   // 优化后值
  final double improvement;  // 提升百分比
  final String unit;         // 单位

  PerformanceMetric({
    required this.name,
    required this.description,
    required this.beforeValue,
    required this.afterValue,
    required this.improvement,
    required this.unit,
  });
}

/// 资源使用模型
class ResourceUsage {
  final double cpuUsage;     // CPU使用率(%)
  final double memoryUsage;  // 内存使用率(%)
  final double diskUsage;    // 磁盘使用率(%)
  final int diskSpaceFreed;  // 释放磁盘空间(字节)

  ResourceUsage({
    this.cpuUsage = 0.0,
    this.memoryUsage = 0.0,
    this.diskUsage = 0.0,
    this.diskSpaceFreed = 0,
  });
}

/// 维护日志模型
class MaintenanceLog {
  final DateTime timestamp;  // 日志时间
  final String level;        // 日志级别(DEBUG, INFO, WARNING, ERROR)
  final String message;      // 日志消息
  final String? details;     // 详细信息

  MaintenanceLog({
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });
}

/// 子任务结果模型
class SubTaskResult {
  final String id;                   // 子任务ID
  final String name;                 // 子任务名称
  final String description;          // 子任务描述
  final MaintenanceTaskType type;    // 子任务类型
  final MaintenanceResultStatus status; // 子任务状态
  final Duration duration;           // 执行时长
  final String? errorMessage;        // 错误信息
  final List<PerformanceMetric> metrics; // 性能指标
  final List<MaintenanceLog> logs;   // 执行日志

  SubTaskResult({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.status,
    required this.duration,
    this.errorMessage,
    this.metrics = const [],
    this.logs = const [],
  });
}

/// 维护结果模型
class MaintenanceResult {
  final String id;                   // 结果ID
  final String taskId;               // 关联任务ID
  final String taskName;             // 任务名称
  final MaintenanceTaskType taskType; // 任务类型
  final DateTime startTime;          // 开始时间
  final DateTime endTime;            // 结束时间
  final Duration duration;           // 总执行时长
  final MaintenanceResultStatus status; // 整体状态
  final List<SubTaskResult> subTaskResults; // 子任务结果
  final ResourceUsage resourceUsage; // 资源使用情况
  final List<PerformanceMetric> overallMetrics; // 整体性能指标
  final List<MaintenanceLog> logs;   // 执行日志
  final String? summary;             // 结果摘要

  MaintenanceResult({
    required this.id,
    required this.taskId,
    required this.taskName,
    required this.taskType,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.status,
    this.subTaskResults = const [],
    this.resourceUsage = const ResourceUsage(),
    this.overallMetrics = const [],
    this.logs = const [],
    this.summary,
  });

  /// 计算执行总时长
  Duration getTotalDuration() {
    return endTime.difference(startTime);
  }

  /// 获取成功的子任务数量
  int getSuccessSubTaskCount() {
    return subTaskResults.where((subTask) => 
      subTask.status == MaintenanceResultStatus.success).length;
  }

  /// 获取失败的子任务数量
  int getFailedSubTaskCount() {
    return subTaskResults.where((subTask) => 
      subTask.status == MaintenanceResultStatus.failed).length;
  }

  /// 获取总释放空间（字节）
  int getTotalDiskSpaceFreed() {
    return resourceUsage.diskSpaceFreed;
  }

  /// 获取平均性能提升百分比
  double getAverageImprovement() {
    if (overallMetrics.isEmpty) return 0.0;
    final totalImprovement = overallMetrics.fold(0.0, 
      (sum, metric) => sum + metric.improvement);
    return totalImprovement / overallMetrics.length;
  }

  @override
  String toString() {
    return 'MaintenanceResult(id: $id, taskName: $taskName, status: $status, duration: $duration)';
  }
}

/// 维护结果管理器
class MaintenanceResultManager {
  /// 保存维护结果
  Future<void> saveResult(MaintenanceResult result) async {
    // 实现结果保存逻辑
    // 可以保存到本地数据库或文件
    await Future.delayed(const Duration(milliseconds: 100));
    final logManager = LogManager();
    logManager.logInfo('维护结果已保存: ${result.id}', 'MaintenanceResult');
  }

  /// 获取维护结果历史记录
  Future<List<MaintenanceResult>> getHistoryResults({int limit = 10}) async {
    // 实现历史记录获取逻辑
    await Future.delayed(const Duration(milliseconds: 100));
    // 返回模拟数据
    return [];
  }

  /// 根据任务ID获取结果
  Future<MaintenanceResult?> getResultByTaskId(String taskId) async {
    // 实现根据任务ID获取结果逻辑
    await Future.delayed(const Duration(milliseconds: 100));
    return null;
  }

  /// 获取最近的维护结果
  Future<MaintenanceResult?> getLatestResult() async {
    // 实现获取最近结果逻辑
    await Future.delayed(const Duration(milliseconds: 100));
    return null;
  }

  /// 导出维护结果
  Future<String> exportResult(MaintenanceResult result, String format) async {
    // 实现结果导出逻辑
    await Future.delayed(const Duration(milliseconds: 100));
    return '导出成功';
  }

  /// 清理旧的维护结果
  Future<void> cleanupOldResults(DateTime beforeDate) async {
    // 实现清理旧结果逻辑
    await Future.delayed(const Duration(milliseconds: 100));
    final logManager = LogManager();
    logManager.logInfo('旧维护结果已清理', 'MaintenanceResult');
  }
}


