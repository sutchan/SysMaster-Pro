import 'dart:async';
import 'dart:io';
import 'package:uuid/uuid.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart'
    as cleanup_history_model;
import 'package:sysmaster_pro/services/file/cleanup_history_service.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

part 'c_drive_cleaner_recycle.dart';

// C盘清理器类
class CDriveCleaner {
  final LogManager _logManager;
  final CleanupHistoryService _historyService;
  final Uuid _uuid = const Uuid();

  CDriveCleaner(this._logManager) : _historyService = CleanupHistoryService();

  // 清理C盘文件
  Future<CleanupResult> cleanCDriveFiles(CDriveCleanResult result) async {
    await _logManager.logInfo('Starting C drive cleanup', 'CDriveCleaner');
    final startTime = DateTime.now();
    int cleanedCount = 0;
    int cleanedSize = 0;
    List<String> errors = [];

    try {
      // 清理临时文件
      if (result.cleanTempFiles) {
        for (final file in result.tempFiles) {
          if (result.selectedFiles.contains(file.path)) {
            final deleteResult = await _deleteFile(file.path, errors);
            cleanedCount += deleteResult['count'] as int;
            cleanedSize += deleteResult['size'] as int;
          }
        }
      }

      // 清理缓存文件
      if (result.cleanCacheFiles) {
        for (final file in result.cacheFiles) {
          if (result.selectedFiles.contains(file.path)) {
            final deleteResult = await _deleteFile(file.path, errors);
            cleanedCount += deleteResult['count'] as int;
            cleanedSize += deleteResult['size'] as int;
          }
        }
      }

      // 清理日志文件
      if (result.cleanLogFiles) {
        for (final file in result.logFiles) {
          if (result.selectedFiles.contains(file.path)) {
            final deleteResult = await _deleteFile(file.path, errors);
            cleanedCount += deleteResult['count'] as int;
            cleanedSize += deleteResult['size'] as int;
          }
        }
      }

      // 清理浏览器缓存
      if (result.cleanBrowserCache) {
        for (final file in result.browserCache) {
          if (result.selectedFiles.contains(file.path)) {
            final deleteResult = await _deleteFile(file.path, errors);
            cleanedCount += deleteResult['count'] as int;
            cleanedSize += deleteResult['size'] as int;
          }
        }
      }

      // 清理Windows更新临时文件
      if (result.cleanWindowsUpdateTemp) {
        for (final file in result.windowsUpdateTemp) {
          if (result.selectedFiles.contains(file.path)) {
            final deleteResult = await _deleteFile(file.path, errors);
            cleanedCount += deleteResult['count'] as int;
            cleanedSize += deleteResult['size'] as int;
          }
        }
      }

      // 清理应用临时文件
      if (result.cleanAppTempFiles) {
        for (final file in result.appTempFiles) {
          if (result.selectedFiles.contains(file.path)) {
            final deleteResult = await _deleteFile(file.path, errors);
            cleanedCount += deleteResult['count'] as int;
            cleanedSize += deleteResult['size'] as int;
          }
        }
      }

      // 清理大文件
      if (result.cleanLargeFiles) {
        for (final file in result.largeFiles) {
          if (result.selectedFiles.contains(file.path)) {
            final deleteResult = await _deleteFile(file.path, errors);
            cleanedCount += deleteResult['count'] as int;
            cleanedSize += deleteResult['size'] as int;
          }
        }
      }

      // 清理重复文件
      if (result.cleanDuplicateFiles) {
        for (final group in result.duplicateFiles) {
          for (final file in group.files) {
            if (result.selectedFiles.contains(file.path)) {
              final deleteResult = await _deleteFile(file.path, errors);
              cleanedCount += deleteResult['count'] as int;
              cleanedSize += deleteResult['size'] as int;
            }
          }
        }
      }

      // 清理回收站
      if (result.cleanRecycleBin) {
        final recycleBinResult = await cleanRecycleBin();
        errors.addAll(recycleBinResult.errors);
      }

      // 记录清理历史
      await _recordCleanupHistory(cleanedCount, cleanedSize, errors);

      await _logManager.logInfo(
        'C drive cleanup completed: $cleanedCount files, ${cleanedSize ~/ (1024 * 1024)} MB',
        'CDriveCleaner',
      );

      return CleanupResult(
        fileCount: cleanedCount,
        freedSpace: cleanedSize,
        successCount: cleanedCount,
        failedCount: errors.length,
        cleanedTypes: const [
          JunkType.temporaryFiles,
          JunkType.cacheFiles,
          JunkType.logFiles,
        ],
        startTime: startTime,
        endTime: DateTime.now(),
        errors: errors,
      );
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to clean C drive: $e',
        'CDriveCleaner',
        st,
      );
      return CleanupResult(
        fileCount: cleanedCount,
        freedSpace: cleanedSize,
        successCount: cleanedCount,
        failedCount: errors.length,
        cleanedTypes: const [
          JunkType.temporaryFiles,
          JunkType.cacheFiles,
          JunkType.logFiles,
        ],
        startTime: startTime,
        endTime: DateTime.now(),
        errors: [...errors, 'Cleanup failed: $e'],
      );
    }
  }
}
