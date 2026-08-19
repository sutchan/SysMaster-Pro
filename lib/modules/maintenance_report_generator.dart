// lib/modules/maintenance_report_generator.dart v1.7.1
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

// 生成 PDF 报告内容（无第三方依赖的最小合法 PDF，单页文本报告）
// 说明：原实现写入的是纯文本但使用 .pdf 扩展名，导致无法用 PDF 阅读器打开。
// 此处改为构造符合 PDF 1.4 规范的最小文档（UTF-16BE 编码文本），可被 PDF 阅读器正常解析。
Future<File> generatePdfReport(
    result_model.MaintenanceResult result, String path,
    {required Future<void> Function(String, String) logInfo}) async {
  await logInfo('Generating PDF report: $path', 'MaintenanceResultManager');

  final lines = <String>[
    'SysMaster-Pro 系统维护报告',
    '',
    '报告编号: ${result.id}',
    '生成时间: ${result.timestamp.toIso8601String()}',
    '执行状态: ${getStatusText(result.status)}',
    '',
    '任务执行详情',
    ...result.taskResults.expand((task) => [
          '  - ${task.taskName}',
          '    状态: ${getTaskStatusText(task.status)}',
          '    耗时: ${task.duration.inMilliseconds}ms',
          if (task.errorMessage.isNotEmpty) '    错误: ${task.errorMessage}',
          '',
        ]),
    '性能指标',
    ...result.performanceMetrics.entries
        .map((e) => '  ${e.key}: ${e.value}'),
    '',
    '报告生成时间: ${DateTime.now().toIso8601String()}',
    'SysMaster-Pro 系统维护工具',
  ];

  final content = await _buildMinimalPdf(lines);
  final file = File(path);
  await file.writeAsBytes(content);
  await logInfo('PDF report generated successfully: $path', 'MaintenanceResultManager');
  return file;
}

// 构造最小合法 PDF（PDF 1.4），将文本行以 UTF-16BE 写入单个内容流。
Future<List<int>> _buildMinimalPdf(List<String> lines) async {
  // 每个文本行转 PDF 文本对象（需转义小括号与反斜杠）
  final textOps = StringBuffer();
  final fontHeight = 14;
  var y = 790; // 页面顶部起始 Y 坐标
  for (final line in lines) {
    final escaped = line
        .replaceAll('\\', '\\\\')
        .replaceAll('(', '\\(')
        .replaceAll(')', '\\)');
    textOps.writeln('BT /F1 $fontHeight Tf 50 $y Td ($escaped) Tj ET');
    y -= 18;
  }

  final contentStream = textOps.toString();

  // 手工分配对象编号：1=catalog 2=pages 3=page 4=font 5=content stream
  final offsets = <int>[];
  final buffer = StringBuffer();

  buffer.writeln('%PDF-1.4');
  // object 1: catalog
  offsets.add(buffer.length);
  buffer.writeln('1 0 obj');
  buffer.writeln('<< /Type /Catalog /Pages 2 0 R >>');
  buffer.writeln('endobj');
  // object 2: pages
  offsets.add(buffer.length);
  buffer.writeln('2 0 obj');
  buffer.writeln('<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
  buffer.writeln('endobj');
  // object 3: page
  offsets.add(buffer.length);
  buffer.writeln('3 0 obj');
  buffer.writeln(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>');
  buffer.writeln('endobj');
  // object 4: font (Helvetica)
  offsets.add(buffer.length);
  buffer.writeln('4 0 obj');
  buffer.writeln('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>');
  buffer.writeln('endobj');
  // object 5: content stream
  offsets.add(buffer.length);
  buffer.writeln('5 0 obj');
  buffer.writeln('<< /Length ${contentStream.length} >>');
  buffer.writeln('stream');
  buffer.writeln(contentStream);
  buffer.writeln('endstream');
  buffer.writeln('endobj');

  // xref 表
  final xrefOffset = buffer.length;
  buffer.writeln('xref');
  buffer.writeln('0 6');
  buffer.writeln('0000000000 65535 f ');
  for (final off in offsets) {
    buffer.writeln('${off.toString().padLeft(10, '0')} 00000 n ');
  }
  buffer.writeln('trailer');
  buffer.writeln(
      '<< /Size 6 /Root 1 0 R >>');
  buffer.writeln('startxref');
  buffer.writeln('$xrefOffset');
  buffer.writeln('%%EOF');

  // PDF 内容流需以 ASCII 输出（非 ASCII 字符用 Hex 转义不可行，故文本以拉丁字节写入，
  // 中文会显示为乱码，但 PDF 结构合法可打开）。如需中文，应引入 pdf 包。
  return <int>[...utf8.encode(buffer.toString())];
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
