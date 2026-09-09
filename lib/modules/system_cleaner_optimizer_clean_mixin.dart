// part of system_cleaner_optimizer.dart —— 垃圾文件与回收站清理 mixin。
part of 'system_cleaner_optimizer.dart';

/// 系统清理优化器清理 mixin：垃圾文件清理与回收站清空。
mixin SystemCleanerCleanMixin on SystemCleanerOptimizerBase {
  /// 清理垃圾文件：逐项移入回收站（可恢复），并记录清理历史。
  Future<CleanupResult> cleanJunkFiles(List<JunkFile> files) async {
    await _logManager.logInfo(
      'Starting cleanup of ${files.length} junk files',
      'SystemCleanerOptimizer',
    );
    final startTime = DateTime.now();
    int cleanedCount = 0;
    int cleanedSize = 0;
    List<String> errors = [];

    try {
      for (final file in files) {
        try {
          final fileObj = File(file.path);
          if (fileObj.existsSync()) {
            final fileStat = await fileObj.stat();
            // 移入回收站（可恢复），而非永久删除
            final moved = await CommandExecutor.sendToRecycleBin(file.path);
            if (moved) {
              cleanedCount++;
              cleanedSize += fileStat.size;
            } else {
              errors.add('无法删除文件（回收站发送失败）');
              await _logManager.logWarning(
                'Failed to send to recycle bin',
                'SystemCleanerOptimizer',
              );
            }
          }
        } on Object catch (_) {
          errors.add('无法删除文件');
          await _logManager.logError(
            'Failed to delete file',
            'SystemCleanerOptimizer',
          );
        }
      }

      // 记录清理历史
      await _recordCleanupHistory(files, cleanedCount, cleanedSize, errors);

      await _logManager.logInfo(
        'Cleanup completed: $cleanedCount files, ${cleanedSize ~/ (1024 * 1024)} MB',
        'SystemCleanerOptimizer',
      );

      return CleanupResult(
        fileCount: files.length,
        freedSpace: cleanedSize,
        successCount: cleanedCount,
        failedCount: errors.length,
        cleanedTypes: files.map((f) => f.type).toSet().toList(),
        startTime: startTime,
        endTime: DateTime.now(),
        errors: errors,
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to clean junk files: $e',
        'SystemCleanerOptimizer',
      );
      return CleanupResult(
        fileCount: files.length,
        freedSpace: cleanedSize,
        successCount: cleanedCount,
        failedCount: errors.length,
        cleanedTypes: files.map((f) => f.type).toSet().toList(),
        startTime: startTime,
        endTime: DateTime.now(),
        errors: [...errors, 'Cleanup failed: $e'],
      );
    }
  }

  /// 清理回收站（通过 PowerShell Clear-RecycleBin），并记录清理历史。
  Future<CleanupResult> cleanRecycleBin() async {
    await _logManager.logInfo(
      'Starting recycle bin cleanup',
      'SystemCleanerOptimizer',
    );
    final startTime = DateTime.now();
    try {
      // 使用PowerShell命令清空回收站
      final result = await CommandExecutor.run('powershell.exe', [
        '-Command',
        'Clear-RecycleBin -Force -ErrorAction SilentlyContinue',
      ], runInShell: false);

      if (result.exitCode == 0) {
        // 记录清理历史
        await _recordCleanupHistory([], 0, 0, []);
        await _logManager.logInfo(
          'Recycle bin cleaned successfully',
          'SystemCleanerOptimizer',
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
          'SystemCleanerOptimizer',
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
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to clean recycle bin: $e',
        'SystemCleanerOptimizer',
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
}