/// 文件名: performance_monitor_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 性能监控服务，负责采集系统性能数据
/// 作者: Sut

import 'dart:async';
import '../models/performance_data.dart';
import '../modules/log_manager.dart' as log;

/// 性能监控服务类
class PerformanceMonitorService {
  /// 单例实例
  static final PerformanceMonitorService _instance = PerformanceMonitorService._internal();
  
  /// 工厂构造函数
  factory PerformanceMonitorService() => _instance;
  
  /// 内部构造函数
  PerformanceMonitorService._internal();
  
  /// 监控定时器
  Timer? _timer;
  
  /// 采集间隔（毫秒）
  int _interval = 1000;
  
  /// 性能数据回调
  Function(PerformanceData)? _onPerformanceData;
  
  /// 开始性能监控
  /// [interval] 采集间隔（毫秒）
  /// [onPerformanceData] 性能数据回调函数
  void startMonitoring({
    int interval = 1000,
    required Function(PerformanceData) onPerformanceData,
  }) {
    _interval = interval;
    _onPerformanceData = onPerformanceData;
    
    // 立即采集一次数据
    _collectPerformanceData();
    
    // 启动定时器
    _timer = Timer.periodic(Duration(milliseconds: _interval), (timer) {
      _collectPerformanceData();
    });
    
    log.LogManager.logInfo('性能监控服务已启动，采集间隔: $_interval ms', 'PerformanceMonitorService');
  }
  
  /// 停止性能监控
  void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
    log.LogManager.logInfo('性能监控服务已停止', 'PerformanceMonitorService');
  }
  
  /// 采集性能数据
  Future<void> _collectPerformanceData() async {
    try {
      // 采集各性能指标
      final cpu = await getCpuUsage();
      final memory = await getMemoryUsage();
      final disks = await getDiskUsage();
      final networks = await getNetworkSpeed();
      
      // 创建性能数据对象
      final performanceData = PerformanceData(
        cpu: cpu,
        memory: memory,
        disks: disks,
        networks: networks,
        timestamp: DateTime.now(),
      );
      
      // 调用回调函数
      _onPerformanceData?.call(performanceData);
    } catch (e) {
      log.LogManager.logError('采集性能数据失败: $e', 'PerformanceMonitorService');
    }
  }
  
  /// 获取CPU使用率
  Future<CpuPerformance> getCpuUsage() async {
    // 模拟数据 - 实际项目中需要调用Windows API
    // 这里使用随机数模拟CPU使用率
    final usage = (50 + (DateTime.now().millisecond % 50)).toDouble();
    final temperature = (40 + (DateTime.now().millisecond % 20)).toDouble();
    final coreUsages = List.generate(4, (index) {
      return (40 + (DateTime.now().millisecond % 40) + index * 5).toDouble();
    });
    
    return CpuPerformance(
      usage: usage,
      temperature: temperature,
      coreUsages: coreUsages,
      timestamp: DateTime.now(),
    );
  }
  
  /// 获取内存使用率
  Future<MemoryUsage> getMemoryUsage() async {
    // 模拟数据 - 实际项目中需要调用Windows API
    final total = 16 * 1024 * 1024 * 1024; // 16GB
    final used = (8 * 1024 * 1024 * 1024) + (DateTime.now().millisecond % (8 * 1024 * 1024 * 1024));
    final available = total - used;
    final usagePercentage = (used / total) * 100;
    final virtualTotal = 32 * 1024 * 1024 * 1024; // 32GB
    final virtualUsed = (16 * 1024 * 1024 * 1024) + (DateTime.now().millisecond % (16 * 1024 * 1024 * 1024));
    
    return MemoryUsage(
      total: total,
      used: used,
      available: available,
      usagePercentage: usagePercentage,
      virtualTotal: virtualTotal,
      virtualUsed: virtualUsed,
      timestamp: DateTime.now(),
    );
  }
  
  /// 获取磁盘使用率
  Future<List<DiskUsage>> getDiskUsage() async {
    // 模拟数据 - 实际项目中需要调用Windows API
    final disks = [
      DiskUsage(
        name: 'C盘',
        path: 'C:',
        total: 512 * 1024 * 1024 * 1024, // 512GB
        used: (256 * 1024 * 1024 * 1024) + (DateTime.now().millisecond % (256 * 1024 * 1024 * 1024)),
        available: 256 * 1024 * 1024 * 1024 - (DateTime.now().millisecond % (256 * 1024 * 1024 * 1024)),
        usagePercentage: 50 + (DateTime.now().millisecond % 30),
        readSpeed: (100 + (DateTime.now().millisecond % 200)) * 1024 * 1024, // 100-300 MB/s
        writeSpeed: (50 + (DateTime.now().millisecond % 150)) * 1024 * 1024, // 50-200 MB/s
        timestamp: DateTime.now(),
      ),
      DiskUsage(
        name: 'D盘',
        path: 'D:',
        total: 1024 * 1024 * 1024 * 1024, // 1TB
        used: (512 * 1024 * 1024 * 1024) + (DateTime.now().millisecond % (512 * 1024 * 1024 * 1024)),
        available: 512 * 1024 * 1024 * 1024 - (DateTime.now().millisecond % (512 * 1024 * 1024 * 1024)),
        usagePercentage: 50 + (DateTime.now().millisecond % 20),
        readSpeed: (150 + (DateTime.now().millisecond % 250)) * 1024 * 1024, // 150-400 MB/s
        writeSpeed: (80 + (DateTime.now().millisecond % 180)) * 1024 * 1024, // 80-260 MB/s
        timestamp: DateTime.now(),
      ),
    ];
    
    return disks;
  }
  
  /// 获取网络速度
  Future<List<NetworkSpeed>> getNetworkSpeed() async {
    // 模拟数据 - 实际项目中需要调用Windows API
    final networks = [
      NetworkSpeed(
        interfaceName: '以太网',
        uploadSpeed: (10 + (DateTime.now().millisecond % 50)) * 1024 * 1024, // 10-60 MB/s
        downloadSpeed: (20 + (DateTime.now().millisecond % 100)) * 1024 * 1024, // 20-120 MB/s
        totalUpload: 100 * 1024 * 1024 * 1024, // 100GB
        totalDownload: 500 * 1024 * 1024 * 1024, // 500GB
        isConnected: true,
        timestamp: DateTime.now(),
      ),
      NetworkSpeed(
        interfaceName: 'Wi-Fi',
        uploadSpeed: (5 + (DateTime.now().millisecond % 30)) * 1024 * 1024, // 5-35 MB/s
        downloadSpeed: (10 + (DateTime.now().millisecond % 80)) * 1024 * 1024, // 10-90 MB/s
        totalUpload: 50 * 1024 * 1024 * 1024, // 50GB
        totalDownload: 200 * 1024 * 1024 * 1024, // 200GB
        isConnected: false,
        timestamp: DateTime.now(),
      ),
    ];
    
    return networks;
  }
  
  /// 生成性能报告
  /// [start] 开始时间
  /// [end] 结束时间
  /// [format] 报告格式（csv、json、pdf）
  Future<String> generateReport(DateTime start, DateTime end, String format) async {
    // 模拟实现 - 实际项目中需要从数据库获取历史数据并生成报告
    log.LogManager.logInfo('生成性能报告，时间范围: $start 至 $end，格式: $format', 'PerformanceMonitorService');
    return '性能报告已生成，格式: $format，时间范围: $start 至 $end';
  }
}