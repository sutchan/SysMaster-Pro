// C盘清理·回收站与文件删除组：回收站清理/删除/清理历史记录。
part of 'c_drive_cleaner.dart';

extension CDriveCleanerRecycle on CDriveCleaner {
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
    } on Object catch (e, st) {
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
    } on Object catch (e, st) {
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
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to record cleanup history: $e',
        'CDriveCleaner',
        st,
      );
    }
  }
}
