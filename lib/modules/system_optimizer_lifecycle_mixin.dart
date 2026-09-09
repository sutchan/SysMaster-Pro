// part of system_optimizer.dart —— 生命周期 mixin。
part of 'system_optimizer.dart';

/// 系统优化器初始化与关闭混入。
mixin SystemOptimizerLifecycleMixin on SystemOptimizerBase {
  // Initialize the system optimizer
  Future<void> initialize() async {
    await _logManager.logInfo(
      'Initializing system optimizer...',
      'SystemOptimizer',
    );
    // Initialize other modules
    await _startupManager.initialize();
    await _logManager.logInfo(
      'System optimizer initialized successfully',
      'SystemOptimizer',
    );
  }

  // Close the system optimizer
  Future<void> close() async {
    await _logManager.logInfo('Closing system optimizer...', 'SystemOptimizer');
    // Close other modules
    await _startupManager.close();
    await _logManager.logInfo(
      'System optimizer closed successfully',
      'SystemOptimizer',
    );
  }
}