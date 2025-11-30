// :? maintenance_result.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : 

import 'maintenance_task.dart';
import 'log_manager.dart';

/// ?enum MaintenanceResultStatus {
  success,      // 
  failed,       // 
  partialSuccess, // 
  canceled,     // ?}

/// 
class PerformanceMetric {
  final String name;         // 
  final String description;  // 
  final double beforeValue;  // ?  final double afterValue;   // ?  final double improvement;  // ?  final String unit;         // 

  PerformanceMetric({
    required this.name,
    required this.description,
    required this.beforeValue,
    required this.afterValue,
    required this.improvement,
    required this.unit,
  });
}

/// 
class ResourceUsage {
  final double cpuUsage;     // CPU?%)
  final double memoryUsage;  // ?%)
  final double diskUsage;    // ?%)
  final int diskSpaceFreed;  // ()

  ResourceUsage({
    this.cpuUsage = 0.0,
    this.memoryUsage = 0.0,
    this.diskUsage = 0.0,
    this.diskSpaceFreed = 0,
  });
}

/// 
class MaintenanceLog {
  final DateTime timestamp;  // 
  final String level;        // (DEBUG, INFO, WARNING, ERROR)
  final String message;      // 
  final String? details;     // 

  MaintenanceLog({
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });
}

/// ?class SubTaskResult {
  final String id;                   // D
  final String name;                 // ?  final String description;          // ?  final MaintenanceTaskType type;    // ?  final MaintenanceResultStatus status; // ?  final Duration duration;           // 
  final String? errorMessage;        // 
  final List<PerformanceMetric> metrics; // 
  final List<MaintenanceLog> logs;   // 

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

/// 
class MaintenanceResult {
  final String id;                   // ID
  final String taskId;               // ID
  final String taskName;             // 
  final MaintenanceTaskType taskType; // 
  final DateTime startTime;          // ?  final DateTime endTime;            // 
  final Duration duration;           // ?  final MaintenanceResultStatus status; // ?  final List<SubTaskResult> subTaskResults; // ?  final ResourceUsage resourceUsage; // 
  final List<PerformanceMetric> overallMetrics; // 
  final List<MaintenanceLog> logs;   // 
  final String? summary;             // 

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

  /// ?  Duration getTotalDuration() {
    return endTime.difference(startTime);
  }

  /// 
  int getSuccessSubTaskCount() {
    return subTaskResults.where((subTask) => 
      subTask.status == MaintenanceResultStatus.success).length;
  }

  /// 
  int getFailedSubTaskCount() {
    return subTaskResults.where((subTask) => 
      subTask.status == MaintenanceResultStatus.failed).length;
  }

  /// ?  int getTotalDiskSpaceFreed() {
    return resourceUsage.diskSpaceFreed;
  }

  /// ?  double getAverageImprovement() {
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

/// ?class MaintenanceResultManager {
  /// 
  Future<void> saveResult(MaintenanceResult result) async {
    // 
    // ?    await Future.delayed(const Duration(milliseconds: 100));
    final logManager = LogManager();
    logManager.logInfo('? ${result.id}', 'MaintenanceResult');
  }

  /// 
  Future<List<MaintenanceResult>> getHistoryResults({int limit = 10}) async {
    // 
    await Future.delayed(const Duration(milliseconds: 100));
    // 
    return [];
  }

  /// ID
  Future<MaintenanceResult?> getResultByTaskId(String taskId) async {
    // ID
    await Future.delayed(const Duration(milliseconds: 100));
    return null;
  }

  /// 
  Future<MaintenanceResult?> getLatestResult() async {
    // 
    await Future.delayed(const Duration(milliseconds: 100));
    return null;
  }

  /// 
  Future<String> exportResult(MaintenanceResult result, String format) async {
    // 
    await Future.delayed(const Duration(milliseconds: 100));
    return '';
  }

  /// 
  Future<void> cleanupOldResults(DateTime beforeDate) async {
    // 
    await Future.delayed(const Duration(milliseconds: 100));
    final logManager = LogManager();
    logManager.logInfo('', 'MaintenanceResult');
  }
}



