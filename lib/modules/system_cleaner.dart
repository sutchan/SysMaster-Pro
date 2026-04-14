// lib/modules/system_cleaner.dart v1.2.0
import 'dart:async';
import 'dart:io';
import 'package:sysmaster_pro/modules/log_manager.dart';

/// 系统清理器类
class SystemCleaner {
  /// 日志管理器
  final LogManager _logManager;

  /// 构造函数
  SystemCleaner(this._logManager);

  /// 清理临时文件
  Future<CleanupResult> cleanupTempFiles() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 定义临时文件夹路径
      final tempPaths = [
        'C:\\Windows\\Temp',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Temp',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Microsoft\\Windows\\INetCache',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache',
      ];

      for (final path in tempPaths) {
        final directory = Directory(path);
        if (directory.existsSync()) {
          try {
            final files = directory.listSync(recursive: true, followLinks: false);
            for (final file in files) {
              if (file is File) {
                fileCount++;
                try {
                  final fileSize = file.lengthSync();
                  file.deleteSync(recursive: false);
                  successCount++;
                  freedSpace += fileSize;
                } catch (e) {
                  failedCount++;
                  failedFiles.add(file.path);
                }
              }
            }
          } catch (e) {
            // 忽略访问权限错误
            skippedCount++;
          }
        }
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup temp files: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }

  /// 清理回收站
  Future<CleanupResult> cleanupRecycleBin() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 使用 PowerShell 清空回收站
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Clear-RecycleBin -Force -ErrorAction SilentlyContinue'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // 回收站清空成功
        successCount = 1;
      } else {
        failedCount = 1;
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup recycle bin: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }

  /// 清理系统日志
  Future<CleanupResult> cleanupSystemLogs() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 定义系统日志路径
      final logPaths = [
        'C:\\Windows\\Logs',
        'C:\\Windows\\System32\\winevt\\Logs',
      ];

      for (final path in logPaths) {
        final directory = Directory(path);
        if (directory.existsSync()) {
          try {
            final files = directory.listSync(recursive: true, followLinks: false);
            for (final file in files) {
              if (file is File && (file.path.endsWith('.log') || file.path.endsWith('.evtx'))) {
                fileCount++;
                try {
                  // 只删除超过30天的日志文件
                  final fileStat = file.statSync();
                  final fileAge = DateTime.now().difference(fileStat.modified);
                  if (fileAge.inDays > 30) {
                    final fileSize = file.lengthSync();
                    file.deleteSync(recursive: false);
                    successCount++;
                    freedSpace += fileSize;
                  } else {
                    skippedCount++;
                  }
                } catch (e) {
                  failedCount++;
                  failedFiles.add(file.path);
                }
              }
            }
          } catch (e) {
            // 忽略访问权限错误
            skippedCount++;
          }
        }
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup system logs: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }

  /// 清理浏览器缓存
  Future<CleanupResult> cleanupBrowserCache() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 定义浏览器缓存路径
      final browserCachePaths = [
        // Chrome
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Code Cache',
        // Edge
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Cache',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Code Cache',
        // Firefox
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Mozilla\\Firefox\\Profiles',
      ];

      for (final path in browserCachePaths) {
        final directory = Directory(path);
        if (directory.existsSync()) {
          try {
            final files = directory.listSync(recursive: true, followLinks: false);
            for (final file in files) {
              if (file is File) {
                fileCount++;
                try {
                  final fileSize = file.lengthSync();
                  file.deleteSync(recursive: false);
                  successCount++;
                  freedSpace += fileSize;
                } catch (e) {
                  failedCount++;
                  failedFiles.add(file.path);
                }
              }
            }
          } catch (e) {
            // 忽略访问权限错误
            skippedCount++;
          }
        }
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup browser cache: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }

  /// 清理应用程序缓存
  Future<CleanupResult> cleanupAppCache() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 定义应用程序缓存路径
      final appCachePaths = [
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Roaming',
      ];

      for (final path in appCachePaths) {
        final directory = Directory(path);
        if (directory.existsSync()) {
          try {
            final subdirectories = directory.listSync(followLinks: false);
            for (final subdir in subdirectories) {
              if (subdir is Directory) {
                // 查找包含 cache、temp、tmp 等关键词的目录
                final dirName = subdir.path.split('\\').last.toLowerCase();
                if (dirName.contains('cache') || dirName.contains('temp') || dirName.contains('tmp')) {
                  try {
                    final files = subdir.listSync(recursive: true, followLinks: false);
                    for (final file in files) {
                      if (file is File) {
                        fileCount++;
                        try {
                          final fileSize = file.lengthSync();
                          file.deleteSync(recursive: false);
                          successCount++;
                          freedSpace += fileSize;
                        } catch (e) {
                          failedCount++;
                          failedFiles.add(file.path);
                        }
                      }
                    }
                  } catch (e) {
                    // 忽略访问权限错误
                    skippedCount++;
                  }
                }
              }
            }
          } catch (e) {
            // 忽略访问权限错误
            skippedCount++;
          }
        }
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup app cache: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }
}

/// 清理结果类
class CleanupResult {
  final int fileCount;
  final int successCount;
  final int failedCount;
  final int skippedCount;
  final int freedSpace;
  final List<String> failedFiles;
  final DateTime startTime;
  final DateTime endTime;

  CleanupResult({
    required this.fileCount,
    required this.successCount,
    required this.failedCount,
    required this.skippedCount,
    required this.freedSpace,
    required this.failedFiles,
    required this.startTime,
    required this.endTime,
  });

  double get successRate {
    if (fileCount == 0) return 0.0;
    return successCount / fileCount;
  }

  Duration get duration {
    return endTime.difference(startTime);
  }
}

/// 注册表清理结果类
class RegistryCleanupResult {
  final int itemCount;
  final int successCount;
  final int failedCount;
  final DateTime startTime;
  final DateTime endTime;
  final List<String> errors;

  RegistryCleanupResult({
    required this.itemCount,
    required this.successCount,
    required this.failedCount,
    required this.startTime,
    required this.endTime,
    required this.errors,
  });

  double get successRate {
    if (itemCount == 0) return 0.0;
    return successCount / itemCount;
  }

  Duration get duration {
    return endTime.difference(startTime);
  }
}