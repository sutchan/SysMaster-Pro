// Dart核心库
import 'dart:async';
import 'dart:math';

// Flutter库
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// 第三方库
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 自定义库
import '../utils/custom_provider.dart';
import '../models/app_config.dart';
import '../modules/log_manager.dart';
import '../modules/performance_monitor.dart';

// 创建性能监控提供者实例
final performanceMonitorProvider = Provider<PerformanceMonitorProvider>((ref) {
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
}

class PerformanceMonitorProvider extends StateNotifier<PerformanceMonitorState> {
  final PerformanceMonitor _performanceMonitor;
  Timer? _monitoringTimer;
  bool _isMonitoring = false;
  PerformanceAlertConfig _alertConfig;
  final List<PerformanceAlert> _activeAlerts = [];
  final List<PerformanceAlert> _alertHistory = [];
  final List<SystemPerformanceData> _performanceHistory = [];
  SystemPerformanceData? _currentPerformanceData;
  final Duration _defaultSamplingInterval = Duration(seconds: 5);

  /// 当前监控状态
  bool get isMonitoring => _isMonitoring;

  /// 当前警报配置
  PerformanceAlertConfig get alertConfig => _alertConfig;

  /// 活跃的性能警报
  List<PerformanceAlert> get activeAlerts => [..._activeAlerts];

  /// 警报历史记录
  List<PerformanceAlert> get alertHistory => [..._alertHistory];

  /// 当前性能数据
  SystemPerformanceData? get currentPerformanceData => _currentPerformanceData;

  /// 性能历史记录
  List<SystemPerformanceData> get performanceHistory =>
      [..._performanceHistory];

  /// 是否正在加载
  bool get isLoading => false; // 简化实现

  /// 错误信息
  String? get errorMessage => null; // 简化实现

  /// 获取性能统计信息
  Map<String, dynamic> get performanceStatistics {
    return _performanceMonitor.getPerformanceStatistics();
  }

  /// 构造函数，初始化性能监控器
  PerformanceMonitorProvider()
      : _performanceMonitor = PerformanceMonitor(),
        _alertConfig = PerformanceAlertConfig() {
    // 初始化性能监控器
    _performanceMonitor.initialize();
    // 订阅警报流
    _performanceMonitor.alertStream.listen(_handleAlert);
  }

  /// 开始性能监控
  void startMonitoring() {
    if (_isMonitoring) return;

    _isMonitoring = true;
    _scheduleNextMonitoring();
    notifyListeners();
    LogManager.logInfo('开始性能监控', 'PerformanceMonitorProvider');
  }

  /// 停止性能监控
  void stopMonitoring() {
    if (!_isMonitoring) return;

    _isMonitoring = false;
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    notifyListeners();
    LogManager.logInfo('停止性能监控', 'PerformanceMonitorProvider');
  }

  /// 切换监控状态
  void toggleMonitoring() {
    if (_isMonitoring) {
      stopMonitoring();
    } else {
      startMonitoring();
    }
  }

  /// 安排下一次监控
  void _scheduleNextMonitoring() {
    if (!_isMonitoring) return;

    _monitoringTimer = Timer(_defaultSamplingInterval, _collectPerformanceData);
  }

  /// 收集性能数据
  void _collectPerformanceData() {
    if (!_isMonitoring) return;

    try {
      // 使用PerformanceMonitor实例获取真实性能数据
      final data = _performanceMonitor.getCurrentPerformanceData();
      
      _currentPerformanceData = data;
      _performanceHistory.add(data);

      // 限制历史记录数量
      if (_performanceHistory.length > 1000) {
        _performanceHistory.removeAt(0);
      }

      // 检查是否需要触发警报
      _checkForAlerts(data);
    } catch (e) {
      LogManager.logError('收集性能数据失败: $e', 'PerformanceMonitorProvider');
    } finally {
      notifyListeners();
      _scheduleNextMonitoring();
    }
  }

  /// 处理接收到的警报
  void _handleAlert(PerformanceAlert alert) {
    // 添加到活跃警报列表
    _activeAlerts.add(alert);
    // 添加到历史记录
    _alertHistory.add(alert);
    
    // 限制历史记录数量
    if (_alertHistory.length > 100) {
      _alertHistory.removeAt(0);
    }
    
    notifyListeners();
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
    _activeAlerts.removeWhere((alert) => alert.timestamp.isBefore(cutoffTime));
  }

  /// 添加警报
  void _checkAlertsManually(SystemPerformanceData data) {
    // 手动检查警报条件
    final config = _alertConfig;
    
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
        _activeAlerts.indexWhere((alert) => alert.type == type);

    if (existingAlertIndex != -1) {
      // 已存在，更新时间戳
      _activeAlerts.removeAt(existingAlertIndex);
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
    
    // 添加到活跃警报和历史记录
    _activeAlerts.add(newAlert);
    _alertHistory.add(newAlert);
    
    // 限制历史警报数量
    if (_alertHistory.length > 100) {
      _alertHistory.removeAt(0);
    }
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
    _alertConfig = _alertConfig.copyWith(
        diskSpeedLowThreshold: minSpeedThreshold,
      );
      notifyListeners();
  }

  /// 清除指定类型的警报
  void clearAlert(PerformanceAlertType type) {
    _activeAlerts.removeWhere((alert) => alert.type == type);
    notifyListeners();
  }

  /// 清除所有警报
  void clearAllAlerts() {
    _activeAlerts.clear();
    notifyListeners();
  }
  
  /// 清除警报历史记录
  void clearAlertHistory() {
    _alertHistory.clear();
    notifyListeners();
    LogManager.logInfo('已清除警报历史记录', 'PerformanceMonitorProvider');
  }

  /// 清除活跃警报
  void clearActiveAlerts() {
    _activeAlerts.clear();
    notifyListeners();
    LogManager.logInfo('已清除活跃警报', 'PerformanceMonitorProvider');
  }

  /// 更新警报配置
  void updateAlertConfig(PerformanceAlertConfig config) {
    _alertConfig = config;
    // 警报配置暂时由Provider管理，因为PerformanceMonitor中没有相应方法
    notifyListeners();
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
    _performanceHistory.clear();
    notifyListeners();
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
  void dispose() {
    _cleanup();
  }
  
  /// 私有清理方法
  void _cleanup() {
    stopMonitoring();
    try {
      _performanceMonitor.dispose();
    } catch (e) {
      LogManager.logError('释放性能监控器资源失败: $e', 'PerformanceMonitorProvider');
    }
    LogManager.logInfo('性能监控提供者已释放', 'PerformanceMonitorProvider');
  }

}