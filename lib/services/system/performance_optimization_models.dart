// 性能优化服务数据模型（从 performance_optimization_service.dart 抽离）。
// 注意：此处 PerfMemoryUsage/PerfMemoryCleanupResult 与
// memory_cleanup_models.dart 中的同名类为不同定义，业务各自持有，勿混用。

import 'package:sysmaster_pro/utils/value_equality.dart';

// 性能统计数据类
class PerformanceStatistics with ValueEquality {
  final double cpuUsage; // CPU使用率百分比
  final PerfMemoryUsage memoryUsage; // 内存使用情况
  final double diskUsage; // 磁盘使用率百分比
  final OptimizationNetworkSpeed networkSpeed; // 网络速度
  final DateTime timestamp; // 统计时间

  PerformanceStatistics({
    required this.cpuUsage,
    required this.memoryUsage,
    required this.diskUsage,
    required this.networkSpeed,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    cpuUsage,
    memoryUsage,
    diskUsage,
    networkSpeed,
    timestamp,
  ];

  @override
  String toString() {
    return 'PerformanceStatistics{cpuUsage: $cpuUsage, memoryUsage: $memoryUsage, diskUsage: $diskUsage, networkSpeed: $networkSpeed, timestamp: $timestamp}';
  }
}

// 内存使用情况类
class PerfMemoryUsage with ValueEquality {
  final int total; // 总内存（字节）
  final int used; // 已使用内存（字节）
  final int available; // 可用内存（字节）

  PerfMemoryUsage({
    required this.total,
    required this.used,
    required this.available,
  });

  // 获取使用率百分比（计算字段，不参与相等性判断）
  double get usagePercentage => total > 0 ? (used / total) * 100 : 0.0;

  @override
  List<Object?> get props => [total, used, available];

  @override
  String toString() {
    return 'PerfMemoryUsage{total: $total, used: $used, available: $available, usagePercentage: $usagePercentage%}';
  }
}

// 网络速度类
class OptimizationNetworkSpeed with ValueEquality {
  final int upload; // 上传速度（字节/秒）
  final int download; // 下载速度（字节/秒）

  OptimizationNetworkSpeed({required this.upload, required this.download});

  @override
  List<Object?> get props => [upload, download];

  @override
  String toString() {
    return 'OptimizationNetworkSpeed{upload: $upload B/s, download: $download B/s}';
  }
}

// 内存清理结果类
class PerfMemoryCleanupResult with ValueEquality {
  final bool success; // 是否清理成功
  final int freedMemory; // 释放的内存（字节）
  final PerfMemoryUsage beforeUsage; // 清理前内存使用情况
  final PerfMemoryUsage afterUsage; // 清理后内存使用情况
  final DateTime timestamp; // 清理时间

  PerfMemoryCleanupResult({
    required this.success,
    required this.freedMemory,
    required this.beforeUsage,
    required this.afterUsage,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    success,
    freedMemory,
    beforeUsage,
    afterUsage,
    timestamp,
  ];

  @override
  String toString() {
    return 'PerfMemoryCleanupResult{success: $success, freedMemory: $freedMemory, beforeUsage: $beforeUsage, afterUsage: $afterUsage, timestamp: $timestamp}';
  }
}

// 系统优化结果类
class SystemOptimizationResult with ValueEquality {
  final bool success; // 是否优化成功
  final PerfMemoryCleanupResult memoryCleanupResult; // 内存清理结果
  final int startupItemsOptimized; // 优化的启动项数量
  final bool visualEffectsOptimized; // 是否优化了视觉效果
  final bool powerSettingsOptimized; // 是否优化了电源设置
  final DateTime timestamp; // 优化时间

  SystemOptimizationResult({
    required this.success,
    required this.memoryCleanupResult,
    required this.startupItemsOptimized,
    required this.visualEffectsOptimized,
    required this.powerSettingsOptimized,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    success,
    memoryCleanupResult,
    startupItemsOptimized,
    visualEffectsOptimized,
    powerSettingsOptimized,
    timestamp,
  ];

  @override
  String toString() {
    return 'SystemOptimizationResult{success: $success, memoryCleanupResult: $memoryCleanupResult, startupItemsOptimized: $startupItemsOptimized, visualEffectsOptimized: $visualEffectsOptimized, powerSettingsOptimized: $powerSettingsOptimized, timestamp: $timestamp}';
  }
}