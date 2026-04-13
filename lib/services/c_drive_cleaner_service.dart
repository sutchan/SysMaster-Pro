// lib/services/c_drive_cleaner_service.dart v1.0.14
import 'dart:async';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import '../models/system_cleanup.dart';
import '../models/cleanup_history.dart' as cleanup_history_model;
import '../services/cleanup_history_service.dart';
import '../modules/log_manager.dart';
import '../utils/custom_error.dart';

// C盘清理服务类
class CDriveCleanerService {
  // 单例模式实现
  static final CDriveCleanerService _instance = CDriveCleanerService._internal();
  factory CDriveCleanerService() => _instance;
  CDriveCleanerService._internal();
  
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  
  // 清理进度回调
  void Function(double)? _cleanupProgressCallback;
  
  // 初始化 C 盘清理服务
  Future<void> initialize() async {
    await _logManager.logInfo('Initializing C drive cleaner service...', 'CDriveCleanerService');
    await _logManager.logInfo('C drive cleaner service initialized successfully', 'CDriveCleanerService');
  }
  
  // 设置清理进度回调
  void setProgressCallback(void Function(double) callback) {
    _cleanupProgressCallback = callback;
  }
  
  // 扫描 C 盘冗余文件
  Future<CDriveScanResult> scanCDrive() async {
    await _logManager.logInfo('Starting C drive scan...', 'CDriveCleanerService');
    final startTime = DateTime.now();
    
    try {
      // 扫描各类冗余文件
      final tempFiles = await _scanTemporaryFiles();
      final cacheFiles = await _scanCacheFiles();
      final logFiles = await _scanLogFiles();
      final browserCache = await _scanBrowserCache();
      final windowsUpdateTemp = await _scanWindowsUpdateTemp();
      final appTempFiles = await _scanAppTempFiles();
      final largeFiles = await _scanLargeFiles();
      final duplicateFiles = await _scanDuplicateFiles();
      final recycleBinInfo = await _getRecycleBinInfo();
      
      // 计算总大小
      final totalJunkSize = (tempFiles.fold(0, (sum, file) => sum + file.size) +
                          cacheFiles.fold(0, (sum, file) => sum + file.size) +
                          logFiles.fold(0, (sum, file) => sum + file.size) +
                          browserCache.fold(0, (sum, file) => sum + file.size) +
                          windowsUpdateTemp.fold(0, (sum, file) => sum + file.size) +
                          appTempFiles.fold(0, (sum, file) => sum + file.size)).toInt();
      
      final result = CDriveScanResult(
        tempFiles: tempFiles,
        cacheFiles: cacheFiles,
        logFiles: logFiles,
        browserCache: browserCache,
        windowsUpdateTemp: windowsUpdateTemp,
        appTempFiles: appTempFiles,
        largeFiles: largeFiles,
        duplicateFiles: duplicateFiles,
        recycleBinSize: recycleBinInfo.size,
        totalJunkSize: totalJunkSize,
        totalFiles: tempFiles.length + cacheFiles.length + logFiles.length +
                   browserCache.length + windowsUpdateTemp.length + appTempFiles.length,
        scanTime: DateTime.now().difference(startTime),
      );
      
      await _logManager.logInfo('C drive scan completed. Found ${result.totalFiles} files, ${result.totalJunkSize ~/ (1024 * 1024)} MB junk', 'CDriveCleanerService');
      return result;
    } catch (e) {
      await _logManager.logError('Failed to scan C drive: $e', 'CDriveCleanerService');
      return CDriveScanResult(
        tempFiles: [],
        cacheFiles: [],
        logFiles: [],
        browserCache: [],
        windowsUpdateTemp: [],
        appTempFiles: [],
        largeFiles: [],
        duplicateFiles: [],
        recycleBinSize: 0,
        totalJunkSize: 0,
        totalFiles: 0,
        scanTime: DateTime.now().difference(startTime),
      );
    }
  }
  
  // 扫描临时文件
  Future<List<JunkFile>> _scanTemporaryFiles() async {
    final List<JunkFile> files = [];
    try {
      // Windows 临时文件夹
      final tempPaths = [
        '${Platform.environment['WINDIR']}Temp',
        Platform.environment['TEMP'] ?? '',
        '${Platform.environment['LOCALAPPDATA']}Temp',
      ];
      
      for (final path in tempPaths) {
        if (path.isEmpty) continue;
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final stat = await file.stat();
                // 只清理30天前的文件
                if (stat.modified.isBefore(DateTime.now().subtract(Duration(days: 30)))) {
                  files.add(JunkFile(
                    path: file.path,
                    name: file.uri.pathSegments.last,
                    size: stat.size,
                    type: JunkType.temporaryFiles,
                    lastModified: stat.modified,
                  ));
                }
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
      await _logManager.logError('Failed to scan temporary files: $e', 'CDriveCleanerService');
      return [];
    }
  }
  
  // 扫描缓存文件
  Future<List<JunkFile>> _scanCacheFiles() async {
    final List<JunkFile> files = [];
    try {
      // 常见缓存目录
      final cachePaths = [
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Windows\INetCache',
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Windows\Explorer',
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Windows\Caches',
      ];
      
      for (final path in cachePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final stat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.cacheFiles,
                  lastModified: stat.modified,
                ));
              } catch (e) {
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError('Failed to scan cache files: $e', 'CDriveCleanerService');
      return [];
    }
  }
  
  // 扫描日志文件
  Future<List<JunkFile>> _scanLogFiles() async {
    final List<JunkFile> files = [];
    try {
      // 常见日志目录
      final logPaths = [
        '${Platform.environment['WINDIR']}Logs',
        '${Platform.environment['PROGRAMDATA']}MicrosoftWindowsWERReportArchive',
        '${Platform.environment['WINDIR']}System32LogFiles',
      ];
      
      for (final path in logPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(recursive: true, followLinks: false)) {
            if (file is File && file.path.toLowerCase().endsWith('.log')) {
              try {
                final stat = await file.stat();
                // 只清理7天前的日志
                if (stat.modified.isBefore(DateTime.now().subtract(Duration(days: 7)))) {
                  files.add(JunkFile(
                    path: file.path,
                    name: file.uri.pathSegments.last,
                    size: stat.size,
                    type: JunkType.logFiles,
                    lastModified: stat.modified,
                  ));
                }
              } catch (e) {
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError('Failed to scan log files: $e', 'CDriveCleanerService');
      return [];
    }
  }
  
  // 扫描浏览器缓存
  Future<List<JunkFile>> _scanBrowserCache() async {
    final List<JunkFile> files = [];
    try {
      // 常见浏览器缓存目录
      final browserPaths = [
        // Chrome
        '${Platform.environment['LOCALAPPDATA']}\Google\Chrome\User Data\Default\Cache',
        '${Platform.environment['LOCALAPPDATA']}\Google\Chrome\User Data\Default\Code Cache',
        // Edge
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Edge\User Data\Default\Cache',
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Edge\User Data\Default\Code Cache',
        // Firefox
        '${Platform.environment['APPDATA']}\Mozilla\Firefox\Profiles',
      ];
      
      for (final path in browserPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final stat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.browserCache,
                  lastModified: stat.modified,
                ));
              } catch (e) {
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError('Failed to scan browser cache: $e', 'CDriveCleanerService');
      return [];
    }
  }
  
  // 扫描系统更新临时文件
  Future<List<JunkFile>> _scanWindowsUpdateTemp() async {
    final List<JunkFile> files = [];
    try {
      // Windows 更新缓存
      final updatePath = '${Platform.environment['WINDIR']}SoftwareDistributionDownload';
      final dir = Directory(updatePath);
      if (dir.existsSync()) {
        await for (final file in dir.list(recursive: true, followLinks: false)) {
          if (file is File) {
            try {
              final stat = await file.stat();
              files.add(JunkFile(
                path: file.path,
                name: file.uri.pathSegments.last,
                size: stat.size,
                type: JunkType.windowsUpdateTemp,
                lastModified: stat.modified,
              ));
            } catch (e) {
              continue;
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError('Failed to scan Windows update temp files: $e', 'CDriveCleanerService');
      return [];
    }
  }
  
  // 扫描应用程序临时文件
  Future<List<JunkFile>> _scanAppTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // 应用程序临时文件
      final appTempPaths = [
        '${Platform.environment['LOCALAPPDATA']}Temp',
        '${Platform.environment['APPDATA']}Temp',
      ];
      
      for (final path in appTempPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final stat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.appTempFiles,
                  lastModified: stat.modified,
                ));
              } catch (e) {
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError('Failed to scan app temp files: $e', 'CDriveCleanerService');
      return [];
    }
  }
  
  // 扫描大文件
  Future<List<LargeFile>> _scanLargeFiles() async {
    final List<LargeFile> files = [];
    try {
      // 使用 PowerShell 查找大文件（100MB 以上）
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          r'Get-ChildItem -Path "C:" -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Length -gt 104857600 } | Select-Object FullName,Name,Length,LastWriteTime | Format-List'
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
            final lastWriteTime = DateTime.tryParse(lastWriteTimeStr) ?? DateTime.now();
            final extension = path.split('.').last.toLowerCase();
            
            files.add(LargeFile(
              path: path,
              name: name,
              size: size,
              modifiedTime: lastWriteTime,
              fileType: extension,
            ));
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError('Failed to scan large files: $e', 'CDriveCleanerService');
      return [];
    }
  }
  
  // 计算文件哈希
  Future<String> _calculateFileHash(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final digest = await _calculateMd5(bytes);
      return digest;
    } catch (e) {
      return '';
    }
  }
  
  // 计算 MD5 哈希
  Future<String> _calculateMd5(List<int> bytes) async {
    try {
      final digest = md5.convert(bytes);
      return digest.toString();
    } catch (e) {
      return '';
    }
  }
  
  // 扫描重复文件
  Future<List<DuplicateFileGroup>> _scanDuplicateFiles() async {
    final List<DuplicateFileGroup> duplicateGroups = [];
    final Map<String, List<LargeFile>> fileGroups = {};
    
    try {
      // 定义要扫描的目录
      final scanPaths = [
        '${Platform.environment['USERPROFILE']}\Documents',
        '${Platform.environment['USERPROFILE']}\Downloads',
        '${Platform.environment['USERPROFILE']}\Pictures',
        '${Platform.environment['USERPROFILE']}\Music',
        '${Platform.environment['USERPROFILE']}\Videos',
      ];
      
      for (final path in scanPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File) {
              try {
                final stat = await entity.stat();
                // 只扫描大于 1MB 的文件
                if (stat.size > 1024 * 1024) {
                  final hash = await _calculateFileHash(entity);
                  if (hash.isNotEmpty) {
                    final key = '$hash-${stat.size}';
                    final extension = entity.path.split('.').last.toLowerCase();
                    final fileList = fileGroups.putIfAbsent(key, () => []);
                    fileList.add(LargeFile(
                      path: entity.path,
                      name: entity.uri.pathSegments.last,
                      size: stat.size,
                      modifiedTime: stat.modified,
                      fileType: extension,
                    ));
                  }
                }
              } catch (e) {
                // 跳过无法访问的文件
                continue;
              }
            }
          }
        }
      }
      
      // 找出有多个文件的组
      for (final entry in fileGroups.entries) {
        if (entry.value.length > 1) {
          final parts = entry.key.split('-');
          final hash = parts[0];
          final size = int.tryParse(parts[1]) ?? 0;
          
          duplicateGroups.add(DuplicateFileGroup(
            hash: hash,
            size: size,
            files: entry.value,
          ));
        }
      }
      
      await _logManager.logInfo('Found ${duplicateGroups.length} duplicate file groups', 'CDriveCleanerService');
      return duplicateGroups;
    } catch (e) {
      await _logManager.logError('Failed to scan duplicate files: $e', 'CDriveCleanerService');
      return [];
    }
  }
  
  // 获取回收站信息
  Future<RecycleBinInfo> _getRecycleBinInfo() async {
    try {
      // 使用 PowerShell 获取回收站大小
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'recycleBin = New-Object -ComObject Shell.Application; folder = recycleBin.NameSpace(0xA); size = 0; foreach (item in folder.Items()) { size += item.Size }; size'
        ],
        runInShell: true,
      );
      
      if (result.exitCode == 0) {
        final sizeStr = result.stdout.toString().trim();
        final size = int.tryParse(sizeStr) ?? 0;
        return RecycleBinInfo(size: size);
      }
      return RecycleBinInfo(size: 0);
    } catch (e) {
      await _logManager.logError('Failed to get recycle bin info: $e', 'CDriveCleanerService');
      return RecycleBinInfo(size: 0);
    }
  }
  
  // 清理 C 盘文件
  Future<CDriveCleanupResult> cleanupCDrive(CDriveCleanupOptions options) async {
    await _logManager.logInfo('Starting C drive cleanup with options: $options', 'CDriveCleanerService');
    final startTime = DateTime.now();
    
    int totalFreedSpace = 0;
    int totalFilesCleaned = 0;
    int totalFailed = 0;
    final errors = <String>[];
    
    try {
      // 清理临时文件
      if (options.cleanTempFiles && options.tempFiles.isNotEmpty) {
        final tempResult = await _cleanupFiles(options.tempFiles);
        totalFreedSpace += tempResult.freedSpace;
        totalFilesCleaned += tempResult.successCount;
        totalFailed += tempResult.failedCount;
        errors.addAll(tempResult.errors);
      }
      
      // 清理缓存文件
      if (options.cleanCacheFiles && options.cacheFiles.isNotEmpty) {
        final cacheResult = await _cleanupFiles(options.cacheFiles);
        totalFreedSpace += cacheResult.freedSpace;
        totalFilesCleaned += cacheResult.successCount;
        totalFailed += cacheResult.failedCount;
        errors.addAll(cacheResult.errors);
      }
      
      // 清理日志文件
      if (options.cleanLogFiles && options.logFiles.isNotEmpty) {
        final logResult = await _cleanupFiles(options.logFiles);
        totalFreedSpace += logResult.freedSpace;
        totalFilesCleaned += logResult.successCount;
        totalFailed += logResult.failedCount;
        errors.addAll(logResult.errors);
      }
      
      // 清理浏览器缓存
      if (options.cleanBrowserCache && options.browserCache.isNotEmpty) {
        final browserResult = await _cleanupFiles(options.browserCache);
        totalFreedSpace += browserResult.freedSpace;
        totalFilesCleaned += browserResult.successCount;
        totalFailed += browserResult.failedCount;
        errors.addAll(browserResult.errors);
      }
      
      // 清理系统更新临时文件
      if (options.cleanWindowsUpdateTemp && options.windowsUpdateTemp.isNotEmpty) {
        final updateResult = await _cleanupFiles(options.windowsUpdateTemp);
        totalFreedSpace += updateResult.freedSpace;
        totalFilesCleaned += updateResult.successCount;
        totalFailed += updateResult.failedCount;
        errors.addAll(updateResult.errors);
      }
      
      // 清理应用临时文件
      if (options.cleanAppTempFiles && options.appTempFiles.isNotEmpty) {
        final appTempResult = await _cleanupFiles(options.appTempFiles);
        totalFreedSpace += appTempResult.freedSpace;
        totalFilesCleaned += appTempResult.successCount;
        totalFailed += appTempResult.failedCount;
        errors.addAll(appTempResult.errors);
      }
      
      // 清理指定的大文件
      if (options.cleanLargeFiles && options.largeFiles.isNotEmpty) {
        final largeFileResult = await _cleanupLargeFiles(options.largeFiles);
        totalFreedSpace += largeFileResult.freedSpace;
        totalFilesCleaned += largeFileResult.successCount;
        totalFailed += largeFileResult.failedCount;
        errors.addAll(largeFileResult.errors);
      }
      
      // 清理重复文件（保留一个，删除其他）
      if (options.cleanDuplicateFiles && options.duplicateFiles.isNotEmpty) {
        final duplicateResult = await _cleanupDuplicateFiles(options.duplicateFiles);
        totalFreedSpace += duplicateResult.freedSpace;
        totalFilesCleaned += duplicateResult.successCount;
        totalFailed += duplicateResult.failedCount;
        errors.addAll(duplicateResult.errors);
      }
      
      // 清空回收站
      if (options.emptyRecycleBin) {
        final recycleResult = await _emptyRecycleBin();
        totalFreedSpace += recycleResult.freedSpace;
        totalFilesCleaned += recycleResult.successCount;
        totalFailed += recycleResult.failedCount;
        errors.addAll(recycleResult.errors);
      }
      
      final cleanupTime = DateTime.now().difference(startTime);
      final result = CDriveCleanupResult(
        totalFreedSpace: totalFreedSpace,
        totalFilesCleaned: totalFilesCleaned,
        totalFailed: totalFailed,
        errors: errors,
        cleanupTime: cleanupTime,
      );
      
      // 保存清理历史
      await _saveCleanupHistory(options, result);
      
      await _logManager.logInfo('C drive cleanup completed. Freed ${totalFreedSpace ~/ (1024 * 1024)} MB', 'CDriveCleanerService');
      return result;
    } catch (e) {
      final cleanupTime = DateTime.now().difference(startTime);
      await _logManager.logError('Failed to cleanup C drive: $e', 'CDriveCleanerService');
      
      final result = CDriveCleanupResult(
        totalFreedSpace: totalFreedSpace,
        totalFilesCleaned: totalFilesCleaned,
        totalFailed: totalFailed,
        errors: [...errors, 'Cleanup failed with error: $e'],
        cleanupTime: cleanupTime,
      );
      
      // 保存清理历史（即使失败）
      await _saveCleanupHistory(options, result);
      
      return result;
    }
  }
  
  // 保存清理历史
  Future<void> _saveCleanupHistory(CDriveCleanupOptions options, CDriveCleanupResult result) async {
    try {
      // 确定清理级别
      cleanup_history_model.CleanupLevel level = cleanup_history_model.CleanupLevel.light;
      int cleanupCount = 0;
      if (options.cleanTempFiles) cleanupCount++;
      if (options.cleanCacheFiles) cleanupCount++;
      if (options.cleanLogFiles) cleanupCount++;
      if (options.cleanBrowserCache) cleanupCount++;
      if (options.cleanWindowsUpdateTemp) cleanupCount++;
      if (options.cleanAppTempFiles) cleanupCount++;
      if (options.cleanLargeFiles) cleanupCount++;
      if (options.cleanDuplicateFiles) cleanupCount++;
      if (options.emptyRecycleBin) cleanupCount++;
      
      if (cleanupCount >= 7) {
        level = cleanup_history_model.CleanupLevel.deep;
      } else if (cleanupCount >= 4) {
        level = cleanup_history_model.CleanupLevel.medium;
      }
      
      // 构建清理详情
      final details = '''
清理项目：
${options.cleanTempFiles ? '✓ 临时文件' : '✗ 临时文件'}
${options.cleanCacheFiles ? '✓ 缓存文件' : '✗ 缓存文件'}
${options.cleanLogFiles ? '✓ 日志文件' : '✗ 日志文件'}
${options.cleanBrowserCache ? '✓ 浏览器缓存' : '✗ 浏览器缓存'}
${options.cleanWindowsUpdateTemp ? '✓ 系统更新临时文件' : '✗ 系统更新临时文件'}
${options.cleanAppTempFiles ? '✓ 应用临时文件' : '✗ 应用临时文件'}
${options.cleanLargeFiles ? '✓ 大文件' : '✗ 大文件'}
${options.cleanDuplicateFiles ? '✓ 重复文件' : '✗ 重复文件'}
${options.emptyRecycleBin ? '✓ 回收站' : '✗ 回收站'}

清理结果：
释放空间：${result.freedSpaceString}
清理文件数：${result.totalFilesCleaned}
失败文件数：${result.totalFailed}
耗时：${result.cleanupTime.inMinutes}分${result.cleanupTime.inSeconds % 60}秒
''';
      
      // 创建清理历史记录
      final history = cleanup_history_model.CleanupHistory(
        id: Uuid().v4(),
        timestamp: DateTime.now(),
        type: cleanup_history_model.CleanupType.systemJunk,
        level: level,
        success: result.errors.isEmpty,
        freedSpace: result.totalFreedSpace,
        duration: result.cleanupTime,
        details: details,
      );
      
      // 保存到历史记录
      await CleanupHistoryService().saveHistory(history);
      await _logManager.logInfo('Cleanup history saved successfully', 'CDriveCleanerService');
    } catch (e) {
      await _logManager.logError('Failed to save cleanup history: $e', 'CDriveCleanerService');
    }
  }
  
  // 清理文件
  Future<CleanupBatchResult> _cleanupFiles(List<JunkFile> files) async {
    int freedSpace = 0;
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];
    
    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      // 更新进度
      _cleanupProgressCallback?.call((i + 1) / files.length);
      
      try {
        final fileObj = File(file.path);
        if (fileObj.existsSync()) {
          final stat = await fileObj.stat();
          await fileObj.delete();
          freedSpace += stat.size;
          successCount++;
        }
      } catch (e) {
        failedCount++;
        errors.add('Failed to delete ${file.path}: $e');
      }
    }
    
    return CleanupBatchResult(
      freedSpace: freedSpace,
      successCount: successCount,
      failedCount: failedCount,
      errors: errors,
    );
  }
  
  // 清理大文件
  Future<CleanupBatchResult> _cleanupLargeFiles(List<LargeFile> files) async {
    int freedSpace = 0;
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];
    
    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      // 更新进度
      _cleanupProgressCallback?.call((i + 1) / files.length);
      
      try {
        final fileObj = File(file.path);
        if (fileObj.existsSync()) {
          await fileObj.delete();
          freedSpace += file.size;
          successCount++;
        }
      } catch (e) {
        failedCount++;
        errors.add('Failed to delete ${file.path}: $e');
      }
    }
    
    return CleanupBatchResult(
      freedSpace: freedSpace,
      successCount: successCount,
      failedCount: failedCount,
      errors: errors,
    );
  }
  
  // 清理重复文件（保留一个，删除其他）
  Future<CleanupBatchResult> _cleanupDuplicateFiles(List<DuplicateFileGroup> groups) async {
    int freedSpace = 0;
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];
    
    int totalFiles = groups.fold(0, (sum, group) => sum + group.files.length - 1);
    int processedFiles = 0;
    
    for (final group in groups) {
      // 保留第一个文件，删除其他文件
      for (var i = 1; i < group.files.length; i++) {
        final file = group.files[i];
        // 更新进度
        processedFiles++;
        _cleanupProgressCallback?.call(processedFiles / totalFiles);
        
        try {
          final fileObj = File(file.path);
          if (fileObj.existsSync()) {
            await fileObj.delete();
            freedSpace += file.size;
            successCount++;
          }
        } catch (e) {
          failedCount++;
          errors.add('Failed to delete duplicate file ${file.path}: $e');
        }
      }
    }
    
    return CleanupBatchResult(
      freedSpace: freedSpace,
      successCount: successCount,
      failedCount: failedCount,
      errors: errors,
    );
  }
  
  // 清空回收站
  Future<CleanupBatchResult> _emptyRecycleBin() async {
    try {
      final result = await Process.run(
        'powershell.exe',
        ['-Command', 'Clear-RecycleBin -Force -ErrorAction SilentlyContinue'],
        runInShell: true,
      );
      
      if (result.exitCode == 0) {
        return CleanupBatchResult(
          freedSpace: 0, // 无法准确获取释放空间
          successCount: 1,
          failedCount: 0,
          errors: [],
        );
      } else {
        return CleanupBatchResult(
          freedSpace: 0,
          successCount: 0,
          failedCount: 1,
          errors: ['Failed to empty recycle bin'],
        );
      }
    } catch (e) {
      return CleanupBatchResult(
        freedSpace: 0,
        successCount: 0,
        failedCount: 1,
        errors: ['Failed to empty recycle bin: $e'],
      );
    }
  }
  
  // 获取 C 盘使用情况
  Future<DiskUsage> getCDriveUsage() async {
    try {
      final result = await Process.run(
        'wmic',
        [
          'logicaldisk',
          'where',
          'DeviceID="C:"',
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
          driveLetter: 'C:',
          totalSize: totalSize,
          usedSize: usedSize,
          freeSize: freeSize,
        );
      } else {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取 C 盘使用情况失败',
          details: result.stderr,
          location: 'CDriveCleanerService.getCDriveUsage',
          solution: '请检查系统API权限',
        );
      }
    } catch (e) {
      await _logManager.logError('Failed to get C drive usage: $e', 'CDriveCleanerService');
      return DiskUsage(
        driveLetter: 'C:',
        totalSize: 0,
        usedSize: 0,
        freeSize: 0,
      );
    }
  }
  
  // 关闭服务
  Future<void> close() async {
    await _logManager.logInfo('Closing C drive cleaner service...', 'CDriveCleanerService');
    await _logManager.logInfo('C drive cleaner service closed successfully', 'CDriveCleanerService');
  }
}

// C盘扫描结果类
class CDriveScanResult {
  final List<JunkFile> tempFiles;
  final List<JunkFile> cacheFiles;
  final List<JunkFile> logFiles;
  final List<JunkFile> browserCache;
  final List<JunkFile> windowsUpdateTemp;
  final List<JunkFile> appTempFiles;
  final List<LargeFile> largeFiles;
  final List<DuplicateFileGroup> duplicateFiles;
  final int recycleBinSize;
  final int totalJunkSize;
  final int totalFiles;
  final Duration scanTime;
  
  CDriveScanResult({
    required this.tempFiles,
    required this.cacheFiles,
    required this.logFiles,
    required this.browserCache,
    required this.windowsUpdateTemp,
    required this.appTempFiles,
    required this.largeFiles,
    required this.duplicateFiles,
    required this.recycleBinSize,
    required this.totalJunkSize,
    required this.totalFiles,
    required this.scanTime,
  });
  
  // 获取各类型文件大小
  int get tempFilesSize => tempFiles.fold(0, (sum, file) => sum + file.size);
  int get cacheFilesSize => cacheFiles.fold(0, (sum, file) => sum + file.size);
  int get logFilesSize => logFiles.fold(0, (sum, file) => sum + file.size);
  int get browserCacheSize => browserCache.fold(0, (sum, file) => sum + file.size);
  int get windowsUpdateTempSize => windowsUpdateTemp.fold(0, (sum, file) => sum + file.size);
  int get appTempFilesSize => appTempFiles.fold(0, (sum, file) => sum + file.size);
  int get largeFilesSize => largeFiles.fold(0, (sum, file) => sum + file.size);
  int get duplicateFilesSize => duplicateFiles.fold(0, (sum, group) => sum + (group.size * (group.files.length - 1)));
}

// C盘清理选项类
class CDriveCleanupOptions {
  final bool cleanTempFiles;
  final bool cleanCacheFiles;
  final bool cleanLogFiles;
  final bool cleanBrowserCache;
  final bool cleanWindowsUpdateTemp;
  final bool cleanAppTempFiles;
  final bool cleanLargeFiles;
  final bool cleanDuplicateFiles;
  final bool emptyRecycleBin;
  
  final List<JunkFile> tempFiles;
  final List<JunkFile> cacheFiles;
  final List<JunkFile> logFiles;
  final List<JunkFile> browserCache;
  final List<JunkFile> windowsUpdateTemp;
  final List<JunkFile> appTempFiles;
  final List<LargeFile> largeFiles;
  final List<DuplicateFileGroup> duplicateFiles;
  
  CDriveCleanupOptions({
    this.cleanTempFiles = false,
    this.cleanCacheFiles = false,
    this.cleanLogFiles = false,
    this.cleanBrowserCache = false,
    this.cleanWindowsUpdateTemp = false,
    this.cleanAppTempFiles = false,
    this.cleanLargeFiles = false,
    this.cleanDuplicateFiles = false,
    this.emptyRecycleBin = false,
    this.tempFiles = const [],
    this.cacheFiles = const [],
    this.logFiles = const [],
    this.browserCache = const [],
    this.windowsUpdateTemp = const [],
    this.appTempFiles = const [],
    this.largeFiles = const [],
    this.duplicateFiles = const [],
  });
}

// C盘清理结果类
class CDriveCleanupResult {
  final int totalFreedSpace;
  final int totalFilesCleaned;
  final int totalFailed;
  final List<String> errors;
  final Duration cleanupTime;
  
  CDriveCleanupResult({
    required this.totalFreedSpace,
    required this.totalFilesCleaned,
    required this.totalFailed,
    required this.errors,
    required this.cleanupTime,
  });
  
  // 获取释放空间的可读字符串
  String get freedSpaceString {
    if (totalFreedSpace < 1024) return '$totalFreedSpace B';
    if (totalFreedSpace < 1024 * 1024) return '${(totalFreedSpace / 1024).toStringAsFixed(2)} KB';
    if (totalFreedSpace < 1024 * 1024 * 1024) return '${(totalFreedSpace / (1024 * 1024)).toStringAsFixed(2)} MB';
    return '${(totalFreedSpace / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

// 清理批次结果类
class CleanupBatchResult {
  final int freedSpace;
  final int successCount;
  final int failedCount;
  final List<String> errors;
  
  CleanupBatchResult({
    required this.freedSpace,
    required this.successCount,
    required this.failedCount,
    required this.errors,
  });
}

// 回收站信息类
class RecycleBinInfo {
  final int size;
  
  RecycleBinInfo({required this.size});
}
