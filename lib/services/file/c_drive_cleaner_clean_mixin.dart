// part of c_drive_cleaner_service.dart —— C盘清理执行 mixin。
part of 'c_drive_cleaner_service.dart';

/// 清理过程的累计统计（回收量 / 文件数 / 失败数与错误信息）。
class _CleanupStats {
  int freedSpace = 0;
  int filesCleaned = 0;
  int failed = 0;
  final List<String> errors = <String>[];
}

/// 清理执行混入（文件清理、回收站与按选项清理）。
mixin CDriveCleanerCleanMixin on CDriveCleanerServiceBase {
  /// 验证文件路径是否安全（SEC-006）
  /// 防止路径遍历攻击和不允许的目录
  bool _isFilePathSafe(String filePath) {
    return PathValidator.isPathSafe(filePath) &&
        PathValidator.isPathInAllowedDirs(filePath, _allowedCleanDirs);
  }

  // 清理 C 盘文件
  Future<CleanupResult> cleanCDrive(CDriveCleanResult result) async {
    return await _cleaner.cleanCDriveFiles(result);
  }

  // 清理回收站
  Future<CleanupResult> cleanRecycleBin() async {
    return await _cleaner.cleanRecycleBin();
  }

  /// 将单个文件移入回收站（可恢复），并累计到 [stats]。
  ///
  /// 路径不在白名单内时记失败并跳过；文件不存在时静默跳过（非错误）。
  Future<void> _recycleOneFile(
    String path,
    _CleanupStats stats, {
    String failureMessage = 'Failed to delete file',
  }) async {
    if (!_isFilePathSafe(path)) {
      stats.errors.add('Path not allowed: $path');
      stats.failed++;
      return;
    }
    final fileObj = File(path);
    if (!fileObj.existsSync()) return;
    try {
      final fileStat = await fileObj.stat();
      // 移入回收站（可恢复），而非永久删除
      final moved = await CommandExecutor.sendToRecycleBin(path);
      if (moved) {
        stats.filesCleaned++;
        stats.freedSpace += fileStat.size;
      } else {
        stats.errors.add(failureMessage);
        stats.failed++;
      }
    } on Object catch (_) {
      stats.errors.add(failureMessage);
      stats.failed++;
    }
  }

  /// 批量清理一组文件（逐项安全校验 + 移入回收站）。
  Future<void> _recycleFiles(
    Iterable<String> paths,
    _CleanupStats stats, {
    String failureMessage = 'Failed to delete file',
  }) async {
    for (final path in paths) {
      await _recycleOneFile(path, stats, failureMessage: failureMessage);
    }
  }

  // 清理 C 盘文件（支持CDriveCleanupOptions）
  Future<CDriveCleanupResult> cleanupCDrive(
    CDriveCleanupOptions options,
  ) async {
    await _logManager.logInfo(
      'Starting C drive cleanup with options',
      'CDriveCleanerService',
    );
    final startTime = DateTime.now();
    final stats = _CleanupStats();

    try {
      // 各分类文件均为「安全校验 + 移入回收站」，统一走 _recycleFiles
      if (options.cleanTempFiles) {
        await _recycleFiles(options.tempFiles.map((f) => f.path), stats);
      }
      if (options.cleanCacheFiles) {
        await _recycleFiles(options.cacheFiles.map((f) => f.path), stats);
      }
      if (options.cleanLogFiles) {
        await _recycleFiles(options.logFiles.map((f) => f.path), stats);
      }
      if (options.cleanBrowserCache) {
        await _recycleFiles(options.browserCache.map((f) => f.path), stats);
      }
      if (options.cleanWindowsUpdateTemp) {
        await _recycleFiles(options.windowsUpdateTemp.map((f) => f.path), stats);
      }
      if (options.cleanAppTempFiles) {
        await _recycleFiles(options.appTempFiles.map((f) => f.path), stats);
      }
      if (options.cleanLargeFiles) {
        await _recycleFiles(options.largeFiles.map((f) => f.path), stats);
      }
      if (options.cleanDuplicateFiles) {
        await _recycleFiles(
          options.duplicateFiles.expand((g) => g.files).map((f) => f.path),
          stats,
          failureMessage: '无法移动重复文件到回收站',
        );
      }

      // 清空回收站
      if (options.emptyRecycleBin) {
        final recycleResult = await cleanRecycleBin();
        stats.failed += recycleResult.errors.length;
        stats.errors.addAll(recycleResult.errors);
      }

      final result = CDriveCleanupResult(
        totalFreedSpace: stats.freedSpace,
        totalFilesCleaned: stats.filesCleaned,
        totalFailed: stats.failed,
        errors: stats.errors,
        cleanupTime: DateTime.now().difference(startTime),
      );

      await _logManager.logInfo(
        'C drive cleanup completed. Freed ${stats.freedSpace ~/ (1024 * 1024)} MB',
        'CDriveCleanerService',
      );
      return result;
    } on Object catch (_) {
      await _logManager.logError(
        'Failed to cleanup C drive',
        'CDriveCleanerService',
      );
      return CDriveCleanupResult(
        totalFreedSpace: stats.freedSpace,
        totalFilesCleaned: stats.filesCleaned,
        totalFailed: stats.failed,
        errors: [...stats.errors, 'Cleanup failed'],
        cleanupTime: DateTime.now().difference(startTime),
      );
    }
  }
}
