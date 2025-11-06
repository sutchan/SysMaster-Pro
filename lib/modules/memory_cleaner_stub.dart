import 'dart:async';
import '../modules/log_manager.dart' as log;

/// 为Web平台提供的内存清理器存根实现
class MemoryCleaner {
  // 取消操作标志
  bool _isCanceled = false;
  
  /// 开始内存清理操作
  Future<Map<String, dynamic>> startCleanup() async {
    log.LogManager.logInfo('Web平台不支持文件系统清理操作', 'MemoryCleaner');
    
    // 模拟成功结果
    return {
      'success': true,
      'deletedCount': 0,
      'freedSpaceBytes': 0,
      'message': 'Web平台不支持文件系统清理功能'
    };
  }
  
  /// 取消清理操作
  void cancelCleanup() {
    _isCanceled = true;
    log.LogManager.logInfo('清理操作已取消', 'MemoryCleaner');
  }
  
  /// 检查系统是否需要清理
  Future<Map<String, dynamic>> checkSystemStatus() async {
    log.LogManager.logInfo('Web平台检查系统状态', 'MemoryCleaner');
    
    // 模拟系统状态
    return {
      'needsCleanup': false,
      'tempFilesCount': 0,
      'tempFilesSize': 0,
      'message': 'Web平台不支持系统状态检查'
    };
  }
}