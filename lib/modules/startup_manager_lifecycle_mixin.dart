// part of startup_manager.dart —— 启动项管理生命周期 mixin。
part of 'startup_manager.dart';

/// 生命周期混入（初始化与关闭）。
mixin StartupManagerLifecycleMixin on StartupManagerBase {
  /// 初始化启动项管理器。
  Future<void> initialize() async {
    await _logManager.logInfo(
      'Initializing startup manager...',
      'StartupManager',
    );
    await _logManager.logInfo(
      'Startup manager initialized successfully',
      'StartupManager',
    );
  }

  /// 关闭启动项管理器。
  Future<void> close() async {
    await _logManager.logInfo('Closing startup manager...', 'StartupManager');
    await _logManager.logInfo(
      'Startup manager closed successfully',
      'StartupManager',
    );
  }
}