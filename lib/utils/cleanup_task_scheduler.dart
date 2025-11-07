import 'dart:async';
import '../modules/log_manager.dart' as log;

/// 清理任务调度器类，用于管理和执行系统清理任务
class CleanupTaskScheduler {
  // 单例实例
  static final CleanupTaskScheduler _instance = CleanupTaskScheduler._internal();
  
  // 任务执行计时器
  Timer? _scheduledTimer;
  
  // 是否启用自动清理
  bool _isAutoCleanupEnabled = false;
  
  // 清理间隔（分钟）
  int _cleanupIntervalMinutes = 60 * 24; // 默认24小时
  
  // 私有构造函数
  CleanupTaskScheduler._internal();
  
  // 获取单例实例
  static CleanupTaskScheduler get instance => _instance;
  
  /// 初始化任务调度器
  void initialize() {
    log.LogManager.logInfo('清理任务调度器初始化', 'CleanupTaskScheduler');
  }
  
  /// 启用或禁用自动清理
  void setAutoCleanupEnabled(bool enabled) {
    _isAutoCleanupEnabled = enabled;
    
    if (enabled) {
      startScheduledCleanup();
    } else {
      stopScheduledCleanup();
    }
    
    log.LogManager.logInfo('自动清理功能${enabled ? '启用' : '禁用'}', 'CleanupTaskScheduler');
  }
  
  /// 设置清理间隔（分钟）
  void setCleanupInterval(int minutes) {
    _cleanupIntervalMinutes = minutes;
    
    // 如果当前启用了自动清理，更新调度器
    if (_isAutoCleanupEnabled) {
      restartScheduledCleanup();
    }
    
    log.LogManager.logInfo('清理间隔设置为$minutes分钟', 'CleanupTaskScheduler');
  }
  
  /// 启动定时清理任务
  void startScheduledCleanup() {
    // 先停止已有的计时器
    stopScheduledCleanup();
    
    // 创建新的计时器
    _scheduledTimer = Timer.periodic(
      Duration(minutes: _cleanupIntervalMinutes),
      (timer) async {
        await _performScheduledCleanup();
      },
    );
    
    log.LogManager.logInfo('定时清理任务已启动，间隔${_cleanupIntervalMinutes}分钟', 'CleanupTaskScheduler');
  }
  
  /// 停止定时清理任务
  void stopScheduledCleanup() {
    _scheduledTimer?.cancel();
    _scheduledTimer = null;
    log.LogManager.logInfo('定时清理任务已停止', 'CleanupTaskScheduler');
  }
  
  /// 重启定时清理任务
  void restartScheduledCleanup() {
    startScheduledCleanup();
  }
  
  /// 立即执行清理任务
  Future<void> performCleanupNow() async {
    log.LogManager.logInfo('立即执行清理任务', 'CleanupTaskScheduler');
    await _performScheduledCleanup();
  }
  
  /// 执行定时清理（内部方法）
  Future<void> _performScheduledCleanup() async {
    try {
      log.LogManager.logInfo('开始执行定时清理', 'CleanupTaskScheduler');
      
      // 这里应该调用实际的清理逻辑
      // 由于我们没有具体的清理实现，这里只是记录日志
      
      // 模拟清理过程
      await Future.delayed(Duration(seconds: 2));
      
      log.LogManager.logInfo('定时清理执行完成', 'CleanupTaskScheduler');
    } catch (e) {
      log.LogManager.logError('定时清理执行失败: $e', 'CleanupTaskScheduler');
    }
  }
  
  /// 获取当前设置
  Map<String, dynamic> getCurrentSettings() {
    return {
      'isAutoCleanupEnabled': _isAutoCleanupEnabled,
      'cleanupIntervalMinutes': _cleanupIntervalMinutes,
    };
  }
  
  /// 从设置恢复
  void restoreFromSettings(Map<String, dynamic> settings) {
    if (settings.containsKey('isAutoCleanupEnabled')) {
      _isAutoCleanupEnabled = settings['isAutoCleanupEnabled'] as bool;
    }
    
    if (settings.containsKey('cleanupIntervalMinutes')) {
      _cleanupIntervalMinutes = settings['cleanupIntervalMinutes'] as int;
    }
    
    // 根据恢复的设置启动或停止调度器
    if (_isAutoCleanupEnabled) {
      startScheduledCleanup();
    }
  }
}