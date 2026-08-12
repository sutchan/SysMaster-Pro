// lib/modules/maintenance_report_generator.dart v1.6.3
// 维护报告生成与建议/文本映射的纯函数模块（从 maintenance_result.dart 抽离）。
import 'dart:convert';
import 'dart:io';
import '../models/maintenance_result.dart' as result_model;
import '../models/maintenance_task.dart' as task_model;

// 维护结果状态中文文本
String getStatusText(result_model.MaintenanceStatus status) {
  switch (status) {
    case result_model.MaintenanceStatus.success:
      return '全部成功';
    case result_model.MaintenanceStatus.failed:
      return '全部失败';
    case result_model.MaintenanceStatus.partialSuccess:
      return '部分成功';
  }
}

// 任务状态中文文本
String getTaskStatusText(result_model.TaskStatus status) {
  switch (status) {
    case result_model.TaskStatus.success:
      return '成功';
    case result_model.TaskStatus.failed:
      return '失败';
    case result_model.TaskStatus.skipped:
      return '跳过';
    case result_model.TaskStatus.warning:
      return '警告';
  }
}

// 执行状态 -> 任务状态映射
result_model.TaskStatus mapExecutionStatus(
    task_model.ExecutionStatus executionStatus) {
  switch (executionStatus) {
    case task_model.ExecutionStatus.succeeded:
      return result_model.TaskStatus.success;
    case task_model.ExecutionStatus.failed:
      return result_model.TaskStatus.failed;
    case task_model.ExecutionStatus.canceled:
    case task_model.ExecutionStatus.timedOut:
      return result_model.TaskStatus.failed;
    case task_model.ExecutionStatus.running:
      return result_model.TaskStatus
          .success; // 运行中的任务不会被保存到结果中
  }
}

// 根据任务结果确定维护结果整体状态
result_model.MaintenanceStatus determineMaintenanceStatus(
    List<result_model.TaskResult> taskResults) {
  if (taskResults.isEmpty) {
    return result_model.MaintenanceStatus.success;
  }
  final failedTasks = taskResults
      .where((task) => task.status == result_model.TaskStatus.failed)
      .toList();
  if (failedTasks.isEmpty) {
    return result_model.MaintenanceStatus.success;
  } else if (failedTasks.length == taskResults.length) {
    return result_model.MaintenanceStatus.failed;
  } else {
    return result_model.MaintenanceStatus.partialSuccess;
  }
}

// 生成优化建议（纯函数）
List<String> generateOptimizationSuggestions(
    result_model.MaintenanceResult result, bool showOptimizationSuggestions) {
  final suggestions = <String>[];
  if (!showOptimizationSuggestions) {
    return suggestions;
  }

  final failedTasks =
      result.taskResults.where((t) => t.status == result_model.TaskStatus.failed).toList();
  final successfulTasks =
      result.taskResults.where((t) => t.status == result_model.TaskStatus.success).toList();

  if (failedTasks.isNotEmpty) {
    suggestions.add('建议检查失败的任务：${failedTasks.map((t) => t.taskName).join(',')}');
  }

  if (result.status == result_model.MaintenanceStatus.failed) {
    suggestions.add('系统维护任务全部失败，建议检查系统权限和资源状态');
    suggestions.add('尝试重新执行维护任务前，请确保系统资源充足');
  }

  if (result.performanceMetrics.isNotEmpty) {
    if (result.performanceMetrics.containsKey('cpu_usage_avg') &&
        result.performanceMetrics['cpu_usage_avg'] > 80) {
      suggestions.add('CPU使用率较高，建议优化后台进程或减少同时运行的任务数量');
    }
    if (result.performanceMetrics.containsKey('memory_usage_avg') &&
        result.performanceMetrics['memory_usage_avg'] > 85) {
      suggestions.add('内存使用率偏高，建议运行内存清理或重启占用内存较大的程序');
    }
    if (result.performanceMetrics.containsKey('disk_usage_percent') &&
        result.performanceMetrics['disk_usage_percent'] > 90) {
      suggestions.add('磁盘空间不足，建议清理临时文件或卸载不常用的程序');
    }
  }

  if (successfulTasks.isNotEmpty) {
    final totalDuration = successfulTasks.fold<int>(
        0, (sum, t) => sum + t.duration.inMilliseconds);
    if (totalDuration > 60000) {
      suggestions.add('维护任务执行时间较长，建议优化后续执行顺序或减少任务频率');
    }
  }

  if (suggestions.isEmpty) {
    suggestions.add('定期执行系统清理任务可以提高系统性能');
    suggestions.add('优化启动项可以加速系统启动速度');
    suggestions.add('定期检查系统更新可以提高系统安全性');
  }

  return suggestions;
}

// 生成 PDF 报告内容
Future<File> generatePdfReport(
    result_model.MaintenanceResult result, String path,
    {required Future<void> Function(String, String) logInfo}) async {
  await logInfo('Generating PDF report: $path', 'MaintenanceResultManager');
  final buffer = StringBuffer();
  buffer.writeln(
      '========================================================================');
  buffer.writeln('                    SysMaster-Pro 系统维护报告');
  buffer.writeln(
      '========================================================================');
  buffer.writeln('');
  buffer.writeln('报告信息');
  buffer.writeln(
      '========================================================================');
  buffer.writeln('  报告编号: ${result.id}');
  buffer.writeln('  生成时间: ${result.timestamp.toIso8601String()}');
  buffer.writeln('  执行状态: ${getStatusText(result.status)}');
  buffer.writeln('');
  buffer.writeln('任务执行详情');
  buffer.writeln(
      '========================================================================');
  for (final task in result.taskResults) {
    buffer.writeln('  - ${task.taskName}');
    buffer.writeln('    状态: ${getTaskStatusText(task.status)}');
    buffer.writeln('    耗时: ${task.duration.inMilliseconds}ms');
    if (task.errorMessage.isNotEmpty) {
      buffer.writeln('    错误: ${task.errorMessage}');
    }
    buffer.writeln('');
  }
  buffer.writeln('性能指标');
  buffer.writeln(
      '========================================================================');
  for (final entry in result.performanceMetrics.entries) {
    buffer.writeln('  ${entry.key}: ${entry.value}');
  }
  buffer.writeln('');
  buffer.writeln(
      '========================================================================');
  buffer.writeln(
      '                    报告生成时间: ${DateTime.now().toIso8601String()}');
  buffer.writeln('                    SysMaster-Pro 系统维护工具');
  buffer.writeln(
      '========================================================================');

  final file = File(path);
  await file.writeAsString(buffer.toString());
  await logInfo('PDF report generated successfully: $path', 'MaintenanceResultManager');
  return file;
}

// 生成 CSV 报告内容
Future<File> generateCsvReport(
    result_model.MaintenanceResult result, String path) async {
  final buffer = StringBuffer();
  buffer.writeln('Report ID,Generated At,Status');
  buffer.writeln(
      '${result.id},${result.timestamp.toIso8601String()},${result.status.toString().split('.').last}');
  buffer.writeln();
  buffer.writeln('Task Name,Status,Duration (ms)');
  for (final task in result.taskResults) {
    buffer.writeln(
        '${task.taskName},${task.status.toString().split('.').last},${task.duration.inMilliseconds}');
  }
  buffer.writeln();
  buffer.writeln('Metric,Value');
  for (final entry in result.performanceMetrics.entries) {
    buffer.writeln('${entry.key},${entry.value}');
  }
  final file = File(path);
  await file.writeAsString(buffer.toString());
  return file;
}

// 生成 JSON 报告内容
Future<File> generateJsonReport(
    result_model.MaintenanceResult result, String path,
    {required List<String> Function() getSuggestions}) async {
  final reportData = <String, dynamic>{
    'reportId': result.id,
    'generatedAt': result.timestamp.toIso8601String(),
    'status': result.status.toString().split('.').last,
    'executionSummary': {
      'totalTasks': result.taskResults.length,
      'successfulTasks': result.taskResults
          .where((t) => t.status == result_model.TaskStatus.success)
          .length,
      'failedTasks': result.taskResults
          .where((t) => t.status == result_model.TaskStatus.failed)
          .length,
      'totalDurationMs': result.taskResults
          .fold(0, (sum, t) => sum + t.duration.inMilliseconds),
    },
    'taskResults': result.taskResults
        .map((task) => {
              'taskId': task.taskId,
              'taskName': task.taskName,
              'status': task.status.toString().split('.').last,
              'durationMs': task.duration.inMilliseconds,
              'durationSeconds': task.duration.inSeconds,
              'resultData': task.resultData,
              'errorMessage': task.errorMessage,
            })
        .toList(),
    'performanceMetrics': result.performanceMetrics,
    'optimizationSuggestions': getSuggestions(),
    'generatedBy': 'SysMaster-Pro',
  };
  final file = File(path);
  final encoder = JsonEncoder.withIndent('  ');
  await file.writeAsString(encoder.convert(reportData));
  return file;
}
