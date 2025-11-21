/// 文件名: systemMonitorUtil.dart
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../modules/logManager.dart' as log;

/// System monitoring utility class
/// Provides system resource monitoring capabilities for different platforms
class SystemMonitorUtil {
  // Singleton instance
  static final SystemMonitorUtil _instance = SystemMonitorUtil._internal();
  factory SystemMonitorUtil() => _instance;
  
  SystemMonitorUtil._internal();
  
  // Timer for periodic monitoring
  Timer? _monitorTimer;
  
  // Callbacks for monitoring updates
  Function(double)? onCpuUsageUpdate;
  Function(double)? onMemoryUsageUpdate;
  Function(double)? onDiskUsageUpdate;
  Function(double)? onBatteryLevelUpdate;
  Function(bool)? onBatteryChargingUpdate;
  Function(double)? onNetworkDownloadSpeed;
  Function(double)? onNetworkUploadSpeed;
  
  // Monitoring interval in milliseconds
  int _monitorInterval = 1000;
  
  /// Start monitoring system resources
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
        log.LogManager.logError('Error in system monitoring: $e', 'SystemMonitorUtil');
      }
    });
    
    log.LogManager.logInfo('System monitoring started with interval: $interval ms', 'SystemMonitorUtil');
  }
  
  /// Stop monitoring system resources
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
    
    log.LogManager.logInfo('System monitoring stopped', 'SystemMonitorUtil');
  }
  
  /// Get CPU usage percentage (0-100)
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
      log.LogManager.logError('Error getting CPU usage: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }
  
  /// Get memory usage percentage (0-100)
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
      log.LogManager.logError('Error getting memory usage: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }
  
  /// Get disk usage percentage (0-100)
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
      log.LogManager.logError('Error getting disk usage: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }
  
  /// Get total memory in bytes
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
      log.LogManager.logError('Error getting total memory: $e', 'SystemMonitorUtil');
      return 0;
    }
  }
  
  /// Get used memory in bytes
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
      log.LogManager.logError('Error getting used memory: $e', 'SystemMonitorUtil');
      return 0;
    }
  }
  
  /// Get battery level percentage (0-100)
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
      log.LogManager.logError('Error getting battery level: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }
  
  /// Check if battery is charging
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
      log.LogManager.logError('Error checking battery charging status: $e', 'SystemMonitorUtil');
      return false;
    }
  }
  
  /// Get network download speed in bytes per second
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
      log.LogManager.logError('Error getting network download speed: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }
  
  /// Get network upload speed in bytes per second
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
      log.LogManager.logError('Error getting network upload speed: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }
  
  /// Get system uptime in seconds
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
      log.LogManager.logError('Error getting system uptime: $e', 'SystemMonitorUtil');
      return 0;
    }
  }
  
  /// Get system information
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
      log.LogManager.logError('Error getting system information: $e', 'SystemMonitorUtil');
      return {};
    }
  }
  
  /// Get process information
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
      log.LogManager.logError('Error getting process information: $e', 'SystemMonitorUtil');
      return [];
    }
  }
  
  /// Get network interface information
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
      log.LogManager.logError('Error getting network interface information: $e', 'SystemMonitorUtil');
      return [];
    }
  }
  
  /// Get GPU information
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
      log.LogManager.logError('Error getting GPU information: $e', 'SystemMonitorUtil');
      return {};
    }
  }
  
  /// Check if system is idle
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
      log.LogManager.logError('Error checking system idle status: $e', 'SystemMonitorUtil');
      return false;
    }
  }
  
  /// Get CPU temperature (in Celsius)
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
      log.LogManager.logError('Error getting CPU temperature: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }
  
  /// Get fan speed (in RPM)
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
      log.LogManager.logError('Error getting fan speed: $e', 'SystemMonitorUtil');
      return 0;
    }
  }
  
  /// Format bytes to human-readable string
  static String formatBytes(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return '0 Bytes';
    
    const suffixes = ['Bytes', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    var i = (bytes).floor().toDouble();
    var index = 0;
    
    while (i >= 1024 && index < suffixes.length - 1) {
      i /= 1024;
      index++;
    }
    
    return '${i.toStringAsFixed(decimals)} ${suffixes[index]}';
  }
  
  /// Format percentage to human-readable string
  static String formatPercentage(double percentage, {int decimals = 1}) {
    return '${percentage.toStringAsFixed(decimals)}%';
  }
  
  /// Format speed to human-readable string
  static String formatSpeed(double bytesPerSecond, {int decimals = 2}) {
    if (bytesPerSecond <= 0) return '0 B/s';
    
    const suffixes = ['B/s', 'KB/s', 'MB/s', 'GB/s', 'TB/s'];
    var i = bytesPerSecond;
    var index = 0;
    
    while (i >= 1024 && index < suffixes.length - 1) {
      i /= 1024;
      index++;
    }
    
    return '${i.toStringAsFixed(decimals)} ${suffixes[index]}';
  }
  
  /// Format time to human-readable string
  static String formatTime(int seconds) {
    if (seconds < 60) {
      return '$seconds seconds';
    } else if (seconds < 3600) {
      final minutes = (seconds / 60).floor();
      return '$minutes minutes';
    } else if (seconds < 86400) {
      final hours = (seconds / 3600).floor();
      return '$hours hours';
    } else {
      final days = (seconds / 86400).floor();
      return '$days days';
    }
  }
}
