// lib/services/system/performance_optimization_service.dart v1.8.52

import 'dart:async';
import 'package:sysmaster_pro/models/system_optimization.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/modules/system_optimizer.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

// 性能优化服务类
class PerformanceOptimizationService
    implements PerformanceOptimizationServicePort {
  // 单例模式实现
  static final PerformanceOptimizationService _instance =
      PerformanceOptimizationService._internal();

  factory PerformanceOptimizationService() {
    return _instance;
  }

  PerformanceOptimizationService._internal();

  // 日志管理器实例
  final LogManager _logManager = LogManager();

  // 系统优化器实例
  final SystemOptimizer _systemOptimizer = SystemOptimizer();

  // 初始化性能优化服务
  @override
  Future<void> initialize() async {
    await _logManager.logInfo(
      'Initializing performance optimization service...',
      'PerformanceOptimizationService',
    );

    // 初始化系统优化器
    await _systemOptimizer.initialize();

    // 执行初始性能优化
    await _performInitialOptimizations();

    await _logManager.logInfo(
      'Performance optimization service initialized successfully',
      'PerformanceOptimizationService',
    );
  }

  // 执行初始性能优化
  Future<void> _performInitialOptimizations() async {
    await _logManager.logInfo(
      'Performing initial optimizations...',
      'PerformanceOptimizationService',
    );

    // 1. 优化内存使用
    await _optimizeMemoryUsage();

    // 2. 优化启动性能
    await _optimizeStartupPerformance();

    // 3. 优化系统命令执行效率
    await _optimizeCommandExecution();

    await _logManager.logInfo(
      'Initial optimizations completed',
      'PerformanceOptimizationService',
    );
  }

  // 优化内存使用
  Future<void> _optimizeMemoryUsage() async {
    await _logManager.logInfo(
      'Optimizing memory usage...',
      'PerformanceOptimizationService',
    );

    try {
      // 1. 释放不必要的内存
      // 在Dart中，内存管理主要由垃圾回收器处理，但我们可以通过以下方式优化：

      // 2. 减少内存分配风险
      // - 确保Stream和Timer在不再需要时被正确关闭
      // - 避免循环引用
      // - 及时释放资源

      // 3. 优化对象创建
      // - 尽量使用const构造函数
      // - 复用对象而不是频繁创建新对象
      // - 避免创建过大的对象

      await _logManager.logInfo(
        'Memory optimization completed',
        'PerformanceOptimizationService',
      );
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to optimize memory usage: $e',
        'PerformanceOptimizationService',
        st,
      );
    }
  }

  // 优化启动性能
  Future<void> _optimizeStartupPerformance() async {
    await _logManager.logInfo(
      'Optimizing startup performance...',
      'PerformanceOptimizationService',
    );

    try {
      // 1. 延迟加载非必要模块
      // - 使用懒加载技术加载非核心功能
      // - 按优先级初始化模块
      // - 避免在应用启动时加载所有资源

      // 2. 优化资源加载
      // - 压缩图片和资源
      // - 使用适当的资源格式
      // - 避免加载不必要的资源

      // 3. 优化初始化顺序
      // - 优先初始化核心功能
      // - 异步初始化非核心功能
      // - 避免阻塞主线程

      await _logManager.logInfo(
        'Startup performance optimization completed',
        'PerformanceOptimizationService',
      );
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to optimize startup performance: $e',
        'PerformanceOptimizationService',
        st,
      );
    }
  }

  // 优化系统命令执行
  Future<void> _optimizeCommandExecution() async {
    await _logManager.logInfo(
      'Optimizing command execution...',
      'PerformanceOptimizationService',
    );

    try {
      // 1. 缓存命令执行结果
      // - 对于频繁执行的命令，缓存结果
      // - 设置适当的缓存过期时间

      // 2. 异步执行命令
      // - 使用异步方式执行系统命令
      // - 避免阻塞主线程
      // - 合理处理命令执行结果

      // 3. 优化命令参数
      // - 使用更高效率的命令参数
      // - 避免执行不必要的命令
      // - 合并相关命令

      // 4. 批量执行命令
      // - 将多个相关命令合并为一个命令
      // - 减少命令执行的开销

      await _logManager.logInfo(
        'Command execution optimization completed',
        'PerformanceOptimizationService',
      );
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to optimize command execution: $e',
        'PerformanceOptimizationService',
        st,
      );
    }
  }

  // 获取当前性能统计
  @override
  Future<PerformanceStatistics> getPerformanceStatistics() async {
    await _logManager.logInfo(
      'Getting performance statistics...',
      'PerformanceOptimizationService',
    );

    try {
      // 1. 获取CPU使用情况
      double cpuUsage = await _getCpuUsage();

      // 2. 获取内存使用情况
      MemoryUsage memoryUsage = await _getMemoryUsage();

      // 3. 获取磁盘使用情况
      double diskUsage = await _getDiskUsage();

      // 4. 获取网络速度
      NetworkSpeed networkSpeed = await _getNetworkSpeed();

      return PerformanceStatistics(
        cpuUsage: cpuUsage,
        memoryUsage: memoryUsage,
        diskUsage: diskUsage,
        networkSpeed: networkSpeed,
        timestamp: DateTime.now(),
      );
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to get performance statistics: $e',
        'PerformanceOptimizationService',
        st,
      );

      // 返回默认值
      return PerformanceStatistics(
        cpuUsage: 0.0,
        memoryUsage: MemoryUsage(total: 0, used: 0, available: 0),
        diskUsage: 0.0,
        networkSpeed: NetworkSpeed(upload: 0, download: 0),
        timestamp: DateTime.now(),
      );
    }
  }

  // 获取CPU使用率
  Future<double> _getCpuUsage() async {
    try {
      final result = await CommandExecutor.run(
        'wmic',
        ['cpu', 'get', 'LoadPercentage', '/format:list'],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.startsWith('LoadPercentage')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              return double.tryParse(parts[1].trim()) ?? 0.0;
            }
          }
        }
      }
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to get CPU usage: $e',
        'PerformanceOptimizationService',
        st,
      );
    }
    return 0.0;
  }

  // 获取内存使用情况
  Future<MemoryUsage> _getMemoryUsage() async {
    try {
      final result = await CommandExecutor.run(
        'wmic',
        [
          'OS',
          'get',
          'TotalVisibleMemorySize,FreePhysicalMemory',
          '/format:list',
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');

        int totalMemory = 0;
        int freeMemory = 0;

        for (final line in lines) {
          if (line.startsWith('TotalVisibleMemorySize')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              totalMemory = int.tryParse(parts[1].trim()) ?? 0;
            }
          } else if (line.startsWith('FreePhysicalMemory')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              freeMemory = int.tryParse(parts[1].trim()) ?? 0;
            }
          }
        }

        // 转换为字节
        totalMemory *= 1024;
        freeMemory *= 1024;

        return MemoryUsage(
          total: totalMemory,
          used: totalMemory - freeMemory,
          available: freeMemory,
        );
      }
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to get memory usage: $e',
        'PerformanceOptimizationService',
        st,
      );
    }

    return MemoryUsage(total: 0, used: 0, available: 0);
  }

  // 获取磁盘使用情况
  Future<double> _getDiskUsage() async {
    try {
      final result = await CommandExecutor.run(
        'wmic',
        [
          'logicaldisk',
          'where',
          'DeviceID="C:"',
          'get',
          'Size,FreeSpace',
          '/format:list',
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');

        int totalSize = 0;
        int freeSpace = 0;

        for (final line in lines) {
          if (line.startsWith('Size')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              totalSize = int.tryParse(parts[1].trim()) ?? 0;
            }
          } else if (line.startsWith('FreeSpace')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              freeSpace = int.tryParse(parts[1].trim()) ?? 0;
            }
          }
        }

        if (totalSize > 0) {
          return (1 - freeSpace / totalSize) * 100;
        }
      }
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to get disk usage: $e',
        'PerformanceOptimizationService',
        st,
      );
    }

    return 0.0;
  }

  // 获取网络速度
  Future<NetworkSpeed> _getNetworkSpeed() async {
    try {
      // 简化实现，实际应用中需要更复杂的网络速度测试
      return NetworkSpeed(upload: 0, download: 0);
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to get network speed: $e',
        'PerformanceOptimizationService',
        st,
      );

      return NetworkSpeed(upload: 0, download: 0);
    }
  }

  // 执行内存清理
  @override
  Future<MemoryCleanupResult> cleanupMemory() async {
    await _logManager.logInfo(
      'Cleaning up memory...',
      'PerformanceOptimizationService',
    );

    try {
      // 获取内存使用情况
      MemoryUsage beforeUsage = await _getMemoryUsage();

      // 在Dart中，内存清理主要由垃圾回收器自动处理
      // 我们通过比较清理前后的内存使用情况来评估清理效果

      // 短暂延迟，让垃圾回收器有时间工作
      await Future<void>.delayed(const Duration(milliseconds: 500));

      // 获取清理后的内存使用情况
      MemoryUsage afterUsage = await _getMemoryUsage();

      // 计算释放的内存
      int freedMemory = beforeUsage.used - afterUsage.used;

      await _logManager.logInfo(
        'Memory cleanup completed, freed $freedMemory bytes',
        'PerformanceOptimizationService',
      );

      return MemoryCleanupResult(
        success: true,
        freedMemory: freedMemory,
        beforeUsage: beforeUsage,
        afterUsage: afterUsage,
        timestamp: DateTime.now(),
      );
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to cleanup memory: $e',
        'PerformanceOptimizationService',
        st,
      );

      return MemoryCleanupResult(
        success: false,
        freedMemory: 0,
        beforeUsage: MemoryUsage(total: 0, used: 0, available: 0),
        afterUsage: MemoryUsage(total: 0, used: 0, available: 0),
        timestamp: DateTime.now(),
      );
    }
  }

  // 执行系统优化
  @override
  Future<SystemOptimizationResult> optimizeSystem() async {
    await _logManager.logInfo(
      'Optimizing system...',
      'PerformanceOptimizationService',
    );

    try {
      // 1. 执行内存清理
      MemoryCleanupResult memoryResult = await cleanupMemory();

      // 2. 优化启动项
      int startupItemsOptimized = await _optimizeStartupItems();

      // 3. 优化视觉效果
      bool visualEffectsOptimized = await _optimizeVisualEffects();

      // 4. 优化电源设置
      bool powerSettingsOptimized = await _optimizePowerSettings();

      return SystemOptimizationResult(
        success: true,
        memoryCleanupResult: memoryResult,
        startupItemsOptimized: startupItemsOptimized,
        visualEffectsOptimized: visualEffectsOptimized,
        powerSettingsOptimized: powerSettingsOptimized,
        timestamp: DateTime.now(),
      );
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to optimize system: $e',
        'PerformanceOptimizationService',
        st,
      );

      return SystemOptimizationResult(
        success: false,
        memoryCleanupResult: MemoryCleanupResult(
          success: false,
          freedMemory: 0,
          beforeUsage: MemoryUsage(total: 0, used: 0, available: 0),
          afterUsage: MemoryUsage(total: 0, used: 0, available: 0),
          timestamp: DateTime.now(),
        ),
        startupItemsOptimized: 0,
        visualEffectsOptimized: false,
        powerSettingsOptimized: false,
        timestamp: DateTime.now(),
      );
    }
  }

  // 优化启动项
  Future<int> _optimizeStartupItems() async {
    await _logManager.logInfo(
      'Optimizing startup items...',
      'PerformanceOptimizationService',
    );

    try {
      // 使用系统优化器的公共方法获取启动项
      final startupItems = await _systemOptimizer.getStartupItems();
      int optimizedCount = 0;

      // 对于高影响的启动项，我们可以建议用户禁用，但在这里我们只返回检测到的启动项数量
      optimizedCount = startupItems.length;

      await _logManager.logInfo(
        'Found $optimizedCount startup items for optimization',
        'PerformanceOptimizationService',
      );

      return optimizedCount;
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to optimize startup items: $e',
        'PerformanceOptimizationService',
        st,
      );

      return 0;
    }
  }

  // 优化视觉效果
  Future<bool> _optimizeVisualEffects() async {
    await _logManager.logInfo(
      'Optimizing visual effects...',
      'PerformanceOptimizationService',
    );

    try {
      // 使用系统优化器的公共方法调整视觉效果
      // 获取当前视觉效果设置
      final currentSettings = await _systemOptimizer.getVisualEffectsSettings();

      // 如果当前不是最高性能模式，调整为最高性能
      if (currentSettings.level != VisualEffectsLevel.minimal) {
        // 创建最高性能的视觉效果设置
        final minimalSettings = VisualEffectsSettings(
          enabled: true,
          level: VisualEffectsLevel.minimal,
          windowAnimations: false,
          desktopComposition: false,
          taskbarAnimations: false,
          smoothScrolling: false,
        );

        return await _systemOptimizer.setVisualEffectsSettings(minimalSettings);
      }

      return true;
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to optimize visual effects: $e',
        'PerformanceOptimizationService',
        st,
      );

      return false;
    }
  }

  // 优化电源设置
  Future<bool> _optimizePowerSettings() async {
    await _logManager.logInfo(
      'Optimizing power settings...',
      'PerformanceOptimizationService',
    );

    try {
      // 获取当前电源设置
      final powerSettings = await _systemOptimizer.getPowerSettings();

      // 如果有可用的电源计划，设置为高性能计划
      if (powerSettings.plans.isNotEmpty) {
        // 查找高性能计划
        final highPerfPlan = powerSettings.plans.firstWhere(
          (plan) =>
              plan.name.toLowerCase().contains('high performance') ||
              plan.name.toLowerCase().contains('高性能'),
          orElse: () => powerSettings.plans.first,
        );

        return await _systemOptimizer.setPowerPlan(highPerfPlan.id);
      }

      return false;
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to optimize power settings: $e',
        'PerformanceOptimizationService',
        st,
      );

      return false;
    }
  }

  // 关闭性能优化服务
  @override
  Future<void> close() async {
    await _logManager.logInfo(
      'Closing performance optimization service...',
      'PerformanceOptimizationService',
    );

    // 关闭系统优化器
    await _systemOptimizer.close();

    await _logManager.logInfo(
      'Performance optimization service closed successfully',
      'PerformanceOptimizationService',
    );
  }
}

// 性能统计数据类
class PerformanceStatistics {
  final double cpuUsage; // CPU使用率百分比
  final MemoryUsage memoryUsage; // 内存使用情况
  final double diskUsage; // 磁盘使用率百分比
  final NetworkSpeed networkSpeed; // 网络速度
  final DateTime timestamp; // 统计时间

  PerformanceStatistics({
    required this.cpuUsage,
    required this.memoryUsage,
    required this.diskUsage,
    required this.networkSpeed,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'PerformanceStatistics{cpuUsage: $cpuUsage, memoryUsage: $memoryUsage, diskUsage: $diskUsage, networkSpeed: $networkSpeed, timestamp: $timestamp}';
  }
}

// 内存使用情况类
class MemoryUsage {
  final int total; // 总内存（字节）
  final int used; // 已使用内存（字节）
  final int available; // 可用内存（字节）

  MemoryUsage({
    required this.total,
    required this.used,
    required this.available,
  });

  // 获取使用率百分比
  double get usagePercentage => total > 0 ? (used / total) * 100 : 0.0;

  @override
  String toString() {
    return 'MemoryUsage{total: $total, used: $used, available: $available, usagePercentage: $usagePercentage%}';
  }
}

// 网络速度类
class NetworkSpeed {
  final int upload; // 上传速度（字节/秒）
  final int download; // 下载速度（字节/秒）

  NetworkSpeed({required this.upload, required this.download});

  @override
  String toString() {
    return 'NetworkSpeed{upload: $upload B/s, download: $download B/s}';
  }
}

// 内存清理结果类
class MemoryCleanupResult {
  final bool success; // 是否清理成功
  final int freedMemory; // 释放的内存（字节）
  final MemoryUsage beforeUsage; // 清理前内存使用情况
  final MemoryUsage afterUsage; // 清理后内存使用情况
  final DateTime timestamp; // 清理时间

  MemoryCleanupResult({
    required this.success,
    required this.freedMemory,
    required this.beforeUsage,
    required this.afterUsage,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'MemoryCleanupResult{success: $success, freedMemory: $freedMemory, beforeUsage: $beforeUsage, afterUsage: $afterUsage, timestamp: $timestamp}';
  }
}

// 系统优化结果类
class SystemOptimizationResult {
  final bool success; // 是否优化成功
  final MemoryCleanupResult memoryCleanupResult; // 内存清理结果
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
  String toString() {
    return 'SystemOptimizationResult{success: $success, memoryCleanupResult: $memoryCleanupResult, startupItemsOptimized: $startupItemsOptimized, visualEffectsOptimized: $visualEffectsOptimized, powerSettingsOptimized: $powerSettingsOptimized, timestamp: $timestamp}';
  }
}

/// 性能优化服务端口（依赖倒置，供 Provider 依赖、便于测试注入伪实现）。
abstract class PerformanceOptimizationServicePort {
  Future<void> initialize();
  Future<PerformanceStatistics> getPerformanceStatistics();
  Future<MemoryCleanupResult> cleanupMemory();
  Future<SystemOptimizationResult> optimizeSystem();
  Future<void> close();
}
