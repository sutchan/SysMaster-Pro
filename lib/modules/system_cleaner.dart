// lib/modules/system_cleaner.dart v1.8.50

import 'dart:async';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/models/optimization_result.dart';
import 'package:sysmaster_pro/modules/system_cleaner_scanners.dart';
import 'package:sysmaster_pro/modules/system_cleaner_optimizer.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

// 系统清理服务类
class SystemCleaner {
  // 单例模式实现
  static SystemCleaner? _instance;
  // 日志管理器实例
  final LogManager _logManager;
  // 扫描器实例
  final SystemCleanerScanners _scanners;
  // 优化器实例
  final SystemCleanerOptimizer _optimizer;
  // 清理进度回调
  void Function(double)? _cleanupProgressCallback;

  factory SystemCleaner([LogManager? logManager]) {
    _instance ??= SystemCleaner._internal(logManager ?? LogManager());
    return _instance!;
  }

  SystemCleaner._internal(this._logManager)
    : _scanners = SystemCleanerScanners(_logManager),
      _optimizer = SystemCleanerOptimizer(_logManager);

  // 初始化系统清理模块
  Future<void> initialize() async {
    await _logManager.logInfo(
      'Initializing system cleaner...',
      'SystemCleaner',
    );
    await _logManager.logInfo(
      'System cleaner initialized successfully',
      'SystemCleaner',
    );
  }

  // 设置清理进度回调
  void setProgressCallback(void Function(double) callback) {
    _cleanupProgressCallback = callback;
  }

  // 扫描垃圾文件
  Future<List<JunkFile>> scanJunkFiles(List<JunkType> junkTypes) async {
    await _logManager.logInfo(
      'Starting junk file scan with types: $junkTypes',
      'SystemCleaner',
    );
    final List<JunkFile> junkFiles = [];
    try {
      // 根据垃圾类型扫描文件
      for (final type in junkTypes) {
        final files = await _scanners.scanJunkFilesByType(type);
        junkFiles.addAll(files);
        // 触发进度回调
        _cleanupProgressCallback?.call(
          junkTypes.indexOf(type) / junkTypes.length,
        );
      }
      await _logManager.logInfo(
        'Junk file scan completed. Found ${junkFiles.length} files.',
        'SystemCleaner',
      );
      return junkFiles;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan junk files: $e',
        'SystemCleaner',
      );
      return [];
    }
  }

  // 清理垃圾文件
  Future<CleanupResult> cleanJunkFiles(List<JunkFile> files) async {
    return await _optimizer.cleanJunkFiles(files);
  }

  // 清理回收站
  Future<CleanupResult> cleanRecycleBin() async {
    return await _optimizer.cleanRecycleBin();
  }

  // 优化系统
  Future<OptimizationResult> optimizeSystem(
    List<OptimizationType> optimizations,
  ) async {
    return await _optimizer.optimizeSystem(optimizations);
  }

  // 分析磁盘空间
  Future<DiskUsage> analyzeDiskUsage() async {
    return await _optimizer.analyzeDiskUsage();
  }

  // 获取文件扩展名描述
  String getExtensionDescription(String extension) {
    return _optimizer.getExtensionDescription(extension);
  }

  // 获取垃圾文件类型描述
  String getJunkTypeDescription(JunkType type) {
    return _optimizer.getJunkTypeDescription(type);
  }

  // 获取优化类型描述
  String getOptimizationTypeDescription(OptimizationType type) {
    return _optimizer.getOptimizationTypeDescription(type);
  }

  // 格式化文件大小
  String formatFileSize(int size) {
    return _optimizer.formatFileSize(size);
  }
}
