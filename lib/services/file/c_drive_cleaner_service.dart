// lib/services/file/c_drive_cleaner_service.dart v1.7.1
import 'dart:async';
import 'dart:io';
import '../../models/system_cleanup.dart';
import './c_drive_scanner.dart';
import './c_drive_analyzer.dart';
import './c_drive_cleaner.dart';
import '../../modules/log_manager.dart';
import '../../utils/command_executor.dart';

// C盘清理服务类
class CDriveCleanerService {
  // 单例模式实现
  static final CDriveCleanerService _instance = CDriveCleanerService._internal();
  factory CDriveCleanerService() => _instance;
  CDriveCleanerService._internal();
  
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  // 扫描器实例
  final CDriveScanner _scanner = CDriveScanner(LogManager());
  // 分析器实例
  final CDriveAnalyzer _analyzer = CDriveAnalyzer(LogManager());
  // 清理器实例
  final CDriveCleaner _cleaner = CDriveCleaner(LogManager());

  /// 允许清理的目录列表（SEC-006，已收紧范围：仅允许 Temp/回收站/浏览器缓存等临时目录）
  static const List<String> _allowedCleanDirs = [
    r'C:\Windows\Temp',
    r'C:\Users\Default\AppData\Local\Temp',
    r'C:\$Recycle.Bin',
  ];

  /// 清理进度回调
  void Function(double)? _cleanupProgressCallback;

  /// 初始化 C 盘清理服务
  Future<void> initialize() async {
    await _logManager.logInfo('Initializing C drive cleaner service...', 'CDriveCleanerService');
    await _logManager.logInfo('C drive cleaner service initialized successfully', 'CDriveCleanerService');
  }
  
  /// 设置清理进度回调
  void setProgressCallback(void Function(double) callback) {
    _cleanupProgressCallback = callback;
  }

  /// 验证文件路径是否安全（SEC-006）
  /// 防止路径遍历攻击和不允许的目录
  bool _isFilePathSafe(String filePath) {
    return PathValidator.isPathSafe(filePath) && 
           PathValidator.isPathInAllowedDirs(filePath, _allowedCleanDirs);
  }

  /// 清理单个文件（SEC-006）
  Future<bool> _safeDeleteFile(String filePath) async {
    if (!_isFilePathSafe(filePath)) {
      await _logManager.logWarning('File path not allowed: $filePath', 'CDriveCleanerService');
      return false;
    }

    try {
      final fileObj = File(filePath);
      if (fileObj.existsSync()) {
        final fileStat = await fileObj.stat();
        // 移入回收站（可恢复），而非永久删除
        final moved = await CommandExecutor.sendToRecycleBin(filePath);
        return moved;
      }
    } catch (e) {
      await _logManager.logError('Failed to delete file: $filePath', 'CDriveCleanerService');
    }
    return false;
  }

  /// 扫描 C 盘冗余文件
  Future<CDriveScanResult> scanCDrive() async {
    await _logManager.logInfo('Starting C drive scan...', 'CDriveCleanerService');
    final startTime = DateTime.now();
    
    try {
      // 扫描各类冗余文件
      final tempFiles = await _scanner.scanTemporaryFiles();
      _cleanupProgressCallback?.call(0.1);
      
      final cacheFiles = await _scanner.scanCacheFiles();
      _cleanupProgressCallback?.call(0.2);
      
      final logFiles = await _scanner.scanLogFiles();
      _cleanupProgressCallback?.call(0.3);
      
      final browserCache = await _scanner.scanBrowserCache();
      _cleanupProgressCallback?.call(0.4);
      
      final windowsUpdateTemp = await _scanner.scanWindowsUpdateTemp();
      _cleanupProgressCallback?.call(0.5);
      
      final appTempFiles = await _scanner.scanAppTempFiles();
      _cleanupProgressCallback?.call(0.6);
      
      final largeFiles = await _analyzer.scanLargeFiles();
      _cleanupProgressCallback?.call(0.7);
      
      final duplicateFiles = await _analyzer.scanDuplicateFiles();
      _cleanupProgressCallback?.call(0.8);
      
      final recycleBinInfo = await _scanner.getRecycleBinInfo();
      _cleanupProgressCallback?.call(0.9);
      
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
      _cleanupProgressCallback?.call(1.0);
      return result;
    } catch (e) {
      await _logManager.logError('Failed to scan C drive', 'CDriveCleanerService');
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
  
  // 清理 C 盘文件
  Future<CleanupResult> cleanCDrive(CDriveCleanResult result) async {
    return await _cleaner.cleanCDriveFiles(result);
  }
  
  // 清理回收站
  Future<CleanupResult> cleanRecycleBin() async {
    return await _cleaner.cleanRecycleBin();
  }
  
  // 清理 C 盘文件（支持CDriveCleanupOptions）
  Future<CDriveCleanupResult> cleanupCDrive(CDriveCleanupOptions options) async {
    await _logManager.logInfo('Starting C drive cleanup with options', 'CDriveCleanerService');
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
          } catch (e) {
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
          } catch (e) {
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
          } catch (e) {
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
          } catch (e) {
            errors.add('Failed to delete file');
            totalFailed++;
          }
        }
      }
      
      // 清理系统更新临时文件（SEC-006）
      if (options.cleanWindowsUpdateTemp && options.windowsUpdateTemp.isNotEmpty) {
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
          } catch (e) {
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
          } catch (e) {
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
          } catch (e) {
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
                final moved = await CommandExecutor.sendToRecycleBin(file.path);
                if (moved) {
                  totalFilesCleaned++;
                  totalFreedSpace += fileStat.size;
                } else {
                  errors.add('Failed to move duplicate file to recycle bin: ${file.path}');
                  totalFailed++;
                }
              }
            } catch (e) {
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
      
      await _logManager.logInfo('C drive cleanup completed. Freed ${totalFreedSpace ~/ (1024 * 1024)} MB', 'CDriveCleanerService');
      return result;
    } catch (e) {
      await _logManager.logError('Failed to cleanup C drive', 'CDriveCleanerService');
      return CDriveCleanupResult(
        totalFreedSpace: totalFreedSpace,
        totalFilesCleaned: totalFilesCleaned,
        totalFailed: totalFailed,
        errors: [...errors, 'Cleanup failed'],
        cleanupTime: DateTime.now().difference(startTime),
      );
    }
  }
  
  // 获取 C 盘使用情况
  Future<DiskUsage> getCDriveUsage() async {
    try {
      // 使用安全的命令执行方式
      final result = await CommandExecutor.run(
        'wmic',
        ['logicaldisk', 'where', 'DeviceID="C:"', 'get', 'Size,FreeSpace', '/format:list'],
        timeout: const Duration(seconds: 10),
        runInShell: false,
      );
      
      if (result.exitCode == 0) {
        final output = result.stdout;
        final lines = output.split('\n');
        
        int totalSize = 0;
        int freeSpace = 0;
        
        for (final line in lines) {
          if (line.startsWith('Size=')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              totalSize = int.tryParse(parts[1].trim()) ?? 0;
            }
          } else if (line.startsWith('FreeSpace=')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              freeSpace = int.tryParse(parts[1].trim()) ?? 0;
            }
          }
        }
        
        return DiskUsage(
          driveLetter: 'C:',
          totalSize: totalSize,
          usedSize: totalSize - freeSpace,
          freeSize: freeSpace,
        );
      }
    } catch (e) {
      await _logManager.logError('Failed to get C drive usage', 'CDriveCleanerService');
    }
    
    return DiskUsage(
      driveLetter: 'C:',
      totalSize: 0,
      usedSize: 0,
      freeSize: 0,
    );
  }
  
  // 关闭服务
  // 注意：_logManager 是全局单例（LogManager() 返回同一实例），此处不能调用
  // dispose()，否则会清空整个应用的日志并破坏全局日志系统。本服务无独立持有的
  // Stream/Timer 资源，close() 仅作为生命周期占位。
  void close() {
    // 本服务不持有需单独释放的独占资源，保留 close() 以符合既有生命周期约定。
  }
}
