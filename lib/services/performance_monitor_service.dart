// 文件: performance_monitor_service.dart
// 版本: 1.0.14
// 更新日期: 2025-12-20
// 作者: Sut
// 描述: 性能监控服务，用于实时监控系统CPU、内存、磁盘和网络性能
import 'dart:async';
import 'dart:io';
import 'network_monitor_service.dart';

// 性能监控服务，用于实时监控系统性能指标
// 实现了单例模式，提供性能数据的实时流
class PerformanceMonitorService {
  static final PerformanceMonitorService _instance =
      PerformanceMonitorService._internal();
  // 工厂构造函数，返回单例实例
  factory PerformanceMonitorService() {
    return _instance;
  }
  // 私有构造函数
  PerformanceMonitorService._internal();
  // 性能数据流控制器，用于广播性能数据
  final StreamController<Map<String, dynamic>> _performanceController =
      StreamController<Map<String, dynamic>>.broadcast();
  // 性能数据流，外部可以获取实时性能数据
  Stream<Map<String, dynamic>> get performanceStream =>
      _performanceController.stream;
  // 监控定时器，用于定期更新性能数据
  Timer? _monitoringTimer;
  // 开始性能监控
  // 每秒更新一次性能数据
  void startMonitoring() {
    _monitoringTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updatePerformanceData();
    });
  }

  // 停止性能监控
  void stopMonitoring() {
    _monitoringTimer?.cancel();
  }

  // 更新性能数据
  // 从系统获取最新性能数据并通过流广播
  Future<void> _updatePerformanceData() async {
    final performanceData = await _getRealPerformanceData();
    _performanceController.add(performanceData);
  }

  // 获取性能数据
  // 通过调用Windows系统命令获取CPU、内存、磁盘和网络性能数据
  Future<Map<String, dynamic>> getPerformanceData() async {
    return _getRealPerformanceData();
  }

  // 获取真实性能数据
  // 通过调用平台特定命令获取CPU、内存、磁盘和网络性能数据
  Future<Map<String, dynamic>> _getRealPerformanceData() async {
    final data = <String, dynamic>{};
    
    // 平台特定实现
    if (Platform.isWindows) {
      try {
        // 获取CPU使用率
        final cpuResult = await Process.run(
            'wmic', ['cpu', 'get', 'LoadPercentage', '/format:list']);
        final cpuOutput = cpuResult.stdout.toString();
        final cpuLines = cpuOutput.split('\n');
        for (final line in cpuLines) {
          if (line.startsWith('LoadPercentage')) {
            final cpuUsage = int.tryParse(line.split('=')[1].trim()) ?? 0;
            data['cpuUsage'] = cpuUsage.toDouble();
            break;
          }
        }
      } catch (e) {
        data['cpuUsage'] = 0.0;
      }
      try {
        // 获取内存使用情况
        final memResult = await Process.run('wmic', [
          'OS',
          'get',
          'TotalVisibleMemorySize,FreePhysicalMemory',
          '/format:list'
        ]);
        final memOutput = memResult.stdout.toString();
        int totalMemory = 0;
        int freeMemory = 0;
        final memLines = memOutput.split('\n');
        for (final line in memLines) {
          if (line.startsWith('TotalVisibleMemorySize')) {
            totalMemory = int.tryParse(line.split('=')[1].trim()) ?? 0;
          } else if (line.startsWith('FreePhysicalMemory')) {
            freeMemory = int.tryParse(line.split('=')[1].trim()) ?? 0;
          }
        }
        if (totalMemory > 0) {
          final usedMemory = totalMemory - freeMemory;
          final memoryUsage = (usedMemory / totalMemory * 100).toDouble();
          data['memoryUsage'] = memoryUsage;
        } else {
          data['memoryUsage'] = 0.0;
        }
      } catch (e) {
        data['memoryUsage'] = 0.0;
      }
      try {
        // 获取磁盘使用情况
        final diskResult = await Process.run('wmic', [
          'logicaldisk',
          'where',
          'DeviceID="C:"',
          'get',
          'Size,FreeSpace',
          '/format:list'
        ]);
        final diskOutput = diskResult.stdout.toString();
        int totalDisk = 0;
        int freeDisk = 0;
        final diskLines = diskOutput.split('\n');
        for (final line in diskLines) {
          if (line.startsWith('Size')) {
            totalDisk = int.tryParse(line.split('=')[1].trim()) ?? 0;
          } else if (line.startsWith('FreeSpace')) {
            freeDisk = int.tryParse(line.split('=')[1].trim()) ?? 0;
          }
        }
        if (totalDisk > 0) {
          final usedDisk = totalDisk - freeDisk;
          final diskUsage = (usedDisk / totalDisk * 100).toDouble();
          data['diskUsage'] = diskUsage;
        } else {
          data['diskUsage'] = 0.0;
        }
      } catch (e) {
        data['diskUsage'] = 0.0;
      }
    } else {
      // 非Windows平台默认实现
      // 这里可以根据不同平台添加相应的实现
      // 目前返回默认值
      data['cpuUsage'] = 0.0;
      data['memoryUsage'] = 0.0;
      data['diskUsage'] = 0.0;
    }
    
    // 获取网络速度（跨平台实现，NetworkMonitorService内部处理平台差异）
    try {
      final networkMonitor = NetworkMonitorService();
      final networkSpeed = await networkMonitor.getNetworkSpeed();
      data['uploadSpeed'] = networkSpeed.uploadSpeed.toDouble();
      data['downloadSpeed'] = networkSpeed.downloadSpeed.toDouble();
    } catch (e) {
      data['uploadSpeed'] = 0.0;
      data['downloadSpeed'] = 0.0;
    }
    
    return data;
  }

  // 释放资源
  // 关闭定时器和流控制器，防止内存泄漏
  void dispose() {
    _monitoringTimer?.cancel();
    _performanceController.close();
  }
}
