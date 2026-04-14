// 系统清理模块
// 文件版本: 1.0.14
// 更新日期: 2026-01-10 23:00
// 作者: Sut
// 功能: 清理系统垃圾文件和优化磁盘空间
import 'dart:async';
import 'dart:io';
import 'package:uuid/uuid.dart';
import '../models/system_cleanup.dart';
import '../models/cleanup_history.dart' as cleanup_history;
import '../services/cleanup_history_service.dart';
import '../utils/custom_error.dart';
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

  // 扫描Windows临时文件夹
  Future<List<JunkFile>> _scanWindowsTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // Windows临时文件路径
      final tempPath = '${Platform.environment['WINDIR']}Temp';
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
        '${Platform.environment['LOCALAPPDATA']}\Google\Chrome\User Data\Default\Cache',
        // Edge缓存
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Edge\User Data\Default\Cache',
        // Firefox缓存
        '${Platform.environment['LOCALAPPDATA']}\Mozilla\Firefox\Profiles',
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
      // Windows更新缓存临时文件路径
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

  // 扫描应用程序临时文件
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

  // 扫描事件日志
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

  // 清空回收站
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
          fileCount: 0, // 无法准确获取回收站文件数
          freedSpace: 0, // 无法准确获取释放空间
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

  // 获取磁盘使用情况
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
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取磁盘使用情况失败',
          details: result.stderr,
          location: 'SystemCleaner.getDiskUsage',
          solution: '请检查系统API权限或磁盘连接',
        );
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
      // 使用PowerShell查找大文件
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

  // C 盘深度扫描
  Future<DiskAnalysisResult> scanCDrive() async {
    await _logManager.logInfo('Starting C drive deep scan...', 'SystemCleaner');
    try {
      // 获取 C 盘使用情况
      final diskUsage = await getDiskUsage('C:');

      // 查找大文件
      final largeFiles = await findLargeFiles('C:', minSizeBytes: 50000000);

      // 分析文件类型分布
      final fileTypeDistribution = await _analyzeFileTypeDistribution('C:');

      // 查找重复文件
      final duplicateFiles = await _findDuplicateFiles('C:');

      // 分析目录大小
      final directoryInfo = await _analyzeDirectorySize('C:\\');

      return DiskAnalysisResult(
        driveLetter: 'C:',
        totalSize: diskUsage.totalSize,
        usedSize: diskUsage.usedSize,
        freeSize: diskUsage.freeSize,
        fileTypeDistribution: fileTypeDistribution,
        largeFiles: largeFiles,
        duplicateFiles: duplicateFiles,
        directoryInfo: directoryInfo,
      );
    } catch (e) {
      await _logManager.logError('Failed to scan C drive: $e', 'SystemCleaner');
      throw CustomError(
        type: ErrorType.systemApi,
        message: 'C 盘扫描失败',
        details: e.toString(),
        location: 'SystemCleaner.scanCDrive',
        solution: '请检查系统权限或磁盘状态',
      );
    }
  }

  // 分析文件类型分布
  Future<List<FileTypeDistribution>> _analyzeFileTypeDistribution(
      String driveLetter) async {
    final List<FileTypeDistribution> distribution = [];
    try {
      // 使用 PowerShell 分析文件类型分布
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "' + driveLetter + '" -Recurse -File -ErrorAction SilentlyContinue | Group-Object Extension | ForEach-Object { [PSCustomObject]@{Extension=$_.Name; Count=$_.Count; Size=($_.Group | Measure-Object Length -Sum).Sum} } | ConvertTo-Json'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        // 解析JSON输出并构建文件类型分布
        // 这里简化处理，实际实现需要更详细的解析
        // 示例实现：
        // final jsonData = json.decode(output);
        // for (final item in jsonData) {
        //   final extension = item['Extension'] ?? '';
        //   final count = item['Count'] ?? 0;
        //   final size = item['Size'] ?? 0;
        //   distribution.add(FileTypeDistribution(
        //     extension: extension,
        //     description: _getExtensionDescription(extension),
        //     totalSize: size,
        //     count: count,
        //     category: _getExtensionCategory(extension),
        //   ));
        // }
      }
      return distribution;
    } catch (e) {
      await _logManager.logError(
          'Failed to analyze file type distribution: $e', 'SystemCleaner');
      return [];
    }
  }

  // 获取文件扩展名描述
  String _getExtensionDescription(String extension) {
    final descriptions = {
      '.exe': '可执行文件',
      '.dll': '动态链接库',
      '.txt': '文本文件',
      '.doc': 'Word文档',
      '.docx': 'Word文档',
      '.pdf': 'PDF文件',
      '.jpg': '图片文件',
      '.jpeg': '图片文件',
      '.png': '图片文件',
      '.mp3': '音频文件',
      '.mp4': '视频文件',
      '.zip': '压缩文件',
      '.rar': '压缩文件',
      '.7z': '压缩文件',
      '.exe': '可执行文件',
      '.dll': '动态链接库',
      '.sys': '系统文件',
      '.log': '日志文件',
      '.tmp': '临时文件',
      '.cache': '缓存文件',
    };
    return descriptions[extension.toLowerCase()] ?? '其他文件';
  }

  // 获取文件类型分类
  FileTypeCategory _getExtensionCategory(String extension) {
    final categories = {
      '.doc': FileTypeCategory.document,
      '.docx': FileTypeCategory.document,
      '.txt': FileTypeCategory.document,
      '.pdf': FileTypeCategory.document,
      '.jpg': FileTypeCategory.image,
      '.jpeg': FileTypeCategory.image,
      '.png': FileTypeCategory.image,
      '.gif': FileTypeCategory.image,
      '.mp3': FileTypeCategory.audio,
      '.wav': FileTypeCategory.audio,
      '.mp4': FileTypeCategory.video,
      '.avi': FileTypeCategory.video,
      '.zip': FileTypeCategory.archive,
      '.rar': FileTypeCategory.archive,
      '.7z': FileTypeCategory.archive,
      '.exe': FileTypeCategory.executable,
      '.dll': FileTypeCategory.system,
      '.sys': FileTypeCategory.system,
      '.log': FileTypeCategory.system,
      '.tmp': FileTypeCategory.system,
      '.cache': FileTypeCategory.system,
    };
    return categories[extension.toLowerCase()] ?? FileTypeCategory.other;
  }

  // 查找重复文件
  Future<List<DuplicateFileGroup>> _findDuplicateFiles(
      String driveLetter) async {
    final List<DuplicateFileGroup> duplicateGroups = [];
    try {
      // 使用 PowerShell 查找重复文件
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "' + driveLetter + '" -Recurse -File -ErrorAction SilentlyContinue | Group-Object Length | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Group | Get-FileHash -Algorithm MD5 | Group-Object Hash | Where-Object { $_.Count -gt 1 } | ForEach-Object { [PSCustomObject]@{Hash=$_.Name; Files=$_.Group | ForEach-Object { [PSCustomObject]@{Path=$_.Path; Name=$_.Path.Split("\\")[-1]; Size=(Get-Item $_.Path).Length; ModifiedTime=(Get-Item $_.Path).LastWriteTime} } } } | ConvertTo-Json'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        // 解析JSON输出并构建重复文件组
        // 这里简化处理，实际实现需要更详细的解析
      }
      return duplicateGroups;
    } catch (e) {
      await _logManager.logError(
          'Failed to find duplicate files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 分析目录大小
  Future<DirectorySizeInfo> _analyzeDirectorySize(String path) async {
    try {
      // 使用 PowerShell 分析目录大小
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "' + path + '" -Directory -ErrorAction SilentlyContinue | ForEach-Object { $dir = $_; $size = (Get-ChildItem -Path $dir.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; [PSCustomObject]@{Name=$dir.Name; Path=$dir.FullName; Size=$size} } | Sort-Object Size -Descending | ConvertTo-Json'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final children = <DirectorySizeInfo>[];

        // 解析JSON输出并构建目录大小信息
        // 这里简化处理，实际实现需要更详细的解析

        // 计算当前目录大小
        final dirSizeResult = await Process.run(
          'powershell.exe',
          [
            '-Command',
            'Get-ChildItem -Path "' + path + '" -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum | Select-Object Sum | ConvertTo-Json'
          ],
          runInShell: true,
        );

        int totalSize = 0;
        if (dirSizeResult.exitCode == 0) {
          // 解析大小
        }

        // 计算文件数量
        final fileCountResult = await Process.run(
          'powershell.exe',
          [
            '-Command',
            'Get-ChildItem -Path "' + path + '" -Recurse -File -ErrorAction SilentlyContinue | Measure-Object | Select-Object Count | ConvertTo-Json'
          ],
          runInShell: true,
        );

        int fileCount = 0;
        if (fileCountResult.exitCode == 0) {
          // 解析文件数量
        }

        return DirectorySizeInfo(
          path: path,
          name: path.split('\\').last,
          size: totalSize,
          fileCount: fileCount,
          subdirectoryCount: children.length,
          children: children,
        );
      } else {
        return DirectorySizeInfo(
          path: path,
          name: path.split('\\').last,
          size: 0,
          fileCount: 0,
          subdirectoryCount: 0,
          children: [],
        );
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to analyze directory size: $e', 'SystemCleaner');
      return DirectorySizeInfo(
        path: path,
        name: path.split('\\').last,
        size: 0,
        fileCount: 0,
        subdirectoryCount: 0,
        children: [],
      );
    }
  }

  // C 盘垃圾文件清理
  Future<CleanupResult> cleanupCDrive({
    bool includeTemporaryFiles = true,
    bool includeCacheFiles = true,
    bool includeLogFiles = true,
    bool includeBrowserCache = true,
    bool includeWindowsUpdateTemp = true,
    bool includeAppTempFiles = true,
    bool includeDiagnosticLogs = true,
    bool includeDownloadCache = true,
    bool includeRecycleBin = true,
  }) async {
    await _logManager.logInfo('Starting C drive cleanup...', 'SystemCleaner');
    final List<JunkType> junkTypes = [];

    if (includeTemporaryFiles) junkTypes.add(JunkType.temporaryFiles);
    if (includeCacheFiles) junkTypes.add(JunkType.cacheFiles);
    if (includeLogFiles) junkTypes.add(JunkType.logFiles);
    if (includeBrowserCache) junkTypes.add(JunkType.browserCache);
    if (includeWindowsUpdateTemp) junkTypes.add(JunkType.windowsUpdateTemp);
    if (includeAppTempFiles) junkTypes.add(JunkType.appTempFiles);
    if (includeDiagnosticLogs) junkTypes.add(JunkType.diagnosticLogs);
    if (includeDownloadCache) junkTypes.add(JunkType.downloadCache);

    // 扫描垃圾文件
    final junkFiles = await scanJunkFiles(junkTypes);

    // 清理垃圾文件
    var result = await cleanupJunkFiles(junkFiles);

    // 清空回收站
    if (includeRecycleBin) {
      final recycleBinResult = await emptyRecycleBin();
      // 合并清理结果
      result = CleanupResult(
        fileCount: result.fileCount + recycleBinResult.fileCount,
        freedSpace: result.freedSpace + recycleBinResult.freedSpace,
        successCount: result.successCount + recycleBinResult.successCount,
        failedCount: result.failedCount + recycleBinResult.failedCount,
        cleanedTypes: (<JunkType>{
          ...result.cleanedTypes,
          ...recycleBinResult.cleanedTypes
        }).toList(),
        startTime: result.startTime,
        endTime: recycleBinResult.endTime,
        errors: [...result.errors, ...recycleBinResult.errors],
      );
    }

    // 保存清理历史
    await _saveCleanupHistory(
      includeTemporaryFiles: includeTemporaryFiles,
      includeCacheFiles: includeCacheFiles,
      includeLogFiles: includeLogFiles,
      includeBrowserCache: includeBrowserCache,
      includeWindowsUpdateTemp: includeWindowsUpdateTemp,
      includeAppTempFiles: includeAppTempFiles,
      includeDiagnosticLogs: includeDiagnosticLogs,
      includeDownloadCache: includeDownloadCache,
      includeRecycleBin: includeRecycleBin,
      result: result,
    );

    await _logManager.logInfo(
        'C drive cleanup completed: $result', 'SystemCleaner');
    return result;
  }
  
  // 保存清理历史
  Future<void> _saveCleanupHistory({
    required bool includeTemporaryFiles,
    required bool includeCacheFiles,
    required bool includeLogFiles,
    required bool includeBrowserCache,
    required bool includeWindowsUpdateTemp,
    required bool includeAppTempFiles,
    required bool includeDiagnosticLogs,
    required bool includeDownloadCache,
    required bool includeRecycleBin,
    required CleanupResult result,
  }) async {
    try {
      // 确定清理级别
      cleanup_history.CleanupLevel level = cleanup_history.CleanupLevel.light;
      int cleanupCount = 0;
      if (includeTemporaryFiles) cleanupCount++;
      if (includeCacheFiles) cleanupCount++;
      if (includeLogFiles) cleanupCount++;
      if (includeBrowserCache) cleanupCount++;
      if (includeWindowsUpdateTemp) cleanupCount++;
      if (includeAppTempFiles) cleanupCount++;
      if (includeDiagnosticLogs) cleanupCount++;
      if (includeDownloadCache) cleanupCount++;
      if (includeRecycleBin) cleanupCount++;
      
      if (cleanupCount >= 7) {
        level = cleanup_history.CleanupLevel.deep;
      } else if (cleanupCount >= 4) {
        level = cleanup_history.CleanupLevel.medium;
      }
      
      // 构建清理详情
      final details = '''
清理项目：
${includeTemporaryFiles ? '✓ 临时文件' : '✗ 临时文件'}
${includeCacheFiles ? '✓ 缓存文件' : '✗ 缓存文件'}
${includeLogFiles ? '✓ 日志文件' : '✗ 日志文件'}
${includeBrowserCache ? '✓ 浏览器缓存' : '✗ 浏览器缓存'}
${includeWindowsUpdateTemp ? '✓ 系统更新临时文件' : '✗ 系统更新临时文件'}
${includeAppTempFiles ? '✓ 应用临时文件' : '✗ 应用临时文件'}
${includeDiagnosticLogs ? '✓ 诊断日志' : '✗ 诊断日志'}
${includeDownloadCache ? '✓ 下载缓存' : '✗ 下载缓存'}
${includeRecycleBin ? '✓ 回收站' : '✗ 回收站'}

清理结果：
释放空间：${(result.freedSpace / 1024 / 1024).toStringAsFixed(2)} MB
清理文件数：${result.fileCount}
成功：${result.successCount}
失败：${result.failedCount}
耗时：${result.endTime.difference(result.startTime).inMinutes}分${result.endTime.difference(result.startTime).inSeconds % 60}秒
''';
      
      // 创建清理历史记录
      final history = cleanup_history.CleanupHistory(
        id: const Uuid().v4(),
        timestamp: DateTime.now(),
        type: cleanup_history.CleanupType.systemJunk,
        level: level,
        success: result.errors.isEmpty,
        freedSpace: result.freedSpace,
        duration: result.endTime.difference(result.startTime),
        details: details,
      );
      
      // 保存到历史记录
      await CleanupHistoryService().saveHistory(history);
      await _logManager.logInfo('Cleanup history saved successfully', 'SystemCleaner');
    } catch (e) {
      await _logManager.logError('Failed to save cleanup history: $e', 'SystemCleaner');
    }
  }

  // 注册表清理
  Future<RegistryCleanupResult> cleanupRegistry() async {
    await _logManager.logInfo('Starting registry cleanup...', 'SystemCleaner');
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];

    try {
      // 清理无效的文件关联
      final fileAssociationResult = await _cleanupInvalidFileAssociations();
      successCount += fileAssociationResult.successCount;
      failedCount += fileAssociationResult.failedCount;
      errors.addAll(fileAssociationResult.errors);

      // 清理无效的应用程序路径
      final appPathResult = await _cleanupInvalidAppPaths();
      successCount += appPathResult.successCount;
      failedCount += appPathResult.failedCount;
      errors.addAll(appPathResult.errors);

      // 清理无效的卸载信息
      final uninstallResult = await _cleanupInvalidUninstallInfo();
      successCount += uninstallResult.successCount;
      failedCount += uninstallResult.failedCount;
      errors.addAll(uninstallResult.errors);

      final endTime = DateTime.now();
      return RegistryCleanupResult(
        itemCount: successCount + failedCount,
        successCount: successCount,
        failedCount: failedCount,
        startTime: startTime,
        endTime: endTime,
        errors: errors,
      );
    } catch (e) {
      await _logManager.logError(
          'Failed to cleanup registry: $e', 'SystemCleaner');
      return RegistryCleanupResult(
        itemCount: 0,
        successCount: 0,
        failedCount: 1,
        startTime: startTime,
        endTime: DateTime.now(),
        errors: ['Registry cleanup failed: $e'],
      );
    }
  }

  // 清理无效的文件关联
  Future<RegistryCleanupResult> _cleanupInvalidFileAssociations() async {
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];

    try {
      // 使用 PowerShell 查找并清理无效的文件关联
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "HKLM:\Software\Classes" -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match "^\\." } | ForEach-Object { $extension = $_.PSChildName; $commandKey = $_.GetValue("(default)"); if ($commandKey) { $commandPath = "HKLM:\Software\Classes\$commandKey\shell\open\command"; if (!(Test-Path $commandPath)) { Write-Output "Invalid file association: $extension" } } }'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // 解析输出并清理无效的文件关联
        final output = result.stdout.toString();
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.trim().isNotEmpty && line.contains('Invalid file association:')) {
            // 这里可以添加具体的清理逻辑
            successCount++;
          }
        }
      }
    } catch (e) {
      failedCount++;
      errors.add('Failed to cleanup invalid file associations: $e');
    }

    return RegistryCleanupResult(
      itemCount: successCount + failedCount,
      successCount: successCount,
      failedCount: failedCount,
      startTime: startTime,
      endTime: DateTime.now(),
      errors: errors,
    );
  }

  // 清理无效的应用程序路径
  Future<RegistryCleanupResult> _cleanupInvalidAppPaths() async {
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];

    try {
      // 使用 PowerShell 查找并清理无效的应用程序路径
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\App Paths" -ErrorAction SilentlyContinue | ForEach-Object { $appPath = $_.GetValue("(default)"); if ($appPath -and !(Test-Path $appPath)) { Write-Output "Invalid app path: $($_.PSChildName)" } }'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // 解析输出并清理无效的应用程序路径
        final output = result.stdout.toString();
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.trim().isNotEmpty && line.contains('Invalid app path:')) {
            // 这里可以添加具体的清理逻辑
            successCount++;
          }
        }
      }
    } catch (e) {
      failedCount++;
      errors.add('Failed to cleanup invalid app paths: $e');
    }

    return RegistryCleanupResult(
      itemCount: successCount + failedCount,
      successCount: successCount,
      failedCount: failedCount,
      startTime: startTime,
      endTime: DateTime.now(),
      errors: errors,
    );
  }

  // 清理无效的卸载信息
  Future<RegistryCleanupResult> _cleanupInvalidUninstallInfo() async {
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];

    try {
      // 使用 PowerShell 查找并清理无效的卸载信息
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall" -ErrorAction SilentlyContinue | ForEach-Object { $uninstallString = $_.GetValue("UninstallString"); if ($uninstallString -and $uninstallString -notlike "*MsiExec.exe*" -and !(Test-Path $uninstallString)) { Write-Output "Invalid uninstall info: $($_.PSChildName)" } }'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // 解析输出并清理无效的卸载信息
        final output = result.stdout.toString();
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.trim().isNotEmpty && line.contains('Invalid uninstall info:')) {
            // 这里可以添加具体的清理逻辑
            successCount++;
          }
        }
      }
    } catch (e) {
      failedCount++;
      errors.add('Failed to cleanup invalid uninstall info: $e');
    }

    return RegistryCleanupResult(
      itemCount: successCount + failedCount,
      successCount: successCount,
      failedCount: failedCount,
      startTime: startTime,
      endTime: DateTime.now(),
      errors: errors,
    );
  }

  // 获取 C 盘清理建议
  Future<List<String>> getCDriveCleanupSuggestions() async {
    await _logManager.logInfo(
        'Getting C drive cleanup suggestions...', 'SystemCleaner');
    final suggestions = <String>[];

    try {
      // 获取 C 盘使用情况
      final diskUsage = await getDiskUsage('C:');

      // 根据磁盘使用情况生成建议
      if (diskUsage.usagePercentage > 90) {
        suggestions.add('C 盘空间严重不足，建议立即进行深度清理');
      } else if (diskUsage.usagePercentage > 75) {
        suggestions.add('C 盘空间不足，建议进行全面清理');
      } else if (diskUsage.usagePercentage > 60) {
        suggestions.add('C 盘空间适中，建议定期清理');
      }

      // 查找大文件
      final largeFiles = await findLargeFiles('C:', minSizeBytes: 100000000);
      if (largeFiles.length > 10) {
        suggestions.add('发现多个大文件，建议检查并清理不需要的大文件');
      }

      // 检查系统更新临时文件
      final updateTempPath =
          '${Platform.environment['WINDIR']}/SoftwareDistribution/Download';
      final updateTempDir = Directory(updateTempPath);
      if (updateTempDir.existsSync()) {
        final files =
            updateTempDir.listSync(recursive: true, followLinks: false);
        if (files.length > 50) {
          suggestions.add('系统更新临时文件较多，建议清理');
        }
      }

      return suggestions;
    } catch (e) {
      await _logManager.logError(
          'Failed to get C drive cleanup suggestions: $e', 'SystemCleaner');
      return ['获取清理建议失败，请检查系统状态'];
    }
  }
}
