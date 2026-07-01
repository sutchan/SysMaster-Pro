// lib/modules/maintenance_result.dart v1.4.2
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/maintenance_result.dart' as result_model;
import '../models/maintenance_task.dart' as task_model;
import '../modules/log_manager.dart';
import '../utils/custom_error.dart';

// 维护结果模块主要处理系统维护任务的执行结果和报告生成
// 实现了单例模式提供结果管理、报告生成和导出功能
class MaintenanceResultManager {
  static final MaintenanceResultManager _instance =
      MaintenanceResultManager._internal();
  final LogManager _logManager = LogManager();
  // 维护结果列表
  final List<result_model.MaintenanceResult> _results = [];
  // 配置选项
  int _resultRetentionDays = 30;
  bool _autoExportReports = false;
  result_model.ReportFormat _defaultReportFormat =
      result_model.ReportFormat.pdf;
  bool _showOptimizationSuggestions = true;
  int _resultRefreshInterval = 5;
  // 工厂构造函数返回单例实例
  factory MaintenanceResultManager() {
    return _instance;
  }
  // 私有构造函数
  MaintenanceResultManager._internal();
  // 初始化维护结果管理
  Future<void> initialize({
    int resultRetentionDays = 30,
    bool autoExportReports = false,
    result_model.ReportFormat defaultReportFormat =
        result_model.ReportFormat.pdf,
    bool showOptimizationSuggestions = true,
    int resultRefreshInterval = 5,
  }) async {
    await _logManager.logInfo('Initializing maintenance result manager...',
        'MaintenanceResultManager');
    // 配置选项
    _resultRetentionDays = resultRetentionDays;
    _autoExportReports = autoExportReports;
    _defaultReportFormat = defaultReportFormat;
    _showOptimizationSuggestions = showOptimizationSuggestions;
    _resultRefreshInterval = resultRefreshInterval;
    // 加载保存的维护结果
    try {
      final reportsDir = Directory('${Directory.current.path}/reports');
      if (reportsDir.existsSync()) {
        final jsonFiles = reportsDir
            .listSync(followLinks: false)
            .whereType<File>()
            .where((file) => file.path.endsWith('.json'));
        for (final file in jsonFiles) {
          final content = await file.readAsString();
          final jsonMap = json.decode(content) as Map<String, dynamic>;
          final result = result_model.MaintenanceResult(
            id: jsonMap['id'] as String,
            timestamp: DateTime.parse(jsonMap['timestamp'] as String),
            status: result_model.MaintenanceStatus.values.firstWhere(
              (e) => e.toString().split('.').last == jsonMap['status'],
              orElse: () => result_model.MaintenanceStatus.success,
            ),
            taskResults: (jsonMap['taskResults'] as List<dynamic>)
                .map((e) => result_model.TaskResult(
                      taskId: e['taskId'] as String,
                      taskName: e['taskName'] as String,
                      status: result_model.TaskStatus.values.firstWhere(
                        (s) => s.toString().split('.').last == e['status'],
                        orElse: () => result_model.TaskStatus.success,
                      ),
                      duration: Duration(milliseconds: e['duration'] as int),
                      resultData: e['resultData'] as Map<String, dynamic>,
                      errorMessage: e['errorMessage'] as String,
                    ))
                .toList(),
            performanceMetrics:
                Map<String, dynamic>.from(jsonMap['performanceMetrics'] ?? {}),
          );
          _results.add(result);
        }
      }
      await _logManager.logInfo(
          'Loaded ${_results.length} saved maintenance results',
          'MaintenanceResultManager');
    } catch (e) {
      await _logManager.logInfo('Failed to load saved maintenance results: $e',
          'MaintenanceResultManager');
    }
    // 处理过期结果
    await _cleanupExpiredResults();
    await _logManager.logInfo(
        'Maintenance result manager initialized successfully',
        'MaintenanceResultManager');
  }

  // 获取最近的维护结果
  Future<result_model.MaintenanceResult> getLatestResult() async {
    try {
      await _logManager.logInfo('获取最近的维护结果', 'MaintenanceResultManager');
      if (_results.isEmpty) {
        // 返回空结果
        return result_model.MaintenanceResult(
          id: 'empty',
          timestamp: DateTime.now(),
          status: result_model.MaintenanceStatus.success,
          taskResults: [],
          performanceMetrics: {},
        );
      }
      // 按时间排序，返回第一个结果
      _results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return _results.first;
    } catch (e, stackTrace) {
      await _logManager.logError('获取最近的维护结果失败: $e', 'MaintenanceResultManager', stackTrace);
      throw CustomError(
        type: ErrorType.systemApi,
        message: '获取最近的维护结果失败',
        details: '无法获取最近的维护结果',
        originalError: e,
        location: 'MaintenanceResultManager.getLatestResult',
        solution: '请检查系统状态并重试',
      );
    }
  }

  // 获取历史维护结果列表
  Future<List<result_model.MaintenanceResult>> getHistoryResults(
      {int limit = 10, int offset = 0}) async {
    try {
      await _logManager.logInfo('获取历史维护结果, limit: $limit, offset: $offset',
          'MaintenanceResultManager');
      // 按时间排序
      _results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      // 应用分页
      final startIndex = offset;
      final endIndex = offset + limit;
      final slicedResults = startIndex < _results.length
          ? _results.sublist(startIndex,
              endIndex < _results.length ? endIndex : _results.length)
          : <result_model.MaintenanceResult>[];
      return slicedResults;
    } catch (e, stackTrace) {
      await _logManager.logError('获取历史维护结果失败: $e', 'MaintenanceResultManager', stackTrace);
      throw CustomError(
        type: ErrorType.systemApi,
        message: '获取历史维护结果失败',
        details: '无法获取历史维护结果列表',
        originalError: e,
        location: 'MaintenanceResultManager.getHistoryResults',
        solution: '请检查系统状态并重试',
      );
    }
  }

  // 保存维护结果
  Future<void> saveResult(result_model.MaintenanceResult result) async {
    try {
      await _logManager.logInfo('Saving maintenance result: ${result.id}',
          'MaintenanceResultManager');
      // 添加到结果列表
      _results.add(result);
      // 处理过期结果
      await _cleanupExpiredResults();
      // 自动导出报告
      if (_autoExportReports) {
        await exportReport(result, _defaultReportFormat);
      }
      // 保存结果到持久化存储
      final resultsFile =
          File('${Directory.current.path}/reports/results.json');
      await resultsFile.create(recursive: true);
      final resultsJson = _results
          .map((r) => {
                'id': r.id,
                'timestamp': r.timestamp.toIso8601String(),
                'status': r.status.toString().split('.').last,
                'taskResults': r.taskResults
                    .map((t) => {
                          'taskId': t.taskId,
                          'taskName': t.taskName,
                          'status': t.status.toString().split('.').last,
                          'duration': t.duration.inMilliseconds,
                          'resultData': t.resultData,
                          'errorMessage': t.errorMessage,
                        })
                    .toList(),
                'performanceMetrics': r.performanceMetrics,
              })
          .toList();
      await resultsFile.writeAsString(json.encode(resultsJson));
      await _logManager.logInfo(
          'Maintenance result saved successfully', 'MaintenanceResultManager');
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to save maintenance result: $e', 'MaintenanceResultManager', stackTrace);
      throw CustomError(
        type: ErrorType.systemApi,
        message: '保存维护结果失败',
        details: '无法保存维护结果',
        originalError: e,
        location: 'MaintenanceResultManager.saveResult',
        solution: '请检查系统状态并重试',
      );
    }
  }

  // 导出维护报告
  Future<File> exportReport(
    result_model.MaintenanceResult result,
    result_model.ReportFormat format,
  ) async {
    try {
      await _logManager.logInfo(
          'Exporting maintenance report: ${result.id}, format: $format',
          'MaintenanceResultManager');
      // 生成报告文件路径
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final formatStr = format.toString().split('.').last;
      final reportPath =
          '${Directory.current.path}/reports/report_${result.id}_$timestamp.$formatStr';
      // 创建报告目录
      await Directory('${Directory.current.path}/reports')
          .create(recursive: true);
      // 根据不同格式生成报告
      File reportFile;
      switch (format) {
        case result_model.ReportFormat.pdf:
          reportFile = await _generatePdfReport(result, reportPath);
          break;
        case result_model.ReportFormat.csv:
          reportFile = await _generateCsvReport(result, reportPath);
          break;
        case result_model.ReportFormat.json:
          reportFile = await _generateJsonReport(result, reportPath);
          break;
      }
      await _logManager.logInfo(
          'Maintenance report exported successfully: $reportPath',
          'MaintenanceResultManager');
      return reportFile;
    } catch (e, stackTrace) {
      await _logManager.logError('Failed to export maintenance report: $e',
          'MaintenanceResultManager', stackTrace);
      throw CustomError(
        type: ErrorType.systemApi,
        message: '导出维护报告失败',
        details: '无法导出维护报告',
        originalError: e,
        location: 'MaintenanceResultManager.exportReport',
        solution: '请检查系统状态和文件权限并重试',
      );
    }
  }

  // 删除维护结果
  Future<void> deleteResult(String resultId) async {
    try {
      await _logManager.logInfo(
          'Deleting maintenance result: $resultId', 'MaintenanceResultManager');
      // 从列表中删除结果
      _results.removeWhere((result) => result.id == resultId);
      // 从持久化存储中删除结果
      final resultsFile =
          File('${Directory.current.path}/reports/results.json');
      if (resultsFile.existsSync()) {
        try {
          final content = await resultsFile.readAsString();
          final List<dynamic> resultsJson = json.decode(content);
          final updatedResults =
              resultsJson.where((r) => r['id'] != resultId).toList();
          await resultsFile.writeAsString(json.encode(updatedResults));
        } catch (e, stackTrace) {
          await _logManager.logError(
              'Failed to update results file: $e', 'MaintenanceResultManager', stackTrace);
        }
      }
      final reportsDir = Directory('${Directory.current.path}/reports');
      if (reportsDir.existsSync()) {
        final reportFiles = reportsDir.listSync(followLinks: false);
        for (final file in reportFiles) {
          if (file is File && file.path.contains(resultId)) {
            await file.delete();
            await _logManager.logInfo('Deleted report file: ${file.path}',
                'MaintenanceResultManager');
          }
        }
      }
      await _logManager.logInfo('Maintenance result deleted successfully',
          'MaintenanceResultManager');
    } catch (e, stackTrace) {
      await _logManager.logError('Failed to delete maintenance result: $e',
          'MaintenanceResultManager', stackTrace);
      throw CustomError(
        type: ErrorType.systemApi,
        message: '删除维护结果失败',
        details: '无法删除ID为$resultId 的维护结果',
        originalError: e,
        location: 'MaintenanceResultManager.deleteResult',
        solution: '请检查结果ID是否正确',
      );
    }
  }

  // 清理过期结果
  Future<void> _cleanupExpiredResults() async {
    try {
      await _logManager.logInfo('清理过期维护结果', 'MaintenanceResultManager');
      final cutoffDate =
          DateTime.now().subtract(Duration(days: _resultRetentionDays));
      final expiredResults = _results
          .where((result) => result.timestamp.isBefore(cutoffDate))
          .toList();
      for (final result in expiredResults) {
        await deleteResult(result.id);
      }
      await _logManager.logInfo(
          '清理了 ${expiredResults.length} 个过期维护结果', 'MaintenanceResultManager');
    } catch (e, stackTrace) {
      await _logManager.logError('清理过期维护结果失败: $e', 'MaintenanceResultManager', stackTrace);
    }
  }

  // 生成PDF报告
  Future<File> _generatePdfReport(
      result_model.MaintenanceResult result, String path) async {
    await _logManager.logInfo(
        'Generating PDF report: $path', 'MaintenanceResultManager');
    final buffer = StringBuffer();
    buffer
        .writeln('========================================================================');
    buffer.writeln('                    SysMaster-Pro 系统维护报告');
    buffer
        .writeln('========================================================================');
    buffer.writeln('');
    buffer.writeln('报告信息');
    buffer
        .writeln('========================================================================');
    buffer.writeln('  报告编号: ${result.id}');
    buffer.writeln('  生成时间: ${result.timestamp.toIso8601String()}');
    buffer.writeln('  执行状态: ${_getStatusText(result.status)}');
    buffer.writeln('');
    buffer.writeln('任务执行详情');
    buffer
        .writeln('========================================================================');
    for (final task in result.taskResults) {
      buffer.writeln('  - ${task.taskName}');
      buffer.writeln('    状态: ${_getTaskStatusText(task.status)}');
      buffer.writeln('    耗时: ${task.duration.inMilliseconds}ms');
      if (task.errorMessage.isNotEmpty) {
        buffer.writeln('    错误: ${task.errorMessage}');
      }
      buffer.writeln('');
    }
    buffer.writeln('性能指标');
    buffer
        .writeln('========================================================================');
    for (final entry in result.performanceMetrics.entries) {
      buffer.writeln('  ${entry.key}: ${entry.value}');
    }
    buffer.writeln('');
    buffer
        .writeln('========================================================================');
    buffer.writeln(
        '                    报告生成时间: ${DateTime.now().toIso8601String()}');
    buffer.writeln('                    SysMaster-Pro 系统维护工具');
    buffer
        .writeln('========================================================================');

    final file = File(path);
    await file.writeAsString(buffer.toString());
    await _logManager.logInfo(
        'PDF report generated successfully: $path', 'MaintenanceResultManager');
    return file;
  }

  String _getStatusText(result_model.MaintenanceStatus status) {
    switch (status) {
      case result_model.MaintenanceStatus.success:
        return '全部成功';
      case result_model.MaintenanceStatus.failed:
        return '全部失败';
      case result_model.MaintenanceStatus.partialSuccess:
        return '部分成功';
    }
  }

  String _getTaskStatusText(result_model.TaskStatus status) {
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

  // 生成CSV报告
  Future<File> _generateCsvReport(
      result_model.MaintenanceResult result, String path) async {
    // 生成CSV报告
    final buffer = StringBuffer();
    // 写入CSV头部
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
    // 写入文件
    final file = File(path);
    await file.writeAsString(buffer.toString());
    return file;
  }

  // 生成JSON报告
  Future<File> _generateJsonReport(
      result_model.MaintenanceResult result, String path) async {
    await _logManager.logInfo(
        'Generating JSON report: $path', 'MaintenanceResultManager');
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
      'optimizationSuggestions': getOptimizationSuggestions(result),
      'generatedBy': 'SysMaster-Pro',
    };
    final file = File(path);
    final encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(reportData));
    return file;
  }

  // 根据任务执行结果创建维护结果
  Future<result_model.MaintenanceResult> createResultFromExecution(
      String taskId,
      task_model.TaskExecutionResult executionResult,
      Map<String, dynamic> performanceMetrics) async {
    try {
      await _logManager.logInfo(
          'Creating maintenance result from execution: $taskId',
          'MaintenanceResultManager');
      // 生成结果ID
      final resultId = 'result_${DateTime.now().millisecondsSinceEpoch}';
      // 创建任务结果
      final taskResult = result_model.TaskResult(
        taskId: taskId,
        taskName: '', // 需要从任务对象中获取
        status: _mapExecutionStatus(executionResult.status),
        duration: executionResult.duration,
        resultData: executionResult.resultData,
        errorMessage: executionResult.errorMessage ?? '',
      );
      // 创建维护结果
      final result = result_model.MaintenanceResult(
        id: resultId,
        timestamp: DateTime.now(),
        status: _determineMaintenanceStatus([taskResult]),
        taskResults: [taskResult],
        performanceMetrics: performanceMetrics,
      );
      // 保存结果
      await saveResult(result);
      return result;
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to create maintenance result from execution: $e',
          'MaintenanceResultManager', stackTrace);
      throw CustomError(
        type: ErrorType.systemApi,
        message: '创建维护结果失败',
        details: '无法根据任务执行结果创建维护结果',
        originalError: e,
        location: 'MaintenanceResultManager.createResultFromExecution',
        solution: '请检查系统状态并重试',
      );
    }
  }

  // 将执行状态映射为任务状态
  result_model.TaskStatus _mapExecutionStatus(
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
        return result_model.TaskStatus.success; // 运行中的任务不会被保存到结果中
    }
  }

  // 确定维护结果状态
  result_model.MaintenanceStatus _determineMaintenanceStatus(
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

  // 获取优化建议
  List<String> getOptimizationSuggestions(
      result_model.MaintenanceResult result) {
    final suggestions = <String>[];
    if (!_showOptimizationSuggestions) {
      return suggestions;
    }

    final failedTasks = result.taskResults
        .where((t) => t.status == result_model.TaskStatus.failed)
        .toList();
    final successfulTasks = result.taskResults
        .where((t) => t.status == result_model.TaskStatus.success)
        .toList();

    if (failedTasks.isNotEmpty) {
      suggestions
          .add('建议检查失败的任务：${failedTasks.map((t) => t.taskName).join(',')}');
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

  // 获取配置选项
  Map<String, dynamic> getConfig() {
    return {
      'resultRetentionDays': _resultRetentionDays,
      'autoExportReports': _autoExportReports,
      'defaultReportFormat': _defaultReportFormat,
      'showOptimizationSuggestions': _showOptimizationSuggestions,
      'resultRefreshInterval': _resultRefreshInterval,
    };
  }

  // 更新配置选项
  Future<void> updateConfig({
    int? resultRetentionDays,
    bool? autoExportReports,
    result_model.ReportFormat? defaultReportFormat,
    bool? showOptimizationSuggestions,
    int? resultRefreshInterval,
  }) async {
    await _logManager.logInfo('Updating maintenance result manager config',
        'MaintenanceResultManager');
    if (resultRetentionDays != null) {
      _resultRetentionDays = resultRetentionDays;
    }
    if (autoExportReports != null) {
      _autoExportReports = autoExportReports;
    }
    if (defaultReportFormat != null) {
      _defaultReportFormat = defaultReportFormat;
    }
    if (showOptimizationSuggestions != null) {
      _showOptimizationSuggestions = showOptimizationSuggestions;
    }
    if (resultRefreshInterval != null) {
      _resultRefreshInterval = resultRefreshInterval;
    }
    // 保存配置到持久化存储
    final configFile = File('${Directory.current.path}/reports/config.json');
    await configFile.create(recursive: true);
    final configJson = {
      'resultRetentionDays': _resultRetentionDays,
      'autoExportReports': _autoExportReports,
      'defaultReportFormat': _defaultReportFormat.toString().split('.').last,
      'showOptimizationSuggestions': _showOptimizationSuggestions,
      'resultRefreshInterval': _resultRefreshInterval,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    await configFile.writeAsString(json.encode(configJson));
    await _logManager.logInfo(
        'Maintenance result manager config updated successfully',
        'MaintenanceResultManager');
  }

  // 关闭维护结果模块
  Future<void> close() async {
    await _logManager.logInfo(
        'Closing maintenance result manager...', 'MaintenanceResultManager');
    // 保存结果和配置
    try {
      // 保存结果列表到JSON文件
      final resultsFile =
          File('${Directory.current.path}/reports/results.json');
      await resultsFile.create(recursive: true);
      final resultsJson = _results
          .map((r) => {
                'id': r.id,
                'timestamp': r.timestamp.toIso8601String(),
                'status': r.status.toString().split('.').last,
                'taskResults': r.taskResults
                    .map((t) => {
                          'taskId': t.taskId,
                          'taskName': t.taskName,
                          'status': t.status.toString().split('.').last,
                          'duration': t.duration.inMilliseconds,
                          'resultData': t.resultData,
                          'errorMessage': t.errorMessage,
                        })
                    .toList(),
                'performanceMetrics': r.performanceMetrics,
              })
          .toList();
      await resultsFile.writeAsString(json.encode(resultsJson));

      // 保存配置到JSON文件
      final configFile = File('${Directory.current.path}/reports/config.json');
      await configFile.create(recursive: true);
      final configJson = {
        'resultRetentionDays': _resultRetentionDays,
        'autoExportReports': _autoExportReports,
        'defaultReportFormat': _defaultReportFormat.toString().split('.').last,
        'showOptimizationSuggestions': _showOptimizationSuggestions,
        'resultRefreshInterval': _resultRefreshInterval,
      };
      await configFile.writeAsString(json.encode(configJson));

      await _logManager.logInfo('Saved ${_results.length} results and config',
          'MaintenanceResultManager');
    } catch (e) {
      await _logManager.logInfo(
          'Failed to save results and config: $e', 'MaintenanceResultManager');
    }
    await _logManager.logInfo('Maintenance result manager closed successfully',
        'MaintenanceResultManager');
  }
}
