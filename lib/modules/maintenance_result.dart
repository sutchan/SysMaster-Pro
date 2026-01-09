// 缁存姢缁撴灉妯″潡
// 鏂囦欢鐗堟湰: 1.0.14
// 鏇存柊鏃ユ湡: 2025-12-26
// 浣滆€? Sut
// 鍔熻兘: 澶勭悊绯荤粺缁存姢浠诲姟鐨勬墽琛岀粨鏋滃拰鎶ュ憡鐢熸垚
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/maintenance_result.dart' as result_model;
import '../models/maintenance_task.dart' as task_model;
import '../modules/log_manager.dart';
import '../utils/custom_error.dart';

// 缁存姢缁撴灉妯″潡璐熻矗澶勭悊绯荤粺缁存姢浠诲姟鐨勬墽琛岀粨鏋滃拰鎶ュ憡鐢熸垚
// 瀹炵幇浜嗗崟渚嬫ā寮忔彁渚涚粨鏋滅鐞嗘姤鍛婄敓鎴愬拰瀵煎嚭鍔熻兘
class MaintenanceResultManager {
  static final MaintenanceResultManager _instance =
      MaintenanceResultManager._internal();
  final LogManager _logManager = LogManager();
  // 缁存姢缁撴灉鍒楄〃
  final List<result_model.MaintenanceResult> _results = [];
  // 閰嶇疆閫夐」
  int _resultRetentionDays = 30;
  bool _autoExportReports = false;
  result_model.ReportFormat _defaultReportFormat =
      result_model.ReportFormat.pdf;
  bool _showOptimizationSuggestions = true;
  int _resultRefreshInterval = 5;
  // 宸ュ巶鏋勯€犲嚱鏁拌繑鍥炲崟渚嬪疄渚?
  factory MaintenanceResultManager() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  MaintenanceResultManager._internal();
  // 鍒濆鍖栫淮鎶ょ粨鏋滄ā鍧?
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
    // 閰嶇疆閫夐」
    _resultRetentionDays = resultRetentionDays;
    _autoExportReports = autoExportReports;
    _defaultReportFormat = defaultReportFormat;
    _showOptimizationSuggestions = showOptimizationSuggestions;
    _resultRefreshInterval = resultRefreshInterval;
    // 鍔犺浇宸蹭繚瀛樼殑缁存姢缁撴灉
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
    // 澶勭悊杩囨湡缁撴灉
    await _cleanupExpiredResults();
    await _logManager.logInfo(
        'Maintenance result manager initialized successfully',
        'MaintenanceResultManager');
  }

  // 鑾峰彇鏈€杩戠殑缁存姢缁撴灉
  Future<result_model.MaintenanceResult> getLatestResult() async {
    try {
      await _logManager.logInfo('鑾峰彇鏈€杩戠殑缁存姢缁撴灉', 'MaintenanceResultManager');
      if (_results.isEmpty) {
        // 杩斿洖绌虹粨鏋?
        return result_model.MaintenanceResult(
          id: 'empty',
          timestamp: DateTime.now(),
          status: result_model.MaintenanceStatus.success,
          taskResults: [],
          performanceMetrics: {},
        );
      }
      // 鎸夋椂闂村€掑簭鎺掑簭锛岃繑鍥炵涓€涓粨鏋?
      _results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return _results.first;
    } catch (e) {
      await _logManager.logError('鑾峰彇鏈€杩戠殑缁存姢缁撴灉澶辫触: $e', 'MaintenanceResultManager');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '鑾峰彇鏈€杩戠殑缁存姢缁撴灉澶辫触',
        details: '鏃犳硶鑾峰彇鏈€杩戠殑缁存姢缁撴灉',
        originalError: e,
        location: 'MaintenanceResultManager.getLatestResult',
        solution: '璇锋鏌ョ郴缁熺姸鎬佸苟閲嶈瘯',
      );
    }
  }

  // 鑾峰彇鍘嗗彶缁存姢缁撴灉鍒楄〃
  Future<List<result_model.MaintenanceResult>> getHistoryResults(
      {int limit = 10, int offset = 0}) async {
    try {
      await _logManager.logInfo('鑾峰彇鍘嗗彶缁存姢缁撴灉, limit: $limit, offset: $offset',
          'MaintenanceResultManager');
      // 鎸夋椂闂村€掑簭鎺掑簭
      _results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      // 搴旂敤鍒嗛〉
      final startIndex = offset;
      final endIndex = offset + limit;
      final slicedResults = startIndex < _results.length
          ? _results.sublist(startIndex,
              endIndex < _results.length ? endIndex : _results.length)
          : <result_model.MaintenanceResult>[];
      return slicedResults;
    } catch (e) {
      await _logManager.logError('鑾峰彇鍘嗗彶缁存姢缁撴灉澶辫触: $e', 'MaintenanceResultManager');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '鑾峰彇鍘嗗彶缁存姢缁撴灉澶辫触',
        details: '鏃犳硶鑾峰彇鍘嗗彶缁存姢缁撴灉鍒楄〃',
        originalError: e,
        location: 'MaintenanceResultManager.getHistoryResults',
        solution: '璇锋鏌ョ郴缁熺姸鎬佸苟閲嶈瘯',
      );
    }
  }

  // 淇濆瓨缁存姢缁撴灉
  Future<void> saveResult(result_model.MaintenanceResult result) async {
    try {
      await _logManager.logInfo('Saving maintenance result: ${result.id}',
          'MaintenanceResultManager');
      // 娣诲姞鍒扮粨鏋滃垪琛?
      _results.add(result);
      // 澶勭悊杩囨湡缁撴灉
      await _cleanupExpiredResults();
      // 鑷姩瀵煎嚭鎶ュ憡
      if (_autoExportReports) {
        await exportReport(result, _defaultReportFormat);
      }
      // 淇濆瓨缁撴灉鍒版寔涔呭寲瀛樺偍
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
    } catch (e) {
      await _logManager.logError(
          'Failed to save maintenance result: $e', 'MaintenanceResultManager');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '淇濆瓨缁存姢缁撴灉澶辫触',
        details: '鏃犳硶淇濆瓨缁存姢缁撴灉',
        originalError: e,
        location: 'MaintenanceResultManager.saveResult',
        solution: '璇锋鏌ョ郴缁熺姸鎬佸苟閲嶈瘯',
      );
    }
  }

  // 瀵煎嚭缁存姢鎶ュ憡
  Future<File> exportReport(
    result_model.MaintenanceResult result,
    result_model.ReportFormat format,
  ) async {
    try {
      await _logManager.logInfo(
          'Exporting maintenance report: ${result.id}, format: $format',
          'MaintenanceResultManager');
      // 鐢熸垚鎶ュ憡鏂囦欢璺緞
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final formatStr = format.toString().split('.').last;
      final reportPath =
          '${Directory.current.path}/reports/report_${result.id}_$timestamp.$formatStr';
      // 鍒涘缓鎶ュ憡鐩綍
      await Directory('${Directory.current.path}/reports')
          .create(recursive: true);
      // 鏍规嵁涓嶅悓鏍煎紡鐢熸垚鎶ュ憡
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
    } catch (e) {
      await _logManager.logError('Failed to export maintenance report: $e',
          'MaintenanceResultManager');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '瀵煎嚭缁存姢鎶ュ憡澶辫触',
        details: '鏃犳硶瀵煎嚭缁存姢鎶ュ憡',
        originalError: e,
        location: 'MaintenanceResultManager.exportReport',
        solution: '璇锋鏌ョ郴缁熺姸鎬佸拰鏂囦欢鏉冮檺骞堕噸璇?,
      );
    }
  }

  // 鍒犻櫎缁存姢缁撴灉
  Future<void> deleteResult(String resultId) async {
    try {
      await _logManager.logInfo(
          'Deleting maintenance result: $resultId', 'MaintenanceResultManager');
      // 浠庡垪琛ㄤ腑鍒犻櫎缁撴灉
      _results.removeWhere((result) => result.id == resultId);
      // 浠庢寔涔呭寲瀛樺偍涓垹闄ょ粨鏋?
      final resultsFile =
          File('${Directory.current.path}/reports/results.json');
      if (resultsFile.existsSync()) {
        try {
          final content = await resultsFile.readAsString();
          final List<dynamic> resultsJson = json.decode(content);
          final updatedResults =
              resultsJson.where((r) => r['id'] != resultId).toList();
          await resultsFile.writeAsString(json.encode(updatedResults));
        } catch (e) {
          await _logManager.logError(
              'Failed to update results file: $e', 'MaintenanceResultManager');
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
    } catch (e) {
      await _logManager.logError('Failed to delete maintenance result: $e',
          'MaintenanceResultManager');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '鍒犻櫎缁存姢缁撴灉澶辫触',
        details: '鏃犳硶鍒犻櫎ID涓?resultId 鐨勭淮鎶ょ粨鏋?,
        originalError: e,
        location: 'MaintenanceResultManager.deleteResult',
        solution: '璇锋鏌ョ粨鏋淚D鏄惁姝ｇ‘',
      );
    }
  }

  // 娓呯悊杩囨湡缁撴灉
  Future<void> _cleanupExpiredResults() async {
    try {
      await _logManager.logInfo('娓呯悊杩囨湡缁存姢缁撴灉', 'MaintenanceResultManager');
      final cutoffDate =
          DateTime.now().subtract(Duration(days: _resultRetentionDays));
      final expiredResults = _results
          .where((result) => result.timestamp.isBefore(cutoffDate))
          .toList();
      for (final result in expiredResults) {
        await deleteResult(result.id);
      }
      await _logManager.logInfo(
          '娓呯悊浜?${expiredResults.length} 涓繃鏈熺淮鎶ょ粨鏋?, 'MaintenanceResultManager');
    } catch (e) {
      await _logManager.logError('娓呯悊杩囨湡缁存姢缁撴灉澶辫触: $e', 'MaintenanceResultManager');
    }
  }

  // 鐢熸垚PDF鎶ュ憡
  Future<File> _generatePdfReport(
      result_model.MaintenanceResult result, String path) async {
    await _logManager.logInfo(
        'Generating PDF report: $path', 'MaintenanceResultManager');
    final buffer = StringBuffer();
    buffer
        .writeln('鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺?);
    buffer.writeln('                    SysMaster-Pro 绯荤粺缁存姢鎶ュ憡');
    buffer
        .writeln('鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺?);
    buffer.writeln('');
    buffer.writeln('鎶ュ憡淇℃伅');
    buffer
        .writeln('鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€');
    buffer.writeln('  鎶ュ憡缂栧彿: ${result.id}');
    buffer.writeln('  鐢熸垚鏃堕棿: ${result.timestamp.toIso8601String()}');
    buffer.writeln('  鎵ц鐘舵€? ${_getStatusText(result.status)}');
    buffer.writeln('');
    buffer.writeln('浠诲姟鎵ц璇︽儏');
    buffer
        .writeln('鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€');
    for (final task in result.taskResults) {
      buffer.writeln('  鈥?${task.taskName}');
      buffer.writeln('    鐘舵€? ${_getTaskStatusText(task.status)}');
      buffer.writeln('    鑰楁椂: ${task.duration.inMilliseconds}ms');
      if (task.errorMessage.isNotEmpty) {
        buffer.writeln('    閿欒: ${task.errorMessage}');
      }
      buffer.writeln('');
    }
    buffer.writeln('鎬ц兘鎸囨爣');
    buffer
        .writeln('鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€鈹€');
    for (final entry in result.performanceMetrics.entries) {
      buffer.writeln('  ${entry.key}: ${entry.value}');
    }
    buffer.writeln('');
    buffer
        .writeln('鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺?);
    buffer.writeln(
        '                    鎶ュ憡鐢熸垚鏃堕棿: ${DateTime.now().toIso8601String()}');
    buffer.writeln('                    SysMaster-Pro 绯荤粺缁存姢宸ュ叿');
    buffer
        .writeln('鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺?);

    final file = File(path);
    await file.writeAsString(buffer.toString());
    await _logManager.logInfo(
        'PDF report generated successfully: $path', 'MaintenanceResultManager');
    return file;
  }

  String _getStatusText(result_model.MaintenanceStatus status) {
    switch (status) {
      case result_model.MaintenanceStatus.success:
        return '鍏ㄩ儴鎴愬姛';
      case result_model.MaintenanceStatus.failed:
        return '鍏ㄩ儴澶辫触';
      case result_model.MaintenanceStatus.partialSuccess:
        return '閮ㄥ垎鎴愬姛';
    }
  }

  String _getTaskStatusText(result_model.TaskStatus status) {
    switch (status) {
      case result_model.TaskStatus.success:
        return '鎴愬姛';
      case result_model.TaskStatus.failed:
        return '澶辫触';
      case result_model.TaskStatus.skipped:
        return '璺宠繃';
      case result_model.TaskStatus.warning:
        return '璀﹀憡';
    }
  }

  // 鐢熸垚CSV鎶ュ憡
  Future<File> _generateCsvReport(
      result_model.MaintenanceResult result, String path) async {
    // 鐢熸垚CSV鎶ュ憡
    final buffer = StringBuffer();
    // 鍐欏叆CSV澶撮儴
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
    // 鍐欏叆鏂囦欢
    final file = File(path);
    await file.writeAsString(buffer.toString());
    return file;
  }

  // 鐢熸垚JSON鎶ュ憡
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
      'version': '1.0.16',
    };
    final file = File(path);
    final encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(reportData));
    return file;
  }

  // 鏍规嵁浠诲姟鎵ц缁撴灉鍒涘缓缁存姢缁撴灉
  Future<result_model.MaintenanceResult> createResultFromExecution(
      String taskId,
      task_model.TaskExecutionResult executionResult,
      Map<String, dynamic> performanceMetrics) async {
    try {
      await _logManager.logInfo(
          'Creating maintenance result from execution: $taskId',
          'MaintenanceResultManager');
      // 鐢熸垚缁撴灉ID
      final resultId = 'result_${DateTime.now().millisecondsSinceEpoch}';
      // 鍒涘缓浠诲姟缁撴灉
      final taskResult = result_model.TaskResult(
        taskId: taskId,
        taskName: '', // 闇€瑕佷粠浠诲姟瀵硅薄涓幏鍙?
        status: _mapExecutionStatus(executionResult.status),
        duration: executionResult.duration,
        resultData: executionResult.resultData,
        errorMessage: executionResult.errorMessage ?? '',
      );
      // 鍒涘缓缁存姢缁撴灉
      final result = result_model.MaintenanceResult(
        id: resultId,
        timestamp: DateTime.now(),
        status: _determineMaintenanceStatus([taskResult]),
        taskResults: [taskResult],
        performanceMetrics: performanceMetrics,
      );
      // 淇濆瓨缁撴灉
      await saveResult(result);
      return result;
    } catch (e) {
      await _logManager.logError(
          'Failed to create maintenance result from execution: $e',
          'MaintenanceResultManager');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '鍒涘缓缁存姢缁撴灉澶辫触',
        details: '鏃犳硶鏍规嵁浠诲姟鎵ц缁撴灉鍒涘缓缁存姢缁撴灉',
        originalError: e,
        location: 'MaintenanceResultManager.createResultFromExecution',
        solution: '璇锋鏌ョ郴缁熺姸鎬佸苟閲嶈瘯',
      );
    }
  }

  // 灏嗘墽琛岀姸鎬佹槧灏勪负浠诲姟鐘舵€?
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
        return result_model.TaskStatus.success; // 杩愯涓殑浠诲姟涓嶄細琚繚瀛樺埌缁撴灉涓?
    }
  }

  // 纭畾缁存姢缁撴灉鐘舵€?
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

  // 鑾峰彇浼樺寲寤鸿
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
          .add('寤鸿妫€鏌ュけ璐ョ殑浠诲姟锛?{failedTasks.map((t) => t.taskName).join('銆?)}');
    }

    if (result.status == result_model.MaintenanceStatus.failed) {
      suggestions.add('绯荤粺缁存姢浠诲姟鍏ㄩ儴澶辫触锛屽缓璁鏌ョ郴缁熸潈闄愬拰璧勬簮鐘舵€?);
      suggestions.add('灏濊瘯閲嶆柊鎵ц缁存姢浠诲姟鍓嶏紝璇风‘淇濈郴缁熻祫婧愬厖瓒?);
    }

    if (result.performanceMetrics.isNotEmpty) {
      if (result.performanceMetrics.containsKey('cpu_usage_avg') &&
          result.performanceMetrics['cpu_usage_avg'] > 80) {
        suggestions.add('CPU浣跨敤鐜囪緝楂橈紝寤鸿浼樺寲鍚庡彴杩涚▼鎴栧噺灏戝悓鏃惰繍琛岀殑浠诲姟鏁伴噺');
      }
      if (result.performanceMetrics.containsKey('memory_usage_avg') &&
          result.performanceMetrics['memory_usage_avg'] > 85) {
        suggestions.add('鍐呭瓨浣跨敤鐜囧亸楂橈紝寤鸿鎵ц鍐呭瓨娓呯悊鎴栭噸鍚崰鐢ㄥ唴瀛樿緝澶х殑绋嬪簭');
      }
      if (result.performanceMetrics.containsKey('disk_usage_percent') &&
          result.performanceMetrics['disk_usage_percent'] > 90) {
        suggestions.add('纾佺洏绌洪棿涓嶈冻锛屽缓璁竻鐞嗕复鏃舵枃浠舵垨鍗歌浇涓嶅父鐢ㄧ殑绋嬪簭');
      }
    }

    if (successfulTasks.isNotEmpty) {
      final totalDuration = successfulTasks.fold<int>(
          0, (sum, t) => sum + t.duration.inMilliseconds);
      if (totalDuration > 60000) {
        suggestions.add('缁存姢浠诲姟鎵ц鏃堕棿杈冮暱锛屽缓璁紭鍖栦换鍔℃墽琛岄『搴忔垨鍑忓皯浠诲姟棰戠巼');
      }
    }

    if (suggestions.isEmpty) {
      suggestions.add('瀹氭湡鎵ц绯荤粺娓呯悊浠诲姟鍙互鎻愰珮绯荤粺鎬ц兘');
      suggestions.add('浼樺寲鍚姩椤瑰彲浠ュ姞閫熺郴缁熷惎鍔ㄩ€熷害');
      suggestions.add('瀹氭湡妫€鏌ョ郴缁熸洿鏂板彲浠ユ彁鍗囩郴缁熷畨鍏ㄦ€?);
    }

    return suggestions;
  }

  // 鑾峰彇閰嶇疆閫夐」
  Map<String, dynamic> getConfig() {
    return {
      'resultRetentionDays': _resultRetentionDays,
      'autoExportReports': _autoExportReports,
      'defaultReportFormat': _defaultReportFormat,
      'showOptimizationSuggestions': _showOptimizationSuggestions,
      'resultRefreshInterval': _resultRefreshInterval,
    };
  }

  // 鏇存柊閰嶇疆閫夐」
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
    // 淇濆瓨閰嶇疆鍒版寔涔呭寲瀛樺偍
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

  // 鍏抽棴缁存姢缁撴灉妯″潡
  Future<void> close() async {
    await _logManager.logInfo(
        'Closing maintenance result manager...', 'MaintenanceResultManager');
    // 淇濆瓨缁撴灉鍜岄厤缃?
    try {
      // 淇濆瓨缁撴灉鍒楄〃鍒癑SON鏂囦欢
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

      // 淇濆瓨閰嶇疆鍒癑SON鏂囦欢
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

