import 'dart:async';
import 'dart:math';
import '../utils/custom_provider.dart';
import '../modules/performance_monitor.dart';
import '../models/app_config.dart';
import '../modules/log_manager.dart';

/// 性能监控提供者，连接PerformanceMonitor核心逻辑与UI
class PerformanceMonitorProvider extends ChangeNotifier {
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
      
      if (data != null) {
        _currentPerformanceData = data;
        _performanceHistory.add(data);

        // 限制历史记录数量
        if (_performanceHistory.length > 1000) {
          _performanceHistory.removeAt(0);
        }

        // 检查是否需要触发警报
        _checkForAlerts(data);
      } else {
        LogManager.logWarning('未获取到性能数据', 'PerformanceMonitorProvider');
      }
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

    // 利用PerformanceMonitor内置的警报检查机制
    try {
      _performanceMonitor.checkPerformanceAlerts(data);
    } catch (e) {
      LogManager.logError('检查性能警报失败: $e', 'PerformanceMonitorProvider');
    }
  }

  /// 清理过期的警报
  void _cleanupOldAlerts() {
    // 只保留最近5分钟的警报
    final cutoffTime = DateTime.now().subtract(const Duration(minutes: 5));
    _activeAlerts.removeWhere((alert) => alert.timestamp.isBefore(cutoffTime));
  }

  /// 添加警报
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
    _performanceMonitor.updateAlertConfig(config);
    notifyListeners();
    LogManager.logInfo('已更新警报配置', 'PerformanceMonitorProvider');
  }

  /// 获取性能报告
  Map<String, dynamic> generatePerformanceReport() {
    try {
      return _performanceMonitor.generatePerformanceReport();
    } catch (e) {
      LogManager.logError('生成性能报告失败: $e', 'PerformanceMonitorProvider');
      return {};
    }
  }

  /// 导出性能数据
  Future<bool> exportPerformanceData(String path) async {
    try {
      return await _performanceMonitor.exportPerformanceData(path);
    } catch (e) {
      LogManager.logError('导出性能数据失败: $e', 'PerformanceMonitorProvider');
      return false;
    }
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

  @override
  void dispose() {
    stopMonitoring();
    try {
      _performanceMonitor.dispose();
    } catch (e) {
      LogManager.logError('释放性能监控器资源失败: $e', 'PerformanceMonitorProvider');
    }
    super.dispose();
    LogManager.logInfo('性能监控提供者已释放', 'PerformanceMonitorProvider');
  }
}