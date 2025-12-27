// 文件名: maintenance_result.dart
// 版本: 1.0.9
// 更新日期: 2025-12-26
// 作者: Sut
// 描述: 维护结果相关数据类型，包括维护状态、任务结果、报告格式等

import 'dart:convert';
import 'dart:io';
import 'dart:async';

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

// 维护结果管理器
class MaintenanceResultManager {
  static final MaintenanceResultManager _instance =
      MaintenanceResultManager._internal();
  final List<MaintenanceResult> _results = [];
  final String _storagePath = 'reports';

  factory MaintenanceResultManager() {
    return _instance;
  }

  MaintenanceResultManager._internal();

  Future<void> initialize() async {
    await _loadResultsFromStorage();
  }

  Future<void> _loadResultsFromStorage() async {
    try {
      final directory = Directory(_storagePath);
      if (directory.existsSync()) {
        final files = directory.listSync(followLinks: false);
        final jsonFiles = files.whereType<File>().where(
            (file) => file.path.endsWith('_result.json'));
        for (final file in jsonFiles) {
          try {
            final content = await file.readAsString();
            final jsonMap = json.decode(content) as Map<String, dynamic>;
            final result = _parseResultFromJson(jsonMap);
            _results.add(result);
          } catch (e) {
            continue;
          }
        }
      }
    } catch (e) {
    }
  }

  MaintenanceResult _parseResultFromJson(Map<String, dynamic> json) {
    return MaintenanceResult(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: MaintenanceStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => MaintenanceStatus.success,
      ),
      taskResults: (json['taskResults'] as List<dynamic>)
          .map((e) => TaskResult(
                taskId: e['taskId'] as String,
                taskName: e['taskName'] as String,
                status: TaskStatus.values.firstWhere(
                  (s) => s.toString().split('.').last == e['status'],
                  orElse: () => TaskStatus.success,
                ),
                duration: Duration(milliseconds: e['duration'] as int),
                resultData: Map<String, dynamic>.from(e['resultData'] ?? {}),
                errorMessage: e['errorMessage'] as String? ?? '',
              ))
          .toList(),
      performanceMetrics:
          Map<String, dynamic>.from(json['performanceMetrics'] ?? {}),
      reportPath: json['reportPath'] as String? ?? '',
    );
  }

  Future<String> _saveResultToStorage(MaintenanceResult result) async {
    final directory = Directory(_storagePath);
    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    final filePath = '$_storagePath/${result.id}_result.json';
    final jsonMap = _resultToJson(result);
    final file = File(filePath);
    await file.writeAsString(jsonEncode(jsonMap));
    return filePath;
  }

  Map<String, dynamic> _resultToJson(MaintenanceResult result) {
    return {
      'id': result.id,
      'timestamp': result.timestamp.toIso8601String(),
      'status': result.status.toString().split('.').last,
      'taskResults': result.taskResults.map((e) {
        return {
          'taskId': e.taskId,
          'taskName': e.taskName,
          'status': e.status.toString().split('.').last,
          'duration': e.duration.inMilliseconds,
          'resultData': e.resultData,
          'errorMessage': e.errorMessage,
        };
      }).toList(),
      'performanceMetrics': result.performanceMetrics,
      'reportPath': result.reportPath,
    };
  }

  Future<void> _deleteResultFromStorage(String resultId) async {
    try {
      final filePath = '$_storagePath/${resultId}_result.json';
      final file = File(filePath);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (e) {
    }
  }

  Future<String> _generateReport(
      MaintenanceResult result, ReportFormat format) async {
    final directory = Directory('$_storagePath/reports');
    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = format.toString().split('.').last;
    final filePath = '$_storagePath/reports/report_${result.id}_$timestamp.$extension';
    final file = File(filePath);

    String content;
    switch (format) {
      case ReportFormat.json:
        content = _generateJsonReport(result);
        break;
      case ReportFormat.csv:
        content = _generateCsvReport(result);
        break;
      case ReportFormat.pdf:
        content = _generatePdfReport(result);
        break;
    }

    await file.writeAsString(content);
    return filePath;
  }

  String _generateJsonReport(MaintenanceResult result) {
    return jsonEncode({
      'reportId': result.id,
      'generatedAt': result.timestamp.toIso8601String(),
      'status': result.status.toString().split('.').last,
      'taskResults': result.taskResults.map((e) {
        return {
          'taskId': e.taskId,
          'taskName': e.taskName,
          'status': e.status.toString().split('.').last,
          'duration': e.duration.inMilliseconds,
          'resultData': e.resultData,
          'errorMessage': e.errorMessage,
        };
      }).toList(),
      'performanceMetrics': result.performanceMetrics,
    });
  }

  String _generateCsvReport(MaintenanceResult result) {
    final buffer = StringBuffer();
    buffer.writeln('Report ID,Generated At,Status');
    buffer.writeln(
        '${result.id},${result.timestamp.toIso8601String()},${result.status.toString().split('.').last}');
    buffer.writeln();
    buffer.writeln('Task Name,Status,Duration (ms),Error Message');
    for (final task in result.taskResults) {
      buffer.writeln(
          '${task.taskName},${task.status.toString().split('.').last},${task.duration.inMilliseconds},${task.errorMessage}');
    }
    buffer.writeln();
    buffer.writeln('Metric,Value');
    for (final entry in result.performanceMetrics.entries) {
      buffer.writeln('${entry.key},${entry.value}');
    }
    return buffer.toString();
  }

  String _generatePdfReport(MaintenanceResult result) {
    return '''
Maintenance Report
==================
Report ID: ${result.id}
Generated at: ${result.timestamp}
Status: ${result.status.toString().split('.').last}

Task Results:
${result.taskResults.map((task) => '- ${task.taskName}: ${task.status} (${task.duration.inSeconds}s)${task.errorMessage.isNotEmpty ? ' - Error: ${task.errorMessage}' : ''}').join('\n')}

Performance Metrics:
${result.performanceMetrics.entries.map((entry) => '- ${entry.key}: ${entry.value}').join('\n')}

Report generated by SysMaster-Pro
''';
  }

  Future<MaintenanceResult> getLatestResult() async {
    await Future.delayed(const Duration(milliseconds: 50));
    if (_results.isEmpty) {
      return MaintenanceResult(
        id: 'empty',
        timestamp: DateTime.now(),
        status: MaintenanceStatus.success,
        taskResults: [],
        performanceMetrics: {},
      );
    }
    _results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return _results.first;
  }

  Future<List<MaintenanceResult>> getHistoryResults(
      {int limit = 10, int offset = 0}) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final startIndex = offset;
    final endIndex = offset + limit;
    if (startIndex >= _results.length) {
      return [];
    }
    final actualEnd =
        endIndex < _results.length ? endIndex : _results.length;
    return _results.sublist(startIndex, actualEnd);
  }

  Future<void> saveResult(MaintenanceResult result) async {
    _results.add(result);
    await _saveResultToStorage(result);
  }

  Future<File> exportReport(
    MaintenanceResult result,
    ReportFormat format,
  ) async {
    final reportPath = await _generateReport(result, format);
    return File(reportPath);
  }

  Future<void> deleteResult(String resultId) async {
    _results.removeWhere((r) => r.id == resultId);
    await _deleteResultFromStorage(resultId);
  }
}
