// lib/services/c_drive_cleaner_service.dart v1.0.14
import 'dart:async';
import '../models/system_cleanup.dart';
import '../services/c_drive_scanner.dart';
import '../services/c_drive_analyzer.dart';
import '../services/c_drive_cleaner.dart';
import '../modules/log_manager.dart';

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
  
  // 清理 C 盘文件
  Future<CleanupResult> cleanCDrive(CDriveCleanResult result) async {
    return await _cleaner.cleanCDriveFiles(result);
  }
  
  // 清理回收站
  Future<CleanupResult> cleanRecycleBin() async {
    return await _cleaner.cleanRecycleBin();
  }
}
