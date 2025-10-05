import 'dart:async';
import 'dart:io';
import 'dart:async';
import '../utils/system_monitor_util.dart';
import '../modules/log_manager.dart';

/// 系统性能数据类
class SystemPerformanceData {
  final double cpuUsage;          // CPU使用率(%)
  final int totalMemory;          // 总内存(MB)
  final int usedMemory;           // 已用内存(MB)
  final int freeMemory;           // 可用内存(MB)
  final double diskUsage;         // 磁盘使用率(%)
  final int diskTotal;            // 总磁盘空间(MB)
  final int diskUsed;             // 已用磁盘空间(MB)
  final int diskFree;             // 可用磁盘空间(MB)
  final int networkSent;          // 网络发送字节数
  final int networkReceived;      // 网络接收字节数
  final DateTime timestamp;       // 数据采集时间戳

  SystemPerformanceData({
    required this.cpuUsage,
    required this.totalMemory,
    required this.usedMemory,
    required this.freeMemory,
    required this.diskUsage,
    required this.diskTotal,
    required this.diskUsed,
    required this.diskFree,
    required this.networkSent,
    required this.networkReceived,
    required this.timestamp,
  });

  @override
  String toString() {
    return '''
CPU使用率: ${cpuUsage.toStringAsFixed(1)}%
内存: ${usedMemory}MB/${totalMemory}MB (${(usedMemory / totalMemory * 100).toStringAsFixed(1)}%)
磁盘: ${diskUsed}MB/${diskTotal}MB (${diskUsage.toStringAsFixed(1)}%)
网络: 发送 ${networkSent}B, 接收 ${networkReceived}B
时间: ${timestamp}
''';
  }
}

/// 性能监控器类
class PerformanceMonitor {
  late Timer _performanceTimer;
  final List<SystemPerformanceData> _performanceHistory = [];
  final int _historySize = 60; // 保留60个数据点（约1分钟）
  
  // 用于计算网络流量的变量
  int _prevNetworkSent = 0;
  int _prevNetworkReceived = 0;
  DateTime? _lastNetworkUpdate;
  
  // 缓存最近一次性能数据
  SystemPerformanceData? _lastPerformanceData;
  
  // 配置参数
  int _samplingInterval = 1; // 默认每秒采样一次
  bool _enableCpuMonitoring = true;
  bool _enableMemoryMonitoring = true;
  bool _enableDiskMonitoring = true;
  bool _enableNetworkMonitoring = true;

  /// 初始化性能监控器
  void initialize({
    int samplingInterval = 1,
    bool enableCpuMonitoring = true,
    bool enableMemoryMonitoring = true,
    bool enableDiskMonitoring = true,
    bool enableNetworkMonitoring = true
  }) {
    LogManager.logInfo('初始化性能监控器', 'PerformanceMonitor');
    
    try {
      // 设置配置参数
      _samplingInterval = samplingInterval;
      _enableCpuMonitoring = enableCpuMonitoring;
      _enableMemoryMonitoring = enableMemoryMonitoring;
      _enableDiskMonitoring = enableDiskMonitoring;
      _enableNetworkMonitoring = enableNetworkMonitoring;
      
      // 立即收集一次数据作为初始值
      _collectPerformanceData().then((data) {
        _lastPerformanceData = data;
        _performanceHistory.add(data);
        LogManager.logInfo('初始性能数据已收集', 'PerformanceMonitor');
      });
      
      // 启动性能监控定时器
      _performanceTimer = Timer.periodic(Duration(seconds: _samplingInterval), (timer) {
        _updatePerformanceData();
      });
      
      LogManager.logInfo('性能监控器初始化完成', 'PerformanceMonitor');
    } catch (e) {
      LogManager.logError('性能监控器初始化失败: $e', 'PerformanceMonitor');
      rethrow;
    }
  }
  
  /// 更新性能监控器设置
  void updateSettings({
    int? samplingInterval,
    bool? enableCpuMonitoring,
    bool? enableMemoryMonitoring,
    bool? enableDiskMonitoring,
    bool? enableNetworkMonitoring
  }) {
    LogManager.logInfo('更新性能监控器设置', 'PerformanceMonitor');
    
    try {
      // 更新配置参数
      if (samplingInterval != null) {
        _samplingInterval = samplingInterval;
      }
      if (enableCpuMonitoring != null) {
        _enableCpuMonitoring = enableCpuMonitoring;
      }
      if (enableMemoryMonitoring != null) {
        _enableMemoryMonitoring = enableMemoryMonitoring;
      }
      if (enableDiskMonitoring != null) {
        _enableDiskMonitoring = enableDiskMonitoring;
      }
      if (enableNetworkMonitoring != null) {
        _enableNetworkMonitoring = enableNetworkMonitoring;
      }
      
      // 如果采样间隔改变，重启定时器
      if (samplingInterval != null) {
        _performanceTimer.cancel();
        _performanceTimer = Timer.periodic(Duration(seconds: _samplingInterval), (timer) {
          _updatePerformanceData();
        });
      }
      
      LogManager.logInfo('性能监控器设置更新完成', 'PerformanceMonitor');
    } catch (e) {
      LogManager.logError('更新性能监控器设置失败: $e', 'PerformanceMonitor');
    }
  }

  /// 更新性能数据
  void _updatePerformanceData() {
    try {
      _collectPerformanceData().then((performanceData) {
        // 添加到历史记录并保持固定大小
        _lastPerformanceData = performanceData;
        _performanceHistory.add(performanceData);
        if (_performanceHistory.length > _historySize) {
          _performanceHistory.removeAt(0);
        }
        
        // 记录性能数据更新日志（每10秒记录一次）
        if (_performanceHistory.length % 10 == 0) {
          LogManager.logDebug('性能数据已更新: CPU=${performanceData.cpuUsage.toStringAsFixed(1)}%, 内存=${performanceData.usedMemory}MB/${performanceData.totalMemory}MB', 'PerformanceMonitor');
        }
      });
      
    } catch (e) {
      LogManager.logError('更新性能数据失败: $e', 'PerformanceMonitor');
    }
  }

  /// 收集当前性能数据
  Future<SystemPerformanceData> _collectPerformanceData() async {
    try {
      // 根据配置获取CPU使用率
      double cpuUsage = 0.0;
      if (_enableCpuMonitoring) {
        cpuUsage = await SystemMonitorUtil.getCpuUsage();
      }
      
      // 根据配置获取内存信息
      int totalMemory = 0;
      int usedMemory = 0;
      int freeMemory = 0;
      if (_enableMemoryMonitoring) {
        final memoryInfo = await SystemMonitorUtil.getMemoryInfo();
        totalMemory = memoryInfo['totalMemory'] as int? ?? 0;
        usedMemory = memoryInfo['usedMemory'] as int? ?? 0;
        freeMemory = memoryInfo['freeMemory'] as int? ?? 0;
      }
      
      // 根据配置获取磁盘信息
      double diskUsage = 0.0;
      int diskTotal = 0;
      int diskUsed = 0;
      int diskFree = 0;
      if (_enableDiskMonitoring) {
        final diskInfo = await _getDiskInfo();
        diskTotal = diskInfo['totalSpaceMB'] as int? ?? 0;
        diskUsed = diskInfo['usedSpaceMB'] as int? ?? 0;
        diskFree = diskInfo['freeSpaceMB'] as int? ?? 0;
        diskUsage = diskInfo['usagePercentage'] as double? ?? 0.0;
      }
      
      // 根据配置获取网络信息
      int networkSent = 0;
      int networkReceived = 0;
      if (_enableNetworkMonitoring) {
        final currentTime = DateTime.now();
        // 首次调用时初始化
        if (_lastNetworkUpdate == null) {
          _lastNetworkUpdate = currentTime;
          _prevNetworkSent = 0;
          _prevNetworkReceived = 0;
        } else {
          // 实际应用中应该使用正确的API获取网络统计信息
          // 这里使用简单的模拟数据
          final timeDiff = currentTime.difference(_lastNetworkUpdate!).inSeconds;
          if (timeDiff > 0) {
            // 简单模拟网络流量，实际应用中应该使用正确的API
            networkSent = (_prevNetworkSent + (timeDiff * 1024 * 2)).toInt(); // 模拟每秒2KB发送
            networkReceived = (_prevNetworkReceived + (timeDiff * 1024 * 5)).toInt(); // 模拟每秒5KB接收
            
            _prevNetworkSent = networkSent;
            _prevNetworkReceived = networkReceived;
            _lastNetworkUpdate = currentTime;
          }
        }
      }
      
      return SystemPerformanceData(
        cpuUsage: cpuUsage,
        totalMemory: totalMemory ~/ (1024 * 1024), // 转换为MB
        usedMemory: usedMemory ~/ (1024 * 1024),
        freeMemory: freeMemory ~/ (1024 * 1024),
        diskUsage: diskUsage,
        diskTotal: diskTotal,
        diskUsed: diskUsed,
        diskFree: diskFree,
        networkSent: networkSent,
        networkReceived: networkReceived,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      LogManager.logError('收集性能数据失败: $e', 'PerformanceMonitor');
      // 返回默认数据
      return SystemPerformanceData(
        cpuUsage: 0.0,
        totalMemory: 8192, // 8GB示例值
        usedMemory: 4096, // 4GB示例值
        freeMemory: 4096,
        diskUsage: 0.0,
        diskTotal: 100000, // 示例值
        diskUsed: 50000,
        diskFree: 50000,
        networkSent: 0,
        networkReceived: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 获取磁盘信息的私有方法
  Future<Map<String, dynamic>> _getDiskInfo() async {
    final info = <String, dynamic>{
      'totalSpaceMB': 0,
      'usedSpaceMB': 0,
      'freeSpaceMB': 0,
      'usagePercentage': 0.0,
    };
    
    try {
      if (Platform.isWindows) {
        // 获取Windows磁盘信息
        final result = await Process.run('wmic', ['logicaldisk', 'get', 'DeviceID,Size,FreeSpace']);

        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final lines = output.trim().split('\n').skip(1); // 跳过标题行

          int totalSpaceBytes = 0;
          int freeSpaceBytes = 0;
          
          for (final line in lines) {
            final parts = line.trim().split(RegExp('\\s+'));
            if (parts.length >= 3) {
              final freeSpace = double.tryParse(parts[1]) ?? 0;
              final totalSize = double.tryParse(parts[2]) ?? 0;
              
              totalSpaceBytes += totalSize.toInt();
              freeSpaceBytes += freeSpace.toInt();
            }
          }
          
          final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
          final usagePercentage = totalSpaceBytes > 0 ? (usedSpaceBytes / totalSpaceBytes) * 100 : 0.0;
          
          // 转换为MB
          info['totalSpaceMB'] = (totalSpaceBytes / (1024 * 1024)).toInt();
          info['usedSpaceMB'] = (usedSpaceBytes / (1024 * 1024)).toInt();
          info['freeSpaceMB'] = (freeSpaceBytes / (1024 * 1024)).toInt();
          info['usagePercentage'] = usagePercentage;
        }
      } else if (Platform.isLinux || Platform.isMacOS) {
        // Unix/Linux/MacOS的磁盘信息获取方式
        final result = await Process.run('df', ['-h']);

        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final lines = output.trim().split('\n').skip(1); // 跳过标题行

          // 这里简化处理，只统计第一个磁盘分区
          for (final line in lines) {
            final parts = line.trim().split(RegExp('\\s+'));
            if (parts.length >= 6) {
              try {
                // 解析使用率百分比
                final usagePercentage = double.tryParse(parts[4].replaceAll('%', '')) ?? 0.0;
                
                // 简单模拟MB值，实际应用中需要更精确的解析
                info['totalSpaceMB'] = 100000; // 示例值
                info['usedSpaceMB'] = (100000 * usagePercentage / 100).toInt();
                info['freeSpaceMB'] = 100000 - info['usedSpaceMB'];
                info['usagePercentage'] = usagePercentage;
                break; // 只取第一个分区
              } catch (e) {
                LogManager.logWarning('解析磁盘信息失败: $e', 'PerformanceMonitor');
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取磁盘信息失败: $e', 'PerformanceMonitor');
    }
    
    return info;
  }

  /// 获取当前性能数据
  SystemPerformanceData getCurrentPerformanceData() {
    if (_lastPerformanceData != null) {
      return _lastPerformanceData!;
    }
    // 如果还没有数据，返回一个默认的性能数据对象
    return SystemPerformanceData(
      cpuUsage: 0.0,
      totalMemory: 8192, // 8GB示例值
      usedMemory: 4096, // 4GB示例值
      freeMemory: 4096,
      diskUsage: 0.0,
      diskTotal: 100000, // 示例值
      diskUsed: 50000,
      diskFree: 50000,
      networkSent: 0,
      networkReceived: 0,
      timestamp: DateTime.now(),
    );
  }

  /// 获取性能历史数据
  List<SystemPerformanceData> getPerformanceHistory() {
    return List.from(_performanceHistory);
  }

  /// 释放资源
  void dispose() {
    LogManager.logInfo('释放性能监控器资源', 'PerformanceMonitor');
    _performanceTimer.cancel();
    _performanceHistory.clear();
  }
}