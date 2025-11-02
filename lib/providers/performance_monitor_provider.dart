import 'dart:async';
import '../utils/custom_provider.dart';
import '../modules/performance_monitor.dart';
import 'dart:math'; // 添加Random类的导入

/// 性能监控提供者，连接PerformanceMonitor核心逻辑与UI
class PerformanceMonitorProvider extends ChangeNotifier {
  final PerformanceMonitor _performanceMonitor;
  Timer? _monitoringTimer;
  bool _isMonitoring = false;
  PerformanceAlertConfig _alertConfig;
  List<PerformanceAlert> _activeAlerts = [];
  List<PerformanceAlert> _alertHistory = [];
  List<SystemPerformanceData> _performanceHistory = [];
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
        _alertConfig = PerformanceAlertConfig();

  /// 开始性能监控
  void startMonitoring() {
    if (_isMonitoring) return;

    _isMonitoring = true;
    _scheduleNextMonitoring();
    notifyListeners();
  }

  /// 停止性能监控
  void stopMonitoring() {
    if (!_isMonitoring) return;

    _isMonitoring = false;
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    notifyListeners();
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
      // 使用硬编码的模拟数据，并提供所有必需的参数
      final totalMemory = 16 * 1024 * 1024 * 1024; // 16GB
      final usedMemory = 8 * 1024 * 1024 * 1024; // 8GB
      final freeMemory = totalMemory - usedMemory;
      final diskTotal = 512 * 1024 * 1024 * 1024; // 512GB
      final diskUsed = 256 * 1024 * 1024 * 1024; // 256GB
      final diskFree = diskTotal - diskUsed;
      
      final data = SystemPerformanceData(
        cpuUsage: 50.0,
        totalMemory: totalMemory,
        usedMemory: usedMemory,
        freeMemory: freeMemory,
        diskUsage: 50.0,
        diskTotal: diskTotal,
        diskUsed: diskUsed,
        diskFree: diskFree,
        networkSent: 500 * 1024, // 500KB
        networkReceived: 1024 * 1024, // 1MB
        diskReadSpeed: 5000.0 + (Random().nextDouble() * 2000.0), // 随机5000-7000 KB/s
        diskWriteSpeed: 3000.0 + (Random().nextDouble() * 1500.0), // 随机3000-4500 KB/s
        timestamp: DateTime.now());
      
      _currentPerformanceData = data;
      _performanceHistory.add(data);

      // 限制历史记录数量
      if (_performanceHistory.length > 1000) {
        _performanceHistory.removeAt(0);
      }

      // 检查是否需要触发警报
      _checkForAlerts(data);
    } catch (e) {
      print('收集性能数据时出错: $e');
    } finally {
      notifyListeners();
      _scheduleNextMonitoring();
    }
  }

  /// 检查是否需要触发警报
  void _checkForAlerts(SystemPerformanceData data) {
    // 清理过期警报
    _cleanupOldAlerts();

    // 检查CPU警报
    if (data.cpuUsage > _alertConfig.cpuThreshold) {
      _addAlert(
        PerformanceAlertType.cpuHigh,
        'CPU使用率过高: ${data.cpuUsage.toStringAsFixed(1)}%',
        data.cpuUsage,
        _alertConfig.cpuThreshold,
      );
    }

    // 检查内存警报
    final memoryUsagePercent = (data.usedMemory / data.totalMemory) * 100;
    if (memoryUsagePercent > _alertConfig.memoryThreshold) {
      _addAlert(
        PerformanceAlertType.memoryHigh,
        '内存使用率过高: ${memoryUsagePercent.toStringAsFixed(1)}%',
        memoryUsagePercent,
        _alertConfig.memoryThreshold,
      );
    }

    // 检查磁盘读取速度低警报
    if (data.diskReadSpeed > 0 && data.diskReadSpeed < _alertConfig.diskReadSpeedLowThreshold) {
      _addAlert(
        PerformanceAlertType.diskLowSpeed,
        '磁盘读取速度异常低: ${data.diskReadSpeed.toStringAsFixed(2)} KB/s',
        data.diskReadSpeed,
        _alertConfig.diskReadSpeedLowThreshold,
      );
    }
    
    // 检查磁盘写入速度低警报
    if (data.diskWriteSpeed > 0 && data.diskWriteSpeed < _alertConfig.diskWriteSpeedLowThreshold) {
      _addAlert(
        PerformanceAlertType.diskLowSpeed,
        '磁盘写入速度异常低: ${data.diskWriteSpeed.toStringAsFixed(2)} KB/s',
        data.diskWriteSpeed,
        _alertConfig.diskWriteSpeedLowThreshold,
      );
    }

    // 检查磁盘警报
    if (data.diskUsage > _alertConfig.diskThreshold) {
      _addAlert(
        PerformanceAlertType.diskHigh,
        '磁盘使用率过高: ${data.diskUsage.toStringAsFixed(1)}%',
        data.diskUsage,
        _alertConfig.diskThreshold,
      );
    }

    // 检查网络警报 (简化处理)
    final networkActivity =
        (data.networkSent + data.networkReceived) / (1024 * 1024); // MB
    if (networkActivity > _alertConfig.networkThreshold) {
      _addAlert(
        PerformanceAlertType.networkHigh,
        '网络流量过高: ${networkActivity.toStringAsFixed(2)} MB/s',
        networkActivity,
        _alertConfig.networkThreshold,
      );
    }
  }

  /// 清理过期警报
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
      level: PerformanceAlertLevel.warning,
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

  /// 更新警报配置
  void updateAlertConfig(PerformanceAlertConfig config) {
    _alertConfig = config;
    notifyListeners();
  }
  
  /// 从应用配置加载告警阈值
  void loadAlertThresholdsFromAppConfig(AppConfig appConfig) {
    if (appConfig.performanceConfig != null) {
      _alertConfig = _alertConfig.copyWith(
        diskReadSpeedLowThreshold: appConfig.performanceConfig.diskReadSpeedLowThreshold,
        diskWriteSpeedLowThreshold: appConfig.performanceConfig.diskWriteSpeedLowThreshold,
      );
      notifyListeners();
    }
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
    super.dispose();
  }
}
