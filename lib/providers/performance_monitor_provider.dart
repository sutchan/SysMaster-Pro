// Dart核心库
import 'dart:async';
import 'dart:math';

// 第三方库
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Provider;
import '../models/app_config.dart';
import '../modules/log_manager.dart';
import '../modules/performance_monitor.dart';

// 创建性能监控提供者实例
final performanceMonitorProvider = StateNotifierProvider<PerformanceMonitorProvider, PerformanceMonitorState>((ref) {
  final provider = PerformanceMonitorProvider();
  
  // 当provider被销毁时释放资源
  ref.onDispose(() {
    provider.dispose();
  });
  
  return provider;
});

/// 性能监控提供者，连接PerformanceMonitor核心逻辑与UI
class PerformanceMonitorState {
  final bool isMonitoring;
  final PerformanceAlertConfig alertConfig;
  final List<PerformanceAlert> activeAlerts;
  final List<PerformanceAlert> alertHistory;
  final List<SystemPerformanceData> performanceHistory;
  final SystemPerformanceData? currentPerformanceData;

  PerformanceMonitorState({
    required this.isMonitoring,
    required this.alertConfig,
    required this.activeAlerts,
    required this.alertHistory,
    required this.performanceHistory,
    this.currentPerformanceData,
  });
  
  /// 创建新状态副本，仅更新指定字段
  PerformanceMonitorState copyWith({
    bool? isMonitoring,
    PerformanceAlertConfig? alertConfig,
    List<PerformanceAlert>? activeAlerts,
    List<PerformanceAlert>? alertHistory,
    List<SystemPerformanceData>? performanceHistory,
    SystemPerformanceData? currentPerformanceData,
  }) {
    return PerformanceMonitorState(
      isMonitoring: isMonitoring ?? this.isMonitoring,
      alertConfig: alertConfig ?? this.alertConfig,
      activeAlerts: activeAlerts ?? this.activeAlerts,
      alertHistory: alertHistory ?? this.alertHistory,
      performanceHistory: performanceHistory ?? this.performanceHistory,
      currentPerformanceData: currentPerformanceData ?? this.currentPerformanceData,
    );
  }
}

class PerformanceMonitorProvider extends StateNotifier<PerformanceMonitorState> {
  final PerformanceMonitor _performanceMonitor;
  Timer? _monitoringTimer;
  final Duration _defaultSamplingInterval = Duration(seconds: 5);
  
  PerformanceMonitorProvider() : 
    _performanceMonitor = PerformanceMonitor(),
    super(PerformanceMonitorState(
      isMonitoring: false,
      alertConfig: PerformanceAlertConfig(),
      activeAlerts: [],
      alertHistory: [],
      performanceHistory: [],
      currentPerformanceData: null,
    )) {
    // 初始化性能监控器
    _performanceMonitor.initialize();
    // 订阅警报流
    _performanceMonitor.alertStream.listen(_handleAlert);
  }

  /// 当前监控状态
  bool get isMonitoring => state.isMonitoring;

  /// 当前警报配置
  PerformanceAlertConfig get alertConfig => state.alertConfig;

  /// 活跃的性能警报
  List<PerformanceAlert> get activeAlerts => state.activeAlerts;

  /// 警报历史记录
  List<PerformanceAlert> get alertHistory => state.alertHistory;

  /// 当前性能数据
  SystemPerformanceData? get currentPerformanceData => state.currentPerformanceData;

  /// 性能历史记录
  List<SystemPerformanceData> get performanceHistory => state.performanceHistory;

  /// 是否正在加载
  bool get isLoading => false; // 简化实现

  /// 错误信息
  String? get errorMessage => null; // 简化实现

  /// 获取性能统计信息
  Map<String, dynamic> get performanceStatistics {
    return _performanceMonitor.getPerformanceStatistics();
  }



  /// 开始性能监控
  void startMonitoring() {
    if (state.isMonitoring) return;

    state = PerformanceMonitorState(
      isMonitoring: true,
      alertConfig: state.alertConfig,
      activeAlerts: state.activeAlerts,
      alertHistory: state.alertHistory,
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
    _scheduleNextMonitoring();
    LogManager.logInfo('开始性能监控', 'PerformanceMonitorProvider');
  }

  /// 停止性能监控
  void stopMonitoring() {
    if (!state.isMonitoring) return;

    state = PerformanceMonitorState(
      isMonitoring: false,
      alertConfig: state.alertConfig,
      activeAlerts: state.activeAlerts,
      alertHistory: state.alertHistory,
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    LogManager.logInfo('停止性能监控', 'PerformanceMonitorProvider');
  }

  /// 切换监控状态
  void toggleMonitoring() {
    if (state.isMonitoring) {
      stopMonitoring();
    } else {
      startMonitoring();
    }
  }

  /// 安排下一次监控
  void _scheduleNextMonitoring() {
    if (!state.isMonitoring) return;

    _monitoringTimer = Timer(_defaultSamplingInterval, _collectPerformanceData);
  }

  /// 收集性能数据
  void _collectPerformanceData() {
    if (!state.isMonitoring) return;

    try {
      // 使用PerformanceMonitor实例获取真实性能数据
      final data = _performanceMonitor.getCurrentPerformanceData();
      
      // 创建新的性能历史记录列表
      final newPerformanceHistory = [...state.performanceHistory, data];
      
      // 限制历史记录数量
      if (newPerformanceHistory.length > 1000) {
        newPerformanceHistory.removeAt(0);
      }
      
      // 更新状态
      state = PerformanceMonitorState(
        isMonitoring: state.isMonitoring,
        alertConfig: state.alertConfig,
        activeAlerts: state.activeAlerts,
        alertHistory: state.alertHistory,
        performanceHistory: newPerformanceHistory,
        currentPerformanceData: data,
      );

      // 检查是否需要触发警报
      _checkForAlerts(data);
    } catch (e) {
      LogManager.logError('收集性能数据失败: $e', 'PerformanceMonitorProvider');
    } finally {
      _scheduleNextMonitoring();
    }
  }

  /// 处理接收到的警报
  void _handleAlert(PerformanceAlert alert) {
    // 添加到活跃警报列表和历史记录
    final newActiveAlerts = [...state.activeAlerts, alert];
    final newAlertHistory = [...state.alertHistory, alert];
    
    // 限制历史记录数量
    if (newAlertHistory.length > 100) {
      newAlertHistory.removeAt(0);
    }
    
    // 更新状态
    state = PerformanceMonitorState(
      isMonitoring: state.isMonitoring,
      alertConfig: state.alertConfig,
      activeAlerts: newActiveAlerts,
      alertHistory: newAlertHistory,
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
    
    LogManager.logInfo('收到性能警报: ${alert.message}', 'PerformanceMonitorProvider');
  }

  /// 检查是否需要触发警报
  void _checkForAlerts(SystemPerformanceData data) {
    // 清理过期警报
    _cleanupOldAlerts();

    // 警报检查暂时由Provider直接处理，因为PerformanceMonitor中没有相应方法
    _checkAlertsManually(data);
  }

  /// 清理过期的警报
  void _cleanupOldAlerts() {
    // 只保留最近5分钟的警报
    final cutoffTime = DateTime.now().subtract(const Duration(minutes: 5));
    final filteredAlerts = state.activeAlerts.where((alert) => !alert.timestamp.isBefore(cutoffTime)).toList();
    
    // 如果警报列表有变化，更新状态
    if (filteredAlerts.length != state.activeAlerts.length) {
      state = PerformanceMonitorState(
        isMonitoring: state.isMonitoring,
        alertConfig: state.alertConfig,
        activeAlerts: filteredAlerts,
        alertHistory: state.alertHistory,
        performanceHistory: state.performanceHistory,
        currentPerformanceData: state.currentPerformanceData,
      );
    }
  }

  /// 添加警报
  void _checkAlertsManually(SystemPerformanceData data) {
    // 手动检查警报条件
    final config = state.alertConfig;
    
    if (data.cpuUsage > config.cpuThreshold) {
      _addAlert(PerformanceAlertType.cpuHigh,
          'CPU使用率过高', data.cpuUsage, config.cpuThreshold);
    }
    
    // 计算内存使用率百分比
    final memoryUsagePercent = (data.usedMemory / data.totalMemory * 100);
    if (memoryUsagePercent > config.memoryThreshold) {
      _addAlert(PerformanceAlertType.memoryHigh,
          '内存使用率过高', memoryUsagePercent, config.memoryThreshold);
    }
    
    if (data.diskUsage > config.diskThreshold) {
      _addAlert(PerformanceAlertType.diskHigh,
          '磁盘使用率过高', data.diskUsage, config.diskThreshold);
    }
  }
  
  void _addAlert(PerformanceAlertType type, String message, double currentValue,
      double threshold) {
    // 检查是否已经存在相同类型的警报
    final existingAlertIndex =
        state.activeAlerts.indexWhere((alert) => alert.type == type);

    // 创建新的活跃警报列表
    List<PerformanceAlert> newActiveAlerts = [...state.activeAlerts];
    
    if (existingAlertIndex != -1) {
      // 已存在，移除旧警报
      newActiveAlerts.removeAt(existingAlertIndex);
    }

    // 创建新的警报实例
    final newAlert = PerformanceAlert(
      type: type,
      level: _getAlertLevel(currentValue, threshold),
      message: message,
      currentValue: currentValue,
      threshold: threshold,
      timestamp: DateTime.now(),
    );
    
    // 添加到活跃警报
    newActiveAlerts.add(newAlert);
    
    // 创建新的历史记录列表
    final newAlertHistory = [...state.alertHistory, newAlert];
    
    // 限制历史警报数量
    if (newAlertHistory.length > 100) {
      newAlertHistory.removeAt(0);
    }
    
    // 更新状态
    state = PerformanceMonitorState(
      isMonitoring: state.isMonitoring,
      alertConfig: state.alertConfig,
      activeAlerts: newActiveAlerts,
      alertHistory: newAlertHistory,
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
  }

  /// 获取警报级别
  PerformanceAlertLevel _getAlertLevel(double currentValue, double threshold) {
    final ratio = currentValue / threshold;
    if (ratio >= 2.0) {
      return PerformanceAlertLevel.emergency;
    } else if (ratio >= 1.5) {
      return PerformanceAlertLevel.critical;
    } else {
      return PerformanceAlertLevel.warning;
    }
  }

  /// 从应用配置加载告警阈值
  void loadAlertThresholdsFromAppConfig(AppConfig appConfig) {
    // 使用最低的读写阈值作为统一阈值
    final minSpeedThreshold = min(
      appConfig.performanceConfig.diskReadSpeedLowThreshold.toDouble(),
      appConfig.performanceConfig.diskWriteSpeedLowThreshold.toDouble()
    );
    
    // 更新警报配置
    final newAlertConfig = state.alertConfig.copyWith(
      diskSpeedLowThreshold: minSpeedThreshold,
    );
    
    // 更新状态
    state = PerformanceMonitorState(
      isMonitoring: state.isMonitoring,
      alertConfig: newAlertConfig,
      activeAlerts: state.activeAlerts,
      alertHistory: state.alertHistory,
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
  }

  /// 清除指定类型的警报
  void clearAlert(PerformanceAlertType type) {
    final newActiveAlerts = state.activeAlerts.where((alert) => alert.type != type).toList();
    
    state = PerformanceMonitorState(
      isMonitoring: state.isMonitoring,
      alertConfig: state.alertConfig,
      activeAlerts: newActiveAlerts,
      alertHistory: state.alertHistory,
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
  }

  /// 清除所有警报
  void clearAllAlerts() {
    state = PerformanceMonitorState(
      isMonitoring: state.isMonitoring,
      alertConfig: state.alertConfig,
      activeAlerts: [],
      alertHistory: state.alertHistory,
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
  }
  
  /// 清除警报历史记录
  void clearAlertHistory() {
    state = PerformanceMonitorState(
      isMonitoring: state.isMonitoring,
      alertConfig: state.alertConfig,
      activeAlerts: state.activeAlerts,
      alertHistory: [],
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
    LogManager.logInfo('已清除警报历史记录', 'PerformanceMonitorProvider');
  }

  /// 清除活跃警报
  void clearActiveAlerts() {
    state = PerformanceMonitorState(
      isMonitoring: state.isMonitoring,
      alertConfig: state.alertConfig,
      activeAlerts: [],
      alertHistory: state.alertHistory,
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
    LogManager.logInfo('已清除活跃警报', 'PerformanceMonitorProvider');
  }

  /// 更新警报配置
  void updateAlertConfig(PerformanceAlertConfig config) {
    state = PerformanceMonitorState(
      isMonitoring: state.isMonitoring,
      alertConfig: config,
      activeAlerts: state.activeAlerts,
      alertHistory: state.alertHistory,
      performanceHistory: state.performanceHistory,
      currentPerformanceData: state.currentPerformanceData,
    );
    LogManager.logInfo('已更新警报配置', 'PerformanceMonitorProvider');
  }

  /// 获取性能报告
  Map<String, dynamic> generatePerformanceReport() {
    // 暂时返回空报告，因为PerformanceMonitor中没有相应方法
    return {};
  }

  /// 导出性能数据
  Future<bool> exportPerformanceData(String path) async {
    // 暂时返回false，因为PerformanceMonitor中没有相应方法
    return false;
  }

  /// 清除性能历史记录
  void clearHistory() {
    state = PerformanceMonitorState(
      isMonitoring: state.isMonitoring,
      alertConfig: state.alertConfig,
      activeAlerts: state.activeAlerts,
      alertHistory: state.alertHistory,
      performanceHistory: [],
      currentPerformanceData: state.currentPerformanceData,
    );
  }

  /// 获取性能统计数据
  Map<String, dynamic> getPerformanceStatistics() {
    return _performanceMonitor.getPerformanceStatistics();
  }



  /// 导出性能报告
  Future<String> exportPerformanceReport(String format) async {
    try {
      LogManager.logInfo('开始导出性能报告，格式：$format', 'PerformanceMonitorProvider');
      
      // 根据字符串转换为ReportFormat枚举
      ReportFormat reportFormat;
      switch(format.toLowerCase()) {
        case 'csv':
          reportFormat = ReportFormat.csv;
          break;
        case 'json':
          reportFormat = ReportFormat.json;
          break;
        case 'pdf':
          reportFormat = ReportFormat.pdf;
          break;
        default:
          reportFormat = ReportFormat.json; // 默认使用JSON格式
      }
      
      final reportPath = await _performanceMonitor.exportPerformanceReport(reportFormat);
      
      LogManager.logInfo('性能报告导出成功：$reportPath', 'PerformanceMonitorProvider');
      return reportPath;
    } catch (e) {
      LogManager.logError('导出性能报告失败: $e', 'PerformanceMonitorProvider');
      rethrow;
    }
  }
  
  /// 释放资源
  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }
  
  /// 私有清理方法
  void _cleanup() {
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    // 直接设置状态而不调用stopMonitoring，避免循环调用
    if (state.isMonitoring) {
      state = state.copyWith(isMonitoring: false);
    }
    try {
      _performanceMonitor.dispose();
      LogManager.logInfo('性能监控提供者已释放', 'PerformanceMonitorProvider');
    } catch (e) {
      LogManager.logError('释放性能监控器资源失败: $e', 'PerformanceMonitorProvider');
    }
  }
}