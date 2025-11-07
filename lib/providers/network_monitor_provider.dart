import 'dart:async';
import '../utils/custom_provider.dart';
import '../modules/network_monitor.dart';

import '../modules/log_manager.dart' as log;

/// 网络监控Provider类，连接UI和网络监控模块
class NetworkMonitorProvider extends ChangeNotifier {
  final NetworkMonitor _networkMonitor;

  /// 构造函数
  NetworkMonitorProvider() : _networkMonitor = NetworkMonitor() {
    // 自动初始化网络监控器
    _initialize();
  }

  /// 内部初始化方法
  void _initialize() {
    log.LogManager.logInfo('初始化网络监控Provider', 'NetworkMonitorProvider');
    try {
      _networkMonitor.initialize();
      // 异步加载网络信息
      loadAllNetworkInfo().catchError((e) {
        log.LogManager.logError('初始化时加载网络信息失败: $e', 'NetworkMonitorProvider');
      });
    } catch (e) {
      _errorMessage = '初始化网络监控器失败: $e';
      log.LogManager.logError(_errorMessage!, 'NetworkMonitorProvider');
    }
  }

  /// 网络接口列表
  List<NetworkInterfaceInfo> _networkInterfaces = [];

  /// 网络流量统计
  Map<String, NetworkTrafficStats> _networkTrafficStats = {};

  /// 网络流量速率（字节/秒）
  Map<String, Map<String, double>> _networkRates = {};

  /// 网络连接列表
  List<NetworkConnectionInfo> _networkConnections = [];

  /// DNS服务器列表
  List<String> _dnsServers = [];

  /// 总下载字节数
  int _totalDownloadBytes = 0;

  /// 总上传字节数
  int _totalUploadBytes = 0;

  /// 上次流量更新时间
  DateTime? _lastTrafficUpdateTime;

  /// 是否正在加载
  bool _isLoading = false;

  /// 是否正在监控流量
  bool _isMonitoringTraffic = false;

  /// 流量监控定时器间隔
  Duration _monitoringInterval = const Duration(seconds: 1);

  /// 最近错误信息
  String? _errorMessage;

  /// 网络测速结果
  NetworkMonitor.NetworkSpeedTestResult? _speedTestResult;

  /// 是否正在进行测速
  bool _isRunningSpeedTest = false;

  /// 获取网络接口列表
  List<NetworkInterfaceInfo> get networkInterfaces => _networkInterfaces;

  /// 获取网络流量统计
  Map<String, NetworkTrafficStats> get networkTrafficStats =>
      _networkTrafficStats;

  /// 获取网络流量速率
  Map<String, Map<String, double>> get networkRates => _networkRates;

  /// 获取网络连接列表
  List<NetworkConnectionInfo> get networkConnections => _networkConnections;

  /// 获取DNS服务器列表
  List<String> get dnsServers => _dnsServers;

  /// 获取加载状态
  bool get isLoading => _isLoading;

  /// 获取监控状态
  bool get isMonitoringTraffic => _isMonitoringTraffic;

  /// 获取错误信息
  String? get errorMessage => _errorMessage;

  /// 获取网络测速结果
  NetworkMonitor.NetworkSpeedTestResult? get speedTestResult =>
      _speedTestResult;

  /// 获取测速状态
  bool get isRunningSpeedTest => _isRunningSpeedTest;

  /// 获取累计下载字节数
  int get totalDownloadBytes => _totalDownloadBytes;

  /// 获取累计上传字节数
  int get totalUploadBytes => _totalUploadBytes;

  /// 重新初始化网络监控Provider（供外部调用）
  Future<void> reinitialize() async {
    log.LogManager.logInfo('重新初始化网络监控Provider', 'NetworkMonitorProvider');
    try {
      // 停止现有监控
      if (_isMonitoringTraffic) {
        stopTrafficMonitoring();
      }

      // 重新初始化
      _networkMonitor.initialize();
      await loadAllNetworkInfo();
    } catch (e) {
      _errorMessage = '重新初始化失败: $e';
      log.LogManager.logError(_errorMessage!, 'NetworkMonitorProvider');
    }
  }

  /// 加载所有网络信息
  Future<void> loadAllNetworkInfo() async {
    log.LogManager.logInfo('加载所有网络信息', 'NetworkMonitorProvider');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 并行加载所有网络信息
      await Future.wait([
        loadNetworkInterfaces(),
        loadNetworkTrafficStats(),
        loadNetworkConnections(),
        loadDnsServers(),
      ]);
    } catch (e) {
      _errorMessage = '加载网络信息失败: $e';
      log.LogManager.logError(_errorMessage!, 'NetworkMonitorProvider');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 加载网络接口信息
  Future<void> loadNetworkInterfaces() async {
    log.LogManager.logInfo('加载网络接口信息', 'NetworkMonitorProvider');

    try {
      _networkInterfaces = await _networkMonitor.getNetworkInterfaces();
      log.LogManager.logInfo(
          '成功加载${_networkInterfaces.length}个网络接口', 'NetworkMonitorProvider');
    } catch (e) {
      _errorMessage = '加载网络接口失败: $e';
      log.LogManager.logError(_errorMessage!, 'NetworkMonitorProvider');
    }
  }

  /// 加载网络流量统计
  Future<void> loadNetworkTrafficStats() async {
    log.LogManager.logInfo('加载网络流量统计', 'NetworkMonitorProvider');

    try {
      _networkTrafficStats = await _networkMonitor.getNetworkTrafficStats();
      log.LogManager.logInfo('成功加载网络流量统计', 'NetworkMonitorProvider');
    } catch (e) {
      _errorMessage = '加载网络流量统计失败: $e';
      log.LogManager.logError(_errorMessage!, 'NetworkMonitorProvider');
    }
  }

  /// 加载网络连接信息
  Future<void> loadNetworkConnections() async {
    log.LogManager.logInfo('加载网络连接信息', 'NetworkMonitorProvider');

    try {
      _networkConnections = await _networkMonitor.getNetworkConnections();
      log.LogManager.logInfo(
          '成功加载${_networkConnections.length}个网络连接', 'NetworkMonitorProvider');
    } catch (e) {
      _errorMessage = '加载网络连接失败: $e';
      log.LogManager.logError(_errorMessage!, 'NetworkMonitorProvider');
    }
  }

  /// 加载DNS服务器信息
  Future<void> loadDnsServers() async {
    log.LogManager.logInfo('加载DNS服务器信息', 'NetworkMonitorProvider');

    try {
      _dnsServers = await _networkMonitor.getDnsServers();
      log.LogManager.logInfo(
          '成功加载${_dnsServers.length}个DNS服务器', 'NetworkMonitorProvider');
    } catch (e) {
      _errorMessage = '加载DNS服务器失败: $e';
      log.LogManager.logError(_errorMessage!, 'NetworkMonitorProvider');
    }
  }

  /// 开始监控网络流量
  void startTrafficMonitoring({Duration? interval}) {
    log.LogManager.logInfo('开始监控网络流量', 'NetworkMonitorProvider');

    if (_isMonitoringTraffic) {
      log.LogManager.logWarning('流量监控已经在运行', 'NetworkMonitorProvider');
      return;
    }

    _monitoringInterval = interval ?? _monitoringInterval;

    _networkMonitor.startTrafficMonitoring(
      interval: _monitoringInterval,
      onUpdate: (rates) {
        _networkRates = rates;
        // 更新累计流量统计
        final now = DateTime.now();
        if (_lastTrafficUpdateTime != null) {
          final deltaTime = now.difference(_lastTrafficUpdateTime!).inSeconds;
          if (deltaTime > 0) {
            _networkRates.forEach((interface, rates) {
              if (rates.containsKey('downloadSpeed')) {
                _totalDownloadBytes +=
                    (rates['downloadSpeed']! * deltaTime).toInt();
              }
              if (rates.containsKey('uploadSpeed')) {
                _totalUploadBytes +=
                    (rates['uploadSpeed']! * deltaTime).toInt();
              }
            });
          }
        }
        _lastTrafficUpdateTime = now;
        notifyListeners();
      },
    );

    _isMonitoringTraffic = true;
    _lastTrafficUpdateTime = DateTime.now();
    notifyListeners();
  }

  /// 停止监控网络流量
  void stopTrafficMonitoring() {
    log.LogManager.logInfo('停止监控网络流量', 'NetworkMonitorProvider');

    _networkMonitor.stopTrafficMonitoring();
    _isMonitoringTraffic = false;
    _networkRates.clear();
    notifyListeners();
  }

  /// 切换流量监控状态
  void toggleTrafficMonitoring({Duration? interval}) {
    if (_isMonitoringTraffic) {
      stopTrafficMonitoring();
    } else {
      startTrafficMonitoring(interval: interval);
    }
  }

  /// 设置流量监控间隔
  void setMonitoringInterval(Duration interval) {
    log.LogManager.logInfo(
        '设置流量监控间隔: ${interval.inSeconds}秒', 'NetworkMonitorProvider');

    _monitoringInterval = interval;

    if (_isMonitoringTraffic) {
      // 重新启动监控以应用新间隔
      startTrafficMonitoring(interval: interval);
    }
  }

  /// 获取活动的网络接口
  List<NetworkInterfaceInfo> getActiveNetworkInterfaces() {
    return _networkInterfaces.where((interface) => interface.isActive).toList();
  }

  /// 获取指定接口的流量速率
  Map<String, double>? getInterfaceRates(String interfaceName) {
    return _networkRates[interfaceName];
  }

  /// 按协议过滤网络连接
  List<NetworkConnectionInfo> filterConnectionsByProtocol(String protocol) {
    return _networkConnections
        .where((connection) =>
            connection.protocol.toUpperCase() == protocol.toUpperCase())
        .toList();
  }

  /// 按状态过滤网络连接
  List<NetworkConnectionInfo> filterConnectionsByState(String state) {
    return _networkConnections
        .where((connection) =>
            connection.state.toUpperCase() == state.toUpperCase())
        .toList();
  }

  /// 按进程名过滤网络连接
  List<NetworkConnectionInfo> filterConnectionsByProcess(String processName) {
    return _networkConnections
        .where((connection) => connection.processName
            .toLowerCase()
            .contains(processName.toLowerCase()))
        .toList();
  }

  /// 计算总下载速率
  double getTotalDownloadRate() {
    double totalRate = 0;
    _networkRates.forEach((interface, rates) {
      if (rates.containsKey('downloadSpeed')) {
        totalRate += rates['downloadSpeed']!;
      }
    });
    return totalRate;
  }

  /// 计算总上传速率
  double getTotalUploadRate() {
    double totalRate = 0;
    _networkRates.forEach((interface, rates) {
      if (rates.containsKey('uploadSpeed')) {
        totalRate += rates['uploadSpeed']!;
      }
    });
    return totalRate;
  }

  /// 获取总下载字节数
  int get totalDownloadBytes => _totalDownloadBytes;

  /// 获取总上传字节数
  int get totalUploadBytes => _totalUploadBytes;

  /// 格式化网络速率显示
  String formatNetworkRate(double bytesPerSecond) {
    if (bytesPerSecond < 1024) {
      return '${bytesPerSecond.toStringAsFixed(1)} B/s';
    } else if (bytesPerSecond < 1024 * 1024) {
      return '${(bytesPerSecond / 1024).toStringAsFixed(1)} KB/s';
    } else {
      return '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    }
  }

  /// 格式化网络流量显示
  String formatNetworkTraffic(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  /// 执行网络测速
  Future<NetworkMonitor.NetworkSpeedTestResult> runSpeedTest({
    Duration testDuration = const Duration(seconds: 5),
    String testServerUrl = 'https://www.google.com',
    int pingCount = 5,
  }) async {
    log.LogManager.logInfo('开始执行网络测速', 'NetworkMonitorProvider');

    _isRunningSpeedTest = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _networkMonitor.runNetworkSpeedTest(
        testDuration: testDuration,
        testServerUrl: testServerUrl,
        pingCount: pingCount,
      );

      _speedTestResult = result;
      log.LogManager.logInfo(
        '网络测速完成: 下载速度=${result.formatDownloadSpeed()}, 上传速度=${result.formatUploadSpeed()}, 延迟=${result.latency}ms',
        'NetworkMonitorProvider',
      );

      return result;
    } catch (e) {
      _errorMessage = '网络测速失败: $e';
      log.LogManager.logError(_errorMessage!, 'NetworkMonitorProvider');
      rethrow;
    } finally {
      _isRunningSpeedTest = false;
      notifyListeners();
    }
  }

  /// 清除测速结果
  void clearSpeedTestResult() {
    _speedTestResult = null;
    notifyListeners();
  }

  /// 清除错误信息
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// 释放资源
  @override
  void dispose() {
    log.LogManager.logInfo('释放网络监控Provider资源', 'NetworkMonitorProvider');
    stopTrafficMonitoring();
    _networkMonitor.dispose();
    super.dispose();
  }
}
