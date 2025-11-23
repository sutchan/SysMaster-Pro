/// 文件名: systemMonitorUtil.dart
/// 
/// 版本: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: 系统监控工具类，提供不同平台的系统资源监控功能

import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../modules/logManager.dart' as log;

/// 系统监控工具类
/// 
/// 提供不同平台的系统资源监控功能
class SystemMonitorUtil {
  // 单例实例
  static final SystemMonitorUtil _instance = SystemMonitorUtil._internal();
  factory SystemMonitorUtil() => _instance;
  
  SystemMonitorUtil._internal();
  
  // 定期监控的定时器
  Timer? _monitorTimer;
  
  // 监控更新的回调函数
  Function(double)? onCpuUsageUpdate;
  Function(double)? onMemoryUsageUpdate;
  Function(double)? onDiskUsageUpdate;
  Function(double)? onBatteryLevelUpdate;
  Function(bool)? onBatteryChargingUpdate;
  Function(double)? onNetworkDownloadSpeed;
  Function(double)? onNetworkUploadSpeed;
  
  // 监控间隔（毫秒）
  int _monitorInterval = 1000;
  
  /// 开始监控系统资源
  ///
  /// [interval] 监控间隔，默认为1000毫秒
  /// [monitorCpu] 是否监控CPU使用率，默认为true
  /// [monitorMemory] 是否监控内存使用率，默认为true
  /// [monitorDisk] 是否监控磁盘使用率，默认为false
  /// [monitorBattery] 是否监控电池状态，默认为false
  /// [monitorNetwork] 是否监控网络速度，默认为false
  void startMonitoring({
    int interval = 1000,
    bool monitorCpu = true,
    bool monitorMemory = true,
    bool monitorDisk = false,
    bool monitorBattery = false,
    bool monitorNetwork = false,
  }) {
    _monitorInterval = interval;
    
    // Stop any existing timer
    stopMonitoring();
    
    // Start new monitoring timer
    _monitorTimer = Timer.periodic(Duration(milliseconds: _monitorInterval), (timer) async {
      try {
        if (monitorCpu) {
          final cpuUsage = await getCpuUsage();
          if (onCpuUsageUpdate != null) {
            onCpuUsageUpdate!(cpuUsage);
          }
        }
        
        if (monitorMemory) {
          final memoryUsage = await getMemoryUsage();
          if (onMemoryUsageUpdate != null) {
            onMemoryUsageUpdate!(memoryUsage);
          }
        }
        
        if (monitorDisk) {
          final diskUsage = await getDiskUsage();
          if (onDiskUsageUpdate != null) {
            onDiskUsageUpdate!(diskUsage);
          }
        }
        
        if (monitorBattery) {
          final batteryLevel = await getBatteryLevel();
          if (onBatteryLevelUpdate != null) {
            onBatteryLevelUpdate!(batteryLevel);
          }
          
          final isCharging = await isBatteryCharging();
          if (onBatteryChargingUpdate != null) {
            onBatteryChargingUpdate!(isCharging);
          }
        }
        
        if (monitorNetwork) {
          final downloadSpeed = await getNetworkDownloadSpeed();
          if (onNetworkDownloadSpeed != null) {
            onNetworkDownloadSpeed!(downloadSpeed);
          }
          
          final uploadSpeed = await getNetworkUploadSpeed();
          if (onNetworkUploadSpeed != null) {
            onNetworkUploadSpeed!(uploadSpeed);
          }
        }
      } catch (e) {
        log.LogManager.logError(
          'Error in system monitoring: $e',
          'SystemMonitorUtil'
        );
      }
    });
    
    log.LogManager.logInfo(
      'System monitoring started with interval: $interval ms',
      'SystemMonitorUtil'
    );
  }
  
  /// 停止监控系统资源
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
    
    log.LogManager.logInfo('System monitoring stopped', 'SystemMonitorUtil');
  }
  
  /// 获取CPU使用率百分比（0-100）
  /// 
  /// 返回CPU使用率百分比，Web平台不支持此功能
  Future<double> getCpuUsage() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support CPU usage monitoring
        return 0.0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0.0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting CPU usage: $e',
        'SystemMonitorUtil'
      );
      return 0.0;
    }
  }
  
  /// 获取内存使用率百分比（0-100）
  /// 
  /// 返回内存使用率百分比，Web平台不支持此功能
  Future<double> getMemoryUsage() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support memory usage monitoring
        return 0.0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0.0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting memory usage: $e',
        'SystemMonitorUtil'
      );
      return 0.0;
    }
  }
  
  /// 获取磁盘使用率百分比（0-100）
  /// 
  /// 返回磁盘使用率百分比，Web平台不支持此功能
  Future<double> getDiskUsage() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support disk usage monitoring
        return 0.0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0.0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting disk usage: $e',
        'SystemMonitorUtil'
      );
      return 0.0;
    }
  }
  
  /// 获取总内存（字节）
  /// 
  /// 返回总内存大小（字节），Web平台不支持此功能
  Future<int> getTotalMemory() async {
    try {
      if (kIsWeb) {
        return 0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting total memory: $e',
        'SystemMonitorUtil'
      );
      return 0;
    }
  }
  
  /// 获取已用内存（字节）
  /// 
  /// 返回已用内存大小（字节），Web平台不支持此功能
  Future<int> getUsedMemory() async {
    try {
      if (kIsWeb) {
        return 0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting used memory: $e',
        'SystemMonitorUtil'
      );
      return 0;
    }
  }
  
  /// 获取电池电量百分比（0-100）
  /// 
  /// 返回电池电量百分比，Web平台不支持此功能
  Future<double> getBatteryLevel() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support battery monitoring
        return 100.0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 100.0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting battery level: $e',
        'SystemMonitorUtil'
      );
      return 0.0;
    }
  }
  
  /// 检查电池是否正在充电
  /// 
  /// 返回true表示电池正在充电，false表示未充电，Web平台不支持此功能
  Future<bool> isBatteryCharging() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support battery monitoring
        return true;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return true;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error checking battery charging status: $e',
        'SystemMonitorUtil'
      );
      return false;
    }
  }
  
  /// 获取网络下载速度（字节/秒）
  /// 
  /// 返回网络下载速度（字节/秒），Web平台不支持此功能
  Future<double> getNetworkDownloadSpeed() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support network speed monitoring
        return 0.0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0.0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting network download speed: $e',
        'SystemMonitorUtil'
      );
      return 0.0;
    }
  }
  
  /// 获取网络上传速度（字节/秒）
  /// 
  /// 返回网络上传速度（字节/秒），Web平台不支持此功能
  Future<double> getNetworkUploadSpeed() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support network speed monitoring
        return 0.0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0.0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting network upload speed: $e',
        'SystemMonitorUtil'
      );
      return 0.0;
    }
  }
  
  /// 获取系统运行时间（秒）
  /// 
  /// 返回系统运行时间（秒），Web平台不支持此功能
  Future<int> getSystemUptime() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support system uptime
        return 0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting system uptime: $e',
        'SystemMonitorUtil'
      );
      return 0;
    }
  }
  
  /// 获取系统信息
  /// 
  /// 返回包含平台、操作系统、版本、架构和主机名等信息的Map
  Future<Map<String, dynamic>> getSystemInfo() async {
    try {
      if (kIsWeb) {
        return {
          'platform': 'web',
          'os': 'unknown',
          'version': 'unknown',
          'architecture': 'unknown',
          'hostname': 'localhost',
        };
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return {
          'platform': 'unknown',
          'os': 'unknown',
          'version': 'unknown',
          'architecture': 'unknown',
          'hostname': 'localhost',
        };
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting system information: $e',
        'SystemMonitorUtil'
      );
      return {};
    }
  }
  
  /// 获取进程信息
  /// 
  /// 返回进程信息列表，Web平台不支持此功能
  Future<List<Map<String, dynamic>>> getProcesses() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support process monitoring
        return [];
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return [];
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting process information: $e',
        'SystemMonitorUtil'
      );
      return [];
    }
  }
  
  /// 获取网络接口信息
  /// 
  /// 返回网络接口信息列表，Web平台不支持此功能
  Future<List<Map<String, dynamic>>> getNetworkInterfaces() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support network interface monitoring
        return [];
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return [];
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting network interface information: $e',
        'SystemMonitorUtil'
      );
      return [];
    }
  }
  
  /// 获取GPU信息
  /// 
  /// 返回GPU信息Map，Web平台不支持此功能
  Future<Map<String, dynamic>> getGpuInfo() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support GPU information
        return {};
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return {};
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting GPU information: $e',
        'SystemMonitorUtil'
      );
      return {};
    }
  }
  
  /// 检查系统是否空闲
  /// 
  /// [idleThresholdSeconds] 空闲阈值（秒），默认为60秒
  /// 
  /// 返回true表示系统空闲，false表示系统繁忙，Web平台不支持此功能
  Future<bool> isSystemIdle({int idleThresholdSeconds = 60}) async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support idle detection
        return false;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return false;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error checking system idle status: $e',
        'SystemMonitorUtil'
      );
      return false;
    }
  }
  
  /// 获取CPU温度（摄氏度）
  /// 
  /// 返回CPU温度（摄氏度），Web平台不支持此功能
  Future<double> getCpuTemperature() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support CPU temperature monitoring
        return 0.0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0.0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting CPU temperature: $e',
        'SystemMonitorUtil'
      );
      return 0.0;
    }
  }
  
  /// 获取风扇速度（RPM）
  /// 
  /// 返回风扇速度（RPM），Web平台不支持此功能
  Future<int> getFanSpeed() async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support fan speed monitoring
        return 0;
      } else {
        // For non-web platforms, this would be implemented using platform-specific APIs
        // This is a placeholder implementation
        return 0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting fan speed: $e',
        'SystemMonitorUtil'
      );
      return 0;
    }
  }
  
  /// 将字节数转换为人类可读的字符串
  /// 
  /// [bytes] 字节数
  /// [decimals] 小数位数，默认为2
  /// 
  /// 返回格式化后的字符串，如 "1.5 MB"
  static String formatBytes(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return '0 Bytes';
    
    const suffixes = ['Bytes', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    var i = (bytes).floor().toDouble();
    var index = 0;
    
    // 循环计算合适的单位，直到找到合适的单位或达到最大单位
    while (i >= 1024 && index < suffixes.length - 1) {
      i /= 1024;
      index++;
    }
    
    return '${i.toStringAsFixed(decimals)} ${suffixes[index]}';
  }
  
  /// 将百分比转换为人类可读的字符串
  /// 
  /// [percentage] 百分比值
  /// [decimals] 小数位数，默认为1
  /// 
  /// 返回格式化后的字符串，如 "75.5%"
  static String formatPercentage(double percentage, {int decimals = 1}) {
    return '${percentage.toStringAsFixed(decimals)}%';
  }
  
  /// 将速度转换为人类可读的字符串
  /// 
  /// [bytesPerSecond] 每秒字节数
  /// [decimals] 小数位数，默认为2
  /// 
  /// 返回格式化后的字符串，如 "1.5 MB/s"
  static String formatSpeed(double bytesPerSecond, {int decimals = 2}) {
    if (bytesPerSecond <= 0) return '0 B/s';
    
    const suffixes = ['B/s', 'KB/s', 'MB/s', 'GB/s', 'TB/s'];
    var i = bytesPerSecond;
    var index = 0;
    
    // 循环计算合适的速度单位，直到找到合适的单位或达到最大单位
    while (i >= 1024 && index < suffixes.length - 1) {
      i /= 1024;
      index++;
    }
    
    return '${i.toStringAsFixed(decimals)} ${suffixes[index]}';
  }
  
  /// 将时间转换为人类可读的字符串
  /// 
  /// [seconds] 秒数
  /// 
  /// 返回格式化后的字符串，如 "5 minutes"、"2 hours"
  static String formatTime(int seconds) {
    if (seconds < 60) {
      return '$seconds seconds';
    } else if (seconds < 3600) {
      // 计算分钟数，忽略秒数
      final minutes = (seconds / 60).floor();
      return '$minutes minutes';
    } else if (seconds < 86400) {
      // 计算小时数，忽略分钟和秒数
      final hours = (seconds / 3600).floor();
      return '$hours hours';
    } else {
      // 计算天数，忽略小时、分钟和秒数
      final days = (seconds / 86400).floor();
      return '$days days';
    }
  }
}
