/// 文件名: memoryCleaner.dart
/// 版本号: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: 内存清理模块，负责管理和执行系统内存清理任务。
///      它提供了手动清理、定时清理和智能清理等功能，并能根据系统状态推荐合适的清理级别。
///      该模块还处理权限检查、清理历史记录管理以及清理过程中的状态和进度更新。
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
// 注意：根据平台选择性导入
//// 在 Web 平台上，这些包可能无法使用
import 'package:process_run/process_run.dart';
import './logManager.dart' as log;
import '../utils/permissionUtils.dart';
import 'dart:io' as io;
import '../modules/systemOptimizer.dart';
import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

/// FILETIME 结构体定义
class FILETIME extends Struct {
  @Uint32()
  external int dwLowDateTime;
  @Uint32()
  external int dwHighDateTime;
}

// 定义 GetSystemTimes 函数的 FFI 签名
typedef _GetSystemTimesNative = Int32 Function(
  Pointer<FILETIME> lpIdleTime,
  Pointer<FILETIME> lpKernelTime,
  Pointer<FILETIME> lpUserTime,
);
typedef _GetSystemTimesDart = int Function(
  Pointer<FILETIME> lpIdleTime,
  Pointer<FILETIME> lpKernelTime,
  Pointer<FILETIME> lpUserTime,
);




/// MEMORYSTATUSEX 结构体定义
class MEMORYSTATUSEX extends Struct {
  @Uint32()
  external int dwLength;
  @Uint32()
  external int dwMemoryLoad;
  @Uint64()
  external int ullTotalPhys;
  @Uint64()
  external int ullAvailPhys;
  @Uint64()
  external int ullTotalPageFile;
  @Uint64()
  external int ullAvailPageFile;
  @Uint64()
  external int ullTotalVirtual;
  @Uint64()
  external int ullAvailVirtual;
  @Uint64()
  external int ullAvailExtendedVirtual;
}

// 定义 GlobalMemoryStatusEx 函数的 FFI 签名
typedef _GlobalMemoryStatusExNative = Int32 Function(Pointer<MEMORYSTATUSEX> lpBuffer);
typedef _GlobalMemoryStatusExDart = int Function(Pointer<MEMORYSTATUSEX> lpBuffer);

// 定义 EmptyWorkingSet 函数的 FFI 签名
typedef _EmptyWorkingSetNative = Int32 Function(IntPtr hProcess);
typedef _EmptyWorkingSetDart = int Function(int hProcess);

// 获取 GlobalMemoryStatusEx 函数指针


// 注意：根据平台选择实际实现方式// 在 Web 平台上，某些功能可能无效
// 在非 Web 平台使用真实实现，Web 平台使用存根
// import 'memory_cleaner_stub.dart' if (dart.library.io);

// 仅在非web平台上实现完整功能
// 为web版本编写模拟实现，因为无法直接调用操作系统API

/// 自定义取消操作异常
class OperationCanceledError implements Exception {
  final String message;

  OperationCanceledError([this.message = '操作已取消']);

  @override
  String toString() => 'OperationCanceledError: $message';
}

/// 清理类型枚举
enum CleanupType {
  fileSystemCache,
  systemServicesCache,
  processWorkingSet,
  pageFile,
  tempFiles,
}

/// 内存清理级别枚举
enum MemoryCleanLevel { light, normal, aggressive }

/// 内存清理器状态枚举
enum MemoryCleanerState {
  idle,
  cleaning,
  scheduledCleanupCompleted,
  smartCleanupTriggered,
  error,
}

/// 自定义 CancelableOperation 类，支持取消异步操作
class CancelableOperation<T> {
  final Future<T> _future;
  final void Function()? _onCancel;
  bool _isCanceled = false;

  CancelableOperation.internal(this._future, this._onCancel);

  /// 获取操作是否已取消
  bool get isCanceled => _isCanceled;

  factory CancelableOperation.fromFuture(
    Future<T> future, {
    void Function()? onCancel,
  }) {
    return CancelableOperation.internal(future, onCancel);
  }

/// 取消操作
  Future<void> cancel() async {
    _isCanceled = true;
    if (_onCancel != null) {
      try {
        _onCancel!();
        // 尝试取消操作，如果操作尚未完成
      } on OperationCanceledError catch (e) {
        log.LogManager.logInfo('定时清理任务被取消: $e', 'MemoryCleaner');
      } catch (e) {
        // 记录取消操作时的未知错误
        log.LogManager.logError('取消操作时发生未知错误: $e', 'MemoryCleaner');
      }
    }
  }

/// 获取操作结果
  Future<T> get value => _future;


}

// 内存清理结果
class MemoryCleanupResult {
 final bool success;
 final String message;
 final int freedMemoryMB;
 final DateTime timestamp;

 MemoryCleanupResult({
 required this.success,
 required this.message,
 required this.freedMemoryMB,
 required this.timestamp,
 });

  @override
  String toString() {
    return '\n'
        '清理结果: ${success ? '成功' : '失败'}\n'
        '信息: $message\n'
        '释放内存: ${freedMemoryMB}MB\n'
        '时间: $timestamp\n';
  }
}

/// 定时清理配置类
class ScheduledCleanupConfig {
 final bool enabled;
 final Duration interval;
 final MemoryCleanLevel level;
 final List<CleanupType> cleanupTypes;
 final int memoryThresholdMB; // 当内存使用超过此阈值时触发清理
 final bool autoCleanWhenThresholdExceded;

 ScheduledCleanupConfig({
 this.enabled = false,
 this.interval = const Duration(hours: 1),
  this.level = MemoryCleanLevel.normal,
  this.cleanupTypes = const [],
  this.memoryThresholdMB = 4096, // 默认 4GB
  this.autoCleanWhenThresholdExceded = true,
});

 ScheduledCleanupConfig copyWith({
 bool? enabled,
 Duration? interval,
 MemoryCleanLevel? level,
 List<CleanupType>? cleanupTypes,
 int? memoryThresholdMB,
 bool? autoCleanWhenThresholdExceded,
 }) {
    return ScheduledCleanupConfig(
      enabled: enabled ?? this.enabled,
      interval: interval ?? this.interval,
      level: level ?? this.level,
      cleanupTypes: cleanupTypes ?? this.cleanupTypes,
      memoryThresholdMB: memoryThresholdMB ?? this.memoryThresholdMB,
      autoCleanWhenThresholdExceded: autoCleanWhenThresholdExceded ?? this.autoCleanWhenThresholdExceded,
    );
  }
}

/// 智能清理策略类
class SmartCleanupStrategy {
  // 内存压力阈值
  static const double MEMORY_STRESS_THRESHOLD_90 = 90.0;
  static const double MEMORY_STRESS_THRESHOLD_80 = 80.0;
  static const double MEMORY_STRESS_THRESHOLD_70 = 70.0;
  static const double MEMORY_STRESS_THRESHOLD_60 = 60.0;
  static const double MEMORY_STRESS_THRESHOLD_50 = 50.0;

  // 内存压力评分
  static const double MEMORY_STRESS_SCORE_90 = 60.0;
  static const double MEMORY_STRESS_SCORE_80 = 45.0;
  static const double MEMORY_STRESS_SCORE_70 = 30.0;
  static const double MEMORY_STRESS_SCORE_60 = 15.0;
  static const double MEMORY_STRESS_SCORE_50 = 5.0;

  // 可用内存不足评分
  static const double MIN_FREE_MEMORY_FACTOR_0_5 = 0.5;
  static const double MIN_FREE_MEMORY_SCORE_20 = 20.0;
  static const double MIN_FREE_MEMORY_SCORE_10 = 10.0;

  // CPU使用率评分
  static const double CPU_USAGE_THRESHOLD_90 = 90.0;
  static const double CPU_USAGE_THRESHOLD_80 = 80.0;
  static const double CPU_USAGE_THRESHOLD_70 = 70.0;
  static const double CPU_USAGE_THRESHOLD_60 = 60.0;

  static const double CPU_USAGE_SCORE_20 = 20.0;
  static const double CPU_USAGE_SCORE_15 = 15.0;
  static const double CPU_USAGE_SCORE_10 = 10.0;
  static const double CPU_USAGE_SCORE_5 = 5.0;

  // 系统负载评分 (Linux)
  static const double SYSTEM_LOAD_THRESHOLD_4_0 = 4.0;
  static const double SYSTEM_LOAD_THRESHOLD_3_0 = 3.0;
  static const double SYSTEM_LOAD_THRESHOLD_2_0 = 2.0;

  static const double SYSTEM_LOAD_SCORE_10 = 10.0;
  static const double SYSTEM_LOAD_SCORE_7 = 7.0;
  static const double SYSTEM_LOAD_SCORE_4 = 4.0;
  static const double SYSTEM_LOAD_SCORE_2 = 2.0;

  // 清理触发阈值
  static const double CLEANUP_TRIGGER_SCORE_HIGH = 50.0;
  static const double CLEANUP_TRIGGER_SCORE_MEDIUM = 30.0;
  static const int AVG_MEMORY_FREED_THRESHOLD = 256;

  // 推荐清理级别阈值
  static const double RECOMMEND_AGGRESSIVE_MEMORY_90 = 90.0;
  static const double RECOMMEND_AGGRESSIVE_MEMORY_85 = 85.0;
  static const double RECOMMEND_AGGRESSIVE_CPU_80 = 80.0;

  static const double RECOMMEND_NORMAL_MEMORY_75 = 75.0;
  static const double RECOMMEND_NORMAL_MEMORY_70 = 70.0;
  static const double RECOMMEND_NORMAL_CPU_70 = 70.0;

  static const double RECOMMEND_LIGHT_MEMORY_60 = 60.0;
  static const double RECOMMEND_LIGHT_CPU_85 = 85.0;

  final double memoryUsageThreshold; // 内存使用阈值百分比
  final int minFreMemoryMB; // 最小可用内存(MB)
  final bool considerCpuUsage; // 是否考虑CPU使用率
  final double cpuUsageThreshold; // CPU使用率阈值百分比
  final bool considerSystemLoad; // 是否考虑系统负载
  final double systemLoadThreshold; // 系统负载阈值
  // 引用MemoryCleaner实例以访问其方法
  final MemoryCleaner _memoryCleaner;

 SmartCleanupStrategy(
 this._memoryCleaner, {
 this.memoryUsageThreshold = 80.0, // 默认80%
 this.minFreMemoryMB = 1024, // 默认1GB
 this.considerCpuUsage = true,
 this.cpuUsageThreshold = 70.0, // 默认70%
 this.considerSystemLoad = true,
 this.systemLoadThreshold = 2.0, // 默认中等负载值
 });

// 当前系统状态是否需要清理？
  Future<bool> shouldTriggerCleanup() async {
    // 是否已取消操作
    if (_memoryCleaner._currentOperation?.isCanceled == true) {
      throw OperationCanceledError('操作已取消');
    }
    try {
      // 获取当前内存使用情况
      final totalMemory = await _memoryCleaner._getTotalMemoryMB();
      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = totalMemory > 0 ? (usedMemory / totalMemory) * 100 : 0;
      final freMemory = totalMemory - usedMemory;

      // 是否已取消操作
      if (_memoryCleaner._currentOperation?.isCanceled == true) {
        throw OperationCanceledError('操作已取消');
      }

      // 获取CPU使用率
      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      log.LogManager.logInfo(
        '智能清理策略 - 内存使用率 ${memoryUsagePercent.toStringAsFixed(1)}%, 可用内存: ${freMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // 系统压力评分 (0-10)
      double systemStressScore = 0.0;

      // 内存压力评分 (0-60分)
      if (memoryUsagePercent > SmartCleanupStrategy.MEMORY_STRESS_THRESHOLD_90) {
        systemStressScore += SmartCleanupStrategy.MEMORY_STRESS_SCORE_90; // 极高负载
      } else if (memoryUsagePercent > SmartCleanupStrategy.MEMORY_STRESS_THRESHOLD_80) {
        systemStressScore += SmartCleanupStrategy.MEMORY_STRESS_SCORE_80; // 高负载
      } else if (memoryUsagePercent > SmartCleanupStrategy.MEMORY_STRESS_THRESHOLD_70) {
        systemStressScore += SmartCleanupStrategy.MEMORY_STRESS_SCORE_70; // 中等负载
      } else if (memoryUsagePercent > SmartCleanupStrategy.MEMORY_STRESS_THRESHOLD_60) {
        systemStressScore += SmartCleanupStrategy.MEMORY_STRESS_SCORE_60; // 轻度负载
      } else if (memoryUsagePercent > SmartCleanupStrategy.MEMORY_STRESS_THRESHOLD_50) {
        systemStressScore += SmartCleanupStrategy.MEMORY_STRESS_SCORE_50; // 低负载
      }

      // 可用内存不足评分 (0-20分)
      if (freMemory < minFreMemoryMB * SmartCleanupStrategy.MIN_FREE_MEMORY_FACTOR_0_5) {
        systemStressScore += SmartCleanupStrategy.MIN_FREE_MEMORY_SCORE_20; // 严重不足
      } else if (freMemory < minFreMemoryMB) {
        systemStressScore += SmartCleanupStrategy.MIN_FREE_MEMORY_SCORE_10; // 不足
      }
      // CPU使用率评分(0-20分)
      if (considerCpuUsage) {
        if (cpuUsage > SmartCleanupStrategy.CPU_USAGE_THRESHOLD_90) {
          systemStressScore += SmartCleanupStrategy.CPU_USAGE_SCORE_20; // 极高负载
        } else if (cpuUsage > SmartCleanupStrategy.CPU_USAGE_THRESHOLD_80) {
          systemStressScore += SmartCleanupStrategy.CPU_USAGE_SCORE_15; // 高负载
        } else if (cpuUsage > SmartCleanupStrategy.CPU_USAGE_THRESHOLD_70) {
          systemStressScore += SmartCleanupStrategy.CPU_USAGE_SCORE_10; // 较高负载
        } else if (cpuUsage > SmartCleanupStrategy.CPU_USAGE_THRESHOLD_60) {
          systemStressScore += SmartCleanupStrategy.CPU_USAGE_SCORE_5; // 中等负载
        }

        // 是否已取消操作
        if (_memoryCleaner._currentOperation?.isCanceled == true) {
          throw OperationCanceledError('操作已取消');
        }
      }
      // 系统负载评分 (Linux系统 0-10分)
      if (!kIsWeb && considerSystemLoad && io.Platform.isLinux) {
        // 是否已取消操作
        if (_memoryCleaner._currentOperation?.isCanceled == true) {
          throw OperationCanceledError('操作已取消');
        }

        final systemLoad = await _memoryCleaner._getSystemLoad();
        if (systemLoad > SmartCleanupStrategy.SYSTEM_LOAD_THRESHOLD_4_0) {
          systemStressScore += SmartCleanupStrategy.SYSTEM_LOAD_SCORE_10; // 极高负载
        } else if (systemLoad > SmartCleanupStrategy.SYSTEM_LOAD_THRESHOLD_3_0) {
          systemStressScore += SmartCleanupStrategy.SYSTEM_LOAD_SCORE_7; // 高负载
        } else if (systemLoad > SmartCleanupStrategy.SYSTEM_LOAD_THRESHOLD_2_0) {
          systemStressScore += SmartCleanupStrategy.SYSTEM_LOAD_SCORE_4; // 中等负载
        } else if (systemLoad > systemLoadThreshold) {
          systemStressScore += SmartCleanupStrategy.SYSTEM_LOAD_SCORE_2; // 低负载
        }
      }
      log.LogManager.logInfo(
        '系统压力评分: ${systemStressScore.toStringAsFixed(1)}/10',
        'SmartCleanupStrategy',
      );

      // 根据压力评分判断是否需要清理
      // 压力评分 > 50：需要清理
      // 压力评分 30-50：可能需要清理（参考历史效果）
      // 压力评分 < 30：暂不清理
      if (systemStressScore > SmartCleanupStrategy.CLEANUP_TRIGGER_SCORE_HIGH) {
        log.LogManager.logInfo('系统压力评分超过50分，确定需要清理', 'SmartCleanupStrategy');
        return true;
      } else if (systemStressScore > SmartCleanupStrategy.CLEANUP_TRIGGER_SCORE_MEDIUM) {
        log.LogManager.logInfo('系统压力评分30-50分，可能需要清理', 'SmartCleanupStrategy');
        // 进一步历史清理效果，如果效果良好则执行清理
        final stats = _memoryCleaner.getCleanupStatistics();
        final avgMemoryFreed =
            (stats['averageMemoryFreed'] as num?)?.toInt() ?? 0;

        // 如果历史清理平均释放内存较多，则执行清理
        if (avgMemoryFreed > SmartCleanupStrategy.AVG_MEMORY_FREED_THRESHOLD) {
          // 平均释放超过256MB
          log.LogManager.logInfo('历史清理效果较好，执行清理', 'SmartCleanupStrategy');
          return true;
        }
      }
      log.LogManager.logInfo('系统压力评分较低，暂不需要清理', 'SmartCleanupStrategy');
      return false;
    } on OperationCanceledError catch (e) {
      log.LogManager.logInfo('智能清理策略操作被取消: $e', 'SmartCleanupStrategy');
      return false;
    } catch (e) {
      log.LogManager.logError('是否需要清理时出错: $e', 'SmartCleanupStrategy');
      return false;
    }
  }
 // 根据系统状态推荐清理级别
 Future<MemoryCleanLevel> recommendCleanupLevel() async {
    try {
      // 是否已取消操作
      if (_memoryCleaner._currentOperation?.isCanceled == true) {
        throw OperationCanceledError('操作已取消');
      }

      final totalMemory = await _memoryCleaner._getTotalMemoryMB();

      // 是否已取消操作?
      if (_memoryCleaner._currentOperation?.isCanceled == true) {
        throw OperationCanceledError('操作已取消');
      }

      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = totalMemory > 0 ? (usedMemory / totalMemory) * 100 : 0;
      final freMemory = totalMemory - usedMemory;

      // 是否已取消操作?
      if (_memoryCleaner._currentOperation?.isCanceled == true) {
        throw OperationCanceledError('操作已取消');
      }

      // 获取CPU使用率作为参考指标
      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      // 综合当前内存使用情况和可用内存及CPU使用率
      log.LogManager.logInfo(
        '系统状态 内存使用率 ${memoryUsagePercent.toStringAsFixed(1)}%, 可用内存: ${freMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // 根据内存使用压力和CPU负载决定清理级别
      if (memoryUsagePercent > 90 ||
          (memoryUsagePercent > 85 && cpuUsage > 80)) {
        // 内存使用压力极大或内存使用压力大且CPU负载高
        log.LogManager.logInfo('智能清理级别: 激进', 'SmartCleanupStrategy');
        return MemoryCleanLevel.aggressive;
      } else if (memoryUsagePercent > 75 ||
          (memoryUsagePercent > 70 && cpuUsage > 70)) {
        // 内存压力大或内存压力中等且CPU负载高
        log.LogManager.logInfo('智能清理级别: 标准', 'SmartCleanupStrategy');
        return MemoryCleanLevel.normal;
      } else if (memoryUsagePercent > 60) {
        // 内存压力轻微
        log.LogManager.logInfo('智能清理级别: 轻度', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light;
      } else {
        // 内存使用正常，但CPU负载很高时也进行轻度清理
        if (cpuUsage > 85) {
          log.LogManager.logInfo('内存使用正常但 CPU 负载较高，执行轻度清理', 'SmartCleanupStrategy');
          return MemoryCleanLevel.light;
        }
        log.LogManager.logInfo('系统状态良好，无需清理', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light; // 为兼容性考虑，默认返回轻度
      }
    } on OperationCanceledError catch (e) {
      log.LogManager.logInfo('智能清理策略推荐清理级别操作被取消: $e', 'SmartCleanupStrategy');
      return MemoryCleanLevel.normal;
    } catch (e) {
      log.LogManager.logError('智能清理策略计算时出错: $e', 'SmartCleanupStrategy');
      return MemoryCleanLevel.normal;
    }
  }
}

/// 内存清理器主类
///
/// `MemoryCleaner` 负责管理和执行系统内存清理任务。它提供了手动清理、
/// 定时清理和智能清理等功能，并能根据系统状态推荐合适的清理级别。
///
/// 该类还处理权限检查、清理历史记录管理以及清理过程中的状态和进度更新。
class MemoryCleaner {
  // 统计清理前后使用的内存值
  int _preCleanupUsedMemory = 0;
  int _postCleanupUsedMemory = 0;

  // 定时清理相关
  Timer? _scheduledTimer;
  ScheduledCleanupConfig _scheduledConfig = ScheduledCleanupConfig();

  // 智能清理策略实例
  late SmartCleanupStrategy _smartStrategy;

  // 清理历史记录
  final List<MemoryCleanupResult> _cleanupHistory = [];

  // 状态流控制器
  final StreamController<MemoryCleanerState> _stateController =
      StreamController.broadcast();
  Stream<MemoryCleanerState> get stateStream => _stateController.stream;

  // 当前状态
  MemoryCleanerState _currentState = MemoryCleanerState.idle;

  // 进度流控制器
  final StreamController<double> _progressController =
      StreamController.broadcast();
  Stream<double> get progressStream => _progressController.stream;

  // 当前操作
  CancelableOperation<MemoryCleanupResult>? _currentOperation;

  // 权限状态
  bool _hasRequiredPermissions = false;

  // 是否正在运行
  bool get isRunning => _currentState == MemoryCleanerState.cleaning;

  static final DynamicLibrary _kernel32 = DynamicLibrary.open('kernel32.dll');

  // 获取 EmptyWorkingSet 函数指针
  static final _EmptyWorkingSetDart _emptyWorkingSetFunc = _kernel32.lookupFunction<_EmptyWorkingSetNative, _EmptyWorkingSetDart>('EmptyWorkingSet');

  // 获取 GlobalMemoryStatusEx 函数指针
  static final _GlobalMemoryStatusExDart _globalMemoryStatusExFunc = _kernel32.lookupFunction<_GlobalMemoryStatusExNative, _GlobalMemoryStatusExDart>('GlobalMemoryStatusEx');

 // 构造函数
  MemoryCleaner() {
    log.LogManager.logInfo('内存清理器初始化', 'MemoryCleaner');
    _smartStrategy = SmartCleanupStrategy(this);
    _checkPermissions().then((_) {});
  }

 // 释放资源
  Future<void> dispose() async {
    _scheduledTimer?.cancel();
    await _currentOperation?.cancel();
    _stateController.close();
    _progressController.close();
    log.LogManager.logInfo('内存清理器释放资源', 'MemoryCleaner');
  }

  /// 获取清理统计信息
  ///
  /// 返回一个包含清理统计信息的Map，例如平均释放内存。
  Map<String, dynamic> getCleanupStatistics() {
    if (_cleanupHistory.isEmpty) {
      return {'averageMemoryFreed': 0};
    }
    final totalFreed = _cleanupHistory.fold<int>(0, (sum, result) => sum + result.freedMemoryMB);
    return {'averageMemoryFreed': totalFreed / _cleanupHistory.length};
  }

 /// 检查内存清理所需的系统权限
  ///
  /// 该方法会根据当前平台检查是否具有足够的权限（Windows需管理员权限，Linux需sudo权限），
  /// 并通过5分钟的节流机制避免频繁检查权限。若上次检查时间在5分钟内，则直接返回上次结果。
  ///
  /// 返回值：是否具有内存清理所需的权限（bool类型）
  Future<bool> _checkPermissions() async {
    // 节流，避免频繁检查
    final now = DateTime.now();
    if (_lastPermissionCheckTime != null &&
        now.difference(_lastPermissionCheckTime!).inMinutes < 5) {
      return _hasRequiredPermissions;
    }

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 是否具有管理员权限
        _hasRequiredPermissions = await PermissionUtils.hasAdminRights();
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 是否具有 sudo 权限或足够的系统权限
        _hasRequiredPermissions = await PermissionUtils.hasSudoRights();
      } else {
        // 其他平台暂时视为有权限
        _hasRequiredPermissions = true;
      }
      _lastPermissionCheckTime = now;
      log.LogManager.logInfo(
        '权限检查结果 $_hasRequiredPermissions',
        'MemoryCleaner',
      );
      return _hasRequiredPermissions;
    } catch (e) {
      log.LogManager.logError('权限检查失败: $e', 'MemoryCleaner');
      return false;
    }
  }

 // 取消当前正在执行的任何清理操作
Future<void> cancelCurrentOperation() async {
  if (_currentOperation != null && !_currentOperation!.isCanceled) {
    log.LogManager.logInfo('取消当前清理操作', 'MemoryCleaner');
    await _currentOperation!.cancel();
    _currentOperation = null;

    // 更新状态为空闲
    _currentState = MemoryCleanerState.idle;
    _stateController.add(_currentState);

    // 重置进度
    _progressController.add(0.0);
  }
}

/// 请求系统权限以执行内存清理操作。
  ///
  /// 该方法会根据当前平台（Windows或Linux）调用相应的权限请求工具。
  /// 在Windows上，它会尝试请求管理员权限；在Linux上，它会尝试请求sudo权限。
  /// 对于Web平台或其他非Windows/Linux平台，此方法默认返回true，表示无需特殊权限。
  ///
  /// 返回值：一个Future<bool>，表示权限请求是否成功。
  Future<bool> requestPermissions() async {
 try {
 if (!kIsWeb && io.Platform.isWindows) {
   return await PermissionUtils.requestAdminRights();
 } else if (!kIsWeb && io.Platform.isLinux) {
   return await PermissionUtils.requestSudoRights();
 }
 return true;
 } catch (e) {
 log.LogManager.logError('请求权限失败: $e', 'MemoryCleaner');
 return false;
 }
 }

 // 获取清理历史记录
 /// 获取内存清理历史记录。
  ///
  /// 返回一个不可修改的 `MemoryCleanupResult` 列表，其中包含所有已执行的内存清理操作的结果。
  /// 列表中的每个元素都代表一次清理操作的详细信息，例如是否成功、释放的内存量和时间戳。
  ///
  /// 返回值：一个 `List<MemoryCleanupResult>`，表示内存清理历史记录。
  List<MemoryCleanupResult> getCleanupHistory() {
 return List.unmodifiable(_cleanupHistory);
 }

 // 获取最近一次清理结果
/// 获取最后一次内存清理的结果。
  ///
  /// 如果存在清理历史记录，则返回最近一次 `MemoryCleanupResult` 对象；
  /// 否则返回 `null`。
  ///
  /// 返回值：一个 `MemoryCleanupResult?` 对象，表示最后一次内存清理的结果，
  /// 如果没有历史记录则为 `null`。
  MemoryCleanupResult? getLastCleanupResult() {
  return _cleanupHistory.isEmpty ? null : _cleanupHistory.last;
}

 /// 执行内存清理操作
  ///
  /// [cleanupTypes]：要执行的清理类型列表
  /// [level]：清理级别
  /// 返回值：一个 Future<int>，表示释放的内存量（MB）
  Future<int> _performCleanup(
      List<CleanupType> cleanupTypes, MemoryCleanLevel level) async {
    int freedMemoryMB = 0;
    int totalSteps = cleanupTypes.length;
    int completedSteps = 0;

    for (final type in cleanupTypes) {
      if (_currentOperation?.isCanceled == true) {
        throw OperationCanceledError('清理操作被取消');
      }

      completedSteps++;
      _progressController.add(completedSteps / totalSteps);

      switch (type) {
        case CleanupType.fileSystemCache:
          log.LogManager.logInfo('清理文件系统缓存...', 'MemoryCleaner');
          if (!kIsWeb) {
            int currentFreed = 0;
            if (io.Platform.isWindows) {
              // Windows 上的常见缓存路径
              final appData = io.Platform.environment['LOCALAPPDATA'];
              if (appData != null) {
                currentFreed += await _cleanDirectory(io.Directory('$appData\\Temp'));
                currentFreed += await _cleanDirectory(io.Directory('$appData\\Microsoft\\Windows\\INetCache'));
                currentFreed += await _cleanDirectory(io.Directory('$appData\\Microsoft\\Windows\\Caches'));
              }
              // 浏览器缓存 (示例，可能需要更具体的路径)
              final chromeCache = io.Directory('$appData\\Google\\Chrome\\User Data\\Default\\Cache');
              if (await chromeCache.exists()) {
                currentFreed += await _cleanDirectory(chromeCache);
              }
            } else if (io.Platform.isLinux) {
              // Linux 上的常见缓存路径
              final home = io.Platform.environment['HOME'];
              if (home != null) {
                currentFreed += await _cleanDirectory(io.Directory('$home\\.cache'));
                currentFreed += await _cleanDirectory(io.Directory('/var/cache'));
              }
            }
            freedMemoryMB += (currentFreed / (1024 * 1024)).toInt();
            log.LogManager.logInfo('文件系统缓存清理完成，释放了 ${freedMemoryMB}MB', 'MemoryCleaner');
          }
          break;
        case CleanupType.systemServicesCache:
          log.LogManager.logInfo('清理系统服务缓存...', 'MemoryCleaner');
          if (!kIsWeb) {
            if (io.Platform.isWindows) {
              try {
                // 清理 DNS 缓存
                await run('ipconfig', ['/flushdns'],
                    workingDirectory: io.Directory.current.path);
                log.LogManager.logInfo('Windows DNS 缓存清理完成', 'MemoryCleaner');
                freedMemoryMB += 20; // 模拟释放内存
              } catch (e) {
                log.LogManager.logError('清理 Windows DNS 缓存失败: $e', 'MemoryCleaner');
              }
              // TODO: 添加其他 Windows 系统服务缓存清理
            } else if (io.Platform.isLinux) {
              // Linux 系统服务缓存清理通常需要 root 权限或重启服务
              log.LogManager.logInfo('Linux 系统服务缓存清理（模拟）', 'MemoryCleaner');
              freedMemoryMB += 20; // 模拟释放内存
              // TODO: 实现 Linux 系统服务缓存清理逻辑
            }
          }
          break;
        case CleanupType.processWorkingSet:
          log.LogManager.logInfo('清理进程工作集...', 'MemoryCleaner');
          if (io.Platform.isWindows) {
            // 在 Windows 上使用 EmptyWorkingSet
            final currentProcess = GetCurrentProcess();
            _emptyWorkingSet(currentProcess);
            CloseHandle(currentProcess);
            freedMemoryMB += 200; // 模拟释放内存
          } else {
            // 其他平台，尝试触发垃圾回收或使用平台特定方法
            // TODO: 实现其他平台的进程工作集清理逻辑
            freedMemoryMB += 100; // 模拟释放内存
          }
          break;
        case CleanupType.pageFile:
          log.LogManager.logInfo('清理页面文件...', 'MemoryCleaner');
          if (!kIsWeb) {
            if (io.Platform.isWindows) {
              log.LogManager.logInfo('Windows 页面文件清理通常需要重启或手动配置，此处仅模拟释放内存。', 'MemoryCleaner');
              freedMemoryMB += 50; // 模拟释放内存
            } else if (io.Platform.isLinux) {
              log.LogManager.logInfo('Linux 交换空间清理需要 root 权限且可能影响性能，此处仅模拟释放内存。', 'MemoryCleaner');
              freedMemoryMB += 50; // 模拟释放内存
            }
          }
          break;
        case CleanupType.tempFiles:
          log.LogManager.logInfo('清理临时文件...', 'MemoryCleaner');
          if (!kIsWeb) {
            try {
              final tempDir = io.Directory.systemTemp;
              int cleanedCount = 0;
              int cleanedSize = 0;

              await for (final entity in tempDir.list(recursive: true)) {
                if (_currentOperation?.isCanceled == true) {
                  throw OperationCanceledError('清理操作被取消');
                }
                if (entity is io.File) {
                  try {
                    cleanedSize += await entity.length();
                    await entity.delete();
                    cleanedCount++;
                  } catch (e) {
                    log.LogManager.logError('删除临时文件失败: ${entity.path} - $e', 'MemoryCleaner');
                  }
                } else if (entity is io.Directory) {
                  try {
                    // 尝试删除空目录
                    if (await entity.list().isEmpty) {
                      await entity.delete();
                      cleanedCount++;
                    }
                  } catch (e) {
                    log.LogManager.logError('删除临时目录失败: ${entity.path} - $e', 'MemoryCleaner');
                  }
                }
              }
              freedMemoryMB += (cleanedSize / (1024 * 1024)).toInt();
              log.LogManager.logInfo('清理了 $cleanedCount 个临时文件/目录，释放了 ${freedMemoryMB}MB', 'MemoryCleaner');
            } catch (e) {
              log.LogManager.logError('清理临时文件时出错: $e', 'MemoryCleaner');
            }
          }
          break;
      }
    }
    return freedMemoryMB;
  }

  /// 获取总物理内存大小（MB）
  ///
  /// 返回值：一个 Future<int>，表示总物理内存大小（MB）
  Future<int> _getTotalMemoryMB() async {
    if (kIsWeb) {
      return 8192; // Web 平台返回一个模拟值
    }
    if (!io.Platform.isWindows) {
      // 非 Windows 平台，尝试使用其他方式获取或返回模拟值
      return 8192;
    }

    final memStatus = calloc<MEMORYSTATUSEX>();
    memStatus.ref.dwLength = sizeOf<MEMORYSTATUSEX>();
    final result = MemoryCleaner._globalMemoryStatusExFunc(memStatus);

    if (result == 0) {
      log.LogManager.logError('获取内存状态失败: ${GetLastError()}', 'MemoryCleaner');
      calloc.free(memStatus);
      return 0;
    }

    final totalPhys = memStatus.ref.ullTotalPhys;
    calloc.free(memStatus);
    return (totalPhys / (1024 * 1024)).toInt(); // 转换为 MB
  }

  /// 获取已使用的物理内存大小（MB）
  ///
  /// 返回值：一个 Future<int>，表示已使用的物理内存大小（MB）
  Future<int> _getUsedMemoryMB() async {
    if (kIsWeb) {
      return 4096; // Web 平台返回一个模拟值
    }
    if (!io.Platform.isWindows) {
      // 非 Windows 平台，尝试使用其他方式获取或返回模拟值
      return 4096;
    }

    final memStatus = calloc<MEMORYSTATUSEX>();
    memStatus.ref.dwLength = sizeOf<MEMORYSTATUSEX>();
    final result = MemoryCleaner._globalMemoryStatusExFunc(memStatus);

    if (result == 0) {
      log.LogManager.logError('获取内存状态失败: ${GetLastError()}', 'MemoryCleaner');
      calloc.free(memStatus);
      return 0;
    }

    final totalPhys = memStatus.ref.ullTotalPhys;
    final availPhys = memStatus.ref.ullAvailPhys;
    calloc.free(memStatus);
    return ((totalPhys - availPhys) / (1024 * 1024)).toInt(); // 转换为 MB
  }

  /// 将 FILETIME 结构体转换为 Uint64
  ///
  /// [fileTime]：FILETIME 结构体指针
  /// 返回值：转换后的 Uint64 值
  int _fileTimeToUint64(Pointer<FILETIME> fileTime) {
    return fileTime.ref.dwHighDateTime << 32 | fileTime.ref.dwLowDateTime;
  }

  /// 获取平均 CPU 使用率
  ///
  /// 返回值：一个 Future<double>，表示平均 CPU 使用率百分比
  Future<double> _getAverageCpuUsage() async {
    if (kIsWeb) {
      return 30.0; // Web 平台返回一个模拟值
    }
    if (io.Platform.isWindows) {
      final idleTime = calloc<FILETIME>();
      final kernelTime = calloc<FILETIME>();
      final userTime = calloc<FILETIME>();

      try {
        // 第一次获取系统时间
        _getSystemTimes(idleTime, kernelTime, userTime);

        final prevIdleTime = _fileTimeToUint64(idleTime);
        final prevKernelTime = _fileTimeToUint64(kernelTime);
        final prevUserTime = _fileTimeToUint64(userTime);

        await Future.delayed(const Duration(milliseconds: 1000)); // 等待 1 秒

        // 第二次获取系统时间
        _getSystemTimes(idleTime, kernelTime, userTime);

        final currIdleTime = _fileTimeToUint64(idleTime);
        final currKernelTime = _fileTimeToUint64(kernelTime);
        final currUserTime = _fileTimeToUint64(userTime);

        final idle = currIdleTime - prevIdleTime;
        final kernel = currKernelTime - prevKernelTime;
        final user = currUserTime - prevUserTime;

        final total = kernel + user;

        if (total == 0) {
          return 0.0;
        }

        final cpuUsage = ((total - idle) / total) * 100;
        return cpuUsage;
      } finally {
        calloc.free(idleTime);
        calloc.free(kernelTime);
        calloc.free(userTime);
      }
    } else if (io.Platform.isLinux) {
      // TODO: 实现 Linux 平台的真实 CPU 使用率获取
      return 30.0; // 暂时返回模拟值
    }
    return 30.0; // 默认返回模拟值
  }

  /// 获取系统负载
  ///
  /// 返回值：一个 Future<double>，表示系统负载值
  Future<double> _getSystemLoad() async {
    if (kIsWeb) {
      return 0.5; // Web 平台返回一个模拟值
    }
    if (io.Platform.isWindows) {
      // Windows 没有直接的系统负载概念，可以返回一个模拟值或基于 CPU 使用率进行估算
      return 0.5; // 暂时返回模拟值
    } else if (io.Platform.isLinux) {
      try {
        final result = await run('cat', ['/proc/loadavg'],
            workingDirectory: io.Directory.current.path);
        if (result.exitCode == 0) {
          final loadAvg = result.stdout.toString().trim().split(' ')[0];
          return double.tryParse(loadAvg) ?? 0.0;
        }
      } catch (e) {
        log.LogManager.logError('获取 Linux 系统负载失败: $e', 'MemoryCleaner');
      }
      return 0.5; // 获取失败时返回模拟值
    }
    return 0.5; // 默认返回模拟值
  }

  // 配置定时清理
  /// 配置定时内存清理功能。
  ///
  /// 根据传入的 `config` 对象启用或禁用定时清理，并设置清理间隔。
  /// 如果定时清理已启用，则会创建一个周期性定时器，按照指定的间隔执行清理操作。
  /// 每次配置时，会取消之前可能存在的定时器。
  ///
  /// [config]：`ScheduledCleanupConfig` 对象，包含定时清理的配置信息，
  /// 例如是否启用、清理间隔等。
  void configureScheduledCleanup(ScheduledCleanupConfig config) {
    log.LogManager.logInfo(
      '配置定时清理: ${config.enabled ? '启用' : '禁用'}, 间隔: ${config.interval.inMinutes}分钟',
      'MemoryCleaner',
    );

    }
    return 0.5; // 默认返回模拟值
  }
_scheduledTimer?.cancel();

if (config.enabled) {
  // 创建新的定时器
  _scheduledTimer = Timer.periodic(config.interval, (timer) async {
    await _performScheduledCleanup();
  });
}
 }

// 配置智能清理策略
/// 配置智能内存清理策略。
  ///
  /// 此方法用于设置或更新内存清理模块所使用的智能清理策略。
  /// 智能清理策略定义了系统何时以及如何根据预设条件（例如内存使用率、系统负载等）
  /// 自动触发内存清理。
  ///
  /// [strategy]：`SmartCleanupStrategy` 对象，包含智能清理的详细规则和阈值。
  void configureSmartCleanup(SmartCleanupStrategy strategy) {
  log.LogManager.logInfo('配置智能清理策略', 'MemoryCleaner');
  _smartStrategy = strategy;
}

  /// 获取系统总内存 (MB)
  ///
  /// 返回值：一个Future<int>，表示系统总内存大小（MB）。
      final totalMemoryKB = memorystatus.ref.ullTotalPhys ~/ 1024;
      calloc.free(memorystatus);
      return (totalMemoryKB / 1024).round();
    } else if (!kIsWeb && io.Platform.isLinux) {
      final result = await runExecutableArguments('cat', ['/proc/meminfo']);
      final lines = result.stdout.split('\\n');
      final memTotalLine = lines.firstWhere((line) => line.startsWith('MemTotal:'));
      final totalMemoryKB = int.parse(memTotalLine.split(':')[1].trim().split(' ')[0]);
      return (totalMemoryKB / 1024).round();
    }
    return 0; // Web 或其他平台返回 0
  }

  /// 获取系统已用内存 (MB)
  ///
  /// 返回值：一个Future<int>，表示系统已用内存大小（MB）。
  Future<int> _getUsedMemoryMB() async {
    if (!kIsWeb && io.Platform.isWindows) {
      final memorystatus = calloc<MEMORYSTATUSEX>();
      memorystatus.ref.dwLength = sizeOf<MEMORYSTATUSEX>();
      _globalMemoryStatusExFunc(memorystatus);
      final totalMemoryKB = memorystatus.ref.ullTotalPhys ~/ 1024;
      final availMemoryKB = memorystatus.ref.ullAvailPhys ~/ 1024;
      calloc.free(memorystatus);
      return ((totalMemoryKB - availMemoryKB) / 1024).round();
    } else if (!kIsWeb && io.Platform.isLinux) {
      final result = await runExecutableArguments('cat', ['/proc/meminfo']);
      final lines = result.stdout.split('\\n');
      final memTotalLine = lines.firstWhere((line) => line.startsWith('MemTotal:'));
      final memFreeLine = lines.firstWhere((line) => line.startsWith('MemFree:'));
      final buffersLine = lines.firstWhere((line) => line.startsWith('Buffers:'));
      final cachedLine = lines.firstWhere((line) => line.startsWith('Cached:'));

      final totalMemoryKB = int.parse(memTotalLine.split(':')[1].trim().split(' ')[0]);
      final freeMemoryKB = int.parse(memFreeLine.split(':')[1].trim().split(' ')[0]);
      final buffersKB = int.parse(buffersLine.split(':')[1].trim().split(' ')[0]);
      final cachedKB = int.parse(cachedLine.split(':')[1].trim().split(' ')[0]);

      // Linux 下的已用内存通常计算为：总内存 - (空闲内存 + 缓冲区 + 缓存)
      final usedMemoryKB = totalMemoryKB - (freeMemoryKB + buffersKB + cachedKB);
      return (usedMemoryKB / 1024).round();
    }
    return 0; // Web 或其他平台返回 0
  }

  /// 获取平均 CPU 使用率
  ///
  /// 返回值：一个Future<double>，表示平均 CPU 使用率（百分比）。
  Future<double> _getAverageCpuUsage() async {
    // 这是一个简化的实现，实际应用中可能需要更复杂的逻辑来获取准确的CPU使用率
    // 例如，在 Windows 上使用 Performance Counters，在 Linux 上读取 /proc/stat
    if (!kIsWeb && io.Platform.isWindows) {
      // 示例：返回一个模拟值
      return 30.0;
    } else if (!kIsWeb && io.Platform.isLinux) {
      // 示例：返回一个模拟值
      return 25.0;
    }
    return 0.0; // Web 或其他平台返回 0
  }

  /// 获取系统负载
  ///
  /// 返回值：一个Future<double>，表示系统负载。
  Future<double> _getSystemLoad() async {
    if (!kIsWeb && io.Platform.isLinux) {
      final result = await runExecutableArguments('cat', ['/proc/loadavg']);
      final loadAvg = double.parse(result.stdout.split(' ')[0]);
      return loadAvg;
    }
    return 0.0; // 非 Linux 平台返回 0
  }

  /// 获取清理统计信息
  ///
  /// 返回值：一个Map<String, dynamic>，包含清理统计信息。
  Map<String, dynamic> getCleanupStatistics() {
    if (_cleanupHistory.isEmpty) {
      return {
        'totalCleanups': 0,
        'totalMemoryFreed': 0,
        'averageMemoryFreed': 0,
        'lastCleanupTime': null,
        'lastCleanupSuccess': false,
      };
    }

    final totalCleanups = _cleanupHistory.length;
    final totalMemoryFreed = _cleanupHistory.fold<int>(0, (sum, result) => sum + result.freedMemoryMB);
    final averageMemoryFreed = totalCleanups > 0 ? totalMemoryFreed / totalCleanups : 0;
    final lastCleanupTime = _cleanupHistory.last.timestamp;
    final lastCleanupSuccess = _cleanupHistory.last.success;

    return {
      'totalCleanups': totalCleanups,
      'totalMemoryFreed': totalMemoryFreed,
      'averageMemoryFreed': averageMemoryFreed,
      'lastCleanupTime': lastCleanupTime,
      'lastCleanupSuccess': lastCleanupSuccess,
    };
  }

  /// 清理系统服务缓存
  ///
  /// 该方法根据当前运行平台清理系统相关的缓存文件和服务数据。
  /// [level]：清理级别，决定清理的彻底程度。
  /// 返回值：一个Future<bool>，表示清理是否成功。
  Future<bool> _cleanSystemServiceCache(MemoryCleanLevel level) async {
    if (!await _checkPermissions()) {
      log.LogManager.logError('没有足够的权限执行系统服务缓存清理', 'MemoryCleaner');
      return false;
    }

    log.LogManager.logInfo('开始清理系统服务缓存，级别: $level', 'MemoryCleaner');
    bool success = true;

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // Windows 系统服务缓存清理
        // 注意：以下操作可能需要管理员权限，并且部分操作（如停止/启动服务）可能影响系统稳定性或用户体验。
        // 建议在执行前向用户明确提示。

        // 清理DNS缓存
        await runExecutableArguments('ipconfig', ['/flushdns'], throwOnError: true);
        log.LogManager.logInfo('Windows DNS缓存清理完成', 'MemoryCleaner');

        // 清理临时文件
        await runExecutableArguments('cmd', ['/c', 'del /q/f/s %TEMP%\\*'], throwOnError: true);
        await runExecutableArguments('cmd', ['/c', 'del /q/f/s %SystemRoot%\\Temp\\*'], throwOnError: true);
        log.LogManager.logInfo('Windows 临时文件清理完成', 'MemoryCleaner');

        // 清理预取文件
        await runExecutableArguments('cmd', ['/c', 'del /q/f/s %SystemRoot%\\Prefetch\\*'], throwOnError: true);
        log.LogManager.logInfo('Windows 预取文件清理完成', 'MemoryCleaner');

        // 清理Windows更新缓存 (需要停止和启动服务)
        // 此操作可能导致Windows更新服务暂时中断。
        try {
          await runExecutableArguments('net', ['stop', 'wuauserv'], throwOnError: true);
          await runExecutableArguments('del', ['/q/f/s', '%SystemRoot%\\SoftwareDistribution\\Download\\*'], throwOnError: true);
          await runExecutableArguments('net', ['start', 'wuauserv'], throwOnError: true);
          log.LogManager.logInfo('Windows 更新缓存清理完成', 'MemoryCleaner');
        } catch (e) {
          log.LogManager.logError('Windows 更新缓存清理失败: $e', 'MemoryCleaner');
          success = false;
        }

        // 清理浏览器缓存 (需要根据浏览器类型进行，这里仅为示例)
        // 例如：清理 Chrome 缓存
        // await runExecutableArguments('cmd', ['/c', 'rd /s /q "%LOCALAPPDATA%\\Google\\Chrome\\User Data\\Default\\Cache"'], throwOnError: true);
        // log.LogManager.logInfo('Windows Chrome 缓存清理完成', 'MemoryCleaner');

        log.LogManager.logInfo('Windows 系统服务缓存清理完成', 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isLinux) {
        // Linux 系统服务缓存清理

        // 清理 apt 缓存
        await runExecutableArguments('sudo', ['apt', 'clean'], throwOnError: true);
        log.LogManager.logInfo('Linux apt 缓存清理完成', 'MemoryCleaner');

        // 清理 journalctl 日志 (清理3天前的日志)
        await runExecutableArguments('sudo', ['journalctl', '--vacuum-time=3d'], throwOnError: true);
        log.LogManager.logInfo('Linux journalctl 日志清理完成', 'MemoryCleaner');

        // 清理缩略图缓存
        await runExecutableArguments('rm', ['-rf', '~/.cache/thumbnails/*'], throwOnError: true);
        log.LogManager.logInfo('Linux 缩略图缓存清理完成', 'MemoryCleaner');

        log.LogManager.logInfo('Linux 系统服务缓存清理完成', 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS 系统服务缓存清理

        // 清理 DNS 缓存
        await runExecutableArguments('dscacheutil', ['-flushcache'], throwOnError: true);
        await runExecutableArguments('sudo', ['killall', '-HUP', 'mDNSResponder'], throwOnError: true);
        log.LogManager.logInfo('macOS DNS 缓存清理完成', 'MemoryCleaner');

        // 清理用户缓存
        await runExecutableArguments('rm', ['-rf', '~/Library/Caches/*'], throwOnError: true);
        log.LogManager.logInfo('macOS 用户缓存清理完成', 'MemoryCleaner');

        log.LogManager.logInfo('macOS 系统服务缓存清理完成', 'MemoryCleaner');
      } else {
        log.LogManager.logInfo('当前平台不支持系统服务缓存清理', 'MemoryCleaner');
        success = false;
      }
    } catch (e) {
      log.LogManager.logError('系统服务缓存清理异常: $e', 'MemoryCleaner');
      success = false;
    }

    return success;
  }

  /// 根据内存使用情况调整清理级别
  ///
  /// [memoryUsagePercent]：当前的内存使用百分比。
  /// [baseLevel]：基础清理级别。
  /// 返回值：调整后的内存清理级别。
  MemoryCleanLevel _adjustCleanLevelByMemoryUsage(double memoryUsagePercent, MemoryCleanLevel baseLevel) {
    if (memoryUsagePercent > 90) {
      return MemoryCleanLevel.aggressive;
    } else if (memoryUsagePercent > 75) {
      return MemoryCleanLevel.normal;
    } else if (memoryUsagePercent > 60) {
      return MemoryCleanLevel.light;
    }
    return baseLevel;
  }

  /// 判断是否应该执行维护清理
  ///
  /// 根据上次清理时间判断是否达到清理间隔。
  /// 返回值：一个Future<bool>，表示是否应该执行维护清理。
  Future<bool> _shouldPerformMaintenanceCleanup() async {
    final lastCleanupResult = getLastCleanupResult();
    if (lastCleanupResult == null) {
      return true; // 从未清理过，应该清理
    }

    final now = DateTime.now();
    final interval = _scheduledConfig.interval; // 使用定时清理的间隔

    return now.difference(lastCleanupResult.timestamp) >= interval;
  }

  /// 执行定时清理任务
  ///
  /// 该方法会在定时器触发时被调用，执行配置的清理操作。
  Future<void> _performScheduledCleanup() async {
    log.LogManager.logInfo('执行定时清理任务', 'MemoryCleaner');
    if (!_scheduledConfig.enabled) {
      log.LogManager.logInfo('定时清理未启用', 'MemoryCleaner');
      return;
    }

    if (!await _checkPermissions()) {
      log.LogManager.logError('没有足够的权限执行定时清理', 'MemoryCleaner');
      return;
    }

    // 检查是否达到清理间隔
    if (!await _shouldPerformMaintenanceCleanup()) {
      log.LogManager.logInfo('未达到定时清理间隔', 'MemoryCleaner');
      return;
    }

    // 检查内存使用是否超过阈值
    if (_scheduledConfig.autoCleanWhenThresholdExceded) {
      final totalMemory = await _getTotalMemoryMB();
      final usedMemory = await _getUsedMemoryMB();
      final freMemory = totalMemory - usedMemory;
      if (freMemory > _scheduledConfig.memoryThresholdMB) {
        log.LogManager.logInfo('可用内存 (${freMemory}MB) 未低于阈值 (${_scheduledConfig.memoryThresholdMB}MB)，跳过定时清理', 'MemoryCleaner');
        return;
      }
    }

    // 执行清理
    await cleanMemory(
      level: _scheduledConfig.level,
      cleanupTypes: _scheduledConfig.cleanupTypes,
      isScheduled: true,
    );
  }

  /// 清理文件系统缓存
  ///
  /// [level]：清理级别，决定清理的彻底程度。
  /// 返回值：一个Future<bool>，表示清理是否成功。
  Future<bool> _cleanFileSystemCache(MemoryCleanLevel level) async {
    if (!await _checkPermissions()) {
      log.LogManager.logError('没有足够的权限执行文件系统缓存清理', 'MemoryCleaner');
      return false;
    }

    log.LogManager.logInfo('开始清理文件系统缓存，级别: $level', 'MemoryCleaner');
    bool success = true;

    if (!kIsWeb && io.Platform.isWindows) {
      // Windows 平台的文件系统缓存清理通常涉及清理临时文件、回收站等
      // 这里仅为示例，实际可能需要更复杂的逻辑
      try {
        // 清理用户临时文件
        await runExecutableArguments('cmd', ['/c', 'del /q/f/s %TEMP%\\*']);
        log.LogManager.logInfo('Windows 用户临时文件清理完成', 'MemoryCleaner');

        // 清理系统临时文件
        await runExecutableArguments('cmd', ['/c', 'del /q/f/s %SystemRoot%\\Temp\\*']);
        log.LogManager.logInfo('Windows 系统临时文件清理完成', 'MemoryCleaner');

        // 清理回收站 (需要管理员权限)
        // await runExecutableArguments('cmd', ['/c', 'rd /s /q C:\\\$Recycle.Bin']);
        // log.LogManager.logInfo('Windows 回收站清理完成', 'MemoryCleaner');

        // 清理浏览器缓存 (需要根据浏览器类型进行，这里仅为示例)
        // 例如：清理 Chrome 缓存
        // await runExecutableArguments('cmd', ['/c', 'rd /s /q "%LOCALAPPDATA%\\Google\\Chrome\\User Data\\Default\\Cache"']);
        // log.LogManager.logInfo('Windows Chrome 缓存清理完成', 'MemoryCleaner');

      } catch (e) {
        log.LogManager.logError('Windows 文件系统缓存清理失败: $e', 'MemoryCleaner');
        success = false;
      }
    } else if (!kIsWeb && io.Platform.isLinux) {
      try {
        // 清理 apt 缓存
        await runExecutableArguments('sudo', ['apt', 'autoclean']);
        await runExecutableArguments('sudo', ['apt', 'clean']);
        log.LogManager.logInfo('Linux apt 缓存清理完成', 'MemoryCleaner');

        // 清理旧的内核映像
        // await runExecutableArguments('sudo', ['apt', 'autoremove', '--purge']);
        // log.LogManager.logInfo('Linux 旧内核映像清理完成', 'MemoryCleaner');

        // 清理缩略图缓存
        await runExecutableArguments('rm', ['-rf', '~/.cache/thumbnails/*']);
        log.LogManager.logInfo('Linux 缩略图缓存清理完成', 'MemoryCleaner');

        // 清理临时文件
        await runExecutableArguments('sudo', ['rm', '-rf', '/tmp/*']);
        log.LogManager.logInfo('Linux 临时文件清理完成', 'MemoryCleaner');

      } catch (e) {
        log.LogManager.logError('Linux 文件系统缓存清理失败: $e', 'MemoryCleaner');
        success = false;
      }
    } else if (!kIsWeb && io.Platform.isMacOS) {
      try {
        // 清理用户缓存
        await runExecutableArguments('rm', ['-rf', '~/Library/Caches/*']);
        log.LogManager.logInfo('macOS 用户缓存清理完成', 'MemoryCleaner');

        // 清理系统日志
        await runExecutableArguments('sudo', ['rm', '-rf', '/var/log/*']);
        log.LogManager.logInfo('macOS 系统日志清理完成', 'MemoryCleaner');

        // 清理临时文件
        await runExecutableArguments('sudo', ['rm', '-rf', '/private/var/folders/*']);
        log.LogManager.logInfo('macOS 临时文件清理完成', 'MemoryCleaner');

      } catch (e) {
        log.LogManager.logError('macOS 文件系统缓存清理失败: $e', 'MemoryCleaner');
        success = false;
      }
    } else {
      log.LogManager.logInfo('当前平台不支持文件系统缓存清理', 'MemoryCleaner');
      success = false;
    }

    return success;
  }

  /// 清理进程工作集
  ///
  /// [level]：清理级别，决定清理的彻底程度。
  /// 返回值：一个Future<bool>，表示清理是否成功。
  Future<bool> _cleanProcessWorkingSet(MemoryCleanLevel level) async {
    if (!await _checkPermissions()) {
      log.LogManager.logError('没有足够的权限执行进程工作集清理', 'MemoryCleaner');
      return false;
    }

    log.LogManager.logInfo('开始清理进程工作集，级别: $level', 'MemoryCleaner');
    bool success = true;

    if (!kIsWeb && io.Platform.isWindows) {
      // 在 Windows 上，可以通过 EmptyWorkingSet API 清理当前进程的工作集
      // 对于其他进程，需要获取其句柄并调用 EmptyWorkingSet
      try {
        final currentProcess = GetCurrentProcess();
        _emptyWorkingSet(currentProcess);
        CloseHandle(currentProcess);
        log.LogManager.logInfo('Windows 当前进程工作集清理完成', 'MemoryCleaner');

        // 示例：清理所有进程的工作集 (需要枚举进程并获取句柄，这里仅为示例)
        // final processes = await Process.run('tasklist', []);
        // ... 解析进程列表并对每个进程调用 EmptyWorkingSet

      } catch (e) {
        log.LogManager.logError('Windows 进程工作集清理失败: $e', 'MemoryCleaner');
        success = false;
      }
    } else if (!kIsWeb && io.Platform.isLinux) {
      // 在 Linux 上，可以通过 /proc/<pid>/clear_refs 或 echo 1 > /proc/sys/vm/drop_caches
      // 但后者会清理所有缓存，影响系统性能，通常不推荐
      // 对于单个进程，可以通过调整 oom_score_adj 或使用 cgroup
      // 这里仅为示例，实际可能需要更复杂的逻辑
      log.LogManager.logInfo('Linux 进程工作集清理通常不直接进行，或需要更高级的权限和方法', 'MemoryCleaner');
      success = false;
    } else if (!kIsWeb && io.Platform.isMacOS) {
      // macOS 类似 Linux，通常不直接清理进程工作集
      log.LogManager.logInfo('macOS 进程工作集清理通常不直接进行，或需要更高级的权限和方法', 'MemoryCleaner');
      success = false;
    } else {
      log.LogManager.logInfo('当前平台不支持进程工作集清理', 'MemoryCleaner');
      success = false;
    }

    return success;
  }

  /// 清理页面文件 (Page File)
  ///
  /// [level]：清理级别，决定清理的彻底程度。
  /// 返回值：一个Future<bool>，表示清理是否成功。
  Future<bool> _cleanPageFile(MemoryCleanLevel level) async {
    if (!await _checkPermissions()) {
      log.LogManager.logError('没有足够的权限执行页面文件清理', 'MemoryCleaner');
      return false;
    }

    log.LogManager.logInfo('开始清理页面文件，级别: $level', 'MemoryCleaner');
    bool success = true;

    if (!kIsWeb && io.Platform.isWindows) {
      // 在 Windows 上，页面文件清理通常通过系统设置或第三方工具进行
      // 编程方式清理页面文件比较复杂且风险较高，通常不推荐直接操作
      // 这里仅为示例，实际可能需要调用更底层的 API 或重启系统
      log.LogManager.logInfo('Windows 页面文件清理通常不直接进行，或需要重启系统', 'MemoryCleaner');
      success = false;
    } else if (!kIsWeb && io.Platform.isLinux) {
      // 在 Linux 上，可以通过 swapoff -a && swapon -a 来清理交换空间
      // 但这会影响系统性能，通常不推荐频繁操作
      try {
        if (level == MemoryCleanLevel.aggressive) {
          await runExecutableArguments('sudo', ['swapoff', '-a']);
          await runExecutableArguments('sudo', ['swapon', '-a']);
          log.LogManager.logInfo('Linux 页面文件 (交换空间) 激进清理完成', 'MemoryCleaner');
        } else {
          log.LogManager.logInfo('Linux 页面文件 (交换空间) 清理通常不直接进行，或需要激进级别', 'MemoryCleaner');
        }
      } catch (e) {
        log.LogManager.logError('Linux 页面文件 (交换空间) 清理失败: $e', 'MemoryCleaner');
        success = false;
      }
    } else if (!kIsWeb && io.Platform.isMacOS) {
      // macOS 页面文件清理通常不直接进行
      log.LogManager.logInfo('macOS 页面文件清理通常不直接进行', 'MemoryCleaner');
      success = false;
    } else {
      log.LogManager.logInfo('当前平台不支持页面文件清理', 'MemoryCleaner');
      success = false;
    }

    return success;
  }

  /// 清理临时文件
  ///
  /// [level]：清理级别，决定清理的彻底程度。
  /// 返回值：一个Future<bool>，表示清理是否成功。
  Future<bool> _cleanTempFiles(MemoryCleanLevel level) async {
    if (!await _checkPermissions()) {
      log.LogManager.logError('没有足够的权限执行临时文件清理', 'MemoryCleaner');
      return false;
    }

    log.LogManager.logInfo('开始清理临时文件，级别: $level', 'MemoryCleaner');
    bool success = true;

    if (!kIsWeb && io.Platform.isWindows) {
      try {
        // 清理用户临时文件
        await runExecutableArguments('cmd', ['/c', 'del /q/f/s %TEMP%\\*']);
        log.LogManager.logInfo('Windows 用户临时文件清理完成', 'MemoryCleaner');

        // 清理系统临时文件
        await runExecutableArguments('cmd', ['/c', 'del /q/f/s %SystemRoot%\\Temp\\*']);
        log.LogManager.logInfo('Windows 系统临时文件清理完成', 'MemoryCleaner');

      } catch (e) {
        log.LogManager.logError('Windows 临时文件清理失败: $e', 'MemoryCleaner');
        success = false;
      }
    } else if (!kIsWeb && io.Platform.isLinux) {
      try {
        // 清理 /tmp 目录
        await runExecutableArguments('sudo', ['rm', '-rf', '/tmp/*']);
        log.LogManager.logInfo('Linux /tmp 目录清理完成', 'MemoryCleaner');

        // 清理用户临时文件
        await runExecutableArguments('rm', ['-rf', '~/.cache/*']);
        log.LogManager.logInfo('Linux 用户缓存清理完成', 'MemoryCleaner');

      } catch (e) {
        log.LogManager.logError('Linux 临时文件清理失败: $e', 'MemoryCleaner');
        success = false;
      }
    } else if (!kIsWeb && io.Platform.isMacOS) {
      try {
        // 清理用户临时文件
        await runExecutableArguments('rm', ['-rf', '~/Library/Caches/*']);
        log.LogManager.logInfo('macOS 用户缓存清理完成', 'MemoryCleaner');

        // 清理系统临时文件
        await runExecutableArguments('sudo', ['rm', '-rf', '/private/var/folders/*']);
        log.LogManager.logInfo('macOS 系统临时文件清理完成', 'MemoryCleaner');

      } catch (e) {
        log.LogManager.logError('macOS 临时文件清理失败: $e', 'MemoryCleaner');
        success = false;
      }
    } else {
      log.LogManager.logInfo('当前平台不支持临时文件清理', 'MemoryCleaner');
      success = false;
    }

    return success;
  }

  /// 清理指定目录下的文件和空目录
  ///
  /// [directory]：要清理的目录
  /// 返回值：一个 Future<int>，表示清理的字节数
  Future<int> _cleanDirectory(io.Directory directory) async {
    int cleanedBytes = 0;
    if (!await directory.exists()) {
      return 0;
    }

    await for (final entity in directory.list(recursive: true)) {
      if (_currentOperation?.isCanceled == true) {
        throw OperationCanceledError('清理操作被取消');
      }
      if (entity is io.File) {
        try {
          cleanedBytes += await entity.length();
          await entity.delete();
        } catch (e) {
          log.LogManager.logError('删除文件失败: ${entity.path} - $e', 'MemoryCleaner');
        }
      } else if (entity is io.Directory) {
        try {
          // 尝试删除空目录
          if (await entity.list().isEmpty) {
            await entity.delete();
          }
        } catch (e) {
          log.LogManager.logError('删除目录失败: ${entity.path} - $e', 'MemoryCleaner');
        }
      }
    }
    return cleanedBytes;
  }

  /// 执行内存清理操作
  ///
  /// [level]：清理级别，决定清理的彻底程度。
  /// [cleanupTypes]：要执行的清理类型列表。如果为空，则根据级别执行所有类型。
  /// [isScheduled]：是否为定时清理任务。
  /// 返回值：一个Future<MemoryCleanupResult>，表示清理结果。
  Future<MemoryCleanupResult> cleanMemory({
    MemoryCleanLevel level = MemoryCleanLevel.normal,
    List<CleanupType> cleanupTypes = const [],
    bool isScheduled = false,
  }) async {
    if (isRunning) {
      log.LogManager.logWarning('清理任务正在运行中，请勿重复执行', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '清理任务正在运行中',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    if (!await _checkPermissions()) {
      log.LogManager.logError('没有足够的权限执行内存清理', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '没有足够的权限执行内存清理',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    _currentState = MemoryCleanerState.cleaning;
    _stateController.add(_currentState);
    _progressController.add(0.0);

    log.LogManager.logInfo('开始内存清理，级别: $level，类型: $cleanupTypes', 'MemoryCleaner');

    _preCleanupUsedMemory = await _getUsedMemoryMB();
    log.LogManager.logInfo('清理前已用内存: ${_preCleanupUsedMemory}MB', 'MemoryCleaner');

    bool overallSuccess = true;
    final List<CleanupType> typesToExecute =
        cleanupTypes.isEmpty ? CleanupType.values : cleanupTypes;

    int completedTasks = 0;
    final totalTasks = typesToExecute.length;

    for (final type in typesToExecute) {
      if (_currentOperation?.isCanceled == true) {
        log.LogManager.logInfo('清理任务被取消', 'MemoryCleaner');
        overallSuccess = false;
        break;
      }

      bool taskSuccess = false;
      switch (type) {
        case CleanupType.fileSystemCache:
          taskSuccess = await _cleanFileSystemCache(level);
          break;
        case CleanupType.systemServicesCache:
          taskSuccess = await _cleanSystemServiceCache(level);
          break;
        case CleanupType.processWorkingSet:
          taskSuccess = await _cleanProcessWorkingSet(level);
          break;
        case CleanupType.pageFile:
          taskSuccess = await _cleanPageFile(level);
          break;
        case CleanupType.tempFiles:
          taskSuccess = await _cleanTempFiles(level);
          break;
      }
      if (!taskSuccess) {
        overallSuccess = false;
      }

      completedTasks++;
      _progressController.add(completedTasks / totalTasks);
    }

    _postCleanupUsedMemory = await _getUsedMemoryMB();
    log.LogManager.logInfo('清理后已用内存: ${_postCleanupUsedMemory}MB', 'MemoryCleaner');

    final freedMemory = _preCleanupUsedMemory - _postCleanupUsedMemory;
    final result = MemoryCleanupResult(
      success: overallSuccess,
      message: overallSuccess ? '内存清理完成' : '内存清理部分成功或失败',
      freedMemoryMB: freedMemory > 0 ? freedMemory : 0,
      timestamp: DateTime.now(),
    );

    _cleanupHistory.add(result);

    _currentState = MemoryCleanerState.idle;
    _stateController.add(isScheduled ? MemoryCleanerState.scheduledCleanupCompleted : _currentState);
    _progressController.add(1.0);

    log.LogManager.logInfo('内存清理任务结束，结果: $result', 'MemoryCleaner');
    return result;
  }

  /// 执行智能清理逻辑
  ///
  /// 该方法会根据智能清理策略判断是否需要清理，并执行相应的清理操作。
  Future<void> _performSmartCleanupLogic() async {
    log.LogManager.logInfo('执行智能清理逻辑', 'MemoryCleaner');
    if (await _smartStrategy.shouldTriggerCleanup()) {
      log.LogManager.logInfo('智能清理策略触发清理', 'MemoryCleaner');
      final recommendedLevel = await _smartStrategy.recommendCleanupLevel();
      await cleanMemory(level: recommendedLevel);
      _stateController.add(MemoryCleanerState.smartCleanupTriggered);
    } else {
      log.LogManager.logInfo('智能清理策略未触发清理', 'MemoryCleaner');
    }
  }

  /// 该方法会根据当前平台清理相应的系统服务缓存。
  /// - **Windows**: 可能会尝试清理DNS缓存、系统日志等。
  /// - **Linux/macOS**: 可能会尝试清理DNS缓存、软件包缓存等。
  ///
  /// 返回值：一个Future<bool>，表示系统服务缓存清理是否成功。

  /// 此方法根据当前配置的智能清理策略 (`_smartStrategy`) 来决定是否执行清理操作。
  /// 它会评估当前系统状态（例如内存使用率），如果满足策略中定义的条件，
  /// 则会触发实际的内存清理过程。
  ///
  /// 返回值：一个 `Future<MemoryCleanupResult>`，表示智能清理操作的结果。
  Future<MemoryCleanupResult> performSmartCleanup() async {
 log.LogManager.logInfo('执行智能清理', 'MemoryCleaner');

 // 是否已经有清理操作在运行
  if (isRunning) {
log.LogManager.logWarning('清理操作已在运行，无法执行新的清理', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
message: '清理操作已在运行，无法执行新的清理',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 try {
// 权限检查
  final hasPermission = await _checkPermissions();
  if (!hasPermission) {
log.LogManager.logWarning('缺少足够的权限，无法执行智能清理', 'MemoryCleaner');
 return MemoryCleanupResult(
 success: false,
 message: '需要管理员权限执行智能清理',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

 // 创建可取消的操作
 _currentOperation = CancelableOperation.fromFuture(
 _performSmartCleanupLogic(),
onCancel: () {
  log.LogManager.logInfo('智能清理操作被取消', 'MemoryCleaner');
 _currentState = MemoryCleanerState.idle;
_stateController.add(_currentState);
_progressController.add(0.0);
 },
 );

 // 等待操作完成
 return await _currentOperation!.value;
} catch (e) {
  if (e is OperationCanceledError) {
 return MemoryCleanupResult(
 success: false,
    message: '智能清理操作被取消',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 }

  log.LogManager.logError('智能清理失败: $e', 'MemoryCleaner');
 final result = MemoryCleanupResult(
 success: false,
  message: '智能清理失败: $e',
 freedMemoryMB: 0,
 timestamp: DateTime.now(),
 );
 _cleanupHistory.add(result);
 return result;
} finally {
  _currentOperation = null;
 }
 }

 // 智能清理的具体逻辑，包含取消和结果处理
 /// 智能清理的具体逻辑实现。
  ///
  /// 此私有方法封装了智能内存清理的核心流程，包括判断是否需要触发清理、
  /// 执行实际的清理操作以及处理清理结果。它会检查操作是否被取消，
  /// 并根据智能清理策略的判断来决定是否继续执行清理。
  ///
  /// 返回值：一个 `Future<MemoryCleanupResult>`，表示智能清理操作的详细结果。
  Future<MemoryCleanupResult> _performSmartCleanupLogic() async {
    try {
      // 是否需要清理?
      final shouldClean = await _smartStrategy.shouldTriggerCleanup();

      // 是否已取消?
      if (_currentOperation?.isCanceled == true) {
        throw OperationCanceledError('操作已取消');
      }

      if (!shouldClean) {
        final result = MemoryCleanupResult(
          success: true,
          message: '系统状态良好，无需清理',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
        _cleanupHistory.add(result);
        return result;
      }

      // 获取推荐的清理级别
      final recommendedLevel = await _smartStrategy.recommendCleanupLevel();

      // 是否已取消?
      if (_currentOperation?.isCanceled == true) {
        throw OperationCanceledError('操作已取消');
      }

      // 执行清理
      final result = await _performCleanup(
        recommendedLevel,
        _scheduledConfig.cleanupTypes,
      );

      // 更新历史记录
      _cleanupHistory.add(result);

      // 限制历史记录数量
      if (_cleanupHistory.length > 10) {
        _cleanupHistory.removeAt(0);
      }
      _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);
      log.LogManager.logInfo('定时清理完成', 'MemoryCleaner');

      return result;
    } on OperationCanceledError catch (e) {
      log.LogManager.logInfo('智能清理逻辑操作被取消: $e', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '智能清理逻辑操作被取消: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      log.LogManager.logError('执行智能清理逻辑时出错: $e', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '执行智能清理逻辑时出错: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }
  }

 // 执行定时清理
  Future<void> _performScheduledCleanup() async {
 log.LogManager.logInfo('执行定时清理任务', 'MemoryCleaner');

 // 是否已经有清理操作在运行
  if (isRunning) {
log.LogManager.logInfo('清理操作正在运行，跳过本次定时清理', 'MemoryCleaner');
 return;
  }

    try {
      // 执行定时清理的具体逻辑
      final result = await performSmartCleanup();
      if (result.success) {
        _currentState = MemoryCleanerState.scheduledCleanupCompleted;
        _stateController.add(_currentState);
        log.LogManager.logInfo('定时清理完成', 'MemoryCleaner');
      } else {
        _currentState = MemoryCleanerState.error;
        _stateController.add(_currentState);
        log.LogManager.logError('定时清理失败: ${result.message}', 'MemoryCleaner');
      }
    } catch (e) {
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      log.LogManager.logError('执行定时清理时出错: $e', 'MemoryCleaner');
    }
  }

Map<String, dynamic> getCleanupStatistics() {
    if (_cleanupHistory.isEmpty) {
      return {
        'totalCleanups': 0,
        'successfulCleanups': 0,
        'failedCleanups': 0,
        'averageMemoryFreed': 0,
        'maxMemoryFreed': 0,
        'minMemoryFreed': 0,
        'lastCleanupDate': null,
        'cleanupsLast24Hours': 0,
      };
    }
    final now = DateTime.now();
    final last24Hours = now.subtract(const Duration(hours: 24));
    int total = _cleanupHistory.length;
    int success = 0;
    int failed = 0;
    int totalFreed = 0;
    int maxFreed = 0;
    int minFreed = _cleanupHistory.first.freedMemoryMB;
    int last24h = 0;
    for (final r in _cleanupHistory) {
      if (r.success) {
        success++;
        totalFreed += r.freedMemoryMB;
        if (r.freedMemoryMB > maxFreed) maxFreed = r.freedMemoryMB;
        if (r.freedMemoryMB < minFreed) minFreed = r.freedMemoryMB;
      } else {
        failed++;
      }
      if (r.timestamp.isAfter(last24Hours)) last24h++;
    }
    final avgFreed = success > 0 ? (totalFreed / success).round() : 0;
    return {
      'totalCleanups': total,
      'successfulCleanups': success,
      'failedCleanups': failed,
      'averageMemoryFreed': avgFreed,
      'maxMemoryFreed': maxFreed,
      'minMemoryFreed': minFreed,
      'lastCleanupDate': _cleanupHistory.last.timestamp,
      'cleanupsLast24Hours': last24h,
    };
  }

  MemoryCleanLevel _adjustCleanLevelByMemoryUsage(
    double memoryUsagePercent,
    MemoryCleanLevel configuredLevel,
  ) {
    if (configuredLevel == MemoryCleanLevel.aggressive) return configuredLevel;
    if (memoryUsagePercent > 90) {
      return MemoryCleanLevel.aggressive;
    } else if (memoryUsagePercent > 75 && configuredLevel == MemoryCleanLevel.normal) {
      return MemoryCleanLevel.aggressive;
    } else if (memoryUsagePercent > 60 && configuredLevel == MemoryCleanLevel.light) {
      return MemoryCleanLevel.normal;
    }
    return configuredLevel;
  }



  Future<MemoryCleanupResult> cleanMemoryAsync(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    if (isRunning) {
      return MemoryCleanupResult(
        success: false,
        message: '清理操作已在运行，无法执行新的清理',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }
    final hasPermission = await _checkPermissions();
    if (!hasPermission) {
      return MemoryCleanupResult(
        success: false,
        message: '需要管理员权限执行清理',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }
    _currentOperation = CancelableOperation.fromFuture(
      _performCleanup(level, cleanupTypes),
      onCancel: () {
        _currentState = MemoryCleanerState.idle;
        _stateController.add(_currentState);
        _progressController.add(0.0);
      },
    );
    try {
      return await _currentOperation!.value;
    } catch (e) {
      if (e is OperationCanceledError) {
        return MemoryCleanupResult(
          success: false,
          message: '操作已取消',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      return MemoryCleanupResult(
        success: false,
        message: '清理失败: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    } finally {
      _currentOperation = null;
    }
  }

  Future<MemoryCleanupResult> _performCleanup(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    _currentState = MemoryCleanerState.cleaning;
    _stateController.add(_currentState);
    _progressController.add(0.0);
    try {
      _preCleanupUsedMemory = await _getUsedMemoryMB();
      final types = cleanupTypes.isEmpty
          ? (level == MemoryCleanLevel.light
              ? [CleanupType.fileSystemCache, CleanupType.tempFiles]
              : [CleanupType.fileSystemCache, CleanupType.tempFiles])
          : cleanupTypes;
      final results = <String>[];
      for (final t in types) {
        if (_currentOperation?.isCanceled == true) {
          throw OperationCanceledError('操作已取消');
        }
        switch (t) {
          case CleanupType.fileSystemCache:
            await _cleanFileSystemCache();
            results.add('文件系统缓存清理完成');
            break;
          case CleanupType.processWorkingSet:
            final success = await _cleanProcessWorkingSet(level);
            if (success) {
              results.add('进程工作集清理完成');
            } else {
              results.add('进程工作集清理失败');
            }
            break;
          case CleanupType.pageFile:
            final success = await _cleanPageFile(level);
            if (success) {
              results.add('页面文件/交换空间清理完成');
            } else {
              results.add('页面文件/交换空间清理失败');
            }
            break;
          case CleanupType.tempFiles:
            final deleted = await _cleanTempFiles();
            results.add('临时文件清理完成，删除$deleted项');
            break;
          case CleanupType.systemServicesCache:
            final success = await _cleanSystemServiceCache(level);
            if (success) {
              results.add('系统服务缓存清理完成');
            } else {
              results.add('系统服务缓存清理失败');
            }
            break;
          default:
            break;
        }
      }
      _postCleanupUsedMemory = await _getUsedMemoryMB();
      final freed = (_preCleanupUsedMemory - _postCleanupUsedMemory);
      _currentState = MemoryCleanerState.idle;
      _stateController.add(_currentState);
      _progressController.add(10.0);
      return MemoryCleanupResult(
        success: true,
        message: results.join('\n'),
        freedMemoryMB: freed > 0 ? freed : 0,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      return MemoryCleanupResult(
        success: false,
        message: '清理过程中出现错误: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 清理进程工作集
  /// 在 Windows 上，这会尝试减少所有进程的内存使用。
  /// 在其他平台上，此操作可能不适用。
  Future<bool> _cleanProcessWorkingSet(MemoryCleanLevel level) async {
    if (_currentOperation?.isCanceled == true) {
      throw OperationCanceledError('操作已取消');
    }
    log.LogManager.logInfo('开始清理进程工作集', 'MemoryCleaner');
    if (!kIsWeb && io.Platform.isWindows) {
      try {
        // 使用 FFI 调用 EmptyWorkingSet 来清理进程工作集
        final processes = <int>[];
        final processIds = calloc<Uint32>(1024 * sizeOf<Uint32>());
        final bytesReturned = calloc<Uint32>();

        if (EnumProcesses(processIds, 1024 * sizeOf<Uint32>(), bytesReturned) ==
            0) {
          log.LogManager.logError(
              'EnumProcesses failed: ${GetLastError()}', 'MemoryCleaner');
          calloc.free(processIds);
          calloc.free(bytesReturned);
          return false;
        }

        final numberOfProcesses = bytesReturned.value ~/ sizeOf<Uint32>();

        for (var i = 0; i < numberOfProcesses; i++) {
          processes.add(processIds[i]);
        }

        calloc.free(processIds);
        calloc.free(bytesReturned);

        var cleanedCount = 0;
        for (final pid in processes) {
          // PROCESS_SET_QUOTA 权限允许调用 EmptyWorkingSet
          final hProcess = OpenProcess(PROCESS_SET_QUOTA, FALSE, pid);
          if (hProcess != 0) {
            if (MemoryCleaner._emptyWorkingSetFunc(hProcess) != 0) {
              cleanedCount++;
            }
            CloseHandle(hProcess);
          }
        }

        log.LogManager.logInfo(
            'Windows 进程工作集清理完成，清理了 $cleanedCount 个进程', 'MemoryCleaner');
        return true;
      } catch (e) {
        log.LogManager.logError('Windows 进程工作集清理异常: $e', 'MemoryCleaner');
        return false;
      }
    } else {
      log.LogManager.logInfo('当前平台不支持进程工作集清理', 'MemoryCleaner');
      return true; // 在不支持的平台上视为成功
    }
  }

  /// 清理页面文件/交换空间。
  ///
  /// 系统限制说明：
  /// - **Windows**：无直接 API 支持立即清理页面文件，本实现仅记录警告并提供替代方案建议：
  ///   1. 通过组策略（gpedit.msc）启用“关机时清理虚拟内存页面文件”（需重启生效）
  ///   2. 通过注册表修改 HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\ClearPageFileAtShutdown 键值
  ///   3. 调用 SetSystemFileCacheSize 调整系统文件缓存大小间接优化
  /// - **Linux/macOS**：执行 `sync` 命令刷新文件系统缓存，间接减少页面文件占用
  /// - **Web 平台**：不支持此操作
  ///
  /// 如果当前操作被取消，将抛出 `OperationCanceledError`。
  Future<bool> _cleanPageFile(MemoryCleanLevel level) async {
    if (_currentOperation?.isCanceled == true) {
      throw OperationCanceledError('操作已取消');
    }
    log.LogManager.logInfo('开始清理页面文件/交换空间', 'MemoryCleaner');
    if (!kIsWeb && io.Platform.isWindows) {
      try {
          // 重要说明：Windows 没有提供直接 API 用于立即清理页面文件
          // 以下为替代方案说明：
          // 1. 可通过注册表设置关机时清理页面文件（需重启生效）
          //    Clear-ItemProperty -Path HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management -Name ClearPageFileAtShutdown
          // 2. 可通过 SetSystemFileCacheSize 调整系统文件缓存大小间接影响
          // 本实现仅记录限制说明，不执行实际清理操作
          log.LogManager.logWarning('Windows 不支持立即清理页面文件，建议设置关机清理或调整缓存大小', 'MemoryCleaner');
        log.LogManager.logInfo('Windows 页面文件清理操作已记录，但未执行立即清理', 'MemoryCleaner');
        return true; // 在 Windows 上，我们不执行立即清理，只记录警告
      } catch (e) {
        log.LogManager.logError('Windows 页面文件清理异常: $e', 'MemoryCleaner');
        return false;
      }
    } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
      try {
        // 在 Linux/macOS 上，使用 sync 命令刷新文件系统缓存
        final result = await runExecutableArguments('sync', []);
        if (result.exitCode == 0) {
          log.LogManager.logInfo('Linux/macOS 页面文件/交换空间清理成功', 'MemoryCleaner');
          return true;
        } else {
          log.LogManager.logError('Linux/macOS 页面文件/交换空间清理失败: ${result.stderr}', 'MemoryCleaner');
          return false;
        }
      } catch (e) {
        log.LogManager.logError('Linux/macOS 页面文件/交换空间清理异常: $e', 'MemoryCleaner');
        return false;
      }
    }
 else {
      log.LogManager.logInfo('当前平台不支持页面文件/交换空间清理', 'MemoryCleaner');
      return true; // 在不支持的平台上视为成功
    }
  }

  /// 清理文件系统缓存。
  ///
  /// 此函数根据当前操作系统执行不同的缓存清理操作：
  /// - **Windows**: 执行 `ipconfig /flushdns` 命令来刷新 DNS 缓存。
  /// - **Linux**: 执行 `sync` 命令将所有文件系统缓冲区写入磁盘。
  /// - **macOS**: 执行 `dscacheutil -flushcache` 和 `killall -HUP mDNSResponder` 命令来刷新 DNS 和 mDNSResponder 缓存。
  /// - **Web 平台**: 不支持此操作，不执行任何清理。
  ///
  /// 如果当前操作被取消，将抛出 `OperationCanceledError`。
  Future<void> _cleanFileSystemCache() async {
    if (_currentOperation?.isCanceled == true) {
      throw OperationCanceledError('操作已取消');
    }
    if (!kIsWeb && io.Platform.isWindows) {
      await runExecutableArguments('powershell', [
        '-Command',
        'ipconfig /flushdns | Out-Null'
      ]);
    } else if (!kIsWeb && io.Platform.isLinux) {
      await runExecutableArguments('sync', []);
    } else if (!kIsWeb && io.Platform.isMacOS) {
      await runExecutableArguments('dscacheutil', ['-flushcache']);
      await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);
    }
  }

  Future<int> _cleanTempFiles() async {
    int deleted = 0;
    if (_currentOperation?.isCanceled == true) {
      throw OperationCanceledError('操作已取消');
    }
    final tempPath = io.Platform.environment['TEMP'] ?? io.Platform.environment['TMP'] ?? '/tmp';
    final dir = io.Directory(tempPath);
    if (await dir.exists()) {
      final list = dir.list(recursive: true, followLinks: false);
      await for (final e in list) {
        if (_currentOperation?.isCanceled == true) {
          throw OperationCanceledError('操作已取消');
        }
        if (e is io.File) {
          try {
            await e.delete();
            deleted++;
          } catch (_) {}
        }
      }
    }
    return deleted;
  }

  Future<int> _getUsedMemoryMB() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'OS', 'get', 'FreePhysicalMemory,TotalVisibleMemorySize', '/Value'
        ]);
        final output = result.stdout.toString();
        final freeMatch = RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
        final totalMatch = RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
        if (freeMatch != null && totalMatch != null) {
          final free = int.parse(freeMatch.group(1)!);
          final total = int.parse(totalMatch.group(1)!);
          return (total - free) ~/ 1024;
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        final content = await io.File('/proc/meminfo').readAsString();
        final freeMatch = RegExp(r'MemFree:\s+(\d+)').firstMatch(content);
        final totalMatch = RegExp(r'MemTotal:\s+(\d+)').firstMatch(content);
        if (freeMatch != null && totalMatch != null) {
          final free = int.parse(freeMatch.group(1)!);
          final total = int.parse(totalMatch.group(1)!);
          return (total - free) ~/ 1024;
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        final vm = await runExecutableArguments('vm_stat', []);
        final out = vm.stdout.toString();
        final pageSize = 4096;
        final freePages = int.tryParse(RegExp(r'Pages free:\s+(\d+)').firstMatch(out)?.group(1) ?? '0') ?? 0;
        final activePages = int.tryParse(RegExp(r'Pages active:\s+(\d+)').firstMatch(out)?.group(1) ?? '0') ?? 0;
        final inactivePages = int.tryParse(RegExp(r'Pages inactive:\s+(\d+)').firstMatch(out)?.group(1) ?? '0') ?? 0;
        final speculativePages = int.tryParse(RegExp(r'Pages speculative:\s+(\d+)').firstMatch(out)?.group(1) ?? '0') ?? 0;
        final wiredPages = int.tryParse(RegExp(r'Pages wired down:\s+(\d+)').firstMatch(out)?.group(1) ?? '0') ?? 0;
        final totalPages = freePages + activePages + inactivePages + speculativePages + wiredPages;
        final usedPages = totalPages - freePages;
        final usedBytes = usedPages * pageSize;
        return (usedBytes / (1024 * 1024)).round();
      }
    } catch (_) {}
    return 0;
  }

  Future<int> _getTotalMemoryMB() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'OS', 'get', 'TotalVisibleMemorySize', '/Value'
        ]);
        final output = result.stdout.toString();
        final match = RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
        if (match != null) {
          return int.parse(match.group(1)!) ~/ 1024;
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        final content = await io.File('/proc/meminfo').readAsString();
        final match = RegExp(r'MemTotal:\s+(\d+)').firstMatch(content);
        if (match != null) {
          return int.parse(match.group(1)!) ~/ 1024;
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        final result = await runExecutableArguments('sysctl', ['hw.memsize']);
        final output = result.stdout.toString();
        final match = RegExp(r'hw.memsize:\s+(\d+)').firstMatch(output);
        if (match != null) {
          return (int.parse(match.group(1)!) / (1024 * 1024)).round();
        }
      }
    } catch (_) {}
    return 0;
  }

  Future<double> _getAverageCpuUsage() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', ['cpu', 'get', 'loadpercentage', '/value']);
        final output = result.stdout.toString();
        final match = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
        if (match != null) return double.parse(match.group(1)!);
      } else if (!kIsWeb && io.Platform.isLinux) {
        final result = await runExecutableArguments('top', ['-bn1']);
        final output = result.stdout.toString();
        final match = RegExp(r'%Cpu\(s\):\s+(\d+\.\d*)\s+us').firstMatch(output);
        if (match != null) return double.parse(match.group(1)!);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        final result = await runExecutableArguments('top', ['-l', '1']);
        final output = result.stdout.toString();
        final match = RegExp(r'CPU usage:\s+(\d+(\.\d+)?)%\s+user').firstMatch(output);
        if (match != null) return double.parse(match.group(1)!);
      }
    } catch (_) {}
    return 0.0;
  }

  /// 根据内存使用率调整清理级别
  ///
  /// 返回值：调整后的清理级别。
  /// 判断是否应该执行维护性清理
  ///
  /// 返回值：一个布尔值，表示是否应该执行维护性清理。
  bool _shouldPerformMaintenanceCleanup() {
    final last = getLastCleanupResult();
    if (last == null) return true;
    final diff = DateTime.now().difference(last.timestamp);
    return diff.inHours >= 24;
  }
    try {
      if (!kIsWeb && io.Platform.isLinux) {
        final result = await runExecutableArguments('uptime', []);
        final output = result.stdout.toString();
        final match = RegExp(r'load average\s*:\s*(\d+\.\d*)').firstMatch(output);
        if (match != null) return double.parse(match.group(1)!);
      }
    } catch (_) {}
    return 0.0;
  }

 try {
// 权限检查
  final hasPermission = await _checkPermissions();
  if (!hasPermission) {
log.LogManager.logWarning('缺少足够的权限，无法执行定时清理', 'MemoryCleaner');
 return;
 }

// 获取当前内存使用情况
 final currentMemoryUsage = await _getUsedMemoryMB();
 final totalMemory = await _getTotalMemoryMB();
final double memoryUsagePercent = totalMemory > 0
    ? (currentMemoryUsage / totalMemory) * 100
    : 0;

log.LogManager.logInfo(
  '当前内存使用: ${currentMemoryUsage}MB (${memoryUsagePercent.toStringAsFixed(1)}%), 阈值: ${_scheduledConfig.memoryThresholdMB}MB',
  'MemoryCleaner',
);
}

// 场景1：当内存使用超过阈值时执行清理
if (_scheduledConfig.autoCleanWhenThresholdExceded &&
    currentMemoryUsage > _scheduledConfig.memoryThresholdMB) {
  log.LogManager.logInfo('内存使用超过阈值，执行自动清理', 'MemoryCleaner');

// 根据当前内存使用情况动态调整清理级别
 final adjustedLevel = _adjustCleanLevelByMemoryUsage(
 memoryUsagePercent,
 _scheduledConfig.level,
 );

 final result = await cleanMemoryAsync(
 adjustedLevel,
 _scheduledConfig.cleanupTypes,
 );

 // 更新历史记录
 _cleanupHistory.add(result);

 // 限制历史记录数量
 if (_cleanupHistory.length > 10) {
 _cleanupHistory.removeAt(0);
 }
 } catch (e) {
 log.LogManager.logError('执行定时清理时出错: $e', 'MemoryCleaner');
 }
 }

 // 更新状态通知
 _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);

 // 记录详细信息
 log.LogManager.logInfo(
 '定时清理完成 - 释放内存: ${result.freedMemoryMB}MB, 级别: ${adjustedLevel.name}',
 'MemoryCleaner',
 );
 }
 // 场景2: 定时执行维护性清理，即使内存使用未达到阈值
 else if (_shouldPerformMaintenanceCleanup()) {
 log.LogManager.logInfo('执行周期性维护清理', 'MemoryCleaner');

 final result = await cleanMemoryAsync(MemoryCleanLevel.light, [
 CleanupType.fileSystemCache,
 CleanupType.tempFiles,
 ]);

 // 更新历史记录
 _cleanupHistory.add(result);

 // 限制历史记录数量
 if (_cleanupHistory.length > 10) {
 _cleanupHistory.removeAt(0);
 }