// lib/services/file/c_drive_cleaner.dart v1.8.50

import 'dart:async';
import 'dart:io';
import 'package:uuid/uuid.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart'
    as cleanup_history_model;
import 'package:sysmaster_pro/services/file/cleanup_history_service.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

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
    } on Exception catch (e, st) {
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

  // 清理回收站
  Future<CleanupResult> cleanRecycleBin() async {
    final startTime = DateTime.now();
    try {
      // 使用PowerShell命令清空回收站
      final result = await CommandExecutor.run(
        'powershell.exe',
        ['-Command', 'Clear-RecycleBin -Force -ErrorAction SilentlyContinue'],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      if (result.exitCode == 0) {
        await _logManager.logInfo(
          'Recycle bin cleaned successfully',
          'CDriveCleaner',
        );
        return CleanupResult(
          fileCount: 0,
          freedSpace: 0,
          successCount: 0,
          failedCount: 0,
          cleanedTypes: const [],
          startTime: startTime,
          endTime: DateTime.now(),
          errors: const [],
        );
      } else {
        await _logManager.logError(
          'Failed to clean recycle bin: ${result.stderr}',
          'CDriveCleaner',
        );
        return CleanupResult(
          fileCount: 0,
          freedSpace: 0,
          successCount: 0,
          failedCount: 0,
          cleanedTypes: const [],
          startTime: startTime,
          endTime: DateTime.now(),
          errors: const ['Failed to clean recycle bin'],
        );
      }
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to clean recycle bin: $e',
        'CDriveCleaner',
        st,
      );
      return CleanupResult(
        fileCount: 0,
        freedSpace: 0,
        successCount: 0,
        failedCount: 0,
        cleanedTypes: const [],
        startTime: startTime,
        endTime: DateTime.now(),
        errors: ['Failed to clean recycle bin: $e'],
      );
    }
  }

  // 删除文件（仅依赖路径，兼容 JunkFile / LargeFile 等任意文件类型）
  Future<Map<String, dynamic>> _deleteFile(
    String filePath,
    List<String> errors,
  ) async {
    int count = 0;
    int size = 0;
    try {
      final fileObj = File(filePath);
      if (fileObj.existsSync()) {
        final fileStat = await fileObj.stat();
        // 移入回收站（可恢复），而非永久删除
        final moved = await CommandExecutor.sendToRecycleBin(filePath);
        if (moved) {
          count++;
          size += fileStat.size;
        } else {
          errors.add('Failed to delete $filePath: send to recycle bin failed');
        }
      }
    } on Exception catch (e, st) {
      errors.add(
        'Failed to delete $filePath: ${ErrorMessageSanitizer.sanitize(e.toString())}',
      );
      await _logManager.logError(
        'Failed to delete $filePath: ${ErrorMessageSanitizer.sanitize(e.toString())}',
        'CDriveCleaner',
        st,
      );
    }
    return {'count': count, 'size': size};
  }

  // 记录清理历史
  Future<void> _recordCleanupHistory(
    int cleanedCount,
    int cleanedSize,
    List<String> errors,
  ) async {
    try {
      final history = cleanup_history_model.CleanupHistory(
        id: _uuid.v4(),
        timestamp: DateTime.now(),
        type: cleanup_history_model.CleanupType.systemJunk,
        level: cleanup_history_model.CleanupLevel.medium,
        success: errors.isEmpty,
        freedSpace: cleanedSize,
        duration: const Duration(seconds: 0),
        details:
            '清理了 $cleanedCount 个文件，释放了 ${cleanedSize ~/ (1024 * 1024)} MB 空间',
      );
      await _historyService.saveHistory(history);
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to record cleanup history: $e',
        'CDriveCleaner',
        st,
      );
    }
  }
}
