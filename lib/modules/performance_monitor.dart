import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:process_run/process_run.dart';
import '../utils/system_monitor_util.dart';
import '../modules/log_manager.dart' as log;
import 'dart:io' as io;
// 根据平台条件导入文件系统库
import 'dart:io' if (dart.library.html) 'dart:html' as platform;

/// 性能警报类型枚举
enum PerformanceAlertType {
  cpuHigh,
  memoryHigh,
  diskHigh,
  networkHigh,
  systemOverload,
  diskLowSpeed,
}

/// 性能警报级别枚举
enum PerformanceAlertLevel {
  warning,
  critical,
  emergency,
}

/// 报告格式枚举
enum ReportFormat { csv, json, pdf }

/// 性能警报配置类
class PerformanceAlertConfig {
  final bool enabled;
  final double cpuThreshold;
  final double memoryThreshold;
  final double diskThreshold;
  final double networkThreshold;
  final double diskSpeedLowThreshold; // 磁盘读写速度低阈值 (KB/s)
  final Duration alertCooldown;
  final Map<PerformanceAlertLevel, Duration> levelThresholds;

  // 系统过载检测相关阈值
  final double cpuOverloadThreshold;
  final double memoryOverloadThreshold;
  final double diskOverloadThreshold;
  final double gpuOverloadThreshold;
  final int overloadMetricsCount;
  final double systemLoadThreshold;

  const PerformanceAlertConfig({
    this.enabled = true,
    this.cpuThreshold = 80.0,
    this.memoryThreshold = 85.0,
    this.diskThreshold = 90.0,
    this.networkThreshold = 1000.0, // MB/s
    this.diskSpeedLowThreshold = 10240.0, // 10MB/s (10240KB/s) 作为低速阈值
    this.alertCooldown = const Duration(minutes: 5),
    this.levelThresholds = const {
      PerformanceAlertLevel.warning: Duration(seconds: 30),
      PerformanceAlertLevel.critical: Duration(minutes: 2),
      PerformanceAlertLevel.emergency: Duration(minutes: 5),
    },

    // 系统过载检测默认值
    this.cpuOverloadThreshold = 70.0,
    this.memoryOverloadThreshold = 75.0,
    this.diskOverloadThreshold = 80.0,
    this.gpuOverloadThreshold = 75.0,
    this.overloadMetricsCount = 2, // 至少两项指标异常触发系统过载警报
    this.systemLoadThreshold = 70.0, // 系统负载分数阈值
  });

  PerformanceAlertConfig copyWith({
    bool? enabled,
    double? cpuThreshold,
    double? memoryThreshold,
    double? diskThreshold,
    double? networkThreshold,
    double? diskSpeedLowThreshold,
    Duration? alertCooldown,
    Map<PerformanceAlertLevel, Duration>? levelThresholds,
    double? cpuOverloadThreshold,
    double? memoryOverloadThreshold,
    double? diskOverloadThreshold,
    double? gpuOverloadThreshold,
    int? overloadMetricsCount,
    double? systemLoadThreshold,
  }) {
    return PerformanceAlertConfig(
      enabled: enabled ?? this.enabled,
      cpuThreshold: cpuThreshold ?? this.cpuThreshold,
      memoryThreshold: memoryThreshold ?? this.memoryThreshold,
      diskThreshold: diskThreshold ?? this.diskThreshold,
      networkThreshold: networkThreshold ?? this.networkThreshold,
      diskSpeedLowThreshold:
          diskSpeedLowThreshold ?? this.diskSpeedLowThreshold,
      alertCooldown: alertCooldown ?? this.alertCooldown,
      levelThresholds: levelThresholds ?? this.levelThresholds,

      // 过载检测配置的复制
      cpuOverloadThreshold: cpuOverloadThreshold ?? this.cpuOverloadThreshold,
      memoryOverloadThreshold:
          memoryOverloadThreshold ?? this.memoryOverloadThreshold,
      diskOverloadThreshold:
          diskOverloadThreshold ?? this.diskOverloadThreshold,
      gpuOverloadThreshold: gpuOverloadThreshold ?? this.gpuOverloadThreshold,
      overloadMetricsCount: overloadMetricsCount ?? this.overloadMetricsCount,
      systemLoadThreshold: systemLoadThreshold ?? this.systemLoadThreshold,
    );
  }
}

/// 性能警报类
class PerformanceAlert {
  final PerformanceAlertType type;
  final PerformanceAlertLevel level;
  final String message;
  final double currentValue;
  final double threshold;
  final DateTime timestamp;
  final Map<String, dynamic> additionalData;

  const PerformanceAlert({
    required this.type,
    required this.level,
    required this.message,
    required this.currentValue,
    required this.threshold,
    required this.timestamp,
    this.additionalData = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.toString().split('.').last,
      'level': level.toString().split('.').last,
      'message': message,
      'currentValue': currentValue,
      'threshold': threshold,
      'timestamp': timestamp.toIso8601String(),
      'additionalData': additionalData,
    };
  }

  factory PerformanceAlert.fromJson(Map<String, dynamic> json) {
    return PerformanceAlert(
      type: PerformanceAlertType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => PerformanceAlertType.cpuHigh,
      ),
      level: PerformanceAlertLevel.values.firstWhere(
        (e) => e.toString().split('.').last == json['level'],
        orElse: () => PerformanceAlertLevel.warning,
      ),
      message: json['message']?.toString() ?? '',
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      threshold: (json['threshold'] as num?)?.toDouble() ?? 0.0,
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      additionalData: json['additionalData'] as Map<String, dynamic>? ?? {},
    );
  }
}

/// 系统性能数据类
class SystemPerformanceData {
  final double cpuUsage; // CPU使用率(%)
  final int totalMemory; // 总内存(MB)
  final int usedMemory; // 已用内存(MB)
  final int freeMemory; // 可用内存(MB)
  final double diskUsage; // 磁盘使用率(%)
  final int diskTotal; // 总磁盘空间(MB)
  final int diskUsed; // 已用磁盘空间(MB)
  final int diskFree; // 可用磁盘空间(MB)
  final int networkSent; // 网络发送字节数
  final int networkReceived; // 网络接收字节数
  final double gpuUsage; // GPU使用率(%)
  final double diskReadSpeed; // 磁盘读取速度(KB/s)
  final double diskWriteSpeed; // 磁盘写入速度(KB/s)
  final DateTime timestamp; // 数据采集时间戳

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
    this.gpuUsage = 0.0,
    this.diskReadSpeed = 0.0,
    this.diskWriteSpeed = 0.0,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'cpuUsage': cpuUsage,
      'totalMemory': totalMemory,
      'usedMemory': usedMemory,
      'freeMemory': freeMemory,
      'diskUsage': diskUsage,
      'diskTotal': diskTotal,
      'diskUsed': diskUsed,
      'diskFree': diskFree,
      'networkSent': networkSent,
      'networkReceived': networkReceived,
      'gpuUsage': gpuUsage,
      'diskReadSpeed': diskReadSpeed,
      'diskWriteSpeed': diskWriteSpeed,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory SystemPerformanceData.fromJson(Map<String, dynamic> json) {
    return SystemPerformanceData(
      cpuUsage: (json['cpuUsage'] as num?)?.toDouble() ?? 0.0,
      totalMemory: (json['totalMemory'] as num?)?.toInt() ?? 0,
      usedMemory: (json['usedMemory'] as num?)?.toInt() ?? 0,
      freeMemory: (json['freeMemory'] as num?)?.toInt() ?? 0,
      diskUsage: (json['diskUsage'] as num?)?.toDouble() ?? 0.0,
      diskTotal: (json['diskTotal'] as num?)?.toInt() ?? 0,
      diskUsed: (json['diskUsed'] as num?)?.toInt() ?? 0,
      diskFree: (json['diskFree'] as num?)?.toInt() ?? 0,
      networkSent: (json['networkSent'] as num?)?.toInt() ?? 0,
      networkReceived: (json['networkReceived'] as num?)?.toInt() ?? 0,
      gpuUsage: (json['gpuUsage'] as num?)?.toDouble() ?? 0.0,
      diskReadSpeed: (json['diskReadSpeed'] as num?)?.toDouble() ?? 0.0,
      diskWriteSpeed: (json['diskWriteSpeed'] as num?)?.toDouble() ?? 0.0,
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  /// 转为可读字符串，便于日志与调试
  @override
  String toString() {
    return '''
CPU使用率: ${cpuUsage.toStringAsFixed(1)}%
GPU使用率: ${gpuUsage.toStringAsFixed(1)}%
内存: ${usedMemory}MB/${totalMemory}MB (${totalMemory > 0 ? (usedMemory / totalMemory * 100).toStringAsFixed(1) : '0.0'}%)
磁盘: ${diskUsed}MB/${diskTotal}MB (${diskUsage.toStringAsFixed(1)}%)
磁盘读写: 读 ${diskReadSpeed.toStringAsFixed(1)}KB/s, 写 ${diskWriteSpeed.toStringAsFixed(1)}KB/s
网络: 发送 ${networkSent}B, 接收 ${networkReceived}B
时间: $timestamp
''';
  }
}

/// 性能监控器类
/// 负责采集系统性能数据、触发性能警报等

/// 性能监控器类
class PerformanceMonitor {
  Timer? _performanceTimer;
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

  // 用于跟踪初始化状态
  bool _initialized = false;

  // 性能警报相关
  PerformanceAlertConfig _alertConfig = const PerformanceAlertConfig();

  /// 检查性能监控器是否已初始化
  bool get isInitialized => _initialized;
  final StreamController<PerformanceAlert> _alertController =
      StreamController<PerformanceAlert>.broadcast();
  final List<PerformanceAlert> _alertHistory = [];
  final List<PerformanceAlert> _activeAlerts = [];
  final Map<PerformanceAlertType, DateTime> _lastAlertTimes = {};
  SystemPerformanceData? _prevPerformanceData;

  // 性能数据历史记录，用于趋势分析

  /// 初始化性能监控器
  void initialize({
    int samplingInterval = 1,
    bool enableCpuMonitoring = true,
    bool enableMemoryMonitoring = true,
    bool enableDiskMonitoring = true,
    bool enableNetworkMonitoring = true,
  }) {
    log.LogManager.logInfo('初始化性能监控器', 'PerformanceMonitor');

    try {
      // 初始化所有状态变量
      _prevNetworkSent = 0;
      _prevNetworkReceived = 0;
      _lastNetworkUpdate = null;
      _lastPerformanceData = null;

      // 确保历史数据列表已初始化
      if (_performanceHistory.isEmpty) {
        // _performanceHistory已经在声明时初始化，这里只是确保安全
        log.LogManager.logDebug('确认性能历史数据列表已初始化', 'PerformanceMonitor');
      }

      // 设置配置参数，确保采样间隔有效
      _samplingInterval = samplingInterval.clamp(1, 60); // 限制在1-60秒之间
      _enableCpuMonitoring = enableCpuMonitoring;
      _enableMemoryMonitoring = enableMemoryMonitoring;
      _enableDiskMonitoring = enableDiskMonitoring;
      _enableNetworkMonitoring = enableNetworkMonitoring;

      // 立即收集一次数据作为初始值
      _collectPerformanceData().then((data) {
        try {
          _lastPerformanceData = data;
          _performanceHistory.add(data);
          log.LogManager.logInfo('初始性能数据已收集', 'PerformanceMonitor');
        } catch (addError) {
          log.LogManager.logError(
              '添加初始性能数据失败: $addError', 'PerformanceMonitor');
        }
      }).catchError((error) {
        log.LogManager.logError('收集初始性能数据失败: $error', 'PerformanceMonitor');
        // 创建默认数据作为后备
        _lastPerformanceData = SystemPerformanceData(
          cpuUsage: 0.0,
          totalMemory: 8192,
          usedMemory: 4096,
          freeMemory: 4096,
          diskUsage: 0.0,
          diskTotal: 100000,
          diskUsed: 50000,
          diskFree: 50000,
          networkSent: 0,
          networkReceived: 0,
          timestamp: DateTime.now(),
        );
      });

      // 启动性能监控定时器
      try {
        // 确保之前的定时器已取消（如果存在）
        _performanceTimer?.cancel();
      } catch (e) {
        // 忽略错误
      }

      _performanceTimer =
          Timer.periodic(Duration(seconds: _samplingInterval), (timer) {
        try {
          _updatePerformanceData();
        } catch (updateError) {
          log.LogManager.logError(
              '定时器更新性能数据失败: $updateError', 'PerformanceMonitor');
          // 定时器继续运行，不中断
        }
      });

      _initialized = true;
      log.LogManager.logInfo('性能监控器初始化完成', 'PerformanceMonitor');
    } catch (e) {
      log.LogManager.logError('性能监控器初始化失败: $e', 'PerformanceMonitor');
      // 不重新抛出异常，而是尝试清理资源并继续运行
      try {
        _performanceTimer?.cancel();
      } catch (e) {
        log.LogManager.logError('取消性能监控定时器时出错: $e', 'PerformanceMonitor');
      }

      // 创建默认数据，确保应用不会崩溃
      _lastPerformanceData = SystemPerformanceData(
        cpuUsage: 0.0,
        totalMemory: 8192,
        usedMemory: 4096,
        freeMemory: 4096,
        diskUsage: 0.0,
        diskTotal: 100000,
        diskUsed: 50000,
        diskFree: 50000,
        networkSent: 0,
        networkReceived: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 启动性能监控
  /// 当尚未初始化时将进行初始化，并启动定时采集
  void startMonitoring() {
    try {
      if (!_initialized) {
        initialize();
        return;
      }
      _performanceTimer?.cancel();
      _performanceTimer =
          Timer.periodic(Duration(seconds: _samplingInterval), (timer) {
        _updatePerformanceData();
      });
      log.LogManager.logInfo('性能监控已启动', 'PerformanceMonitor');
    } catch (e) {
      log.LogManager.logError('启动性能监控失败: $e', 'PerformanceMonitor');
    }
  }

  /// 停止性能监控
  /// 取消定时器但保留历史与配置
  void stopMonitoring() {
    try {
      _performanceTimer?.cancel();
      _performanceTimer = null;
      log.LogManager.logInfo('性能监控已停止', 'PerformanceMonitor');
    } catch (e) {
      log.LogManager.logError('停止性能监控失败: $e', 'PerformanceMonitor');
    }
  }

  /// 更新性能监控器设置
  void updateSettings(
      {int? samplingInterval,
      bool? enableCpuMonitoring,
      bool? enableMemoryMonitoring,
      bool? enableDiskMonitoring,
      bool? enableNetworkMonitoring}) {
    log.LogManager.logInfo('更新性能监控器设置', 'PerformanceMonitor');

    try {
      // 更新配置参数
      bool timerNeedRestart = false;

      if (samplingInterval != null) {
        final newInterval = samplingInterval.clamp(1, 60); // 限制在1-60秒之间
        if (newInterval != _samplingInterval) {
          _samplingInterval = newInterval;
          timerNeedRestart = true;
        }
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
      if (timerNeedRestart) {
        try {
          // 安全取消当前定时器
          // 安全检查并取消定时器
          _performanceTimer?.cancel();

          // 创建新的定时器
          _performanceTimer =
              Timer.periodic(Duration(seconds: _samplingInterval), (timer) {
            try {
              _updatePerformanceData();
            } catch (updateError) {
              log.LogManager.logError(
                  '定时器更新性能数据失败: $updateError', 'PerformanceMonitor');
              // 定时器继续运行，不中断
            }
          });

          log.LogManager.logInfo(
              '性能监控定时器已重启，新的间隔: $_samplingInterval秒', 'PerformanceMonitor');
        } catch (timerError) {
          log.LogManager.logError(
              '重启性能监控定时器失败: $timerError', 'PerformanceMonitor');
          // 尝试最小化的恢复
          try {
            if (_performanceTimer?.isActive == false) {
              _performanceTimer = Timer.periodic(Duration(seconds: 1), (timer) {
                try {
                  _updatePerformanceData();
                } catch (e) {
                  log.LogManager.logError(
                      '恢复模式下更新性能数据失败: $e', 'PerformanceMonitor');
                }
              });
            }
          } catch (e) {
            log.LogManager.logError('获取初始性能数据失败: $e', 'PerformanceMonitor');
          }
        }
      }

      log.LogManager.logInfo('性能监控器设置更新完成', 'PerformanceMonitor');
    } catch (e) {
      log.LogManager.logError('更新性能监控器设置异常: $e', 'PerformanceMonitor');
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

        // 检查性能警报
        _checkPerformanceAlerts(performanceData);

        // 记录性能数据更新日志（每10秒记录一次）
        if (_performanceHistory.length % 10 == 0) {
          log.LogManager.logDebug(
              '性能数据已更新: CPU=${performanceData.cpuUsage.toStringAsFixed(1)}%, 内存=${performanceData.usedMemory}MB/${performanceData.totalMemory}MB',
              'PerformanceMonitor');
        }
      });
    } catch (e) {
      log.LogManager.logError('更新性能数据失败: $e', 'PerformanceMonitor');
    }
  }

  /// 收集当前性能数据
  Future<SystemPerformanceData> _collectPerformanceData() async {
    try {
      // 根据配置获取CPU使用率
      double cpuUsage = 0.0;
      if (_enableCpuMonitoring) {
        try {
          final monitor = SystemMonitorUtil();
          cpuUsage = await monitor.getCpuUsage();
          // 确保CPU使用率在有效范围内
          cpuUsage = cpuUsage.clamp(0.0, 100.0);
        } catch (e) {
          log.LogManager.logError('获取CPU使用率失败: $e', 'PerformanceMonitor');
          cpuUsage = 0.0;
        }
      }

      // 根据配置获取内存信息
      int totalMemory = 0;
      int usedMemory = 0;
      int freeMemory = 0;
      if (_enableMemoryMonitoring) {
        try {
          final monitor = SystemMonitorUtil();
          final totalBytes = await monitor.getTotalMemory();
          final usedBytes = await monitor.getUsedMemory();
          totalMemory = (totalBytes / (1024 * 1024)).toInt();
          usedMemory = (usedBytes / (1024 * 1024)).toInt();
          freeMemory = totalMemory - usedMemory;

          // 验证内存数据的合理性
          if (totalMemory < 0) totalMemory = 0;
          if (usedMemory < 0) usedMemory = 0;
          if (freeMemory < 0) freeMemory = 0;
          if (totalMemory > 0 && usedMemory > totalMemory) {
            // 内存数据异常，调整为合理值
            usedMemory = totalMemory ~/ 2;
            freeMemory = totalMemory - usedMemory;
          }
        } catch (e) {
          log.LogManager.logError('获取内存信息失败: $e', 'PerformanceMonitor');
          // 使用默认值
          totalMemory = 8192; // MB
          usedMemory = 4096; // MB
          freeMemory = 4096; // MB
        }
      }

      // 根据配置获取磁盘信息
      double diskUsage = 0.0;
      int diskTotal = 0;
      int diskUsed = 0;
      int diskFree = 0;
      if (_enableDiskMonitoring) {
        try {
          final diskInfo = await _getDiskInfo();
          diskTotal = diskInfo['totalSpaceMB'] as int? ?? 0;
          diskUsed = diskInfo['usedSpaceMB'] as int? ?? 0;
          diskFree = diskInfo['freeSpaceMB'] as int? ?? 0;
          diskUsage = diskInfo['usagePercentage'] as double? ?? 0.0;

          // 验证磁盘数据的合理性
          if (diskTotal < 0) diskTotal = 0;
          if (diskUsed < 0) diskUsed = 0;
          if (diskFree < 0) diskFree = 0;
          if (diskTotal > 0 && diskUsed > diskTotal) {
            // 磁盘数据异常，调整为合理值
            diskUsed = diskTotal ~/ 2;
            diskFree = diskTotal - diskUsed;
            diskUsage = 50.0;
          }
          // 确保使用率在有效范围内
          diskUsage = diskUsage.clamp(0.0, 100.0);
        } catch (e) {
          log.LogManager.logError('获取磁盘信息失败: $e', 'PerformanceMonitor');
          // 使用默认值
          diskTotal = 100000; // 100GB (MB)
          diskUsed = 50000; // 50GB (MB)
          diskFree = 50000; // 50GB (MB)
          diskUsage = 50.0;
        }
      }

      // 根据配置获取网络信息
      int networkSent = 0;
      int networkReceived = 0;
      if (_enableNetworkMonitoring) {
        try {
          final currentTime = DateTime.now();
          // 首次调用时初始化
          if (_lastNetworkUpdate == null) {
            _lastNetworkUpdate = currentTime;
            // 获取初始网络统计数据
            final initialStats = await _getNetworkStats();
            _prevNetworkSent = initialStats['sent'] ?? 0;
            _prevNetworkReceived = initialStats['received'] ?? 0;
          } else {
            // 获取实际的网络统计信息
            final timeDiff =
                currentTime.difference(_lastNetworkUpdate!).inSeconds;
            if (timeDiff > 0) {
              final currentStats = await _getNetworkStats();
              final currentSent = currentStats['sent'] ?? 0;
              final currentReceived = currentStats['received'] ?? 0;

              // 计算增量，防止溢出
              try {
                networkSent = (currentSent - _prevNetworkSent).abs();
                networkReceived =
                    (currentReceived - _prevNetworkReceived).abs();
              } catch (e) {
                // 处理可能的溢出
                networkSent = 0;
                networkReceived = 0;
              }

              // 限制网络数据的最大值，避免异常大的值
              const maxNetworkValue = 1024 * 1024 * 1024; // 1GB
              if (networkSent > maxNetworkValue) networkSent = maxNetworkValue;
              if (networkReceived > maxNetworkValue) {
                networkReceived = maxNetworkValue;
              }

              _prevNetworkSent = currentSent;
              _prevNetworkReceived = currentReceived;
              _lastNetworkUpdate = currentTime;
            }
          }
        } catch (e) {
          log.LogManager.logError('获取网络信息失败: $e', 'PerformanceMonitor');
          networkSent = 0;
          networkReceived = 0;
        }
      }

      // 获取实际磁盘读写速度
      double diskReadSpeed = 0.0;
      double diskWriteSpeed = 0.0;
      if (_enableDiskMonitoring) {
        try {
          final diskIO = await _getDiskIO();
          diskReadSpeed = diskIO['readSpeed'] ?? 0.0;
          diskWriteSpeed = diskIO['writeSpeed'] ?? 0.0;
        } catch (e) {
          log.LogManager.logError('获取磁盘I/O速度失败: $e', 'PerformanceMonitor');
        }
      }

      // 获取实际GPU使用率
      double gpuUsage = 0.0;
      if (_enableCpuMonitoring) {
        try {
          gpuUsage = await _getGPUUsage();
          gpuUsage = gpuUsage.clamp(0.0, 100.0);
        } catch (e) {
          log.LogManager.logError('获取GPU使用率失败: $e', 'PerformanceMonitor');
        }
      }

      return SystemPerformanceData(
        cpuUsage: cpuUsage,
        totalMemory: totalMemory,
        usedMemory: usedMemory,
        freeMemory: freeMemory,
        diskUsage: diskUsage,
        diskTotal: diskTotal,
        diskUsed: diskUsed,
        diskFree: diskFree,
        networkSent: networkSent,
        networkReceived: networkReceived,
        gpuUsage: gpuUsage,
        diskReadSpeed: diskReadSpeed,
        diskWriteSpeed: diskWriteSpeed,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      log.LogManager.logError('收集性能数据异常: $e', 'PerformanceMonitor');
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
        gpuUsage: 0.0,
        diskReadSpeed: 0.0,
        diskWriteSpeed: 0.0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 获取磁盘I/O性能数据（平台无关方法）
  Future<Map<String, dynamic>> _getDiskIO() async {
    final diskIO = <String, dynamic>{
      'readSpeed': 0.0,
      'writeSpeed': 0.0,
    };

    if (!kIsWeb && io.Platform.isWindows) {
      return _getDiskIOWindows();
    } else if (!kIsWeb && io.Platform.isLinux) {
      return _getDiskIOLinux();
    } else if (!kIsWeb && io.Platform.isMacOS) {
      return _getDiskIOMacOS();
    }

    log.LogManager.logWarning('不支持的操作系统，无法获取磁盘I/O数据', 'PerformanceMonitor');
    return diskIO;
  }

  /// 获取Windows系统磁盘I/O性能数据
  Future<Map<String, dynamic>> _getDiskIOWindows() async {
    final diskIO = <String, dynamic>{
      'readSpeed': 0.0,
      'writeSpeed': 0.0,
    };

    try {
      // 使用PowerShell获取磁盘性能计数器
      final String psCommand = '''
      Get-Counter -Counter "\\PhysicalDisk(_Total)\\Disk Read Bytes/sec", "\\PhysicalDisk(_Total)\\Disk Write Bytes/sec" |
      Select-Object -ExpandProperty CounterSamples |
      ForEach-Object {
        @{Name = \$_.Path; Value = \$_.CookedValue}
      } | ConvertTo-Json''';

      final process = await platform.Process.start(
        'powershell',
        ['-Command', psCommand],
        runInShell: true,
      );

      final output = await process.stdout.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;

      if (exitCode == 0 && output.isNotEmpty) {
        try {
          final decodedData = jsonDecode(output) as List;
          double readBytesPerSec = 0.0;
          double writeBytesPerSec = 0.0;

          for (var counter in decodedData) {
            if (counter is Map<String, dynamic>) {
              final path = counter['Name'] as String? ?? '';
              final value = counter['Value'] as double? ?? 0.0;

              if (path.contains('Read Bytes/sec')) {
                readBytesPerSec = value;
              } else if (path.contains('Write Bytes/sec')) {
                writeBytesPerSec = value;
              }
            }
          }

          // 转换为KB/s
          diskIO['readSpeed'] = readBytesPerSec / 1024;
          diskIO['writeSpeed'] = writeBytesPerSec / 1024;
        } catch (e) {
          log.LogManager.logError('解析磁盘I/O数据失败: $e', 'PerformanceMonitor');
        }
      }
    } catch (e) {
      log.LogManager.logError('获取Windows磁盘I/O数据异常: $e', 'PerformanceMonitor');
    }

    return diskIO;
  }

  /// 获取Linux系统磁盘I/O性能数据
  Future<Map<String, dynamic>> _getDiskIOLinux() async {
    final diskIO = <String, dynamic>{
      'readSpeed': 0.0,
      'writeSpeed': 0.0,
    };

    try {
      // Linux下读取/proc/diskstats获取磁盘I/O信息
      final platform.File diskStatsFile = platform.File('/proc/diskstats');
      if (await diskStatsFile.exists()) {
        final String content = await diskStatsFile.readAsString();
        final lines = content.split('\n');

        // 查找总磁盘统计（或累加所有磁盘）
        double readSectors = 0.0;
        double writeSectors = 0.0;

        for (var line in lines) {
          if (line.trim().isEmpty) continue;

          final parts = line.trim().split(RegExp(r'\s+'));
          if (parts.length >= 14) {
            // 跳过分区，只处理物理磁盘（通常以数字开头的设备名）
            final deviceName = parts[2];
            if (!deviceName.startsWith(RegExp(r'[a-z]+\d+$'))) continue;

            readSectors += double.parse(parts[5]);
            writeSectors += double.parse(parts[9]);
          }
        }

        // 假设每个扇区512字节，转换为KB/s
        // 注意：这里需要两次采样计算速率，简化处理
        diskIO['readSpeed'] = (readSectors * 512) / 1024;
        diskIO['writeSpeed'] = (writeSectors * 512) / 1024;
      }
    } catch (e) {
      log.LogManager.logError('获取Linux磁盘I/O数据异常: $e', 'PerformanceMonitor');
    }

    return diskIO;
  }

  /// 获取macOS系统磁盘I/O性能数据
  Future<Map<String, dynamic>> _getDiskIOMacOS() async {
    final diskIO = <String, dynamic>{
      'readSpeed': 0.0,
      'writeSpeed': 0.0,
    };

    try {
      // 使用iostat命令获取磁盘I/O信息
      final process = await platform.Process.start(
        'iostat',
        ['-d', '1', '2'], // 间隔1秒，采样2次
        runInShell: true,
      );

      final output = await process.stdout.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;

      if (exitCode == 0 && output.isNotEmpty) {
        // 解析iostat输出，提取读写速率
        // 注意：实际解析逻辑需要根据iostat输出格式调整
        final lines = output.split('\n');
        for (var i = 0; i < lines.length; i++) {
          if (lines[i].contains('disk0')) {
            final parts = lines[i].trim().split(RegExp(r'\s+'));
            if (parts.length >= 6) {
              // 假设第4和第5列分别是读取和写入的块数
              diskIO['readSpeed'] =
                  double.parse(parts[3]) * 512 / 1024; // 假设每个块512字节
              diskIO['writeSpeed'] = double.parse(parts[4]) * 512 / 1024;
            }
            break;
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取macOS磁盘I/O数据异常: $e', 'PerformanceMonitor');
    }

    return diskIO;
  }

  /// 获取GPU使用率
  Future<double> _getGPUUsage() async {
    try {
      // 在Windows系统上使用PowerShell获取GPU使用率
      // 方法1: 使用Windows性能计数器
      final String psCommand = '''
      Get-Counter -Counter "\\GPU Engine(*)\\Utilization Percentage" |
      Select-Object -ExpandProperty CounterSamples |
      Where-Object { \$_.InstanceName -like "engtype_3D*" } |
      Measure-Object -Property CookedValue -Average |
      Select-Object -ExpandProperty Average''';

      final process = await platform.Process.start(
        'powershell',
        ['-Command', psCommand],
        runInShell: true,
      );

      final output = await process.stdout.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;

      if (exitCode == 0 && output.isNotEmpty && output.trim().isNotEmpty) {
        final gpuUsage = double.tryParse(output.trim());
        if (gpuUsage != null) {
          return gpuUsage;
        }
      }

      // 方法2: 如果方法1失败，尝试使用WMI获取GPU信息作为备选
      final String wmiCommand = '''
      Get-CimInstance -Namespace root\\cimv2 -ClassName Win32_VideoController |
      Select-Object Name''';

      final wmiProcess = await platform.Process.start(
        'powershell',
        ['-Command', wmiCommand],
        runInShell: true,
      );

      await wmiProcess.stdout.transform(utf8.decoder).join();
      await wmiProcess.exitCode;

      // 由于无法直接通过简单命令获取GPU使用率，这里返回0
      // 实际应用中应考虑使用专用库或更复杂的方法
    } catch (e) {
      log.LogManager.logError('获取GPU使用率异常: $e', 'PerformanceMonitor');
    }

    return 0.0;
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
      if (!kIsWeb && io.Platform.isWindows) {
        // 首先尝试wmic方法
        try {
          final result = await platform.Process.run(
              'wmic', ['logicaldisk', 'get', 'DeviceID,Size,FreeSpace']);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final lines = output.trim().split('\n').skip(1); // 跳过标题行

            int totalSpaceBytes = 0;
            int freeSpaceBytes = 0;

            for (final line in lines) {
              if (line.trim().isEmpty) continue;

              try {
                final parts = line.trim().split(RegExp('\\s+'));
                if (parts.length >= 3) {
                  // 确保解析正确的列
                  final freeSpace =
                      double.tryParse(parts[parts.length - 2]) ?? 0;
                  final totalSize =
                      double.tryParse(parts[parts.length - 1]) ?? 0;

                  // 只累加有效的磁盘空间数据
                  if (totalSize > 0 && freeSpace >= 0) {
                    totalSpaceBytes += totalSize.toInt();
                    freeSpaceBytes += freeSpace.toInt();
                  }
                }
              } catch (parseError) {
                log.LogManager.logWarning(
                    '解析单行磁盘信息失败: $parseError', 'PerformanceMonitor');
                // 继续处理下一行
                continue;
              }
            }

            // 验证收集到的数据
            if (totalSpaceBytes > 0) {
              final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
              final usagePercentage = (usedSpaceBytes / totalSpaceBytes) * 100;

              // 转换为MB
              info['totalSpaceMB'] = (totalSpaceBytes / (1024 * 1024)).toInt();
              info['usedSpaceMB'] = (usedSpaceBytes / (1024 * 1024)).toInt();
              info['freeSpaceMB'] = (freeSpaceBytes / (1024 * 1024)).toInt();
              info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
            } else {
              log.LogManager.logWarning(
                  '未收集到有效磁盘信息，使用备用方法', 'PerformanceMonitor');
              throw Exception('No valid disk data collected');
            }
          } else {
            log.LogManager.logWarning(
                'wmic命令执行失败或无输出，使用备用方法', 'PerformanceMonitor');
            throw Exception('wmic command failed');
          }
        } catch (primaryError) {
          // 备用方法：使用PowerShell
          try {
            log.LogManager.logInfo(
                '尝试使用PowerShell获取磁盘信息', 'PerformanceMonitor');
            final result = await runExecutableArguments('powershell', [
              '-Command',
              "Get-PSDrive -PSProvider FileSystem | ForEach-Object { [PSCustomObject]@{ Used = \$_.Used; Free = \$_.Free } } | ConvertTo-Json"
            ]);

            if (result.exitCode == 0 &&
                result.stdout != null &&
                result.stdout.toString().trim().isNotEmpty) {
              try {
                final jsonOutput = result.stdout.toString().trim();
                List<dynamic> drivesList;

                // 处理JSON数组或单个对象
                if (jsonOutput.startsWith('[') && jsonOutput.endsWith(']')) {
                  drivesList = jsonDecode(jsonOutput) as List<dynamic>;
                } else {
                  drivesList = [jsonDecode(jsonOutput)];
                }

                int totalSpaceBytes = 0;
                int freeSpaceBytes = 0;

                for (var drive in drivesList) {
                  final used = drive['Used'] as int? ?? 0;
                  final free = drive['Free'] as int? ?? 0;
                  totalSpaceBytes += (used + free);
                  freeSpaceBytes += free;
                }

                if (totalSpaceBytes > 0) {
                  final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
                  final usagePercentage =
                      (usedSpaceBytes / totalSpaceBytes) * 100;

                  // 转换为MB
                  info['totalSpaceMB'] =
                      (totalSpaceBytes / (1024 * 1024)).toInt();
                  info['usedSpaceMB'] =
                      (usedSpaceBytes / (1024 * 1024)).toInt();
                  info['freeSpaceMB'] =
                      (freeSpaceBytes / (1024 * 1024)).toInt();
                  info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
                }
              } catch (jsonError) {
                log.LogManager.logError(
                    '解析PowerShell磁盘JSON失败: $jsonError', 'PerformanceMonitor');
              }
            }
          } catch (secondaryError) {
            log.LogManager.logError(
                'PowerShell获取磁盘信息失败: $secondaryError', 'PerformanceMonitor');
          }
        }
      } else if (!kIsWeb && (platform.Platform.isLinux || platform.Platform.isMacOS)) {
        // Unix/Linux/MacOS的磁盘信息获取方式
        try {
          // 首先尝试使用更精确的df -B 1
          final result = await platform.Process.run('df', ['-B', '1']);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final lines = output.trim().split('\n').skip(1); // 跳过标题行

            int totalSpaceBytes = 0;
            int freeSpaceBytes = 0;

            for (final line in lines) {
              if (line.trim().isEmpty) continue;

              final parts = line.trim().split(RegExp('\\s+'));
              if (parts.length >= 6) {
                try {
                  // 第一列是挂载点，第二列是总大小，第四列是空闲
                  if (!kIsWeb && platform.Platform.isLinux && parts[0].startsWith('/dev/')) {
                    final totalSize = int.tryParse(parts[1]) ?? 0;
                    final freeSize = int.tryParse(parts[3]) ?? 0;
                    if (totalSize > 0) {
                      totalSpaceBytes += totalSize;
                      freeSpaceBytes += freeSize;
                    }
                  } else if (!kIsWeb && platform.Platform.isMacOS && parts[0].startsWith('/dev/')) {
                    final totalSize = int.tryParse(parts[1]) ?? 0;
                    final usedSize = int.tryParse(parts[2]) ?? 0;
                    if (totalSize > 0) {
                      totalSpaceBytes += totalSize;
                      freeSpaceBytes += (totalSize - usedSize);
                    }
                  }
                } catch (parseError) {
                  log.LogManager.logWarning(
                      '解析磁盘信息失败: $parseError', 'PerformanceMonitor');
                }
              }
            }

            if (totalSpaceBytes > 0) {
              final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
              final usagePercentage = (usedSpaceBytes / totalSpaceBytes) * 100;

              // 转换为MB
              info['totalSpaceMB'] = (totalSpaceBytes / (1024 * 1024)).toInt();
              info['usedSpaceMB'] = (usedSpaceBytes / (1024 * 1024)).toInt();
              info['freeSpaceMB'] = (freeSpaceBytes / (1024 * 1024)).toInt();
              info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
            } else {
              // 退回到简化处理
              log.LogManager.logWarning(
                  'df -B 1未返回有效数据，使用简化处理', 'PerformanceMonitor');
              throw Exception('df -B 1 failed');
            }
          }
        } catch (primaryError) {
          // 简化处理
          final result = await platform.Process.run('df', ['-h']);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final lines = output.trim().split('\n').skip(1); // 跳过标题行

            // 这里简化处理，只统计第一个磁盘分区
            for (final line in lines) {
              final parts = line.trim().split(RegExp('\\s+'));
              if (parts.length >= 6) {
                try {
                  // 解析使用率百分比
                  final usagePercentage =
                      double.tryParse(parts[4].replaceAll('%', '')) ?? 0.0;

                  // 简单模拟MB值，实际应用中需要更精确的解析
                  info['totalSpaceMB'] = 100000; // 示例值
                  info['usedSpaceMB'] =
                      (100000 * usagePercentage / 100).toInt();
                  info['freeSpaceMB'] = 100000 - info['usedSpaceMB'];
                  info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
                  break; // 只取第一个分区
                } catch (e) {
                  log.LogManager.logWarning(
                      '解析磁盘信息失败: $e', 'PerformanceMonitor');
                }
              }
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取磁盘信息异常: $e', 'PerformanceMonitor');
      // 提供默认值
      info['totalSpaceMB'] = 100000; // 100GB (MB)
      info['usedSpaceMB'] = 50000; // 50GB (MB)
      info['freeSpaceMB'] = 50000; // 50GB (MB)
      info['usagePercentage'] = 50.0;
    }

    // 最终验证返回值的合理性
    if (info['totalSpaceMB'] <= 0) {
      info['totalSpaceMB'] = 100000;
      info['usedSpaceMB'] = 50000;
      info['freeSpaceMB'] = 50000;
      info['usagePercentage'] = 50.0;
    }

    return info;
  }

  /// 获取网络统计数据
  Future<Map<String, int>> _getNetworkStats() async {
    log.LogManager.logInfo('获取网络统计数据', 'PerformanceMonitor');
    try {
      if (!kIsWeb && platform.Platform.isWindows) {
        // 尝试多种Windows网络统计方法
        // 方法1: PowerShell Get-NetAdapterStatistics
        try {
          final result = await runExecutableArguments('powershell', [
            '-Command',
            "Get-NetAdapterStatistics | Where-Object { -not \$_.Name.Contains('Loopback') } | Select-Object ReceivedBytes, SentBytes | ConvertTo-Json"
          ]);

          if (result.exitCode == 0 && result.stdout != null) {
            final stdoutStr = result.stdout.toString().trim();
            if (stdoutStr.isNotEmpty) {
              try {
                // 清理输出，确保是有效的JSON
                final cleanOutput =
                    stdoutStr.replaceAll('\r\n', '').replaceAll('\n', '');
                List<dynamic> statsList;

                // 处理JSON数组或单个对象
                if (cleanOutput.startsWith('[') && cleanOutput.endsWith(']')) {
                  statsList = jsonDecode(cleanOutput) as List<dynamic>;
                } else {
                  // 尝试作为单个对象处理
                  try {
                    statsList = [jsonDecode(cleanOutput)];
                  } catch (e) {
                    // 如果解析失败，尝试作为数组处理
                    try {
                      statsList = jsonDecode('[$cleanOutput]') as List<dynamic>;
                    } catch (nestedError) {
                      log.LogManager.logError(
                          'JSON格式无法识别: $cleanOutput', 'PerformanceMonitor');
                      throw Exception('Invalid JSON format');
                    }
                  }
                }

                // 汇总所有网络适配器的统计数据
                int totalSent = 0;
                int totalReceived = 0;

                for (var stat in statsList) {
                  if (stat is Map<String, dynamic>) {
                    totalSent += stat['SentBytes'] as int? ?? 0;
                    totalReceived += stat['ReceivedBytes'] as int? ?? 0;
                  }
                }

                // 验证返回的数据
                if (totalSent >= 0 && totalReceived >= 0) {
                  return {'sent': totalSent, 'received': totalReceived};
                }
              } catch (jsonError) {
                log.LogManager.logError(
                    '解析网络统计JSON失败: $jsonError', 'PerformanceMonitor');
                throw Exception('JSON parse error');
              }
            }
          }
        } catch (primaryError) {
          log.LogManager.logWarning(
              'PowerShell获取网络统计失败，使用备用方法', 'PerformanceMonitor');
        }

        // 方法2: netstat -e
        try {
          final netstatResult = await platform.Process.run('netstat', ['-e']);
          if (netstatResult.exitCode == 0 && netstatResult.stdout != null) {
            final stats = _parseNetstatOutput(netstatResult.stdout.toString());
            if (stats['sent'] != null &&
                stats['received'] != null &&
                stats['sent']! >= 0 &&
                stats['received']! >= 0) {
              return stats;
            }
          }
        } catch (secondaryError) {
          log.LogManager.logError(
              'netstat -e获取网络统计失败: $secondaryError', 'PerformanceMonitor');
        }

        // 方法3: 更简单的PowerShell命令
        try {
          final simpleResult = await runExecutableArguments('powershell', [
            '-Command',
            "Get-NetAdapter | Where-Object { -not \$_.Name.Contains('Loopback') } | ForEach-Object { \$_ | Get-NetAdapterStatistics | Select-Object @{Name='Adapter';Expression={\$_.Name}}, ReceivedBytes, SentBytes } | Format-Table -AutoSize"
          ]);

          if (simpleResult.exitCode == 0) {
            log.LogManager.logInfo(
                '使用简单PowerShell命令获取网络统计', 'PerformanceMonitor');
            // 即使无法解析表格输出，至少确认网络命令可以执行
          }
        } catch (tertiaryError) {
          log.LogManager.logError(
              '简单PowerShell命令获取网络统计失败: $tertiaryError', 'PerformanceMonitor');
        }
      } else if (!kIsWeb && platform.Platform.isLinux) {
        // 在Linux上使用/proc/net/dev获取网络统计信息
        try {
          final result = await platform.Process.run('cat', ['/proc/net/dev']);
          if (result.exitCode == 0 && result.stdout != null) {
            final stats = _parseLinuxNetworkStats(result.stdout.toString());
            if (stats['sent'] != null &&
                stats['received'] != null &&
                stats['sent']! >= 0 &&
                stats['received']! >= 0) {
              return stats;
            }
          }
        } catch (linuxError) {
          log.LogManager.logError(
              'Linux获取网络统计失败: $linuxError', 'PerformanceMonitor');
        }
      } else if (!kIsWeb && platform.Platform.isMacOS) {
        // 在MacOS上使用netstat命令获取网络统计信息
        try {
          final result = await platform.Process.run('netstat', ['-ibn']);
          if (result.exitCode == 0 && result.stdout != null) {
            final stats = _parseMacOSNetworkStats(result.stdout.toString());
            if (stats['sent'] != null &&
                stats['received'] != null &&
                stats['sent']! >= 0 &&
                stats['received']! >= 0) {
              return stats;
            }
          }
        } catch (macOSError) {
          log.LogManager.logError(
              'MacOS获取网络统计失败: $macOSError', 'PerformanceMonitor');
        }
      }

      // 所有方法都失败，返回上次的值或默认值
      log.LogManager.logWarning('所有网络统计方法失败，返回安全默认值', 'PerformanceMonitor');
      return {
        'sent': _prevNetworkSent >= 0 ? _prevNetworkSent : 0,
        'received': _prevNetworkReceived >= 0 ? _prevNetworkReceived : 0
      };
    } catch (e) {
      log.LogManager.logError('获取网络统计数据异常: $e', 'PerformanceMonitor');
      // 返回安全默认值
      return {
        'sent': _prevNetworkSent >= 0 ? _prevNetworkSent : 0,
        'received': _prevNetworkReceived >= 0 ? _prevNetworkReceived : 0
      };
    }
  }

  /// 解析Windows netstat -e输出
  Map<String, int> _parseNetstatOutput(String output) {
    try {
      final lines = output.split('\n');

      // 查找包含统计数据的行
      bool foundHeader = false;
      for (var line in lines) {
        if (line.trim().toLowerCase().contains('received') &&
            line.trim().toLowerCase().contains('sent')) {
          foundHeader = true;
          continue;
        }

        if (foundHeader && line.trim().isNotEmpty) {
          final dataLine = line.trim();
          final parts = dataLine.split(RegExp(r'\\s+'));

          // 确保有足够的部分，并且第一部分是数字
          if (parts.isNotEmpty && RegExp(r'^\\d+$').hasMatch(parts[0])) {
            try {
              // 通常第一部分是接收的字节数，第二部分是发送的字节数
              final received = int.tryParse(parts[0]) ?? 0;
              final sent = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

              return {'received': received, 'sent': sent};
            } catch (e) {
              log.LogManager.logError(
                  '解析netstat输出失败: $e', 'PerformanceMonitor');
            }
          }
          break;
        }
      }
    } catch (e) {
      log.LogManager.logError('netstat输出解析过程异常: $e', 'PerformanceMonitor');
    }

    return {'sent': 0, 'received': 0};
  }

  /// 解析Linux网络统计信息
  Map<String, int> _parseLinuxNetworkStats(String output) {
    try {
      final lines = output.split('\n');
      int totalReceived = 0;
      int totalSent = 0;

      for (var line in lines) {
        // 跳过标题行、空行和回环接口
        if (line.contains(':') &&
            !line.startsWith('Inter') &&
            !line.trim().startsWith('lo:')) {
          try {
            final parts = line.trim().split(RegExp(r'\\s+'));
            // 确保有足够的部分并且格式正确
            if (parts.length >= 10) {
              // 通常第1列是接口名，第2列是接收的字节数，第10列是发送的字节数
              // 修正索引：parts[0] 是接口名:，所以字节数在 parts[1] 和 parts[9]
              final receivedBytes = int.tryParse(parts[1]) ?? 0;
              final sentBytes = int.tryParse(parts[9]) ?? 0;

              // 只累加有效数据
              if (receivedBytes >= 0 && sentBytes >= 0) {
                totalReceived += receivedBytes;
                totalSent += sentBytes;
              }
            }
          } catch (e) {
            // 忽略单行解析错误
            log.LogManager.logWarning(
                '解析单行Linux网络统计失败: $e', 'PerformanceMonitor');
            continue;
          }
        }
      }

      return {'received': totalReceived, 'sent': totalSent};
    } catch (e) {
      log.LogManager.logError('Linux网络统计解析过程异常: $e', 'PerformanceMonitor');
      return {'received': 0, 'sent': 0};
    }
  }

  /// 解析MacOS网络统计信息
  Map<String, int> _parseMacOSNetworkStats(String output) {
    try {
      final lines = output.split('\n');
      int totalReceived = 0;
      int totalSent = 0;

      for (var line in lines) {
        // 跳过标题行、空行和回环接口
        if (!line.startsWith('Name') &&
            line.isNotEmpty &&
            !line.startsWith('--') &&
            !line.trim().startsWith('lo0')) {
          try {
            final parts = line.trim().split(RegExp(r'\\s+'));
            // 确保有足够的部分
            if (parts.length >= 7) {
              // 根据不同macOS版本可能需要调整索引
              // 尝试不同的可能位置来获取接收和发送字节数
              int receivedBytes = 0;
              int sentBytes = 0;

              // 尝试几个可能的位置
              for (int i = 3; i < (6 < parts.length ? 6 : parts.length); i++) {
                if (receivedBytes == 0) {
                  receivedBytes = int.tryParse(parts[i]) ?? 0;
                }
              }

              for (int i = 5; i < (8 < parts.length ? 8 : parts.length); i++) {
                if (sentBytes == 0) {
                  sentBytes = int.tryParse(parts[i]) ?? 0;
                }
              }

              // 只累加有效数据
              if (receivedBytes >= 0 && sentBytes >= 0) {
                totalReceived += receivedBytes;
                totalSent += sentBytes;
              }
            }
          } catch (e) {
            // 忽略单行解析错误
            log.LogManager.logWarning(
                '解析单行MacOS网络统计失败: $e', 'PerformanceMonitor');
            continue;
          }
        }
      }

      return {'received': totalReceived, 'sent': totalSent};
    } catch (e) {
      log.LogManager.logError('MacOS网络统计解析过程异常: $e', 'PerformanceMonitor');
      return {'received': 0, 'sent': 0};
    }
  }

  /// 获取当前性能数据
  SystemPerformanceData getCurrentPerformanceData() {
    try {
      // 返回数据的副本，避免外部修改影响内部状态
      if (_lastPerformanceData != null) {
        return SystemPerformanceData(
          cpuUsage: _lastPerformanceData!.cpuUsage.clamp(0.0, 100.0),
          totalMemory: _lastPerformanceData!.totalMemory.abs(),
          usedMemory: _lastPerformanceData!.usedMemory.abs(),
          freeMemory: _lastPerformanceData!.freeMemory.abs(),
          diskUsage: _lastPerformanceData!.diskUsage.clamp(0.0, 100.0),
          diskTotal: _lastPerformanceData!.diskTotal.abs(),
          diskUsed: _lastPerformanceData!.diskUsed.abs(),
          diskFree: _lastPerformanceData!.diskFree.abs(),
          networkSent: _lastPerformanceData!.networkSent.abs(),
          networkReceived: _lastPerformanceData!.networkReceived.abs(),
          timestamp: _lastPerformanceData!.timestamp,
        );
      }
    } catch (e) {
      log.LogManager.logError('获取当前性能数据失败: $e', 'PerformanceMonitor');
    }

    // 如果还没有数据或出现错误，返回一个默认的性能数据对象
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

  /// 获取性能统计信息
  Map<String, dynamic> getPerformanceStatistics() {
    try {
      if (_performanceHistory.isEmpty) {
        return {
          'sampleCount': 0,
          'duration': Duration.zero,
          'avgCpuUsage': 0.0,
          'maxCpuUsage': 0.0,
          'minCpuUsage': 0.0,
          'avgMemoryUsage': 0.0,
          'maxMemoryUsage': 0.0,
          'minMemoryUsage': 0.0,
          'avgDiskUsage': 0.0,
          'maxDiskUsage': 0.0,
          'minDiskUsage': 0.0,
          'totalNetworkSent': 0,
          'totalNetworkReceived': 0,
          'avgNetworkSent': 0.0,
          'avgNetworkReceived': 0.0,
        };
      }

      final firstSample = _performanceHistory.first;
      final lastSample = _performanceHistory.last;
      final duration = lastSample.timestamp.difference(firstSample.timestamp);

      double totalCpuUsage = 0.0;
      double maxCpuUsage = 0.0;
      double minCpuUsage = double.infinity;

      double totalMemoryUsage = 0.0;
      double maxMemoryUsage = 0.0;
      double minMemoryUsage = double.infinity;

      double totalDiskUsage = 0.0;
      double maxDiskUsage = 0.0;
      double minDiskUsage = double.infinity;

      int totalNetworkSent = 0;
      int totalNetworkReceived = 0;

      for (final data in _performanceHistory) {
        // CPU统计
        totalCpuUsage += data.cpuUsage;
        maxCpuUsage = math.max(maxCpuUsage, data.cpuUsage);
        minCpuUsage = math.min(minCpuUsage, data.cpuUsage);

        // 内存统计
        final memoryUsagePercent = (data.usedMemory / data.totalMemory) * 100;
        totalMemoryUsage += memoryUsagePercent;
        maxMemoryUsage = math.max(maxMemoryUsage, memoryUsagePercent);
        minMemoryUsage = math.min(minMemoryUsage, memoryUsagePercent);

        // 磁盘统计
        totalDiskUsage += data.diskUsage;
        maxDiskUsage = math.max(maxDiskUsage, data.diskUsage);
        minDiskUsage = math.min(minDiskUsage, data.diskUsage);

        // 网络统计
        totalNetworkSent += data.networkSent;
        totalNetworkReceived += data.networkReceived;
      }

      final sampleCount = _performanceHistory.length;
      final avgCpuUsage = totalCpuUsage / sampleCount;
      final avgMemoryUsage = totalMemoryUsage / sampleCount;
      final avgDiskUsage = totalDiskUsage / sampleCount;
      final avgNetworkSent = totalNetworkSent / sampleCount;
      final avgNetworkReceived = totalNetworkReceived / sampleCount;

      return {
        'sampleCount': sampleCount,
        'duration': duration,
        'avgCpuUsage': avgCpuUsage.clamp(0.0, 100.0),
        'maxCpuUsage': maxCpuUsage.clamp(0.0, 100.0),
        'minCpuUsage': minCpuUsage == double.infinity
            ? 0.0
            : minCpuUsage.clamp(0.0, 100.0),
        'avgMemoryUsage': avgMemoryUsage.clamp(0.0, 100.0),
        'maxMemoryUsage': maxMemoryUsage.clamp(0.0, 100.0),
        'minMemoryUsage': minMemoryUsage == double.infinity
            ? 0.0
            : minMemoryUsage.clamp(0.0, 100.0),
        'avgDiskUsage': avgDiskUsage.clamp(0.0, 100.0),
        'maxDiskUsage': maxDiskUsage.clamp(0.0, 100.0),
        'minDiskUsage': minDiskUsage == double.infinity
            ? 0.0
            : minDiskUsage.clamp(0.0, 100.0),
        'totalNetworkSent': totalNetworkSent,
        'totalNetworkReceived': totalNetworkReceived,
        'avgNetworkSent': avgNetworkSent,
        'avgNetworkReceived': avgNetworkReceived,
      };
    } catch (e) {
      log.LogManager.logError('获取性能统计信息失败: $e', 'PerformanceMonitor');
      return {
        'sampleCount': 0,
        'duration': Duration.zero,
        'avgCpuUsage': 0.0,
        'maxCpuUsage': 0.0,
        'minCpuUsage': 0.0,
        'avgMemoryUsage': 0.0,
        'maxMemoryUsage': 0.0,
        'minMemoryUsage': 0.0,
        'avgDiskUsage': 0.0,
        'maxDiskUsage': 0.0,
        'minDiskUsage': 0.0,
        'totalNetworkSent': 0,
        'totalNetworkReceived': 0,
        'avgNetworkSent': 0.0,
        'avgNetworkReceived': 0.0,
      };
    }
  }

  /// 导出性能历史数据为JSON
  String exportPerformanceHistory() {
    try {
      final historyData = _performanceHistory
          .map((data) => {
                'timestamp': data.timestamp.toIso8601String(),
                'cpuUsage': data.cpuUsage,
                'totalMemory': data.totalMemory,
                'usedMemory': data.usedMemory,
                'freeMemory': data.freeMemory,
                'diskUsage': data.diskUsage,
                'diskTotal': data.diskTotal,
                'diskUsed': data.diskUsed,
                'diskFree': data.diskFree,
                'networkSent': data.networkSent,
                'networkReceived': data.networkReceived,
                'gpuUsage': data.gpuUsage,
                'diskReadSpeed': data.diskReadSpeed,
                'diskWriteSpeed': data.diskWriteSpeed,
              })
          .toList();

      final exportData = {
        'exportTime': DateTime.now().toIso8601String(),
        'sampleInterval': _samplingInterval,
        'historyCount': historyData.length,
        'performanceHistory': historyData,
      };

      return jsonEncode(exportData);
    } catch (e) {
      log.LogManager.logError('导出性能历史数据失败: $e', 'PerformanceMonitor');
      return '{}';
    }
  }

  /// 从JSON导入性能历史数据
  void importPerformanceHistory(String jsonData) {
    try {
      final data = jsonDecode(jsonData);
      if (data is Map<String, dynamic> &&
          data.containsKey('performanceHistory')) {
        final historyList = data['performanceHistory'] as List<dynamic>;
        final importedHistory = <SystemPerformanceData>[];

        for (final item in historyList) {
          if (item is Map<String, dynamic>) {
            try {
              final performanceData = SystemPerformanceData(
                cpuUsage: (item['cpuUsage'] as num?)?.toDouble() ?? 0.0,
                totalMemory: (item['totalMemory'] as num?)?.toInt() ?? 0,
                usedMemory: (item['usedMemory'] as num?)?.toInt() ?? 0,
                freeMemory: (item['freeMemory'] as num?)?.toInt() ?? 0,
                diskUsage: (item['diskUsage'] as num?)?.toDouble() ?? 0.0,
                diskTotal: (item['diskTotal'] as num?)?.toInt() ?? 0,
                diskUsed: (item['diskUsed'] as num?)?.toInt() ?? 0,
                diskFree: (item['diskFree'] as num?)?.toInt() ?? 0,
                networkSent: (item['networkSent'] as num?)?.toInt() ?? 0,
                networkReceived:
                    (item['networkReceived'] as num?)?.toInt() ?? 0,
                gpuUsage: (item['gpuUsage'] as num?)?.toDouble() ?? 0.0,
                diskReadSpeed:
                    (item['diskReadSpeed'] as num?)?.toDouble() ?? 0.0,
                diskWriteSpeed:
                    (item['diskWriteSpeed'] as num?)?.toDouble() ?? 0.0,
                timestamp:
                    DateTime.tryParse(item['timestamp']?.toString() ?? '') ??
                        DateTime.now(),
              );
              importedHistory.add(performanceData);
            } catch (e) {
              log.LogManager.logWarning('解析单条性能数据失败: $e', 'PerformanceMonitor');
            }
          }
        }

        // 清空现有历史并导入新数据
        _performanceHistory.clear();
        _performanceHistory.addAll(importedHistory);

        log.LogManager.logInfo(
            '成功导入 ${importedHistory.length} 条性能历史数据', 'PerformanceMonitor');
      }
    } catch (e) {
      log.LogManager.logError('导入性能历史数据失败: $e', 'PerformanceMonitor');
    }
  }

  /// 配置性能警报
  void configurePerformanceAlerts(PerformanceAlertConfig config) {
    try {
      _alertConfig = config;
      log.LogManager.logInfo('性能警报配置已更新', 'PerformanceMonitor');
    } catch (e) {
      log.LogManager.logError('配置性能警报失败: $e', 'PerformanceMonitor');
    }
  }

  /// 获取性能警报流
  Stream<PerformanceAlert> get alertStream => _alertController.stream;

  /// 获取警报历史
  List<PerformanceAlert> getAlertHistory() {
    return List.from(_alertHistory);
  }

  /// 清除警报历史
  void clearAlertHistory() {
    try {
      _alertHistory.clear();
      _lastAlertTimes.clear();
      log.LogManager.logInfo('警报历史已清除', 'PerformanceMonitor');
    } catch (e) {
      log.LogManager.logError('清除警报历史失败: $e', 'PerformanceMonitor');
    }
  }

  /// 检查性能警报
  void _checkPerformanceAlerts(SystemPerformanceData currentData) {
    if (!_alertConfig.enabled) return;

    try {
      final now = DateTime.now();

      // 检查CPU使用率警报
      if (_enableCpuMonitoring &&
          currentData.cpuUsage > _alertConfig.cpuThreshold) {
        _triggerAlertIfNeeded(
          PerformanceAlertType.cpuHigh,
          currentData.cpuUsage,
          _alertConfig.cpuThreshold,
          'CPU使用率过高: ${currentData.cpuUsage.toStringAsFixed(1)}%',
          now,
          {'cpuUsage': currentData.cpuUsage},
        );
      }

      // 检查内存使用率警报
      if (_enableMemoryMonitoring) {
        final memoryUsagePercent =
            (currentData.usedMemory / currentData.totalMemory) * 100;
        if (memoryUsagePercent > _alertConfig.memoryThreshold) {
          _triggerAlertIfNeeded(
            PerformanceAlertType.memoryHigh,
            memoryUsagePercent,
            _alertConfig.memoryThreshold,
            '内存使用率过高: ${memoryUsagePercent.toStringAsFixed(1)}%',
            now,
            {
              'usedMemory': currentData.usedMemory,
              'totalMemory': currentData.totalMemory,
              'freeMemory': currentData.freeMemory,
            },
          );
        }
      }

      // 检查磁盘使用率警报
      if (_enableDiskMonitoring &&
          currentData.diskUsage > _alertConfig.diskThreshold) {
        _triggerAlertIfNeeded(
          PerformanceAlertType.diskHigh,
          currentData.diskUsage,
          _alertConfig.diskThreshold,
          '磁盘使用率过高: ${currentData.diskUsage.toStringAsFixed(1)}%',
          now,
          {
            'diskUsage': currentData.diskUsage,
            'diskUsed': currentData.diskUsed,
            'diskTotal': currentData.diskTotal,
            'diskFree': currentData.diskFree,
          },
        );
      }

      // 检查磁盘读写速度低警报
      if (_enableDiskMonitoring) {
        // 检查读取速度（单位：KB/s）
        if (currentData.diskReadSpeed > 0 &&
            currentData.diskReadSpeed < _alertConfig.diskSpeedLowThreshold) {
          _triggerAlertIfNeeded(
            PerformanceAlertType.diskLowSpeed,
            currentData.diskReadSpeed,
            _alertConfig.diskSpeedLowThreshold,
            '磁盘读取速度异常低: ${currentData.diskReadSpeed.toStringAsFixed(2)} KB/s',
            now,
            {
              'diskReadSpeed': currentData.diskReadSpeed,
              'diskWriteSpeed': currentData.diskWriteSpeed,
            },
          );
        }
        // 检查写入速度（单位：KB/s）- 使用独立的if条件，确保两种速度都能触发警报
        if (currentData.diskWriteSpeed > 0 &&
            currentData.diskWriteSpeed < _alertConfig.diskSpeedLowThreshold) {
          _triggerAlertIfNeeded(
            PerformanceAlertType.diskLowSpeed,
            currentData.diskWriteSpeed,
            _alertConfig.diskSpeedLowThreshold,
            '磁盘写入速度异常低: ${currentData.diskWriteSpeed.toStringAsFixed(2)} KB/s',
            now,
            {
              'diskReadSpeed': currentData.diskReadSpeed,
              'diskWriteSpeed': currentData.diskWriteSpeed,
            },
          );
        }
      }

      // 检查网络使用率警报（简化版本，基于总流量）
      if (_enableNetworkMonitoring && _prevPerformanceData != null) {
        final timeDiff = currentData.timestamp
            .difference(_prevPerformanceData!.timestamp)
            .inSeconds;
        if (timeDiff > 0) {
          final sentDiff =
              currentData.networkSent - _prevPerformanceData!.networkSent;
          final receivedDiff = currentData.networkReceived -
              _prevPerformanceData!.networkReceived;
          final totalNetworkRate =
              ((sentDiff + receivedDiff) / timeDiff) / (1024 * 1024); // MB/s

          if (totalNetworkRate > _alertConfig.networkThreshold) {
            _triggerAlertIfNeeded(
              PerformanceAlertType.networkHigh,
              totalNetworkRate,
              _alertConfig.networkThreshold,
              '网络流量过高: ${totalNetworkRate.toStringAsFixed(2)} MB/s',
              now,
              {
                'networkSent': currentData.networkSent,
                'networkReceived': currentData.networkReceived,
                'networkRate': totalNetworkRate,
              },
            );
          }
        }
      }

      // 检查系统过载警报（综合指标）
      if (_isSystemOverloaded(currentData)) {
        final loadScore = _calculateSystemLoadScore(currentData);
        final alertMessage = _generateOverloadAlertMessage(currentData);
        _triggerAlertIfNeeded(
          PerformanceAlertType.systemOverload,
          loadScore,
          _alertConfig.systemLoadThreshold, // 使用配置的系统负载阈值
          alertMessage,
          now,
          {
            'cpuUsage': currentData.cpuUsage,
            'memoryUsage':
                (currentData.usedMemory / currentData.totalMemory) * 100,
            'diskUsage': currentData.diskUsage,
            'gpuUsage': currentData.gpuUsage,
            'systemLoadScore': loadScore,
            'overloadedMetrics': _getOverloadedMetrics(currentData),
            'alertDetails': alertMessage,
          },
        );
      }

      // 记录性能数据到历史记录
      _recordPerformanceHistory(currentData);

      // 保存当前数据作为下一次比较的基础
      _prevPerformanceData = currentData;
    } catch (e) {
      log.LogManager.logError('检查性能警报失败: $e', 'PerformanceMonitor');
    }
  }

  /// 触发警报（如果需要）
  void _triggerAlertIfNeeded(
    PerformanceAlertType type,
    double currentValue,
    double threshold,
    String message,
    DateTime timestamp,
    Map<String, dynamic> additionalData,
  ) {
    try {
      // 检查冷却时间
      final lastAlertTime = _lastAlertTimes[type];
      if (lastAlertTime != null) {
        final timeSinceLastAlert = timestamp.difference(lastAlertTime);
        if (timeSinceLastAlert < _alertConfig.alertCooldown) {
          return; // 还在冷却期内，不触发警报
        }
      }

      // 确定警报级别
      final level = _determineAlertLevel(type, currentValue, threshold);

      // 创建警报
      final alert = PerformanceAlert(
        type: type,
        level: level,
        message: message,
        currentValue: currentValue,
        threshold: threshold,
        timestamp: timestamp,
        additionalData: additionalData,
      );

      // 添加到历史记录
      _alertHistory.add(alert);

      // 限制历史记录大小
      if (_alertHistory.length > 1000) {
        _alertHistory.removeAt(0);
      }

      // 更新最后警报时间
      _lastAlertTimes[type] = timestamp;

      // 发送警报到流
      _alertController.add(alert);

      // 记录日志
      log.LogManager.logWarning('性能警报: $message', 'PerformanceMonitor');
    } catch (e) {
      log.LogManager.logError('触发性能警报失败: $e', 'PerformanceMonitor');
    }
  }

  /// 确定警报级别
  PerformanceAlertLevel _determineAlertLevel(
      PerformanceAlertType type, double currentValue, double threshold) {
    final percentage = (currentValue / threshold) * 100;

    if (percentage >= 150) {
      return PerformanceAlertLevel.emergency;
    } else if (percentage >= 120) {
      return PerformanceAlertLevel.critical;
    } else {
      return PerformanceAlertLevel.warning;
    }
  }

  /// 检查系统是否过载
  bool _isSystemOverloaded(SystemPerformanceData data) {
    try {
      int overloadCount = 0;

      // 确保数据有效
      if (data.totalMemory <= 0) return false;

      // 使用配置的阈值进行系统过载检测
      if (data.cpuUsage >= _alertConfig.cpuOverloadThreshold) {
        overloadCount++;
      }
      if ((data.usedMemory / data.totalMemory) * 100 >=
          _alertConfig.memoryOverloadThreshold) {
        overloadCount++;
      }
      if (data.diskUsage >= _alertConfig.diskOverloadThreshold) {
        overloadCount++;
      }
      if (data.gpuUsage >= _alertConfig.gpuOverloadThreshold) {
        overloadCount++;
      }

      return overloadCount >= _alertConfig.overloadMetricsCount; // 达到配置的异常指标数量
    } catch (e) {
      log.LogManager.logError('检查系统过载状态异常: $e', 'PerformanceMonitor');
      return false;
    }
  }

  /// 计算系统负载分数
  double _calculateSystemLoadScore(SystemPerformanceData data) {
    try {
      double score = 0.0;

      // 确保数据有效
      if (data.totalMemory <= 0) return 0.0;

      score += (data.cpuUsage / 100) * 30; // CPU占30分
      score +=
          ((data.usedMemory / data.totalMemory) * 100 / 100) * 30; // 内存占30分
      score += (data.diskUsage / 100) * 20; // 磁盘占20分
      score += (data.gpuUsage / 100) * 20; // GPU占20分

      return score.clamp(0.0, 100.0);
    } catch (e) {
      log.LogManager.logError('计算系统负载分数异常: $e', 'PerformanceMonitor');
      return 0.0;
    }
  }

  /// 记录性能数据到历史记录
  void _recordPerformanceHistory(SystemPerformanceData data) {
    try {
      // 直接添加SystemPerformanceData对象到历史记录
      _performanceHistory.add(data);

      // 保持历史记录在合理范围内
      if (_performanceHistory.length > _historySize) {
        _performanceHistory.removeAt(0);
      }
    } catch (e) {
      log.LogManager.logError('记录性能历史数据异常: $e', 'PerformanceMonitor');
    }
  }

  /// 获取过载的指标列表
  List<String> _getOverloadedMetrics(SystemPerformanceData data) {
    try {
      final List<String> metrics = [];

      // 确保数据有效
      if (data.totalMemory <= 0) return metrics;

      if (data.cpuUsage >= _alertConfig.cpuOverloadThreshold) {
        metrics.add('CPU使用率 (${data.cpuUsage.toStringAsFixed(1)}%)');
      }
      if ((data.usedMemory / data.totalMemory) * 100 >=
          _alertConfig.memoryOverloadThreshold) {
        metrics.add(
            '内存使用率 (${((data.usedMemory / data.totalMemory) * 100).toStringAsFixed(1)}%)');
      }
      if (data.diskUsage >= _alertConfig.diskOverloadThreshold) {
        metrics.add('磁盘使用率 (${data.diskUsage.toStringAsFixed(1)}%)');
      }
      if (data.gpuUsage >= _alertConfig.gpuOverloadThreshold) {
        metrics.add('GPU使用率 (${data.gpuUsage.toStringAsFixed(1)}%)');
      }

      return metrics;
    } catch (e) {
      log.LogManager.logError('获取过载指标列表异常: $e', 'PerformanceMonitor');
      return [];
    }
  }

  /// 生成系统过载警报消息
  String _generateOverloadAlertMessage(SystemPerformanceData data) {
    try {
      final List<String> overloadedMetrics = _getOverloadedMetrics(data);
      final double loadScore = _calculateSystemLoadScore(data);

      String message = '系统过载警报！\n当前系统负载分数: ${loadScore.toStringAsFixed(1)}/100';
      message += '\n过载指标: ${overloadedMetrics.join(', ')}';

      // 添加系统负载阈值检查
      if (loadScore >= _alertConfig.systemLoadThreshold) {
        message += '\n系统总体负载超出预设阈值(${_alertConfig.systemLoadThreshold})';
      }

      return message;
    } catch (e) {
      log.LogManager.logError('生成过载警报消息异常: $e', 'PerformanceMonitor');
      return '系统过载警报！检测到系统资源占用过高。';
    }
  }

  /// 导出性能报告
  Future<String> exportPerformanceReport(ReportFormat format) async {
    try {
      final timestamp = DateTime.now();
      final directory = platform.Directory.systemTemp;
      String filePath;
      String content;

      // 生成文件名
      final filename =
          'performance_report_${timestamp.year}${timestamp.month.toString().padLeft(2, '0')}${timestamp.day.toString().padLeft(2, '0')}_${timestamp.hour.toString().padLeft(2, '0')}${timestamp.minute.toString().padLeft(2, '0')}';

      // 准备数据
      final historyData = _performanceHistory
          .map((data) => {
                'timestamp': data.timestamp.toIso8601String(),
                'cpuUsage': data.cpuUsage,
                'memoryUsage': (data.usedMemory / data.totalMemory) * 100,
                'diskUsage': data.diskUsage,
                'gpuUsage': data.gpuUsage,
                'diskReadSpeed': data.diskReadSpeed,
                'diskWriteSpeed': data.diskWriteSpeed,
              })
          .toList();

      switch (format) {
        case ReportFormat.csv:
          // 生成CSV内容
          content = _generateCSVReport(historyData);
          filePath = '${directory.path}/$filename.csv';
          break;
        case ReportFormat.json:
          // 生成JSON内容
          final jsonData = {
            'reportTime': timestamp.toIso8601String(),
            'sampleCount': historyData.length,
            'sampleInterval': _samplingInterval,
            'performanceData': historyData,
            'alerts': _alertHistory.map((alert) => alert.toJson()).toList(),
          };
          content = jsonEncode(jsonData);
          filePath = '${directory.path}/$filename.json';
          break;
        case ReportFormat.pdf:
          // 简化版PDF导出（实际应用中可能需要使用pdf生成库）
          content = _generatePDFReport(historyData);
          filePath = '${directory.path}/$filename.txt'; // 使用txt作为替代
          break;
      }

      // 写入文件
      final file = io.File(filePath);
    await file.writeAsString(content);

      log.LogManager.logInfo('性能报告已导出: $filePath', 'PerformanceMonitor');
      return filePath;
    } catch (e) {
      log.LogManager.logError('导出性能报告失败: $e', 'PerformanceMonitor');
      rethrow;
    }
  }

  /// 生成CSV格式报告
  String _generateCSVReport(List<Map<String, dynamic>> data) {
    final StringBuffer csv = StringBuffer();

    // 添加报告标题和元数据
    csv.writeln('===== 系统性能监控报告 =====');
    csv.writeln('生成时间:,${DateTime.now()}');
    csv.writeln('数据样本数:,${data.length}');
    csv.writeln('采样间隔:,${_samplingInterval}ms');
    csv.writeln('警报总数:,${_alertHistory.length}');
    csv.writeln();

    // 计算统计信息
    String summary = _calculatePerformanceSummary(data);
    csv.writeln(summary);
    csv.writeln();

    // CSV标题行
    csv.writeln(
        '时间戳,CPU使用率(%),内存使用率(%),磁盘使用率(%),GPU使用率(%),磁盘读取速度(KB/s),磁盘写入速度(KB/s),网络发送量(KB),网络接收量(KB)');

    // CSV数据行
    for (int i = 0; i < data.length; i++) {
      final row = data[i];
      // 计算网络流量 (基于实际的性能历史数据)
      int sent = 0, received = 0;
      if (i < _performanceHistory.length) {
        sent = (_performanceHistory[i].networkSent / 1024).round();
        received = (_performanceHistory[i].networkReceived / 1024).round();
      }

      csv.writeln(
          '${row['timestamp']},${row['cpuUsage'].toStringAsFixed(2)},${row['memoryUsage'].toStringAsFixed(2)},${row['diskUsage'].toStringAsFixed(2)},${row['gpuUsage'].toStringAsFixed(2)},${row['diskReadSpeed'].toStringAsFixed(2)},${row['diskWriteSpeed'].toStringAsFixed(2)},$sent,$received');
    }

    // 添加警报信息
    csv.writeln();
    csv.writeln('===== 警报历史 =====');
    csv.writeln('时间戳,警报级别,警报类型,消息');
    for (final alert in _alertHistory) {
      csv.writeln(
          '${alert.timestamp},${alert.level.name},${alert.type.name},${alert.message}');
    }

    return csv.toString();
  }

  /// 生成PDF格式报告（增强版）
  String _generatePDFReport(List<Map<String, dynamic>> data) {
    final StringBuffer report = StringBuffer();

    report.writeln('===== 系统性能详细报告 =====');
    report.writeln('=' * 50);
    report.writeln('生成时间: ${DateTime.now()}');
    report.writeln('数据样本数: ${data.length}');
    report.writeln('采样间隔: ${_samplingInterval}ms');
    report.writeln('监控时长: ${_formatDuration(_calculateMonitoringDuration())}');
    report.writeln('\n===== 性能统计摘要 =====');
    report.writeln('-' * 30);

    // 计算详细统计信息
    if (data.isNotEmpty) {
      // CPU统计
      final cpuValues = data.map((d) => d['cpuUsage'] as double).toList();
      final cpuAvg = cpuValues.reduce((a, b) => a + b) / cpuValues.length;
      final cpuMax = cpuValues.reduce((a, b) => a > b ? a : b);
      final cpuMin = cpuValues.reduce((a, b) => a < b ? a : b);

      // 内存统计
      final memoryValues = data.map((d) => d['memoryUsage'] as double).toList();
      final memoryAvg =
          memoryValues.reduce((a, b) => a + b) / memoryValues.length;
      final memoryMax = memoryValues.reduce((a, b) => a > b ? a : b);
      final memoryMin = memoryValues.reduce((a, b) => a < b ? a : b);

      // 磁盘统计
      final diskValues = data.map((d) => d['diskUsage'] as double).toList();
      final diskAvg = diskValues.reduce((a, b) => a + b) / diskValues.length;
      final diskMax = diskValues.reduce((a, b) => a > b ? a : b);
      final diskMin = diskValues.reduce((a, b) => a < b ? a : b);

      // GPU统计
      final gpuValues = data.map((d) => d['gpuUsage'] as double).toList();
      final gpuAvg = gpuValues.reduce((a, b) => a + b) / gpuValues.length;
      final gpuMax = gpuValues.reduce((a, b) => a > b ? a : b);
      final gpuMin = gpuValues.reduce((a, b) => a < b ? a : b);

      // 磁盘I/O统计
      final diskReadValues =
          data.map((d) => d['diskReadSpeed'] as double).toList();
      final diskWriteValues =
          data.map((d) => d['diskWriteSpeed'] as double).toList();
      final diskReadAvg =
          diskReadValues.reduce((a, b) => a + b) / diskReadValues.length;
      final diskWriteAvg =
          diskWriteValues.reduce((a, b) => a + b) / diskWriteValues.length;

      // 网络统计
      int totalSent = 0, totalReceived = 0;
      for (var perfData in _performanceHistory) {
        totalSent += perfData.networkSent;
        totalReceived += perfData.networkReceived;
      }

      // 输出统计信息
      report.writeln('CPU使用率:');
      report.writeln('  平均: ${cpuAvg.toStringAsFixed(2)}%');
      report.writeln('  最高: ${cpuMax.toStringAsFixed(2)}%');
      report.writeln('  最低: ${cpuMin.toStringAsFixed(2)}%');
      report.writeln();

      report.writeln('内存使用率:');
      report.writeln('  平均: ${memoryAvg.toStringAsFixed(2)}%');
      report.writeln('  最高: ${memoryMax.toStringAsFixed(2)}%');
      report.writeln('  最低: ${memoryMin.toStringAsFixed(2)}%');
      report.writeln();

      report.writeln('磁盘使用率:');
      report.writeln('  平均: ${diskAvg.toStringAsFixed(2)}%');
      report.writeln('  最高: ${diskMax.toStringAsFixed(2)}%');
      report.writeln('  最低: ${diskMin.toStringAsFixed(2)}%');
      report.writeln();

      report.writeln('GPU使用率:');
      report.writeln('  平均: ${gpuAvg.toStringAsFixed(2)}%');
      report.writeln('  最高: ${gpuMax.toStringAsFixed(2)}%');
      report.writeln('  最低: ${gpuMin.toStringAsFixed(2)}%');
      report.writeln();

      report.writeln('磁盘I/O:');
      report.writeln('  平均读取速度: ${diskReadAvg.toStringAsFixed(2)} KB/s');
      report.writeln('  平均写入速度: ${diskWriteAvg.toStringAsFixed(2)} KB/s');
      report.writeln();

      report.writeln('网络流量:');
      report.writeln('  总发送: ${_formatBytes(totalSent)}');
      report.writeln('  总接收: ${_formatBytes(totalReceived)}');
      report.writeln('  总计: ${_formatBytes(totalSent + totalReceived)}');
    }

    // 系统负载评分
    report.writeln('\n===== 系统负载评分 =====');
    report.writeln('-' * 30);
    if (_performanceHistory.isNotEmpty) {
      final latestData = _performanceHistory.last;
      final loadScore = _calculateSystemLoadScore(latestData);
      String loadStatus;

      if (loadScore < 30) {
        loadStatus = '负载较低';
      } else if (loadScore < 60) {
        loadStatus = '负载正常';
      } else if (loadScore < 80) {
        loadStatus = '负载较高';
      } else {
        loadStatus = '负载过高';
      }

      report.writeln('当前系统负载评分: ${loadScore.toStringAsFixed(1)}/100');
      report.writeln('状态: $loadStatus');
    }

    // 警报历史
    report.writeln('\n===== 警报历史 =====');
    report.writeln('-' * 30);
    if (_alertHistory.isNotEmpty) {
      report.writeln('总警报数: ${_alertHistory.length}');
      report.writeln('活跃警报数: ${_activeAlerts.length}');
      report.writeln('\n最近警报记录:');

      // 按警报级别分组
      final alertsByLevel = <PerformanceAlertLevel, List<PerformanceAlert>>{};
      for (var level in PerformanceAlertLevel.values) {
        alertsByLevel[level] = [];
      }

      for (final alert in _alertHistory) {
        alertsByLevel[alert.level]?.add(alert);
      }

      // 输出各级别的警报
      for (var level in [
        PerformanceAlertLevel.emergency,
        PerformanceAlertLevel.critical,
        PerformanceAlertLevel.warning
      ]) {
        final levelAlerts = alertsByLevel[level]!;
        if (levelAlerts.isNotEmpty) {
          report.writeln(
              '\n${level.name.toUpperCase()} (${levelAlerts.length}条):');
          for (final alert in levelAlerts.take(5)) {
            // 每个级别最多显示5条
            report.writeln(
                '  [${alert.timestamp}] ${alert.type.name}: ${alert.message}');
            if (alert.additionalData.isNotEmpty) {
              report.writeln('    详情: ${alert.additionalData}');
            }
          }
          if (levelAlerts.length > 5) {
            report.writeln('    ... 还有 ${levelAlerts.length - 5} 条');
          }
        }
      }
    } else {
      report.writeln('无警报记录');
    }

    return report.toString();
  }

  /// 计算性能摘要
  String _calculatePerformanceSummary(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return '===== 性能统计摘要 =====\n暂无数据';

    final StringBuffer summary = StringBuffer();
    summary.writeln('===== 性能统计摘要 =====');

    // CPU统计
    final cpuValues = data.map((d) => d['cpuUsage'] as double).toList();
    final cpuAvg = cpuValues.reduce((a, b) => a + b) / cpuValues.length;
    final cpuMax = cpuValues.reduce((a, b) => a > b ? a : b);
    final cpuMin = cpuValues.reduce((a, b) => a < b ? a : b);

    // 内存统计
    final memoryValues = data.map((d) => d['memoryUsage'] as double).toList();
    final memoryAvg =
        memoryValues.reduce((a, b) => a + b) / memoryValues.length;

    // 网络统计
    int totalSent = 0, totalReceived = 0;
    for (var perfData in _performanceHistory) {
      totalSent += perfData.networkSent;
      totalReceived += perfData.networkReceived;
    }

    summary.writeln('统计项,平均值,最大值,最小值');
    summary.writeln(
        'CPU使用率(%),${cpuAvg.toStringAsFixed(2)},${cpuMax.toStringAsFixed(2)},${cpuMin.toStringAsFixed(2)}');
    summary.writeln(
        '内存使用率(%),${memoryAvg.toStringAsFixed(2)},${memoryValues.reduce((a, b) => a > b ? a : b).toStringAsFixed(2)},${memoryValues.reduce((a, b) => a < b ? a : b).toStringAsFixed(2)}');
    summary.writeln('网络流量统计');
    summary.writeln('总发送流量,${_formatBytes(totalSent)}');
    summary.writeln('总接收流量,${_formatBytes(totalReceived)}');

    return summary.toString();
  }

  /// 计算监控时长
  Duration _calculateMonitoringDuration() {
    if (_performanceHistory.isEmpty) return Duration.zero;

    final firstData = _performanceHistory.first;
    final lastData = _performanceHistory.last;

    // 直接使用已有的DateTime类型时间戳
    try {
      final firstTime = firstData.timestamp;
      final lastTime = lastData.timestamp;
      return lastTime.difference(firstTime);
    } catch (e) {
      // 如果时间戳比较失败，使用样本数和采样间隔估算
      log.LogManager.logWarning('计算监控时长失败，使用估算值: $e', 'PerformanceMonitor');
      return Duration(
          milliseconds: _performanceHistory.length * _samplingInterval);
    }
  }

  /// 格式化持续时间为可读格式
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours小时$minutes分钟$seconds秒';
    } else if (minutes > 0) {
      return '$minutes分钟$seconds秒';
    } else {
      return '$seconds秒';
    }
  }

  /// 格式化字节大小为人类可读格式
  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1048576) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1073741824) {
      return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
    }
  }

  /// 释放资源
  void dispose() {
    log.LogManager.logInfo('释放性能监控器资源', 'PerformanceMonitor');
    try {
      // 安全取消定时器
      _performanceTimer?.cancel();
    } catch (timerError) {
      log.LogManager.logError('取消性能监控定时器失败: $timerError', 'PerformanceMonitor');
    }

    try {
      // 关闭警报流控制器
      _alertController.close();
    } catch (alertError) {
      log.LogManager.logError('关闭警报流控制器失败: $alertError', 'PerformanceMonitor');
    }

    try {
      // 清理历史数据
      _performanceHistory.clear();
      _alertHistory.clear();
      _lastAlertTimes.clear();
    } catch (historyError) {
      log.LogManager.logError('清理历史数据失败: $historyError', 'PerformanceMonitor');
    }

    try {
      // 重置网络统计相关变量
      _prevNetworkSent = 0;
      _prevNetworkReceived = 0;
      _lastNetworkUpdate = null;
      _lastPerformanceData = null;
      _prevPerformanceData = null;
    } catch (resetError) {
      log.LogManager.logError('重置性能监控变量失败: $resetError', 'PerformanceMonitor');
    }
  }
}
