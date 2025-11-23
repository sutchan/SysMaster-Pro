import 'package:flutter/foundation.dart';
import '../modules/networkMonitor.dart';

/// 网络监控提供者类，用于管理网络监控相关状态和数据
class NetworkMonitorProvider extends ChangeNotifier {
  // 网络接口信息列表
  List<dynamic> _networkInterfaces = [];
  Map<dynamic, dynamic>? _trafficStats;
  List<dynamic> _networkConnections = [];
  List<dynamic> _dnsServers = [];
  bool _isMonitoring = false;
  bool _isSpeedTestRunning = false;
  Map<dynamic, dynamic>? _speedTestResults;
  
  /// 加载所有网络信息
  Future<void> loadAllNetworkInfo() async {
    try {
      _networkInterfaces = _getNetworkInterfaces();
      _trafficStats = await _getNetworkTrafficStats();
      _networkConnections = await _getNetworkConnections();
      _dnsServers = await _getDnsServers();
      notifyListeners();
    } catch (e) {
      // 初始化失败时，将所有数据设置为空
      _networkInterfaces = [];
      _trafficStats = {};
      _networkConnections = [];
      _dnsServers = [];
    }
  }
  
  // 获取网络接口信息
  List<dynamic> _getNetworkInterfaces() {
    return [];
  }
  
  // 获取网络流量统计
  Future<Map<dynamic, dynamic>> _getNetworkTrafficStats() async {
    return {};
  }
  
  // 获取网络连接信息
  Future<List<dynamic>> _getNetworkConnections() async {
    return [];
  }
  
  // 获取DNS服务器信息
  Future<List<dynamic>> _getDnsServers() async {
    return ['1.1.1.1', '8.8.8.8'];
  }
  
  // 公共访问器
  List<dynamic> get networkInterfaces => _networkInterfaces;
  Map<dynamic, dynamic>? get trafficStats => _trafficStats;
  List<dynamic> get networkConnections => _networkConnections;
  List<dynamic> get dnsServers => _dnsServers;
  bool get isMonitoring => _isMonitoring;
  bool get isSpeedTestRunning => _isSpeedTestRunning;
  Map<dynamic, dynamic>? get speedTestResults => _speedTestResults;
  
  /// 开始流量监控
  void startTrafficMonitoring() {
    try {
      if (_isMonitoring) return;
      
      _isMonitoring = true;
      notifyListeners();
    } catch (e) {
      _isMonitoring = false;
      notifyListeners();
    }
  }
  
  /// 停止流量监控
  void stopTrafficMonitoring() {
    try {
      if (!_isMonitoring) return;
      
      _isMonitoring = false;
      notifyListeners();
    } catch (e) {
      // 忽略错误
    }
  }
  
  /// 刷新网络连接信息
  Future<void> refreshNetworkConnections() async {
    try {
      _networkConnections = await _getNetworkConnections();
      notifyListeners();
    } catch (e) {
      _networkConnections = [];
    }
  }
  
  /// 运行网络速度测试
  Future<void> runNetworkSpeedTest() async {
    try {
      if (_isSpeedTestRunning) return;
      
      _isSpeedTestRunning = true;
      notifyListeners();
      
      // 模拟速度测试结果
      _speedTestResults = {
        'downloadSpeed': 12.5,
        'uploadSpeed': 3.2,
        'ping': 15,
        'jitter': 2,
        'timestamp': DateTime.now().millisecondsSinceEpoch
      };
      
      // 模拟测试耗时
      await Future.delayed(const Duration(seconds: 2));
      
      _isSpeedTestRunning = false;
      notifyListeners();
    } catch (e) {
      _isSpeedTestRunning = false;
      _speedTestResults = null;
      notifyListeners();
    }
  }
  
  /// 清除速度测试结果
  void clearSpeedTestResults() {
    _speedTestResults = null;
    notifyListeners();
  }
  
  /// 计算网络使用情况
  Map<dynamic, dynamic> calculateNetworkUsage() {
    return {
      'download': 0,
      'upload': 0,
      'total': 0
    };
  }
  
  /// 获取活跃连接数量
  int getActiveConnectionsCount() {
    return _networkConnections.length;
  }
  
  /// 获取总下载速率
  double getTotalDownloadRate() {
    try {
      if (_trafficStats != null && _trafficStats!.containsKey('downloadRate')) {
        return (_trafficStats!['downloadRate'] as num).toDouble();
      }
      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }
  
  /// 获取总上传速率
  double getTotalUploadRate() {
    try {
      if (_trafficStats != null && _trafficStats!.containsKey('uploadRate')) {
        return (_trafficStats!['uploadRate'] as num).toDouble();
      }
      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }
  
  /// 格式化网络速率显示
  String formatNetworkRate(double rate) {
    if (rate < 1024) {
      return '${rate.toStringAsFixed(2)} B/s';
    } else if (rate < 1024 * 1024) {
      return '${(rate / 1024).toStringAsFixed(2)} KB/s';
    } else if (rate < 1024 * 1024 * 1024) {
      return '${(rate / (1024 * 1024)).toStringAsFixed(2)} MB/s';
    } else {
      return '${(rate / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB/s';
    }
  }
  
  /// 格式化网络流量显示
  String formatNetworkTraffic(int bytes) {
    if (bytes < 1024) {
      return '${bytes} B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
  
  /// 获取网络状态信息
  Map<dynamic, dynamic> getNetworkStatus() {
    try {
      final activeInterfaces = _networkInterfaces.where((interface) {
        try {
          return interface['isActive'] == true;
        } catch (e) {
          return false;
        }
      }).toList();
      
      return {
        'isConnected': activeInterfaces.isNotEmpty,
        'activeInterfaces': activeInterfaces.length,
        'totalInterfaces': _networkInterfaces.length,
        'hasInternet': activeInterfaces.isNotEmpty,
        'connectionType': activeInterfaces.isNotEmpty 
            ? (activeInterfaces.first['type'] ?? '未知') 
            : '无连接',
      };
    } catch (e) {
      return {
        'isConnected': false,
        'activeInterfaces': 0,
        'totalInterfaces': 0,
        'hasInternet': false,
        'connectionType': '未知',
      };
    }
  }
  
  /// 获取流量数据
  Map<dynamic, dynamic> getTrafficData() {
    try {
      final downloadRate = getTotalDownloadRate();
      final uploadRate = getTotalUploadRate();
      
      return {
        'downloadRate': downloadRate,
        'uploadRate': uploadRate,
        'totalRate': downloadRate + uploadRate,
        'totalDownload': 0, // 需要从系统获取
        'totalUpload': 0,   // 需要从系统获取
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
    } catch (e) {
      return {
        'downloadRate': 0.0,
        'uploadRate': 0.0,
        'totalRate': 0.0,
        'totalDownload': 0,
        'totalUpload': 0,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
    }
  }
  
  /// 获取活跃的网络接口列表
  List<dynamic> getActiveNetworkInterfaces() {
    return _networkInterfaces.where((interface) {
      try {
        return interface['isActive'] == true;
      } catch (e) {
        return false;
      }
    }).toList();
  }
  
  /// 是否正在监控流量
  bool get isMonitoringTraffic => _isMonitoring;
  
  /// 切换流量监控状态
  void toggleTrafficMonitoring({Duration? interval}) {
    if (_isMonitoring) {
      stopTrafficMonitoring();
    } else {
      startTrafficMonitoring();
    }
  }
  
  /// 总下载字节数
  int get totalDownloadBytes {
    try {
      if (_trafficStats != null && _trafficStats!.containsKey('totalDownload')) {
        return (_trafficStats!['totalDownload'] as num).toInt();
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }
  
  /// 总上传字节数
  int get totalUploadBytes {
    try {
      if (_trafficStats != null && _trafficStats!.containsKey('totalUpload')) {
        return (_trafficStats!['totalUpload'] as num).toInt();
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }
  
  /// 重新初始化网络监控
  void reinitialize() {
    _isMonitoring = false;
    _trafficStats = {};
    _networkInterfaces = [];
    _networkConnections = [];
    _dnsServers = [];
    loadAllNetworkInfo();
  }
}