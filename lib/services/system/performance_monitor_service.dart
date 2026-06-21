// lib/services/system/performance_monitor_service.dart v1.4.1
import 'dart:async';
import 'dart:io';
import './network_monitor_service.dart';
import '../utils/command_executor.dart';

/// 性能监控服务，用于实时监控系统性能指标
/// 实现了单例模式，提供性能数据的实时流
class PerformanceMonitorService {
  static final PerformanceMonitorService _instance =
      PerformanceMonitorService._internal();
  /// 工厂构造函数，返回单例实例
  factory PerformanceMonitorService() {
    return _instance;
  }
  /// 私有构造函数
  PerformanceMonitorService._internal();
  
  /// 性能数据流控制器，用于广播性能数据
  final StreamController<Map<String, dynamic>> _performanceController =
      StreamController<Map<String, dynamic>>.broadcast();
  
  /// 性能数据流，外部可以获取实时性能数据
  Stream<Map<String, dynamic>> get performanceStream =>
      _performanceController.stream;
  
  /// 监控定时器，用于定期更新性能数据
  Timer? _monitoringTimer;
  
  /// 上一次性能数据，用于避免抖动更新
  Map<String, dynamic>? _lastPerformanceData;
  
  /// 数据变化阈值，超过该值才更新（百分比）
  static const double _dataChangeThreshold = 0.5;
  
  /// 错误回调，用于通知外部错误信息
  void Function(String error, StackTrace? stackTrace)? onError;

  /// 开始性能监控
  /// 根据不同场景调整更新频率
  /// 默认为每秒更新一次，可通过参数调整
  void startMonitoring({Duration interval = const Duration(seconds: 1)}) {
    // 确保只创建一个定时器
    if (_monitoringTimer?.isActive ?? false) {
      return;
    }
    _monitoringTimer = Timer.periodic(interval, (timer) {
      _updatePerformanceData();
    });
  }

  /// 停止性能监控
  void stopMonitoring() {
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
  }

  /// 更新性能数据
  /// 从系统获取最新性能数据并通过流广播
  Future<void> _updatePerformanceData() async {
    try {
      final performanceData = await _getRealPerformanceData();

      // 检查流是否已关闭，避免在关闭后添加数据
      if (_performanceController.isClosed) {
        return;
      }

      // 检查数据是否有显著变化，避免抖动更新
      if (_shouldUpdateData(performanceData)) {
        _performanceController.add(performanceData);
        _lastPerformanceData = performanceData;
      }
    } catch (e, stackTrace) {
      _handleError('Failed to update performance data', e, stackTrace);
    }
  }

  /// 判断是否应该更新数据
  /// 只有当数据变化超过阈值时才更新
  bool _shouldUpdateData(Map<String, dynamic> newData) {
    if (_lastPerformanceData == null) {
      return true; // 第一次更新，总是发送数据
    }

    // 检查主要性能指标是否有显著变化
    final metricsToCheck = ['cpuUsage', 'memoryUsage', 'diskUsage'];
    for (final metric in metricsToCheck) {
      // 确保指标存在且为数字
      if (!_lastPerformanceData!.containsKey(metric) ||
          !newData.containsKey(metric)) {
        return true; // 指标不存在，发送数据
      }

      final oldValue = _lastPerformanceData![metric] as double;
      final newValue = newData[metric] as double;

      // 处理当前值为0的情况，避免除零
      if (oldValue == 0) {
        return newValue > 0; // 当前值为0，新值大于0则发送数据
      }

      final change = ((newValue - oldValue).abs() / oldValue) * 100;
      if (change >= _dataChangeThreshold) {
        return true; // 变化超过阈值，发送数据
      }
    }

    return false;
  }

  /// 获取性能数据
  /// 通过调用Windows系统命令获取CPU、内存、磁盘和网络性能数据
  Future<Map<String, dynamic>> getPerformanceData() async {
    try {
      return await _getRealPerformanceData();
    } catch (e, stackTrace) {
      _handleError('Failed to get performance data', e, stackTrace);
      // 返回默认数据
      return {
        'cpuUsage': 0.0,
        'memoryUsage': 0.0,
        'diskUsage': 0.0,
        'uploadSpeed': 0.0,
        'downloadSpeed': 0.0,
      };
    }
  }

  /// 获取真实性能数据
  /// 通过调用平台特定命令获取CPU、内存、磁盘和网络性能数据
  Future<Map<String, dynamic>> _getRealPerformanceData() async {
    final data = <String, dynamic>{
      'cpuUsage': 0.0,
      'memoryUsage': 0.0,
      'diskUsage': 0.0,
      'uploadSpeed': 0.0,
      'downloadSpeed': 0.0,
    };

    try {
      // 平台特定实现
      if (Platform.isWindows) {
        // 并行执行所有系统命令以提高性能
        final futures = <Future<void>>[
          // 获取CPU使用率
          _getCpuUsage(data),
          // 获取内存使用情况
          _getMemoryUsage(data),
          // 获取磁盘使用情况
          _getDiskUsage(data),
          // 获取网络速度
          _getNetworkSpeed(data),
        ];

        await Future.wait(futures);
      }
    } catch (e, stackTrace) {
      _handleError('Failed to fetch system performance data', e, stackTrace);
    }

    return data;
  }

  /// 获取CPU使用率
  Future<void> _getCpuUsage(Map<String, dynamic> data) async {
    try {
      final cpuResult = await CommandExecutor.run(
          'wmic', ['cpu', 'get', 'LoadPercentage', '/format:list'],
          timeout: Duration(seconds: 10), runInShell: false);
      
      if (cpuResult.exitCode != 0) {
        throw ProcessException(
          'wmic',
          ['cpu', 'get', 'LoadPercentage', '/format:list'],
          'Process exited with code ${cpuResult.exitCode}',
          cpuResult.exitCode,
        );
      }
      
      final cpuOutput = cpuResult.stdout.toString();
      final cpuLines = cpuOutput.split('\n');
      for (final line in cpuLines) {
        if (line.startsWith('LoadPercentage')) {
          final valuePart = line.split('=')[1].trim();
          final cpuUsage = int.tryParse(valuePart);
          if (cpuUsage != null) {
            data['cpuUsage'] = cpuUsage.toDouble();
          }
          break;
        }
      }
    } catch (e, stackTrace) {
      _handleError('Failed to get CPU usage', e, stackTrace);
      // 如果获取失败，保持默认值
    }
  }

  /// 获取内存使用情况
  Future<void> _getMemoryUsage(Map<String, dynamic> data) async {
    try {
      final memResult = await CommandExecutor.run('wmic', [
        'OS',
        'get',
        'TotalVisibleMemorySize,FreePhysicalMemory',
        '/format:list'
      ], timeout: Duration(seconds: 10), runInShell: false);
      
      if (memResult.exitCode != 0) {
        throw ProcessException(
          'wmic',
          ['OS', 'get', 'TotalVisibleMemorySize,FreePhysicalMemory', '/format:list'],
          'Process exited with code ${memResult.exitCode}',
          memResult.exitCode,
        );
      }
      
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
      }
    } catch (e, stackTrace) {
      _handleError('Failed to get memory usage', e, stackTrace);
      // 如果获取失败，保持默认值
    }
  }

  /// 获取磁盘使用情况
  Future<void> _getDiskUsage(Map<String, dynamic> data) async {
    try {
      final diskResult = await CommandExecutor.run('wmic', [
        'logicaldisk',
        'where',
        'DeviceID="C:"',
        'get',
        'Size,FreeSpace',
        '/format:list'
      ], timeout: Duration(seconds: 10), runInShell: false);
      
      if (diskResult.exitCode != 0) {
        throw ProcessException(
          'wmic',
          ['logicaldisk', 'where', 'DeviceID="C:"', 'get', 'Size,FreeSpace', '/format:list'],
          'Process exited with code ${diskResult.exitCode}',
          diskResult.exitCode,
        );
      }
      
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
      }
    } catch (e, stackTrace) {
      _handleError('Failed to get disk usage', e, stackTrace);
      // 如果获取失败，保持默认值
    }
  }

  /// 获取网络速度
  Future<void> _getNetworkSpeed(Map<String, dynamic> data) async {
    try {
      final networkMonitor = NetworkMonitorService();
      final networkSpeed = await networkMonitor.getNetworkSpeed();
      data['uploadSpeed'] = networkSpeed.uploadSpeed.toDouble();
      data['downloadSpeed'] = networkSpeed.downloadSpeed.toDouble();
    } catch (e, stackTrace) {
      _handleError('Failed to get network speed', e, stackTrace);
      // 如果获取失败，保持默认值
    }
  }

  /// 处理错误
  void _handleError(String message, dynamic error, StackTrace? stackTrace) {
    print('PerformanceMonitorService: $message - $error');
    if (stackTrace != null) {
      print('Stack trace: $stackTrace');
    }
    
    // 调用外部错误回调
    if (onError != null) {
      onError!(message, stackTrace);
    }
  }

  /// 释放资源
  /// 关闭定时器和流控制器，防止内存泄漏
  void dispose() {
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    if (!_performanceController.isClosed) {
      _performanceController.close();
    }
  }
}
