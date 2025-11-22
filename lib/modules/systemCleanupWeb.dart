/// 文件名: systemCleanupWeb.dart
import 'dart:async';
import './logManager.dart';
import './system_cleanup.dart'; // 导入统一的接口和类定义

/// SystemCleanup的Web版本实现
class SystemCleanup {
  /// 清理浏览器数据的Web版本实现
  Future<CleanupResult> cleanBrowserData({
    required BrowserType browser,
    required List<BrowserDataType> dataTypes,
    required String userHomeDir,
    void Function(double progress)? onProgress,
    Completer<void>? cancelCompleter,
  }) async {
    LogManager.logInfo(
      'Web平台不支持浏览器数据清理功能',
      'SystemCleanup',
    );

    return CleanupResult(
      success: false,
      errorMessage: 'Web平台不支持浏览器数据清理功能',
    );
  }

  /// 清理目录的Web版本实现
  Future<CleanupResult> cleanDirectory({
    required List<String> directories,
    required List<String> fileExtensions,
    required bool includeSubdirectories,
    required int fileAgeDays,
    required bool useSecureDelete,
    required int secureDeletePasses,
    required List<String> protectedPaths,
    required bool followSymlinks,
    required int maxFileSizeMB,
    void Function(double progress)? onProgress,
    Completer<void>? cancelCompleter,
  }) async {
    LogManager.logInfo(
      'Web平台不支持目录清理功能',
      'SystemCleanup',
    );

    return CleanupResult(
      success: false,
      errorMessage: 'Web平台不支持目录清理功能',
    );
  }

  /// 加载清理任务的Web版本实现
  Future<List<CleanupSchedule>> loadTasks() async {
    LogManager.logInfo('Web平台加载清理任务', 'SystemCleanup');
    return [];
  }

  /// 保存清理任务的Web版本实现
  Future<bool> saveTask(CleanupSchedule task) async {
    LogManager.logInfo('Web平台保存清理任务: ${task.name}', 'SystemCleanup');
    LogManager.logWarning('Web平台不支持保存清理任务', 'SystemCleanup');
    return false;
  }

  /// 删除清理任务的Web版本实现
  Future<bool> deleteTask(String taskId) async {
    LogManager.logInfo('Web平台删除清理任务: $taskId', 'SystemCleanup');
    LogManager.logWarning('Web平台不支持删除清理任务', 'SystemCleanup');
    return false;
  }
}
