// part of c_drive_cleaner_service.dart —— C盘清理服务生命周期 mixin。
part of 'c_drive_cleaner_service.dart';

/// 生命周期混入（初始化、进度回调设置与关闭）。
mixin CDriveLifecycleMixin on CDriveCleanerServiceBase {
  /// 初始化 C 盘清理服务
  Future<void> initialize() async {
    await _logManager.logInfo(
      'Initializing C drive cleaner service...',
      'CDriveCleanerService',
    );
    await _logManager.logInfo(
      'C drive cleaner service initialized successfully',
      'CDriveCleanerService',
    );
  }

  /// 设置清理进度回调
  void setProgressCallback(void Function(double) callback) {
    _cleanupProgressCallback = callback;
  }

  // 关闭服务
  // 注意：_logManager 是全局单例（LogManager() 返回同一实例），此处不能调用
  // dispose()，否则会清空整个应用的日志并破坏全局日志系统。本服务无独立持有的
  // Stream/Timer 资源，close() 仅作为生命周期占位。
  void close() {
    // 本服务不持有需单独释放的独占资源，保留 close() 以符合既有生命周期约定。
  }
}