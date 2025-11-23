/// 文件名: networkMonitor.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 网络监控模块，负责监控网络状态、流量统计和网络接口信息

import 'dart:async';
import 'dart:io';
import './logManager.dart' as log;

/// 网络监控类，用于监控系统网络状态和流量
class NetworkMonitor {
  static final NetworkMonitor _instance = NetworkMonitor._internal();
  factory NetworkMonitor() => _instance;
  NetworkMonitor._internal();

  // 监控状态
  bool _isMonitoring = false;
  Timer? _monitorTimer;
  int _updateInterval = 1000; // 默认更新间隔1秒

  // 网络流量统计
  int _totalDownload = 0;
  int _totalUpload = 0;
  int _lastDownload = 0;
  int _lastUpload = 0;
  double _downloadSpeed = 0.0;
  double _uploadSpeed = 0.0;

  // 网络接口信息
  List<NetworkInterface> _networkInterfaces = [];

  /// 回调函数，当网络状态改变时调用
  ///
  /// 该回调函数会传递一个包含网络状态信息的Map对象，包含以下键值对：
  /// - 'totalDownload': 总下载流量（字节）
  /// - 'totalUpload': 总上传流量（字节）
  /// - 'downloadSpeed': 当前下载速度（字节/秒）
  /// - 'uploadSpeed': 当前上传速度（字节/秒）
  /// - 'interfaces': 网络接口列表，每个接口包含名称、地址、子网掩码等信息
  Function(Map<String, dynamic>)? onNetworkStatusChanged;

  /// 初始化网络监控
  Future<void> initialize() async {
    try {
      await _loadNetworkInterfaces();
      log.LogManager.logInfo('网络监控初始化完成', 'NetworkMonitor');
    } catch (e) {
      log.LogManager.logError('网络监控初始化失败: $e', 'NetworkMonitor');
    }
  }

  /// 加载网络接口信息
  Future<void> _loadNetworkInterfaces() async {
    try {
      if (Platform.isWindows) {
        // 在Windows平台上获取网络接口
        _networkInterfaces = await NetworkInterface.list(type: InternetAddressType.any);
      } else {
        // 其他平台的实现
        _networkInterfaces = [];
      }
    } catch (e) {
      log.LogManager.logError('获取网络接口失败: $e', 'NetworkMonitor');
      _networkInterfaces = [];
    }
  }

  /// 开始网络监控
  void startMonitoring({int updateInterval = 1000}) {
    try {
      if (_isMonitoring) {
        log.LogManager.logWarning('网络监控已经在运行中', 'NetworkMonitor');
        return;
      }

      _isMonitoring = true;
      _updateInterval = updateInterval;

      // 初始化流量统计
      _lastDownload = _totalDownload;
      _lastUpload = _totalUpload;

      // 启动定时器
      _monitorTimer = Timer.periodic(Duration(milliseconds: _updateInterval), (timer) {
        _updateNetworkStats();
      });

      log.LogManager.logInfo('网络监控已启动', 'NetworkMonitor');
    } catch (e) {
      log.LogManager.logError('启动网络监控失败: $e', 'NetworkMonitor');
      _isMonitoring = false;
    }
  }

  /// 停止网络监控
  void stopMonitoring() {
    try {
      if (!_isMonitoring) {
        log.LogManager.logWarning('网络监控已经停止', 'NetworkMonitor');
        return;
      }

      _monitorTimer?.cancel();
      _monitorTimer = null;
      _isMonitoring = false;

      log.LogManager.logInfo('网络监控已停止', 'NetworkMonitor');
    } catch (e) {
      log.LogManager.logError('停止网络监控失败: $e', 'NetworkMonitor');
    }
  }

  /// 更新网络统计信息
  void _updateNetworkStats() {
    try {
      // 模拟获取网络流量数据
      // 在实际应用中，这里应该调用平台特定的API获取真实的网络流量数据
      final newDownload = _totalDownload + 1024; // 模拟下载增加1KB
      final newUpload = _totalUpload + 512; // 模拟上传增加512B

      // 计算网速（字节/秒）
      _downloadSpeed = (newDownload - _lastDownload) * 1000 / _updateInterval;
      _uploadSpeed = (newUpload - _lastUpload) * 1000 / _updateInterval;

      // 更新统计数据
      _lastDownload = newDownload;
      _lastUpload = newUpload;
      _totalDownload = newDownload;
      _totalUpload = newUpload;

      // 发送状态更新
      if (onNetworkStatusChanged != null) {
        onNetworkStatusChanged!(_getNetworkStatus());
      }
    } catch (e) {
      log.LogManager.logError('更新网络统计失败: $e', 'NetworkMonitor');
    }
  }

  /// 获取网络状态信息
  Map<String, dynamic> _getNetworkStatus() {
    return {
      'isMonitoring': _isMonitoring,
      'downloadSpeed': _downloadSpeed,
      'uploadSpeed': _uploadSpeed,
      'totalDownload': _totalDownload,
      'totalUpload': _totalUpload,
      'networkInterfaces': _networkInterfaces.map((interface) => {
        'name': interface.name,
        'addresses': interface.addresses.map((address) => address.address).toList(),
      }).toList(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
  }

  /// 获取当前网络状态
  Map<String, dynamic> getCurrentStatus() {
    return _getNetworkStatus();
  }

  /// 获取网络接口列表
  List<NetworkInterface> getNetworkInterfaces() {
    return _networkInterfaces;
  }

  /// 获取下载速度（字节/秒）
  double getDownloadSpeed() {
    return _downloadSpeed;
  }

  /// 获取上传速度（字节/秒）
  double getUploadSpeed() {
    return _uploadSpeed;
  }

  /// 获取总下载量（字节）
  int getTotalDownload() {
    return _totalDownload;
  }

  /// 获取总上传量（字节）
  int getTotalUpload() {
    return _totalUpload;
  }

  /// 检查网络连接状态
  Future<bool> checkNetworkConnection() async {
    try {
      // 尝试连接到Google DNS服务器来检查网络连接
      final result = await InternetAddress.lookup('8.8.8.8').timeout(Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      log.LogManager.logError('检查网络连接失败: $e', 'NetworkMonitor');
      return false;
    }
  }

  /// 获取DNS服务器信息
  Future<List<String>> getDnsServers() async {
    try {
      // 在实际应用中，这里应该调用平台特定的API获取真实的DNS服务器信息
      return ['8.8.8.8', '1.1.1.1']; // 模拟DNS服务器
    } catch (e) {
      log.LogManager.logError('获取DNS服务器信息失败: $e', 'NetworkMonitor');
      return [];
    }
  }

  /// 执行网络速度测试
  Future<Map<String, dynamic>> runSpeedTest() async {
    try {
      log.LogManager.logInfo('开始网络速度测试', 'NetworkMonitor');

      // 模拟速度测试
      await Future.delayed(Duration(seconds: 2));

      final results = {
        'downloadSpeed': 12.5, // Mbps
        'uploadSpeed': 3.2, // Mbps
        'ping': 15, // ms
        'jitter': 2, // ms
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      log.LogManager.logInfo('网络速度测试完成', 'NetworkMonitor');
      return results;
    } catch (e) {
      log.LogManager.logError('网络速度测试失败: $e', 'NetworkMonitor');
      return {
        'downloadSpeed': 0.0,
        'uploadSpeed': 0.0,
        'ping': 0,
        'jitter': 0,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'error': e.toString(),
      };
    }
  }

  /// 释放资源
  void dispose() {
    stopMonitoring();
    onNetworkStatusChanged = null;
    log.LogManager.logInfo('网络监控资源已释放', 'NetworkMonitor');
  }
}