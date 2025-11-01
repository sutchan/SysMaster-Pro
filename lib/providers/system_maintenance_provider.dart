import 'dart:async';
import 'package:flutter/foundation.dart';
import '../modules/system_maintenance_scheduler.dart';
import '../modules/memory_cleaner.dart';
import '../modules/system_optimizer.dart';
import '../modules/performance_monitor.dart';
import '../modules/process_manager.dart';
import '../models/app_config.dart';
import '../utils/config_manager.dart';
import '../modules/log_manager.dart';

/// 系统维护状态枚举
enum SystemMaintenanceState {
  idle,          // 空闲状态
  running,       // 正在运行维护任务
  paused,        // 暂停状态
  completed,     // 完成状态
  failed,        // 失败状态
  initializing   // 初始化状态
}

/// 系统维护提供者类 - 连接UI与核心功能模块
class SystemMaintenanceProvider with ChangeNotifier {
  late SystemMaintenanceScheduler _scheduler;
  late MemoryCleaner _memoryCleaner;
  late SystemOptimizer _systemOptimizer;
  late PerformanceMonitor _performanceMonitor;
  late ProcessManager _processManager;
  
  SystemMaintenanceState _state = SystemMaintenanceState.initializing;
  MaintenanceResult? _currentResult;
  double _progress = 0.0;
  bool _isInitialized = false;
  AppConfig? _appConfig;
  
  // 流订阅
  StreamSubscription<MaintenanceProgress>? _progressSubscription;
  StreamSubscription<MaintenanceResult>? _resultSubscription;
  
  /// 获取当前维护状态
  SystemMaintenanceState get state => _state;
  
  /// 获取当前维护结果
  MaintenanceResult? get currentResult => _currentResult;
  
  /// 获取当前进度
  double get progress => _progress;
  
  /// 获取是否已初始化
  bool get isInitialized => _isInitialized;
  
  /// 获取应用配置
  AppConfig get appConfig => _appConfig ?? AppConfig.defaultConfig();
  
  /// 构造函数
  SystemMaintenanceProvider() {
    LogManager.logInfo('初始化系统维护提供者', 'SystemMaintenanceProvider');
    _initialize();
  }
  
  /// 初始化提供者
  Future<void> _initialize() async {
    try {
      // 加载配置
      _appConfig = await ConfigManager.loadConfig();
      
      // 初始化各个模块
      _memoryCleaner = MemoryCleaner();
      _systemOptimizer = SystemOptimizer();
      _performanceMonitor = PerformanceMonitor();
      _processManager = ProcessManager();
      
      // 初始化调度器
      _scheduler = SystemMaintenanceScheduler();
      
      // 订阅进度和结果流
      _progressSubscription = _scheduler.progressStream.listen((progress) {
        _progress = progress.progress;
        notifyListeners();
      });
      
      _resultSubscription = _scheduler.resultStream.listen((result) {
        _currentResult = result;
        _state = result.success ? SystemMaintenanceState.completed : SystemMaintenanceState.failed;
        LogManager.logInfo('维护任务完成: ${result.success ? '成功' : '失败'}', 'SystemMaintenanceProvider');
        notifyListeners();
      });
      
      // 初始化性能监控器
      _performanceMonitor.initialize(
        samplingInterval: _appConfig?.refreshRate ?? 3,
        enableCpuMonitoring: true,
        enableMemoryMonitoring: true,
        enableDiskMonitoring: true,
        enableNetworkMonitoring: true,
      );
      
      _isInitialized = true;
      _state = SystemMaintenanceState.idle;
      LogManager.logInfo('系统维护提供者初始化完成', 'SystemMaintenanceProvider');
    } catch (e) {
      _state = SystemMaintenanceState.failed;
      LogManager.logError('系统维护提供者初始化失败: $e', 'SystemMaintenanceProvider');
    } finally {
      notifyListeners();
    }
  }
  
  /// 执行内存清理任务
  Future<void> performMemoryCleanup([MemoryCleanLevel level = MemoryCleanLevel.normal]) async {
    if (!_canPerformTask()) return;
    
    try {
      _state = SystemMaintenanceState.running;
      _progress = 0.0;
      notifyListeners();
      
      LogManager.logInfo('开始执行内存清理任务，级别: $level', 'SystemMaintenanceProvider');
      await _scheduler.executeMemoryCleanup(level);
    } catch (e) {
      _state = SystemMaintenanceState.failed;
      LogManager.logError('内存清理任务执行失败: $e', 'SystemMaintenanceProvider');
      notifyListeners();
    }
  }
  
  /// 执行系统优化任务
  Future<void> performSystemOptimization() async {
    if (!_canPerformTask()) return;
    
    try {
      _state = SystemMaintenanceState.running;
      _progress = 0.0;
      notifyListeners();
      
      LogManager.logInfo('开始执行系统优化任务', 'SystemMaintenanceProvider');
      await _scheduler.executeSystemOptimization();
    } catch (e) {
      _state = SystemMaintenanceState.failed;
      LogManager.logError('系统优化任务执行失败: $e', 'SystemMaintenanceProvider');
      notifyListeners();
    }
  }
  
  /// 执行完整维护任务
  Future<void> performFullMaintenance() async {
    if (!_canPerformTask()) return;
    
    try {
      _state = SystemMaintenanceState.running;
      _progress = 0.0;
      notifyListeners();
      
      LogManager.logInfo('开始执行完整维护任务', 'SystemMaintenanceProvider');
      await _scheduler.executeAllTasks();
    } catch (e) {
      _state = SystemMaintenanceState.failed;
      LogManager.logError('完整维护任务执行失败: $e', 'SystemMaintenanceProvider');
      notifyListeners();
    }
  }
  
  /// 暂停维护任务
  void pauseMaintenance() {
    if (_state == SystemMaintenanceState.running) {
      _scheduler.pauseMaintenance();
      _state = SystemMaintenanceState.paused;
      LogManager.logInfo('维护任务已暂停', 'SystemMaintenanceProvider');
      notifyListeners();
    }
  }
  
  /// 恢复维护任务
  void resumeMaintenance() {
    if (_state == SystemMaintenanceState.paused) {
      _scheduler.resumeMaintenance();
      _state = SystemMaintenanceState.running;
      LogManager.logInfo('维护任务已恢复', 'SystemMaintenanceProvider');
      notifyListeners();
    }
  }
  
  /// 停止维护任务
  void stopMaintenance() {
    if (_state == SystemMaintenanceState.running || _state == SystemMaintenanceState.paused) {
      _scheduler.stopMaintenance();
      _state = SystemMaintenanceState.idle;
      _progress = 0.0;
      LogManager.logInfo('维护任务已停止', 'SystemMaintenanceProvider');
      notifyListeners();
    }
  }
  
  /// 配置自动维护
  Future<void> configureAutoMaintenance(bool enabled, {Duration? interval}) async {
    try {
      await _scheduler.configureAutoMaintenance(enabled, interval: interval);
      LogManager.logInfo('自动维护配置更新: 已${enabled ? '启用' : '禁用'}', 'SystemMaintenanceProvider');
      
      // 更新配置并保存
      if (_appConfig != null) {
        _appConfig!.autoCleanupEnabled = enabled;
        await ConfigManager.saveConfig(_appConfig!);
      }
    } catch (e) {
      LogManager.logError('自动维护配置失败: $e', 'SystemMaintenanceProvider');
    }
  }
  
  /// 获取当前性能数据
  SystemPerformanceData? getCurrentPerformanceData() {
    return _performanceMonitor.lastPerformanceData;
  }
  
  /// 获取活跃任务
  List<MaintenanceTaskType> getActiveTasks() {
    return _scheduler.activeTasks;
  }
  
  /// 获取清理统计信息
  Future<Map<String, dynamic>> getCleanupStatistics() async {
    return await _memoryCleaner.getCleanupStatistics();
  }
  
  /// 检查是否可以执行任务
  bool _canPerformTask() {
    if (!_isInitialized) {
      LogManager.logWarning('系统维护提供者未初始化，无法执行任务', 'SystemMaintenanceProvider');
      return false;
    }
    
    if (_state == SystemMaintenanceState.running) {
      LogManager.logWarning('维护任务正在运行中，无法启动新任务', 'SystemMaintenanceProvider');
      return false;
    }
    
    return true;
  }
  
  /// 更新应用配置
  Future<void> updateAppConfig(AppConfig config) async {
    try {
      _appConfig = config;
      await ConfigManager.saveConfig(config);
      
      // 更新性能监控器设置
      _performanceMonitor.updateSettings(
        samplingInterval: config.refreshRate,
      );
      
      LogManager.logInfo('应用配置已更新', 'SystemMaintenanceProvider');
      notifyListeners();
    } catch (e) {
      LogManager.logError('更新应用配置失败: $e', 'SystemMaintenanceProvider');
    }
  }
  
  /// 刷新配置
  Future<void> refreshConfig() async {
    try {
      _appConfig = await ConfigManager.loadConfig();
      LogManager.logInfo('配置已刷新', 'SystemMaintenanceProvider');
      notifyListeners();
    } catch (e) {
      LogManager.logError('刷新配置失败: $e', 'SystemMaintenanceProvider');
    }
  }
  
  @override
  void dispose() {
    // 取消流订阅
    _progressSubscription?.cancel();
    _resultSubscription?.cancel();
    
    // 释放资源
    _scheduler.dispose();
    _performanceMonitor.dispose();
    
    LogManager.logInfo('系统维护提供者已释放资源', 'SystemMaintenanceProvider');
    super.dispose();
  }
}