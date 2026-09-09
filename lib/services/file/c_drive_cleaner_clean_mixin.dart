// part of c_drive_cleaner_service.dart —— C盘清理执行 mixin。
part of 'c_drive_cleaner_service.dart';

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

  // 清理 C 盘文件（支持CDriveCleanupOptions）
  Future<CDriveCleanupResult> cleanupCDrive(
    CDriveCleanupOptions options,
  ) async {
    await _logManager.logInfo(
      'Starting C drive cleanup with options',
      'CDriveCleanerService',
    );
    final startTime = DateTime.now();

    int totalFreedSpace = 0;
    int totalFilesCleaned = 0;
    int totalFailed = 0;
    final errors = <String>[];

    try {
      // 清理临时文件（SEC-006）
      if (options.cleanTempFiles && options.tempFiles.isNotEmpty) {
        for (final file in options.tempFiles) {
          try {
            // 验证路径安全性
            if (!_isFilePathSafe(file.path)) {
              errors.add('Path not allowed: ${file.path}');
              totalFailed++;
              continue;
            }

            final fileObj = File(file.path);
            if (fileObj.existsSync()) {
              final fileStat = await fileObj.stat();
              // 移入回收站（可恢复），而非永久删除
              final moved = await CommandExecutor.sendToRecycleBin(file.path);
              if (moved) {
                totalFilesCleaned++;
                totalFreedSpace += fileStat.size;
              } else {
                errors.add('Failed to delete file');
                totalFailed++;
              }
            }
          } on Object catch (_) {
            errors.add('Failed to delete file');
            totalFailed++;
          }
        }
      }

      // 清理缓存文件（SEC-006）
      if (options.cleanCacheFiles && options.cacheFiles.isNotEmpty) {
        for (final file in options.cacheFiles) {
          try {
            if (!_isFilePathSafe(file.path)) {
              errors.add('Path not allowed: ${file.path}');
              totalFailed++;
              continue;
            }

            final fileObj = File(file.path);
            if (fileObj.existsSync()) {
              final fileStat = await fileObj.stat();
              // 移入回收站（可恢复），而非永久删除
              final moved = await CommandExecutor.sendToRecycleBin(file.path);
              if (moved) {
                totalFilesCleaned++;
                totalFreedSpace += fileStat.size;
              } else {
                errors.add('Failed to delete file');
                totalFailed++;
              }
            }
          } on Object catch (_) {
            errors.add('Failed to delete file');
            totalFailed++;
          }
        }
      }

      // 清理日志文件（SEC-006）
      if (options.cleanLogFiles && options.logFiles.isNotEmpty) {
        for (final file in options.logFiles) {
          try {
            if (!_isFilePathSafe(file.path)) {
              errors.add('Path not allowed: ${file.path}');
              totalFailed++;
              continue;
            }

            final fileObj = File(file.path);
            if (fileObj.existsSync()) {
              final fileStat = await fileObj.stat();
              // 移入回收站（可恢复），而非永久删除
              final moved = await CommandExecutor.sendToRecycleBin(file.path);
              if (moved) {
                totalFilesCleaned++;
                totalFreedSpace += fileStat.size;
              } else {
                errors.add('Failed to delete file');
                totalFailed++;
              }
            }
          } on Object catch (_) {
            errors.add('Failed to delete file');
            totalFailed++;
          }
        }
      }

      // 清理浏览器缓存（SEC-006）
      if (options.cleanBrowserCache && options.browserCache.isNotEmpty) {
        for (final file in options.browserCache) {
          try {
            if (!_isFilePathSafe(file.path)) {
              errors.add('Path not allowed: ${file.path}');
              totalFailed++;
              continue;
            }

            final fileObj = File(file.path);
            if (fileObj.existsSync()) {
              final fileStat = await fileObj.stat();
              // 移入回收站（可恢复），而非永久删除
              final moved = await CommandExecutor.sendToRecycleBin(file.path);
              if (moved) {
                totalFilesCleaned++;
                totalFreedSpace += fileStat.size;
              } else {
                errors.add('Failed to delete file');
                totalFailed++;
              }
            }
          } on Object catch (_) {
            errors.add('Failed to delete file');
            totalFailed++;
          }
        }
      }

      // 清理系统更新临时文件（SEC-006）
      if (options.cleanWindowsUpdateTemp &&
          options.windowsUpdateTemp.isNotEmpty) {
        for (final file in options.windowsUpdateTemp) {
          try {
            if (!_isFilePathSafe(file.path)) {
              errors.add('Path not allowed: ${file.path}');
              totalFailed++;
              continue;
            }

            final fileObj = File(file.path);
            if (fileObj.existsSync()) {
              final fileStat = await fileObj.stat();
              // 移入回收站（可恢复），而非永久删除
              final moved = await CommandExecutor.sendToRecycleBin(file.path);
              if (moved) {
                totalFilesCleaned++;
                totalFreedSpace += fileStat.size;
              } else {
                errors.add('Failed to delete file');
                totalFailed++;
              }
            }
          } on Object catch (_) {
            errors.add('Failed to delete file');
            totalFailed++;
          }
        }
      }

      // 清理应用临时文件（SEC-006）
      if (options.cleanAppTempFiles && options.appTempFiles.isNotEmpty) {
        for (final file in options.appTempFiles) {
          try {
            if (!_isFilePathSafe(file.path)) {
              errors.add('Path not allowed: ${file.path}');
              totalFailed++;
              continue;
            }

            final fileObj = File(file.path);
            if (fileObj.existsSync()) {
              final fileStat = await fileObj.stat();
              // 移入回收站（可恢复），而非永久删除
              final moved = await CommandExecutor.sendToRecycleBin(file.path);
              if (moved) {
                totalFilesCleaned++;
                totalFreedSpace += fileStat.size;
              } else {
                errors.add('Failed to delete file');
                totalFailed++;
              }
            }
          } on Object catch (_) {
            errors.add('Failed to delete file');
            totalFailed++;
          }
        }
      }

      // 清理大文件（SEC-006）
      if (options.cleanLargeFiles && options.largeFiles.isNotEmpty) {
        for (final file in options.largeFiles) {
          try {
            if (!_isFilePathSafe(file.path)) {
              errors.add('Path not allowed: ${file.path}');
              totalFailed++;
              continue;
            }

            final fileObj = File(file.path);
            if (fileObj.existsSync()) {
              final fileStat = await fileObj.stat();
              // 移入回收站（可恢复），而非永久删除
              final moved = await CommandExecutor.sendToRecycleBin(file.path);
              if (moved) {
                totalFilesCleaned++;
                totalFreedSpace += fileStat.size;
              } else {
                errors.add('Failed to delete file');
                totalFailed++;
              }
            }
          } on Object catch (_) {
            errors.add('Failed to delete file');
            totalFailed++;
          }
        }
      }

      // 清理重复文件（SEC-006）
      if (options.cleanDuplicateFiles && options.duplicateFiles.isNotEmpty) {
        for (final group in options.duplicateFiles) {
          for (final file in group.files) {
            try {
              if (!_isFilePathSafe(file.path)) {
                errors.add('Path not allowed: ${file.path}');
                totalFailed++;
                continue;
              }

              final fileObj = File(file.path);
              if (fileObj.existsSync()) {
                final fileStat = await fileObj.stat();
                // 移入回收站（可恢复），而非永久删除（SEC-006）
                final moved = await CommandExecutor.sendToRecycleBin(
                  file.path,
                );
                if (moved) {
                  totalFilesCleaned++;
                  totalFreedSpace += fileStat.size;
                } else {
                  errors.add('无法移动重复文件到回收站');
                  totalFailed++;
                }
              }
            } on Object catch (_) {
              errors.add('Failed to delete file');
              totalFailed++;
            }
          }
        }
      }

      // 清空回收站
      if (options.emptyRecycleBin) {
        final recycleResult = await cleanRecycleBin();
        totalFailed += recycleResult.errors.length;
        errors.addAll(recycleResult.errors);
      }

      final result = CDriveCleanupResult(
        totalFreedSpace: totalFreedSpace,
        totalFilesCleaned: totalFilesCleaned,
        totalFailed: totalFailed,
        errors: errors,
        cleanupTime: DateTime.now().difference(startTime),
      );

      await _logManager.logInfo(
        'C drive cleanup completed. Freed ${totalFreedSpace ~/ (1024 * 1024)} MB',
        'CDriveCleanerService',
      );
      return result;
    } on Object catch (_) {
      await _logManager.logError(
        'Failed to cleanup C drive',
        'CDriveCleanerService',
      );
      return CDriveCleanupResult(
        totalFreedSpace: totalFreedSpace,
        totalFilesCleaned: totalFilesCleaned,
        totalFailed: totalFailed,
        errors: [...errors, 'Cleanup failed'],
        cleanupTime: DateTime.now().difference(startTime),
      );
    }
  }
}