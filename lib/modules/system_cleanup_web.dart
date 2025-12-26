// 系统清理Web实现
// 文件版本: 1.0.13
// 更新日期: 2025-12-18
// 作者: Sut
// 功能: 系统清理模块的Web平台实现
import 'dart:async';
import '../models/system_cleanup.dart';
import '../modules/log_manager.dart';

// SystemCleanup的Web版本实现
class SystemCleanupWeb {
  final LogManager _logManager = LogManager();
  // 扫描垃圾文件的Web版本实现
  Future<List<JunkFile>> scanJunkFiles(List<JunkType> junkTypes) async {
    await _logManager.logInfo('Web平台不支持扫描垃圾文件', 'SystemCleanupWeb');
    return [];
  }

  // 清理垃圾文件的Web版本实现
  Future<CleanupResult> cleanupJunkFiles(List<JunkFile> junkFiles) async {
    await _logManager.logInfo('Web平台不支持清理垃圾文件', 'SystemCleanupWeb');
    return CleanupResult(
      fileCount: 0,
      freedSpace: 0,
      successCount: 0,
      failedCount: 0,
      cleanedTypes: [],
      startTime: DateTime.now(),
      endTime: DateTime.now(),
    );
  }

  // 获取清理历史记录的Web版本实现
  Future<List<CleanupHistory>> getCleanupHistory() async {
    await _logManager.logInfo('Web平台不支持获取清理历史记录', 'SystemCleanupWeb');
    return [];
  }

  // 保存清理历史记录的Web版本实现
  Future<void> saveCleanupHistory(CleanupHistory history) async {
    await _logManager.logInfo('Web平台不支持保存清理历史记录', 'SystemCleanupWeb');
  }

  // 设置清理进度回调的Web版本实现
  void setProgressCallback(void Function(double) callback) {
    // Web平台不支持进度回调
  }
}
