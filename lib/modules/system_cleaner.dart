// 系统清理模块
// 文件版本: 1.0.13
// 更新日期: 2025-12-18
// 作者: Sut
// 功能: 清理系统垃圾文件和优化磁盘空间
import 'dart:async';
import 'dart:io';
import '../models/system_cleanup.dart';
import '../modules/log_manager.dart';

// 系统清理服务类
class SystemCleaner {
  // 单例模式实现
  static final SystemCleaner _instance = SystemCleaner._internal();
  factory SystemCleaner() => _instance;
  SystemCleaner._internal();
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  // 清理进度回调
  void Function(double)? _cleanupProgressCallback;
  // 初始化系统清理模块
  Future<void> initialize() async {
    await _logManager.logInfo(
        'Initializing system cleaner...', 'SystemCleaner');
    await _logManager.logInfo(
        'System cleaner initialized successfully', 'SystemCleaner');
  }

  // 设置清理进度回调
  void setProgressCallback(void Function(double) callback) {
    _cleanupProgressCallback = callback;
  }

  // 扫描垃圾文件
  Future<List<JunkFile>> scanJunkFiles(List<JunkType> junkTypes) async {
    await _logManager.logInfo(
        'Starting junk file scan with types: $junkTypes', 'SystemCleaner');
    final List<JunkFile> junkFiles = [];
    try {
      // 根据垃圾类型扫描文件
      for (final type in junkTypes) {
        final files = await _scanJunkFilesByType(type);
        junkFiles.addAll(files);
      }
      await _logManager.logInfo(
          'Junk file scan completed. Found ${junkFiles.length} files.',
          'SystemCleaner');
      return junkFiles;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan junk files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 按类型扫描垃圾文件
  Future<List<JunkFile>> _scanJunkFilesByType(JunkType type) async {
    final List<JunkFile> files = [];
    try {
      switch (type) {
        case JunkType.temporaryFiles:
          files.addAll(await _scanWindowsTempFiles());
          break;
        case JunkType.cacheFiles:
          files.addAll(await _scanCacheFiles());
          break;
        case JunkType.logFiles:
          files.addAll(await _scanLogFiles());
          break;
        case JunkType.browserCache:
          files.addAll(await _scanBrowserCache());
          break;
        case JunkType.windowsUpdateTemp:
          files.addAll(await _scanWindowsUpdateTempFiles());
          break;
        case JunkType.appTempFiles:
          files.addAll(await _scanAppTempFiles());
          break;
        case JunkType.diagnosticLogs:
          files.addAll(await _scanDiagnosticLogs());
          break;
        case JunkType.eventLogs:
          files.addAll(await _scanEventLogs());
          break;
        case JunkType.downloadCache:
          files.addAll(await _scanDownloadCache());
          break;
        case JunkType.recycleBin:
          // 回收站清理需要特殊处理
          break;
      }
      await _logManager.logInfo(
          'Scanned ${files.length} $type files', 'SystemCleaner');
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan $type files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鎵弿Windows涓存椂文件澶
  Future<List<JunkFile>> _scanWindowsTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // Windows临时文件路径
      final tempPath = '${Platform.environment['WINDIR']}\\Temp';
      final tempDir = Directory(tempPath);
      if (tempDir.existsSync()) {
        await for (final file
            in tempDir.list(recursive: true, followLinks: false)) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(JunkFile(
                path: file.path,
                name: file.uri.pathSegments.last,
                size: fileStat.size,
                type: JunkType.temporaryFiles,
                lastModified: fileStat.modified,
              ));
            } catch (e) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan Windows temp files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 扫描缓存文件
  Future<List<JunkFile>> _scanCacheFiles() async {
    final List<JunkFile> files = [];
    try {
      // 扫描常用缓存目录
      final commonCachePaths = [
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/INetCache',
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/Explorer',
      ];
      for (final path in commonCachePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file
              in dir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final fileStat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.cacheFiles,
                  lastModified: fileStat.modified,
                ));
              } catch (e) {
                // 跳过无法访问的文件
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan cache files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 扫描日志文件
  Future<List<JunkFile>> _scanLogFiles() async {
    final List<JunkFile> files = [];
    try {
      // 扫描常用日志目录
      final commonLogPaths = [
        '${Platform.environment['WINDIR']}/Logs',
        '${Platform.environment['PROGRAMDATA']}/Microsoft/Windows/WER/ReportArchive',
      ];
      for (final path in commonLogPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file
              in dir.list(recursive: true, followLinks: false)) {
            if (file is File && file.path.toLowerCase().endsWith('.log')) {
              try {
                final fileStat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.logFiles,
                  lastModified: fileStat.modified,
                ));
              } catch (e) {
                // 跳过无法访问的文件
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan log files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 扫描浏览器缓存
  Future<List<JunkFile>> _scanBrowserCache() async {
    final List<JunkFile> files = [];
    try {
      // 扫描常用浏览器缓存目录
      final browserCachePaths = [
        // Chrome缓存
        '${Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Cache',
        // Edge缓存
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Cache',
        // Firefox缓存
        '${Platform.environment['LOCALAPPDATA']}\\Mozilla\\Firefox\\Profiles',
      ];
      for (final path in browserCachePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file
              in dir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final fileStat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.browserCache,
                  lastModified: fileStat.modified,
                ));
              } catch (e) {
                // 跳过无法访问的文件
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan browser cache: $e', 'SystemCleaner');
      return [];
    }
  }

  // 扫描系统更新临时文件
  Future<List<JunkFile>> _scanWindowsUpdateTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // Windows更新涓存椂文件澶
      final updateTempPath =
          '${Platform.environment['WINDIR']}/SoftwareDistribution/Download';
      final updateTempDir = Directory(updateTempPath);
      if (updateTempDir.existsSync()) {
        await for (final file
            in updateTempDir.list(recursive: true, followLinks: false)) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(JunkFile(
                path: file.path,
                name: file.uri.pathSegments.last,
                size: fileStat.size,
                type: JunkType.windowsUpdateTemp,
                lastModified: fileStat.modified,
              ));
            } catch (e) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan Windows update temp files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鎵弿应用绋嬪簭涓存椂文件
  Future<List<JunkFile>> _scanAppTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // 应用程序临时文件路径
      final appTempPath = Platform.environment['TEMP'] ?? '';
      if (appTempPath.isNotEmpty) {
        final appTempDir = Directory(appTempPath);
        if (appTempDir.existsSync()) {
          await for (final file
              in appTempDir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final fileStat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.appTempFiles,
                  lastModified: fileStat.modified,
                ));
              } catch (e) {
                // 跳过无法访问的文件
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan app temp files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 扫描诊断日志
  Future<List<JunkFile>> _scanDiagnosticLogs() async {
    final List<JunkFile> files = [];
    try {
      // 诊断日志路径
      final diagLogPath = '${Platform.environment['WINDIR']}/System32/LogFiles';
      final diagLogDir = Directory(diagLogPath);
      if (diagLogDir.existsSync()) {
        await for (final file
            in diagLogDir.list(recursive: true, followLinks: false)) {
          if (file is File && file.path.toLowerCase().endsWith('.log')) {
            try {
              final fileStat = await file.stat();
              files.add(JunkFile(
                path: file.path,
                name: file.uri.pathSegments.last,
                size: fileStat.size,
                type: JunkType.diagnosticLogs,
                lastModified: fileStat.modified,
              ));
            } catch (e) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan diagnostic logs: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鎵弿事件鏃織
  Future<List<JunkFile>> _scanEventLogs() async {
    // 事件日志需要通过Windows API访问，这里返回空列表
    return [];
  }

  // 扫描下载缓存
  Future<List<JunkFile>> _scanDownloadCache() async {
    final List<JunkFile> files = [];
    try {
      // 下载缓存路径
      final downloadCachePath =
          '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/INetCache';
      final downloadCacheDir = Directory(downloadCachePath);
      if (downloadCacheDir.existsSync()) {
        await for (final file
            in downloadCacheDir.list(recursive: true, followLinks: false)) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(JunkFile(
                path: file.path,
                name: file.uri.pathSegments.last,
                size: fileStat.size,
                type: JunkType.downloadCache,
                lastModified: fileStat.modified,
              ));
            } catch (e) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan download cache: $e', 'SystemCleaner');
      return [];
    }
  }

  // 清理垃圾文件
  Future<CleanupResult> cleanupJunkFiles(List<JunkFile> junkFiles) async {
    await _logManager.logInfo(
        'Starting cleanup of ${junkFiles.length} junk files', 'SystemCleaner');
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    int freedSpace = 0;
    final errors = <String>[];
    // 获取清理的文件类型
    final cleanedTypes = junkFiles.map((file) => file.type).toSet().toList();
    try {
      for (var i = 0; i < junkFiles.length; i++) {
        final file = junkFiles[i];
        // 更新进度
        final progress = (i + 1) / junkFiles.length;
        _cleanupProgressCallback?.call(progress);
        try {
          if (file.isDeletable) {
            final fileObj = File(file.path);
            if (fileObj.existsSync()) {
              final fileStat = await fileObj.stat();
              await fileObj.delete();
              freedSpace += fileStat.size;
              successCount++;
              await _logManager.logInfo(
                  'Deleted file: ${file.path}', 'SystemCleaner');
            }
          }
        } catch (e) {
          failedCount++;
          errors.add('Failed to delete ${file.path}: $e');
          await _logManager.logError(
              'Failed to delete ${file.path}: $e', 'SystemCleaner');
        }
      }
      final endTime = DateTime.now();
      final result = CleanupResult(
        fileCount: junkFiles.length,
        freedSpace: freedSpace,
        successCount: successCount,
        failedCount: failedCount,
        cleanedTypes: cleanedTypes,
        startTime: startTime,
        endTime: endTime,
        errors: errors,
      );
      await _logManager.logInfo('Cleanup completed: $result', 'SystemCleaner');
      return result;
    } catch (e) {
      await _logManager.logError(
          'Failed to cleanup junk files: $e', 'SystemCleaner');
      return CleanupResult(
        fileCount: junkFiles.length,
        freedSpace: freedSpace,
        successCount: successCount,
        failedCount: failedCount,
        cleanedTypes: cleanedTypes,
        startTime: startTime,
        endTime: DateTime.now(),
        errors: [...errors, 'Cleanup failed with error: $e'],
      );
    }
  }

  // 清空鍥炴敹绔
  Future<CleanupResult> emptyRecycleBin() async {
    await _logManager.logInfo('Emptying recycle bin...', 'SystemCleaner');
    final startTime = DateTime.now();
    try {
      // 使用PowerShell命令清空回收站
      final result = await Process.run(
        'powershell.exe',
        ['-Command', 'Clear-RecycleBin -Force -ErrorAction SilentlyContinue'],
        runInShell: true,
      );
      final endTime = DateTime.now();
      if (result.exitCode == 0) {
        await _logManager.logInfo(
            'Recycle bin emptied successfully', 'SystemCleaner');
        return CleanupResult(
          fileCount: 0, // 鏃犳硶鑾峰彇鍏蜂綋文件鏁伴噺
          freedSpace: 0, // 鏃犳硶鑾峰彇鍏蜂綋释放绌洪棿
          successCount: 1,
          failedCount: 0,
          cleanedTypes: [JunkType.recycleBin],
          startTime: startTime,
          endTime: endTime,
          errors: [],
        );
      } else {
        await _logManager.logError(
            'Failed to empty recycle bin: ${result.stderr}', 'SystemCleaner');
        return CleanupResult(
          fileCount: 0,
          freedSpace: 0,
          successCount: 0,
          failedCount: 1,
          cleanedTypes: [JunkType.recycleBin],
          startTime: startTime,
          endTime: endTime,
          errors: ['Failed to empty recycle bin: ${result.stderr}'],
        );
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to empty recycle bin: $e', 'SystemCleaner');
      return CleanupResult(
        fileCount: 0,
        freedSpace: 0,
        successCount: 0,
        failedCount: 1,
        cleanedTypes: [JunkType.recycleBin],
        startTime: startTime,
        endTime: DateTime.now(),
        errors: ['Failed to empty recycle bin: $e'],
      );
    }
  }

  // 鑾峰彇磁盘使用鎯呭喌
  Future<DiskUsage> getDiskUsage(String driveLetter) async {
    await _logManager.logInfo(
        'Getting disk usage for $driveLetter', 'SystemCleaner');
    try {
      final result = await Process.run(
        'wmic',
        [
          'logicaldisk',
          'where',
          'DeviceID="$driveLetter"',
          'get',
          'Size,FreeSpace',
          '/format:list'
        ],
        runInShell: true,
      );
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        final data = <String, int>{};
        for (final line in lines) {
          final parts = line.split('=');
          if (parts.length == 2) {
            final key = parts[0].trim();
            final value = int.tryParse(parts[1].trim()) ?? 0;
            data[key] = value;
          }
        }
        final totalSize = data['Size'] ?? 0;
        final freeSize = data['FreeSpace'] ?? 0;
        final usedSize = totalSize - freeSize;
        return DiskUsage(
          driveLetter: driveLetter,
          totalSize: totalSize,
          usedSize: usedSize,
          freeSize: freeSize,
        );
      } else {
        throw Exception('Failed to get disk usage: ${result.stderr}');
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get disk usage for $driveLetter: $e', 'SystemCleaner');
      return DiskUsage(
        driveLetter: driveLetter,
        totalSize: 0,
        usedSize: 0,
        freeSize: 0,
      );
    }
  }

  // 查找大文件
  Future<List<LargeFile>> findLargeFiles(String driveLetter,
      {int minSizeBytes = 100000000}) async {
    await _logManager.logInfo(
        'Finding large files on $driveLetter with min size: $minSizeBytes',
        'SystemCleaner');
    final List<LargeFile> largeFiles = [];
    try {
      // 使用PowerShell鍛戒护鏌壘澶枃浠
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "$driveLetter" -Recurse -File -ErrorAction SilentlyContinue | Where-Object { \$_.Length -gt $minSizeBytes } | Select-Object FullName,Name,Length,LastWriteTime | Format-List'
        ],
        runInShell: true,
      );
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final fileBlocks = output.split('\n\n');
        for (final block in fileBlocks) {
          if (block.trim().isEmpty) continue;
          final lines = block.split('\n');
          final fileData = <String, String>{};
          for (final line in lines) {
            final parts = line.split(':');
            if (parts.length > 1) {
              final key = parts[0].trim();
              final value = parts.sublist(1).join(':').trim();
              fileData[key] = value;
            }
          }
          final path = fileData['FullName'] ?? '';
          final name = fileData['Name'] ?? '';
          final sizeStr = fileData['Length'] ?? '0';
          final lastWriteTimeStr = fileData['LastWriteTime'] ?? '';
          if (path.isNotEmpty && name.isNotEmpty) {
            final size = int.tryParse(sizeStr) ?? 0;
            final lastWriteTime =
                DateTime.tryParse(lastWriteTimeStr) ?? DateTime.now();
            // 获取文件类型
            final fileExtension = path.split('.').last.toLowerCase();
            largeFiles.add(LargeFile(
              path: path,
              name: name,
              size: size,
              modifiedTime: lastWriteTime,
              fileType: fileExtension,
            ));
          }
        }
      }
      await _logManager.logInfo(
          'Found ${largeFiles.length} large files on $driveLetter',
          'SystemCleaner');
      return largeFiles;
    } catch (e) {
      await _logManager.logError(
          'Failed to find large files on $driveLetter: $e', 'SystemCleaner');
      return [];
    }
  }

  // 关闭系统清理模块
  Future<void> close() async {
    await _logManager.logInfo('Closing system cleaner...', 'SystemCleaner');
    await _logManager.logInfo(
        'System cleaner closed successfully', 'SystemCleaner');
  }
}
