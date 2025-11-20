import 'dart:async';import 'dart:convert';import 'dart:core';import 'package:flutter/foundation.dart' show kIsWeb;// 注意：根据平台选择性导入// 在 Web 平台上，这些包可能无法使用import 'package:process_run/process_run.dart';import './logManager.dart';import '../utils/permission_utils.dart';import 'dart:io' as io;// 注意：根据平台选择实际实现方式// 在 Web 平台上，某些功能可能无效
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

  CancelableOperation._(this._future, this._onCancel);

/// 创建新的 CancelableOperation
  factory CancelableOperation.fromFuture(
    Future<T> future, {
    void Function()? onCancel,
  }) {
    return CancelableOperation._(future, onCancel);
  }

/// 取消操作
  Future<void> cancel() async {
    _isCanceled = true;
    if (_onCancel != null) {
      _onCancel!();
    }
    try {
      // 尝试取消操作，如果操作尚未完成
    } on OperationCanceledError catch (e) {
     LogManager.logInfo('定时清理任务被取消: $e', 'MemoryCleaner');

    } catch (e) {
      // 记录取消操作时的未知错误
      // 注意：LogManager 已在文件顶部导入，无需额外处理
      LogManager.logError('取消操作时发生未知错误: $e', 'MemoryCleaner');
    }
    LogManager.logError('取消操作时发生未知错误: $e', 'MemoryCleaner');
    }
  }

/// 获取操作结果
  Future<T> get value => _future;

 // 操作是否已取消
  bool get isCanceled => _isCanceled;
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

      LogManager.logInfo(
        '智能清理策略 - 内存使用率 ${memoryUsagePercent.toStringAsFixed(1)}%, 可用内存: ${freMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // 系统压力评分 (0-10)
      double systemStressScore = 0.0;

      // 内存压力评分 (0-60分)
      if (memoryUsagePercent > 90) {
        systemStressScore += 60; // 极高负载
      } else if (memoryUsagePercent > 80) {
        systemStressScore += 45; // 高负载
      } else if (memoryUsagePercent > 70) {
        systemStressScore += 30; // 中等负载
      } else if (memoryUsagePercent > 60) {
        systemStressScore += 15; // 轻度负载
      } else if (memoryUsagePercent > 50) {
        systemStressScore += 5; // 低负载
      }

      // 可用内存不足评分 (0-20分)
      if (freMemory < minFreMemoryMB * 0.5) {
        systemStressScore += 20; // 严重不足
      } else if (freMemory < minFreMemoryMB) {
        systemStressScore += 10; // 不足
      }
      // CPU使用率评分(0-20分)
      if (considerCpuUsage) {
        if (cpuUsage > 90) {
          systemStressScore += 20; // 极高负载
        } else if (cpuUsage > 80) {
          systemStressScore += 15; // 高负载
        } else if (cpuUsage > 70) {
          systemStressScore += 10; // 较高负载
        } else if (cpuUsage > 60) {
          systemStressScore += 5; // 中等负载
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
        if (systemLoad > 4.0) {
          systemStressScore += 10; // 极高负载
        } else if (systemLoad > 3.0) {
          systemStressScore += 7; // 高负载
        } else if (systemLoad > 2.0) {
          systemStressScore += 4; // 中等负载
        } else if (systemLoad > systemLoadThreshold) {
          systemStressScore += 2; // 低负载
        }
      }
      LogManager.logInfo(
        '系统压力评分: ${systemStressScore.toStringAsFixed(1)}/10',
        'SmartCleanupStrategy',
      );

      // 根据压力评分判断是否需要清理
      // 压力评分 > 50：需要清理
      // 压力评分 30-50：可能需要清理（参考历史效果）
      // 压力评分 < 30：暂不清理
      if (systemStressScore > 50) {
        LogManager.logInfo('系统压力评分超过50分，确定需要清理', 'SmartCleanupStrategy');
        return true;
      } else if (systemStressScore > 30) {
        LogManager.logInfo('系统压力评分30-50分，可能需要清理', 'SmartCleanupStrategy');
        // 进一步历史清理效果，如果效果良好则执行清理
        final stats = _memoryCleaner.getCleanupStatistics();
        final avgMemoryFreed =
            (stats['averageMemoryFreed'] as num?)?.toInt() ?? 0;

        // 如果历史清理平均释放内存较多，则执行清理
        if (avgMemoryFreed > 256) {
          // 平均释放超过256MB
          LogManager.logInfo('历史清理效果较好，执行清理', 'SmartCleanupStrategy');
          return true;
        }
      }
      LogManager.logInfo('系统压力评分较低，暂不需要清理', 'SmartCleanupStrategy');
      return false;
    } on OperationCanceledError catch (e) {
      LogManager.logInfo('智能清理策略操作被取消: $e', 'SmartCleanupStrategy');
      return false;
    } catch (e) {
      LogManager.logError('是否需要清理时出错: $e', 'SmartCleanupStrategy');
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
      LogManager.logInfo(
        '系统状态 内存使用率 ${memoryUsagePercent.toStringAsFixed(1)}%, 可用内存: ${freMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // 根据内存使用压力和CPU负载决定清理级别
      if (memoryUsagePercent > 90 ||
          (memoryUsagePercent > 85 && cpuUsage > 80)) {
        // 内存使用压力极大或内存使用压力大且CPU负载高
        LogManager.logInfo('智能清理级别: 激进', 'SmartCleanupStrategy');
        return MemoryCleanLevel.aggressive;
      } else if (memoryUsagePercent > 75 ||
          (memoryUsagePercent > 70 && cpuUsage > 70)) {
        // 内存压力大或内存压力中等且CPU负载高
        LogManager.logInfo('智能清理级别: 标准', 'SmartCleanupStrategy');
        return MemoryCleanLevel.normal;
      } else if (memoryUsagePercent > 60) {
        // 内存压力轻微
        LogManager.logInfo('智能清理级别: 轻度', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light;
      } else {
        // 内存使用正常，但CPU负载很高时也进行轻度清理
        if (cpuUsage > 85) {
          LogManager.logInfo('内存使用正常但 CPU 负载较高，执行轻度清理', 'SmartCleanupStrategy');
          return MemoryCleanLevel.light;
        }
        LogManager.logInfo('系统状态良好，无需清理', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light; // 为兼容性考虑，默认返回轻度
      }
    } on OperationCanceledError catch (e) {
      LogManager.logInfo('智能清理策略推荐清理级别操作被取消: $e', 'SmartCleanupStrategy');
      return MemoryCleanLevel.normal;
    } catch (e) {
      LogManager.logError('智能清理策略计算时出错: $e', 'SmartCleanupStrategy');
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

  // 上次权限检查时间
  DateTime? _lastPermissionCheckTime;

 // 构造函数
  MemoryCleaner() {
    LogManager.logInfo('内存清理器初始化', 'MemoryCleaner');
    _smartStrategy = SmartCleanupStrategy(this);
    _checkPermissions();
  }

 // 释放资源
  Future<void> dispose() async {
    _scheduledTimer?.cancel();
    await _currentOperation?.cancel();
    _stateController.close();
    _progressController.close();
    LogManager.logInfo('内存清理器释放资源', 'MemoryCleaner');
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
      LogManager.logInfo(
        '权限检查结果 $_hasRequiredPermissions',
        'MemoryCleaner',
      );
      return _hasRequiredPermissions;
    } catch (e) {
      LogManager.logError('权限检查失败: $e', 'MemoryCleaner');
      return false;
    }
  }

 // 取消当前正在执行的任何清理操作
Future<void> cancelCurrentOperation() async {
  if (_currentOperation != null && !_currentOperation!.isCanceled) {
    LogManager.logInfo('取消当前清理操作', 'MemoryCleaner');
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
 LogManager.logError('请求权限失败: $e', 'MemoryCleaner');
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
LogManager.logInfo(
  '配置定时清理: ${config.enabled ? '启用' : '禁用'}, 间隔: ${config.interval.inMinutes}分钟',
  'MemoryCleaner',
);

 _scheduledConfig = config;

// 取消之前的定时器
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
  LogManager.logInfo('配置智能清理策略', 'MemoryCleaner');
  _smartStrategy = strategy;
}

 // 执行智能清理
 /// 执行智能内存清理。
  ///
  /// 此方法根据当前配置的智能清理策略 (`_smartStrategy`) 来决定是否执行清理操作。
  /// 它会评估当前系统状态（例如内存使用率），如果满足策略中定义的条件，
  /// 则会触发实际的内存清理过程。
  ///
  /// 返回值：一个 `Future<MemoryCleanupResult>`，表示智能清理操作的结果。
  Future<MemoryCleanupResult> performSmartCleanup() async {
 LogManager.logInfo('执行智能清理', 'MemoryCleaner');

 // 是否已经有清理操作在运行
  if (isRunning) {
LogManager.logWarning('清理操作已在运行，无法执行新的清理', 'MemoryCleaner');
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
LogManager.logWarning('缺少足够的权限，无法执行智能清理', 'MemoryCleaner');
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
  LogManager.logInfo('智能清理操作被取消', 'MemoryCleaner');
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

  LogManager.logError('智能清理失败: $e', 'MemoryCleaner');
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
      LogManager.logInfo('定时清理完成', 'MemoryCleaner');

      return result;
    } on OperationCanceledError catch (e) {
      LogManager.logInfo('智能清理逻辑操作被取消: $e', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '智能清理逻辑操作被取消: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      LogManager.logError('执行智能清理逻辑时出错: $e', 'MemoryCleaner');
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
 LogManager.logInfo('执行定时清理任务', 'MemoryCleaner');

 // 是否已经有清理操作在运行
  if (isRunning) {
LogManager.logInfo('清理操作正在运行，跳过本次定时清理', 'MemoryCleaner');
 return;
  }

    try {
      // 执行定时清理的具体逻辑
      final result = await performSmartCleanup();
      if (result.success) {
        _currentState = MemoryCleanerState.scheduledCleanupCompleted;
        _stateController.add(_currentState);
        LogManager.logInfo('定时清理完成', 'MemoryCleaner');
      } else {
        _currentState = MemoryCleanerState.error;
        _stateController.add(_currentState);
        LogManager.logError('定时清理失败: ${result.message}', 'MemoryCleaner');
      }
    } catch (e) {
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      LogManager.logError('执行定时清理时出错: $e', 'MemoryCleaner');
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

  bool _shouldPerformMaintenanceCleanup() {
    final last = getLastCleanupResult();
    if (last == null) return true;
    final diff = DateTime.now().difference(last.timestamp);
    return diff.inHours >= 24;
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

  Future<double> _getSystemLoad() async {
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
LogManager.logWarning('缺少足够的权限，无法执行定时清理', 'MemoryCleaner');
 return;
 }

// 获取当前内存使用情况
 final currentMemoryUsage = await _getUsedMemoryMB();
 final totalMemory = await _getTotalMemoryMB();
final double memoryUsagePercent = totalMemory > 0
    ? (currentMemoryUsage / totalMemory) * 100
    : 0;

LogManager.logInfo(
  '当前内存使用: ${currentMemoryUsage}MB (${memoryUsagePercent.toStringAsFixed(1)}%), 阈值: ${_scheduledConfig.memoryThresholdMB}MB',
  'MemoryCleaner',
);

// 场景1：当内存使用超过阈值时执行清理
if (_scheduledConfig.autoCleanWhenThresholdExceded &&
    currentMemoryUsage > _scheduledConfig.memoryThresholdMB) {
  LogManager.logInfo('内存使用超过阈值，执行自动清理', 'MemoryCleaner');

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

 // 更新状态通知
 _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);

 // 记录详细信息
 LogManager.logInfo(
 '定时清理完成 - 释放内存: ${result.freedMemoryMB}MB, 级别: ${adjustedLevel.name}',
 'MemoryCleaner',
 );
 }
 // 场景2: 定时执行维护性清理，即使内存使用未达到阈值
 else if (_shouldPerformMaintenanceCleanup()) {
 LogManager.logInfo('执行周期性维护清理', 'MemoryCleaner');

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
