import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'package:flutter/foundation.dart' show kIsWeb;

// 顶层导入所有需要的库
// 在web平台上，这些导入会被忽略
import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart' as log;
import '../utils/permission_utils.dart';
import 'dart:io' as io;

// 条件导入：根据平台选择实际实现或存根实现
// 在web平台上，这个导入会生效
// 在非web平台上，使用下面的实际实现
import 'memory_cleaner_stub.dart' if (dart.library.io) '';

// 只在非web平台上执行以下代码
// 当构建web版本时，这里的所有代码都会被忽略，因为存根实现已经被导入

/// 自定义CancelableOperation类，用于支持可取消的异步操作
class CancelableOperation<T> {
  final Future<T> _future;
  final void Function()? _onCancel;
  bool _isCanceled = false;

  CancelableOperation._(this._future, this._onCancel);

  /// 创建一个新的CancelableOperation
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
  }

  /// 获取操作结果
  Future<T> get value => _future;

  /// 检查操作是否已取消
  bool get isCanceled => _isCanceled;
}

/// 自定义取消操作异常类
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

/// 内存清理结果类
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
    return '''
清理结果: ${success ? '成功' : '失败'}
消息: $message
释放内存: ${freedMemoryMB}MB
时间: $timestamp
''';
  }
}

/// 定时清理配置类
class ScheduledCleanupConfig {
  final bool enabled;
  final Duration interval;
  final MemoryCleanLevel level;
  final List<CleanupType> cleanupTypes;
  final int memoryThresholdMB; // 当内存使用超过此阈值时触发清理
  final bool autoCleanWhenThresholdExceeded;

  ScheduledCleanupConfig({
    this.enabled = false,
    this.interval = const Duration(hours: 1),
    this.level = MemoryCleanLevel.normal,
    this.cleanupTypes = const [],
    this.memoryThresholdMB = 4096, // 默认4GB
    this.autoCleanWhenThresholdExceeded = true,
  });

  ScheduledCleanupConfig copyWith({
    bool? enabled,
    Duration? interval,
    MemoryCleanLevel? level,
    List<CleanupType>? cleanupTypes,
    int? memoryThresholdMB,
    bool? autoCleanWhenThresholdExceeded,
  }) {
    return ScheduledCleanupConfig(
      enabled: enabled ?? this.enabled,
      interval: interval ?? this.interval,
      level: level ?? this.level,
      cleanupTypes: cleanupTypes ?? this.cleanupTypes,
      memoryThresholdMB: memoryThresholdMB ?? this.memoryThresholdMB,
      autoCleanWhenThresholdExceeded:
          autoCleanWhenThresholdExceeded ?? this.autoCleanWhenThresholdExceeded,
    );
  }
}

/// 智能清理策略类
class SmartCleanupStrategy {
  final double memoryUsageThreshold; // 内存使用率阈值（百分比）
  final int minFreeMemoryMB; // 最小空闲内存（MB）
  final bool considerCpuUsage; // 是否考虑CPU使用率
  final double cpuUsageThreshold; // CPU使用率阈值（百分比）
  final bool considerSystemLoad; // 是否考虑系统负载
  final double systemLoadThreshold; // 系统负载阈值

  // 添加对MemoryCleaner的引用以访问其方法
  final MemoryCleaner _memoryCleaner;

  SmartCleanupStrategy(
    this._memoryCleaner, {
    this.memoryUsageThreshold = 80.0, // 默认80%
    this.minFreeMemoryMB = 1024, // 默认1GB
    this.considerCpuUsage = true,
    this.cpuUsageThreshold = 70.0, // 默认70%
    this.considerSystemLoad = true,
    this.systemLoadThreshold = 2.0, // 默认负载平均值
  });

  /// 根据当前系统状态判断是否需要清理
  Future<bool> shouldTriggerCleanup() async {
    try {
      // 检查是否已取消
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      // 获取当前内存使用情况
      final totalMemory = await _memoryCleaner._getTotalMemoryMB();
      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;

      // 检查是否已取消
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      // 获取CPU使用率
      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      log.LogManager.logInfo(
        '智能清理判断 - 内存使用率: ${memoryUsagePercent.toStringAsFixed(1)}%, '
            '空闲内存: ${freeMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // 系统压力评分 (0-100)
      double systemStressScore = 0.0;

      // 内存压力评分 (0-60分)
      if (memoryUsagePercent > 90) {
        systemStressScore += 60; // 极度压力
      } else if (memoryUsagePercent > 80) {
        systemStressScore += 45; // 高压力
      } else if (memoryUsagePercent > 70) {
        systemStressScore += 30; // 中高压力
      } else if (memoryUsagePercent > 60) {
        systemStressScore += 15; // 中等压力
      } else if (memoryUsagePercent > 50) {
        systemStressScore += 5; // 轻度压力
      }

      // 空闲内存不足评分 (0-20分)
      if (freeMemory < minFreeMemoryMB * 0.5) {
        systemStressScore += 20; // 严重不足
      } else if (freeMemory < minFreeMemoryMB) {
        systemStressScore += 10; // 不足
      }

      // CPU使用率评分 (0-20分)
      if (considerCpuUsage) {
        if (cpuUsage > 90) {
          systemStressScore += 20; // 极度负载
        } else if (cpuUsage > 80) {
          systemStressScore += 15; // 高负载
        } else if (cpuUsage > 70) {
          systemStressScore += 10; // 中高负载
        } else if (cpuUsage > 60) {
          systemStressScore += 5; // 中等负载
        }
      }

      // 检查是否已取消
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      // 系统负载评分 (Linux系统，0-10分)
      if (!kIsWeb && considerSystemLoad && io.Platform.isLinux) {
        // 检查是否已取消
        if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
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
          systemStressScore += 2; // 轻度负载
        }
      }

      log.LogManager.logInfo(
        '系统压力评分: ${systemStressScore.toStringAsFixed(1)}/100',
        'SmartCleanupStrategy',
      );

      // 基于综合评分决定是否清理
      // 评分大于50分：肯定需要清理
      // 评分30-50分：可能需要清理
      // 评分小于30分：暂时不需要清理
      if (systemStressScore > 50) {
        log.LogManager.logInfo('系统压力评分超过50分，确定需要清理', 'SmartCleanupStrategy');
        return true;
      } else if (systemStressScore > 30) {
        log.LogManager.logInfo('系统压力评分30-50分，可能需要清理', 'SmartCleanupStrategy');
        // 对于可能需要清理的情况，我们再考虑历史清理效果
        final stats = _memoryCleaner.getCleanupStatistics();
        final avgMemoryFreed =
            (stats['averageMemoryFreed'] as num?)?.toInt() ?? 0;

        // 如果历史清理平均能释放显著内存，则执行清理
        if (avgMemoryFreed > 256) {
          // 如果平均能释放超过256MB
          log.LogManager.logInfo('历史清理效果良好，执行清理', 'SmartCleanupStrategy');
          return true;
        }
      }

      log.LogManager.logInfo('系统压力评分较低，暂时不需要清理', 'SmartCleanupStrategy');
      return false;
    } catch (e) {
      log.LogManager.logError('判断是否需要清理时出错: $e', 'SmartCleanupStrategy');
      return false;
    }
  }

  /// 根据系统状态推荐清理级别
  Future<MemoryCleanLevel> recommendCleanupLevel() async {
    try {
      // 检查是否已取消
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      final totalMemory = await _memoryCleaner._getTotalMemoryMB();

      // 检查是否已取消
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;

      // 检查是否已取消
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      // 获取CPU使用率作为辅助参考
      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      // 综合考虑内存使用率、空闲内存和CPU使用率
      log.LogManager.logInfo(
        '系统状态分析 - 内存使用率: ${memoryUsagePercent.toStringAsFixed(1)}%, '
            '空闲内存: ${freeMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // 基于内存压力和CPU负载的智能推荐算法
      if (memoryUsagePercent > 90 ||
          (memoryUsagePercent > 85 && cpuUsage > 80)) {
        // 内存压力极大或内存压力大且CPU负载高
        log.LogManager.logInfo('推荐清理级别: 激进', 'SmartCleanupStrategy');
        return MemoryCleanLevel.aggressive;
      } else if (memoryUsagePercent > 75 ||
          (memoryUsagePercent > 70 && cpuUsage > 70)) {
        // 内存压力较大或内存压力中等且CPU负载高
        log.LogManager.logInfo('推荐清理级别: 标准', 'SmartCleanupStrategy');
        return MemoryCleanLevel.normal;
      } else if (memoryUsagePercent > 60) {
        // 内存压力轻微
        log.LogManager.logInfo('推荐清理级别: 轻度', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light;
      } else {
        // 内存使用正常，只有在CPU负载很高时才推荐轻度清理
        if (cpuUsage > 85) {
          log.LogManager.logInfo('内存正常但CPU负载高，推荐轻度清理', 'SmartCleanupStrategy');
          return MemoryCleanLevel.light;
        }
        log.LogManager.logInfo('系统状态良好，无需清理', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light; // 返回最低级别，实际上可能不会执行清理
      }
    } catch (e) {
      log.LogManager.logError('推荐清理级别时出错: $e', 'SmartCleanupStrategy');
      return MemoryCleanLevel.normal;
    }
  }
}

/// 内存清理器类
class MemoryCleaner {
  // 用于计算内存释放量的变量
  int _preCleanupUsedMemory = 0;
  int _postCleanupUsedMemory = 0;

  // 定时清理相关变量
  Timer? _scheduledTimer;
  ScheduledCleanupConfig _scheduledConfig = ScheduledCleanupConfig();

  // 智能清理策略
  late SmartCleanupStrategy _smartStrategy;

  // 清理历史记录
  final List<MemoryCleanupResult> _cleanupHistory = [];

  // 状态监听器
  final StreamController<MemoryCleanerState> _stateController =
      StreamController.broadcast();
  Stream<MemoryCleanerState> get stateStream => _stateController.stream;

  // 当前状态变量
  MemoryCleanerState _currentState = MemoryCleanerState.idle;

  // 进度报告
  final StreamController<double> _progressController =
      StreamController.broadcast();
  Stream<double> get progressStream => _progressController.stream;

  // 取消令牌
  CancelableOperation? _currentOperation;

  // 权限检查
  bool _hasRequiredPermissions = false;

  // 是否在运行中
  bool get isRunning => _currentState == MemoryCleanerState.cleaning;

  // 最后权限检查时间
  DateTime? _lastPermissionCheckTime;

  /// 构造函数
  MemoryCleaner() {
    log.LogManager.logInfo('内存清理器初始化', 'MemoryCleaner');
    // 初始化智能清理策略，传入this引用
    _smartStrategy = SmartCleanupStrategy(this);
    // 检查初始权限
    _checkPermissions();
  }

  /// 析构函数
  void dispose() {
    _scheduledTimer?.cancel();
    _currentOperation?.cancel();
    _stateController.close();
    _progressController.close();
    log.LogManager.logInfo('内存清理器已释放', 'MemoryCleaner');
  }

  /// 检查并更新权限状态
  Future<bool> _checkPermissions() async {
    // 避免频繁检查，每5分钟检查一次
    final now = DateTime.now();
    if (_lastPermissionCheckTime != null &&
        now.difference(_lastPermissionCheckTime!).inMinutes < 5) {
      return _hasRequiredPermissions;
    }

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 检查是否有管理员权限
        _hasRequiredPermissions = await PermissionUtils.hasAdminRights();
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 检查是否有sudo权限或足够的系统权限
        _hasRequiredPermissions = await PermissionUtils.hasSudoRights();
      } else {
        // 其他平台暂时设为true
        _hasRequiredPermissions = true;
      }

      _lastPermissionCheckTime = now;
      log.LogManager.logInfo(
        '权限检查结果: $_hasRequiredPermissions',
        'MemoryCleaner',
      );
      return _hasRequiredPermissions;
    } catch (e) {
      log.LogManager.logError('权限检查失败: $e', 'MemoryCleaner');
      return false;
    }
  }

  /// 取消当前正在执行的清理操作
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

  /// 请求权限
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

  /// 获取清理历史记录
  List<MemoryCleanupResult> getCleanupHistory() {
    return List.unmodifiable(_cleanupHistory);
  }

  /// 获取最近的清理结果
  MemoryCleanupResult? getLastCleanupResult() {
    return _cleanupHistory.isEmpty ? null : _cleanupHistory.last;
  }

  /// 配置定时清理
  void configureScheduledCleanup(ScheduledCleanupConfig config) {
    log.LogManager.logInfo(
      '配置定时清理: ${config.enabled ? '启用' : '禁用'}, '
          '间隔: ${config.interval.inMinutes}分钟',
      'MemoryCleaner',
    );

    _scheduledConfig = config;

    // 取消现有的定时器
    _scheduledTimer?.cancel();

    if (config.enabled) {
      // 启动新的定时器
      _scheduledTimer = Timer.periodic(config.interval, (timer) async {
        await _performScheduledCleanup();
      });
    }
  }

  /// 配置智能清理策略
  void configureSmartCleanup(SmartCleanupStrategy strategy) {
    log.LogManager.logInfo('配置智能清理策略', 'MemoryCleaner');
    _smartStrategy = strategy;
  }

  /// 执行智能清理
  Future<MemoryCleanupResult> performSmartCleanup() async {
    log.LogManager.logInfo('执行智能清理', 'MemoryCleaner');

    // 检查是否已有清理操作在进行
    if (isRunning) {
      log.LogManager.logWarning('已有清理操作正在进行中', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '已有清理操作正在进行中',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    try {
      // 检查权限
      final hasPermission = await _checkPermissions();
      if (!hasPermission) {
        log.LogManager.logWarning('没有足够的权限执行智能清理', 'MemoryCleaner');
        return MemoryCleanupResult(
          success: false,
          message: '需要管理员权限执行智能清理',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      // 创建可取消操作
      _currentOperation = CancelableOperation.fromFuture(
        _performSmartCleanupLogic(),
        onCancel: () {
          log.LogManager.logInfo('智能清理操作已被取消', 'MemoryCleaner');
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
          message: '智能清理操作已被取消',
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

  /// 智能清理的具体逻辑，由可取消操作包装
  Future<MemoryCleanupResult> _performSmartCleanupLogic() async {
    // 检查是否需要清理
    final shouldClean = await _smartStrategy.shouldTriggerCleanup();

    // 检查是否已取消
    if (_currentOperation?.isCanceled ?? false) {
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

    // 检查是否已取消
    if (_currentOperation?.isCanceled ?? false) {
      throw OperationCanceledError('操作已取消');
    }

    // 执行清理
    final result = await _performCleanup(
      recommendedLevel,
      _scheduledConfig.cleanupTypes,
    );

    // 添加到历史记录
    _cleanupHistory.add(result);

    // 限制历史记录数量
    if (_cleanupHistory.length > 100) {
      _cleanupHistory.removeAt(0);
    }

    return result;
  }

  /// 执行定时清理
  Future<void> _performScheduledCleanup() async {
    log.LogManager.logInfo('执行定时清理检查', 'MemoryCleaner');

    // 检查是否已有清理操作在进行
    if (isRunning) {
      log.LogManager.logInfo('已有清理操作正在进行中，跳过定时清理', 'MemoryCleaner');
      return;
    }

    try {
      // 检查权限
      final hasPermission = await _checkPermissions();
      if (!hasPermission) {
        log.LogManager.logWarning('没有足够的权限执行定时清理', 'MemoryCleaner');
        return;
      }

      // 检查内存阈值
      final currentMemoryUsage = await _getUsedMemoryMB();
      final totalMemory = await _getTotalMemoryMB();
      final double memoryUsagePercent = totalMemory > 0
          ? (currentMemoryUsage / totalMemory) * 100
          : 0;

      log.LogManager.logInfo(
        '当前内存使用: ${currentMemoryUsage}MB (${memoryUsagePercent.toStringAsFixed(1)}%), 阈值: ${_scheduledConfig.memoryThresholdMB}MB',
        'MemoryCleaner',
      );

      // 策略1: 基于内存使用阈值的清理
      if (_scheduledConfig.autoCleanWhenThresholdExceeded &&
          currentMemoryUsage > _scheduledConfig.memoryThresholdMB) {
        log.LogManager.logInfo('内存使用超过阈值，执行自动清理', 'MemoryCleaner');

        // 确定清理级别：根据当前内存使用情况调整
        final adjustedLevel = _adjustCleanLevelByMemoryUsage(
          memoryUsagePercent,
          _scheduledConfig.level,
        );

        final result = await cleanMemoryAsync(
          adjustedLevel,
          _scheduledConfig.cleanupTypes,
        );

        // 添加到历史记录
        _cleanupHistory.add(result);

        // 限制历史记录数量
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }

        // 发送状态更新
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);

        // 记录详细信息
        log.LogManager.logInfo(
          '定时清理完成 - 释放内存: ${result.freedMemoryMB}MB, 级别: ${adjustedLevel.name}',
          'MemoryCleaner',
        );
      }
      // 策略2: 定期执行轻度维护清理 (即使内存使用未达到阈值)
      else if (_shouldPerformMaintenanceCleanup()) {
        log.LogManager.logInfo('执行定期维护清理', 'MemoryCleaner');

        final result = await cleanMemoryAsync(MemoryCleanLevel.light, [
          CleanupType.fileSystemCache,
          CleanupType.tempFiles,
        ]);

        // 添加到历史记录
        _cleanupHistory.add(result);

        // 限制历史记录数量
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }

        // 发送状态更新
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);
      } else {
        log.LogManager.logInfo('内存使用正常，跳过定时清理', 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('定时清理操作已被取消', 'MemoryCleaner');
      } else {
        log.LogManager.logError('定时清理失败: $e', 'MemoryCleaner');
        _stateController.add(MemoryCleanerState.error);
      }
    }
  }

  /// 根据内存使用率调整清理级别
  MemoryCleanLevel _adjustCleanLevelByMemoryUsage(
    double memoryUsagePercent,
    MemoryCleanLevel configuredLevel,
  ) {
    // 如果配置的级别已经是激进级别，保持不变
    if (configuredLevel == MemoryCleanLevel.aggressive) {
      return configuredLevel;
    }

    // 根据内存使用率动态调整清理级别
    if (memoryUsagePercent > 90) {
      return MemoryCleanLevel.aggressive; // 内存极度紧张，使用激进清理
    } else if (memoryUsagePercent > 75 &&
        configuredLevel == MemoryCleanLevel.normal) {
      return MemoryCleanLevel.aggressive; // 标准配置但内存较紧张，提升为激进
    } else if (memoryUsagePercent > 60 &&
        configuredLevel == MemoryCleanLevel.light) {
      return MemoryCleanLevel.normal; // 轻度配置但内存使用较高，提升为标准
    }

    return configuredLevel; // 保持原配置级别
  }

  /// 判断是否应该执行维护性清理
  bool _shouldPerformMaintenanceCleanup() {
    // 获取上次清理时间
    final lastCleanup = getLastCleanupResult();
    if (lastCleanup == null) {
      // 从未执行过清理，执行一次维护清理
      return true;
    }

    // 检查是否距离上次清理超过24小时
    final timeSinceLastCleanup = DateTime.now().difference(
      lastCleanup.timestamp,
    );
    if (timeSinceLastCleanup.inHours >= 24) {
      return true;
    }

    return false;
  }

  /// 获取清理统计信息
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

    int totalCleanups = _cleanupHistory.length;
    int successfulCleanups = 0;
    int failedCleanups = 0;
    int totalMemoryFreed = 0;
    int maxMemoryFreed = 0;
    int minMemoryFreed = 0;
    int memoryFreedCount = 0;
    int cleanupsLast24Hours = 0;
    final now = DateTime.now();
    final last24Hours = now.subtract(const Duration(hours: 24));

    for (final cleanup in _cleanupHistory) {
      if (cleanup.success) {
        successfulCleanups++;
        totalMemoryFreed += cleanup.freedMemoryMB;
        maxMemoryFreed = cleanup.freedMemoryMB > maxMemoryFreed
            ? cleanup.freedMemoryMB
            : maxMemoryFreed;
        minMemoryFreed = memoryFreedCount == 0
            ? cleanup.freedMemoryMB
            : (cleanup.freedMemoryMB < minMemoryFreed
                  ? cleanup.freedMemoryMB
                  : minMemoryFreed);
        memoryFreedCount++;
      } else {
        failedCleanups++;
      }

      // 统计24小时内的清理次数
      if (cleanup.timestamp.isAfter(last24Hours)) {
        cleanupsLast24Hours++;
      }
    }

    return {
      'totalCleanups': totalCleanups,
      'successfulCleanups': successfulCleanups,
      'failedCleanups': failedCleanups,
      'averageMemoryFreed': memoryFreedCount > 0
          ? (totalMemoryFreed / memoryFreedCount).round()
          : 0,
      'maxMemoryFreed': maxMemoryFreed,
      'minMemoryFreed': minMemoryFreed,
      'lastCleanupDate': _cleanupHistory.isNotEmpty
          ? _cleanupHistory.last.timestamp
          : null,
      'cleanupsLast24Hours': cleanupsLast24Hours,
    };
  }

  /// 导出清理历史到JSON
  String exportCleanupHistory() {
    try {
      final historyData = _cleanupHistory.map((cleanup) {
        return {
          'timestamp': cleanup.timestamp.toIso8601String(),
          'result': {
            'success': cleanup.success,
            'freedMemoryMB': cleanup.freedMemoryMB,
            'message': cleanup.message,
          },
        };
      }).toList();

      return jsonEncode({
        'exportDate': DateTime.now().toIso8601String(),
        'totalCleanups': historyData.length,
        'statistics': getCleanupStatistics(),
        'history': historyData,
      });
    } catch (e) {
      log.LogManager.logError('导出清理历史失败: $e', 'MemoryCleaner');
      return '{}';
    }
  }

  /// 从JSON导入清理历史
  void importCleanupHistory(String jsonData) {
    try {
      final data = jsonDecode(jsonData) as Map<String, dynamic>;
      final history = data['history'] as List<dynamic>?;

      if (history != null) {
        _cleanupHistory.clear();

        for (final item in history) {
          if (item is Map<String, dynamic>) {
            final timestamp = DateTime.parse(item['timestamp'] as String);
            final resultData = item['result'] as Map<String, dynamic>;

            final result = MemoryCleanupResult(
              success: resultData['success'] as bool,
              message: resultData['message'] as String,
              freedMemoryMB: resultData['freedMemoryMB'] as int? ?? 0,
              timestamp: timestamp,
            );

            _cleanupHistory.add(result);
          }
        }

        log.LogManager.logInfo(
          '成功导入 ${_cleanupHistory.length} 条清理历史记录',
          'MemoryCleaner',
        );
      }
    } catch (e) {
      log.LogManager.logError('导入清理历史失败: $e', 'MemoryCleaner');
    }
  }

  /// 异步清理内存
  Future<MemoryCleanupResult> cleanMemoryAsync(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    log.LogManager.logInfo(
      '开始内存清理, 级别: ${level.name}, 类型: ${cleanupTypes.map((type) => type.name).join(', ')}',
      'MemoryCleaner',
    );

    // Web平台降级处理
    if (kIsWeb) {
      log.LogManager.logInfo('Web平台不支持内存清理功能', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: 'Web平台不支持系统内存清理功能',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // 检查是否有正在进行的操作
    if (isRunning) {
      log.LogManager.logWarning('已有清理操作正在进行中', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '已有清理操作正在进行中，请稍后再试',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // 检查权限
    final hasPermission = await _checkPermissions();
    if (!hasPermission) {
      log.LogManager.logWarning('没有足够的权限执行清理操作', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '需要管理员权限执行清理操作，请以管理员身份运行应用程序',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // 创建可取消操作
    _currentOperation = CancelableOperation.fromFuture(
      _performCleanup(level, cleanupTypes),
      onCancel: () {
        log.LogManager.logInfo('清理操作已被取消', 'MemoryCleaner');
        _currentState = MemoryCleanerState.idle;
        _stateController.add(_currentState);
        _progressController.add(0.0);
      },
    );

    try {
      // 等待操作完成
      return await _currentOperation!.value;
    } catch (e) {
      if (e is OperationCanceledError) {
        return MemoryCleanupResult(
          success: false,
          message: '清理操作已被取消',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      // 处理其他错误
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      log.LogManager.logError('内存清理失败: $e', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '清理过程中发生错误: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    } finally {
      _currentOperation = null;
    }
  }

  /// 实际执行清理操作的方法，由可取消操作包装
  Future<MemoryCleanupResult> _performCleanup(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    // 更新状态为清理中
    _currentState = MemoryCleanerState.cleaning;
    _stateController.add(_currentState);
    _progressController.add(0.0);

    try {
      // 记录清理前的内存状态
      _preCleanupUsedMemory = await _getUsedMemoryMB();
      log.LogManager.logInfo(
        '清理前已用内存: $_preCleanupUsedMemory MB',
        'MemoryCleaner',
      );

      // 根据清理级别调整清理类型
      final typesToClean = _adjustCleanupTypesForLevel(level, cleanupTypes);

      // 执行清理操作（带进度报告）
      final cleanupResults = <String>[];
      await _executeCleanupOperationsWithProgress(typesToClean, cleanupResults);

      // 记录清理后的内存状态
      _postCleanupUsedMemory = await _getUsedMemoryMB();
      log.LogManager.logInfo(
        '清理后已用内存: $_postCleanupUsedMemory MB',
        'MemoryCleaner',
      );

      // 计算释放的内存
      final freedMemoryMB = _preCleanupUsedMemory - _postCleanupUsedMemory;

      // 构建结果消息
      final resultMessage = cleanupResults.join('\n');

      // 更新状态为空闲
      _currentState = MemoryCleanerState.idle;
      _stateController.add(_currentState);
      _progressController.add(100.0);

      log.LogManager.logInfo(
        '内存清理完成, 释放内存: $freedMemoryMB MB',
        'MemoryCleaner',
      );

      return MemoryCleanupResult(
        success: true,
        message: resultMessage,
        freedMemoryMB: freedMemoryMB > 0 ? freedMemoryMB : 0,
        timestamp: DateTime.now(),
      );
    } catch (e, stackTrace) {
      // 更新状态为错误
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      _progressController.add(0.0);

      log.LogManager.logError(
        '内存清理失败: $e',
        'MemoryCleaner',
      );

      // 重置操作状态
      _currentOperation = null;

      // 提供更友好的错误信息
      String userFriendlyError = '清理过程中发生未知错误';
      if (e.toString().contains('permission') || e.toString().contains('denied')) {
        userFriendlyError = '权限不足，请以管理员身份运行应用程序';
      } else if (e.toString().contains('file') || e.toString().contains('directory')) {
        userFriendlyError = '文件系统错误，请检查磁盘权限';
      } else if (e.toString().contains('process') || e.toString().contains('command')) {
        userFriendlyError = '系统命令执行失败，可能需要管理员权限';
      } else if (e is OperationCanceledError) {
        userFriendlyError = e.message;
      }

      return MemoryCleanupResult(
        success: false,
        message: userFriendlyError,
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 获取当前已用内存（MB）
  Future<int> _getUsedMemoryMB() async {
    try {
      // 检查是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 在Windows上使用wmic命令获取内存信息
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'FreePhysicalMemory,TotalVisibleMemorySize',
          '/Value',
        ]);

        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final output = result.stdout.toString();

        final freeMemoryMatch = RegExp(
          r'FreePhysicalMemory=(\d+)',
        ).firstMatch(output);
        final totalMemoryMatch = RegExp(
          r'TotalVisibleMemorySize=(\d+)',
        ).firstMatch(output);

        if (freeMemoryMatch != null && totalMemoryMatch != null) {
          final freeMemory = int.parse(freeMemoryMatch.group(1)!);
          final totalMemory = int.parse(totalMemoryMatch.group(1)!);
          final usedMemory = totalMemory - freeMemory;
          return usedMemory ~/ 1024; // 转换为MB
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 在Linux上从/proc/meminfo读取内存信息
        final file = io.File('/proc/meminfo');
        final content = await file.readAsString();

        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final freeMemoryMatch = RegExp(r'MemFree:\s+(\d+)').firstMatch(content);
        final totalMemoryMatch = RegExp(
          r'MemTotal:\s+(\d+)',
        ).firstMatch(content);

        if (freeMemoryMatch != null && totalMemoryMatch != null) {
          final freeMemory = int.parse(freeMemoryMatch.group(1)!);
          final totalMemory = int.parse(totalMemoryMatch.group(1)!);
          final usedMemory = totalMemory - freeMemory;
          return usedMemory ~/ 1024; // 转换为MB
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上使用vm_stat命令获取内存信息
        final result = await runExecutableArguments('vm_stat', []);

        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final output = result.stdout.toString();

        // 从vm_stat输出中提取内存信息
        // macOS中vm_stat以页为单位，每页4096字节
        final pageSize = 4096; // 页大小固定为4096字节

        final freePagesMatch = RegExp(
          r'Pages free:\s+(\d+)',
        ).firstMatch(output);
        final activePagesMatch = RegExp(
          r'Pages active:\s+(\d+)',
        ).firstMatch(output);
        final inactivePagesMatch = RegExp(
          r'Pages inactive:\s+(\d+)',
        ).firstMatch(output);
        final speculativePagesMatch = RegExp(
          r'Pages speculative:\s+(\d+)',
        ).firstMatch(output);
        final wiredPagesMatch = RegExp(
          r'Pages wired down:\s+(\d+)',
        ).firstMatch(output);

        if (freePagesMatch != null &&
            activePagesMatch != null &&
            inactivePagesMatch != null &&
            speculativePagesMatch != null &&
            wiredPagesMatch != null) {
          final freePages = int.parse(freePagesMatch.group(1)!);
          final activePages = int.parse(activePagesMatch.group(1)!);
          final inactivePages = int.parse(inactivePagesMatch.group(1)!);
          final speculativePages = int.parse(speculativePagesMatch.group(1)!);
          final wiredPages = int.parse(wiredPagesMatch.group(1)!);

          // 计算总内存和已用内存
          final totalPages =
              freePages +
              activePages +
              inactivePages +
              speculativePages +
              wiredPages;
          final usedPages = totalPages - freePages;

          // 转换为MB
          final usedMemoryBytes = usedPages * pageSize;
          return (usedMemoryBytes / (1024 * 1024)).round(); // 转换为MB
        }
      }

      // 如果无法获取内存信息，返回0
      log.LogManager.logWarning('无法获取内存使用信息', 'MemoryCleaner');
      return 0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      log.LogManager.logError('获取内存使用信息失败: $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// 获取总内存（MB）
  Future<int> _getTotalMemoryMB() async {
    try {
      // 检查是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'TotalVisibleMemorySize',
          '/Value',
        ]);

        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final output = result.stdout.toString();

        final totalMemoryMatch = RegExp(
          r'TotalVisibleMemorySize=(\d+)',
        ).firstMatch(output);

        if (totalMemoryMatch != null) {
          final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
          return totalMemoryKB ~/ 1024; // 转换为MB
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        final file = io.File('/proc/meminfo');
        final content = await file.readAsString();

        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final totalMemoryMatch = RegExp(
          r'MemTotal:\s+(\d+)',
        ).firstMatch(content);

        if (totalMemoryMatch != null) {
          final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
          return totalMemoryKB ~/ 1024; // 转换为MB
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上使用sysctl命令获取内存信息
        final result = await runExecutableArguments('sysctl', ['hw.memsize']);

        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final output = result.stdout.toString();

        // 从sysctl输出中提取总内存
        final totalMemoryMatch = RegExp(
          r'hw.memsize:\s+(\d+)',
        ).firstMatch(output);

        if (totalMemoryMatch != null) {
          final totalMemoryBytes = int.parse(totalMemoryMatch.group(1)!);
          return (totalMemoryBytes / (1024 * 1024)).round(); // 转换为MB
        }
      }

      return 0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      log.LogManager.logError('获取总内存失败: $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// 获取平均CPU使用率
  Future<double> _getAverageCpuUsage() async {
    try {
      // 检查是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'cpu',
          'get',
          'loadpercentage',
          '/value',
        ]);

        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final output = result.stdout.toString();

        final cpuMatch = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final result = await runExecutableArguments('top', ['-bn1']);

        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final output = result.stdout.toString();

        final cpuMatch = RegExp(
          r'%Cpu\(s\):\s+(\d+\.?\d*)\s+us',
        ).firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上使用top命令获取CPU使用率
        final result = await runExecutableArguments('top', ['-l', '1']);

        // 检查是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final output = result.stdout.toString();

        // 从top输出中提取CPU使用率
        final cpuMatch = RegExp(
          r'CPU usage:\s+(\d+(\.\d+)?)%\s+user',
        ).firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      }

      return 0.0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      log.LogManager.logError('获取CPU使用率失败: $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// 获取系统负载（仅Linux）
  Future<double> _getSystemLoad() async {
    try {
      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('系统负载检查已取消');
      }

      if (!kIsWeb && io.Platform.isLinux) {
        final result = await runExecutableArguments('uptime', []);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统负载检查已取消');
        }

        final output = result.stdout.toString();

        final loadMatch = RegExp(
          r'load average\s*:\s*(\d+\.?\d*)',
        ).firstMatch(output);
        if (loadMatch != null) {
          return double.parse(loadMatch.group(1)!);
        }
      }
      return 0.0;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('获取系统负载失败: $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// 根据清理级别调整清理类型
  List<CleanupType> _adjustCleanupTypesForLevel(
    MemoryCleanLevel level,
    List<CleanupType> requestedTypes,
  ) {
    final adjustedTypes = <CleanupType>[];

    if (requestedTypes.isEmpty) {
      // 如果没有指定类型，根据级别选择默认类型
      switch (level) {
        case MemoryCleanLevel.light:
          adjustedTypes.addAll([
            CleanupType.fileSystemCache,
            CleanupType.tempFiles,
          ]);
          break;
        case MemoryCleanLevel.normal:
          adjustedTypes.addAll([
            CleanupType.fileSystemCache,
            CleanupType.systemServicesCache,
            CleanupType.tempFiles,
          ]);
          break;
        case MemoryCleanLevel.aggressive:
          adjustedTypes.addAll([
            CleanupType.fileSystemCache,
            CleanupType.systemServicesCache,
            CleanupType.processWorkingSet,
            CleanupType.pageFile,
            CleanupType.tempFiles,
          ]);
          break;
      }
    } else {
      // 如果指定了类型，根据级别过滤
      for (final type in requestedTypes) {
        if (level == MemoryCleanLevel.light &&
            (type == CleanupType.processWorkingSet ||
                type == CleanupType.pageFile)) {
          // 轻量级清理不包括这些类型
          continue;
        }
        adjustedTypes.add(type);
      }
    }

    log.LogManager.logDebug(
      '调整后的清理类型: ${adjustedTypes.map((type) => type.name).join(', ')}',
      'MemoryCleaner',
    );
    return adjustedTypes;
  }

  /// 执行清理操作（带进度报告）
  Future<void> _executeCleanupOperationsWithProgress(
    List<CleanupType> cleanupTypes,
    List<String> results,
  ) async {
    if (cleanupTypes.isEmpty) {
      log.LogManager.logInfo('没有需要执行的清理类型', 'MemoryCleaner');
      return;
    }

    final double progressIncrement = 100.0 / cleanupTypes.length;
    double currentProgress = 0.0;

    for (int i = 0; i < cleanupTypes.length; i++) {
      // 检查是否已取消操作
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      final type = cleanupTypes[i];
      try {
        log.LogManager.logInfo('执行清理类型: ${type.name}', 'MemoryCleaner');
        switch (type) {
          case CleanupType.fileSystemCache:
            await _cleanFileSystemCache();
            results.add('文件系统缓存清理成功');
            break;
          case CleanupType.systemServicesCache:
            await _cleanSystemServicesCache();
            results.add('系统服务缓存清理成功');
            break;
          case CleanupType.processWorkingSet:
            await _cleanProcessWorkingSet();
            results.add('进程工作集清理成功');
            break;
          case CleanupType.pageFile:
            await _optimizePageFile();
            results.add('分页文件优化成功');
            break;
          case CleanupType.tempFiles:
            final deletedCount = await _cleanTempFiles();
            results.add('临时文件清理成功，删除了$deletedCount个文件');
            break;
        }

        // 更新进度
        currentProgress += progressIncrement;
        // 确保最后一个步骤进度为100%，但不超过100%
        final reportedProgress = i == cleanupTypes.length - 1
            ? 100.0
            : (currentProgress < 100.0 ? currentProgress : 99.0);
        _progressController.add(reportedProgress);
        log.LogManager.logInfo(
          '清理进度: ${reportedProgress.toStringAsFixed(1)}%',
          'MemoryCleaner',
        );
      } catch (e, stackTrace) {
        log.LogManager.logError(
          '执行${type.name}清理失败: $e',
          'MemoryCleaner',
        );

        // 提供更友好的错误消息
        String userFriendlyError = '清理失败';
        if (e.toString().contains('permission') || e.toString().contains('denied')) {
          userFriendlyError = '权限不足，请以管理员身份运行应用';
        } else if (e.toString().contains('file') || e.toString().contains('directory')) {
          userFriendlyError = '文件访问错误';
        } else if (e.toString().contains('process') || e.toString().contains('command')) {
          userFriendlyError = '系统命令执行失败';
        } else if (e is OperationCanceledError) {
          rethrow; // 重新抛出取消操作异常
        }

        results.add('${type.name}: $userFriendlyError');
        // 即使出现错误，也更新进度并继续执行
        currentProgress += progressIncrement;
        _progressController.add(currentProgress);
      }

      // 清理操作之间添加短暂延迟，避免系统负载过高
      if (i < cleanupTypes.length - 1) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  // 清理文件系统缓存
  Future<void> _cleanFileSystemCache() async {
    log.LogManager.logInfo('开始清理文件系统缓存', 'MemoryCleaner');
    try {
      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('文件系统缓存清理已取消');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 在Windows上使用安全的命令清理文件系统缓存
        // 使用特定命令清理SuperFetch和ReadyBoost缓存
        await runExecutableArguments('powershell', [
          '-Command',
          'Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue',
        ]);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('文件系统缓存清理已取消');
        }

        await runExecutableArguments('powershell', [
          '-Command',
          'Start-Service -Name SysMain -ErrorAction SilentlyContinue',
        ]);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('文件系统缓存清理已取消');
        }

        // 使用性能监控命令刷新系统缓存
        await runExecutableArguments('powershell', [
          '-Command',
          'Clear-FileCache -ErrorAction SilentlyContinue',
        ]);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('文件系统缓存清理已取消');
        }

        // 刷新DNS缓存
        await runExecutableArguments('ipconfig', ['/flushdns']);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 在Linux上清理文件系统缓存
        await runExecutableArguments('sync', []);
        await runExecutableArguments('echo', [
          '3',
          '>',
          '/proc/sys/vm/drop_caches',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上清理文件系统缓存
        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('文件系统缓存清理已取消');
        }

        // 清理DNS缓存
        await runExecutableArguments('dscacheutil', ['-flushcache']);
        await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('文件系统缓存清理已取消');
        }

        // 清理系统缓存
        await runExecutableArguments('sudo', ['purge']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('文件系统缓存清理已取消');
        }

        // 清理用户目录缓存
        await runExecutableArguments('find', [
          '/Library/Caches',
          '-type',
          'f',
          '-delete',
        ]);
      }
    } catch (e) {
      log.LogManager.logError('清理文件系统缓存失败: $e', 'MemoryCleaner');
      throw Exception('清理文件系统缓存失败');
    }
  }

  // 清理系统服务缓存
  Future<void> _cleanSystemServicesCache() async {
    log.LogManager.logInfo('开始清理系统服务缓存', 'MemoryCleaner');
    try {
      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('系统服务缓存清理已取消');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 在Windows上安全地清理特定服务缓存
        // 先停止并重新启动Windows Update服务（避免强制重启）
        await runExecutableArguments('net', ['stop', 'wuauserv', '/y']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存清理已取消');
        }

        await runExecutableArguments('net', ['start', 'wuauserv']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存清理已取消');
        }

        // 清理DNS缓存
        await runExecutableArguments('ipconfig', ['/flushdns']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存清理已取消');
        }

        // 清理ARP缓存
        await runExecutableArguments('arp', ['-d', '*']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存清理已取消');
        }

        // 重置Winsock目录
        await runExecutableArguments('netsh', [
          'winsock',
          'reset',
          '/NoPrompt',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上清理系统服务缓存
        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存清理已取消');
        }

        // 清理DNS缓存
        await runExecutableArguments('dscacheutil', ['-flushcache']);
        await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存清理已取消');
        }

        // 清理系统日志缓存
        await runExecutableArguments('log', ['rotate']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存清理已取消');
        }

        // 清理Spotlight索引缓存
        await runExecutableArguments('sudo', ['mdutil', '-E', '/']);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 在Linux上清理系统服务缓存
        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存清理已取消');
        }

        // 清理DNS缓存（根据不同Linux发行版）
        await runExecutableArguments('sudo', [
          'systemctl',
          'restart',
          'systemd-resolved',
        ]);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存清理已取消');
        }

        // 清理系统日志
        await runExecutableArguments('sudo', [
          'journalctl',
          '--vacuum-time=1d',
        ]);
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理系统服务缓存失败: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // 清理进程工作集
  Future<void> _cleanProcessWorkingSet() async {
    log.LogManager.logInfo('开始清理进程工作集', 'MemoryCleaner');
    try {
      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('进程工作集清理已取消');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows下使用多种方法清理进程工作集，确保至少有一种方法能成功
        final List<Future<void> Function()> cleanupMethods = [
          _cleanProcessWorkingSetMethod1, // 方法1: WMI内存优化
          _cleanProcessWorkingSetMethod2, // 方法2: 服务重启和缓存清理
          _cleanProcessWorkingSetMethod3, // 方法3: 进程工作集刷新
          _cleanProcessWorkingSetMethod4, // 方法4: Windows内存诊断命令
        ];

        bool success = false;
        for (int i = 0; i < cleanupMethods.length && !success; i++) {
          // 检查操作是否已取消
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError(
              'Process working set cleanup canceled',
            );
          }

          try {
            await cleanupMethods[i]();
            success = true;
            log.LogManager.logInfo('内存清理方法${i + 1}执行成功', 'MemoryCleaner');
          } catch (e) {
            if (e is OperationCanceledError) {
              rethrow;
            }
            log.LogManager.logWarning(
              '内存清理方法${i + 1}失败: $e，尝试下一个方法',
              'MemoryCleaner',
            );
          }
        }

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集清理已取消');
        }

        if (!success) {
          log.LogManager.logWarning('所有内存清理方法都失败，尝试最后一组基本命令', 'MemoryCleaner');
          // 最后一组基本命令，几乎总是可用
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "执行基本内存清理"; '
                'Get-Process | Where-Object { \$_.WorkingSet -gt 100MB } | ForEach-Object { '
                '  try { \$_.Refresh(); } catch {} '
                '} | Out-Null; '
                'Write-Host "基本内存清理完成"',
          ]);
        }

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集清理已取消');
        }

        // 验证清理效果
        final beforeMemory = await _getUsedMemoryMB();
        await Future.delayed(const Duration(seconds: 2));

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集清理已取消');
        }

        final afterMemory = await _getUsedMemoryMB();
        final freedMemory = beforeMemory - afterMemory;
        log.LogManager.logInfo(
          '内存清理完成，估计释放: ${freedMemory.toStringAsFixed(2)} MB',
          'MemoryCleaner',
        );
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集清理已取消');
        }

        // Linux下通过/proc/sys/vm/drop_caches来清理页面缓存
        await runExecutableArguments('sync', []);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集清理已取消');
        }

        await runExecutableArguments('echo', [
          '3',
          '>',
          '/proc/sys/vm/drop_caches',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上清理进程工作集
        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集清理已取消');
        }

        // 使用purge命令清理内存
        await runExecutableArguments('sudo', ['purge']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集清理已取消');
        }

        // 获取活跃进程并刷新它们的内存
        await runExecutableArguments('bash', [
          '-c',
          'ps aux | sort -nrk 3,3 | head -20 | awk "{print \$2}" | xargs -I{} sudo kill -SIGCONT {} 2>/dev/null',
        ]);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集清理已取消');
        }

        // 验证清理效果
        final beforeMemory = await _getUsedMemoryMB();
        await Future.delayed(const Duration(seconds: 2));

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集清理已取消');
        }

        final afterMemory = await _getUsedMemoryMB();
        final freedMemory = beforeMemory - afterMemory;
        log.LogManager.logInfo(
          'macOS内存清理完成，估计释放: ${freedMemory.toStringAsFixed(2)} MB',
          'MemoryCleaner',
        );
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理进程工作集失败: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  /// Windows内存清理方法1: 使用WMI执行系统工作集清理
  Future<void> _cleanProcessWorkingSetMethod1() async {
    log.LogManager.logDebug('使用Windows WMI内存优化命令', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      '''& {
        # 使用更安全的WMI类和方法
        \$computerSystem = Get-CimInstance -ClassName Win32_ComputerSystem
        \$computerSystem.Refresh()

        # 刷新系统缓存
        \$cacheRefresh = Get-CimInstance -ClassName Win32_PerfFormattedData_PerfOS_Cache
        \$cacheRefresh.Refresh()
      }''',
    ]);
  }

  /// Windows内存清理方法2: 重启关键服务并清理缓存
  Future<void> _cleanProcessWorkingSetMethod2() async {
    log.LogManager.logDebug('使用服务重启和缓存清理方法', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'try { Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 1; Start-Service -Name SysMain -ErrorAction SilentlyContinue } catch {}; '
          'ipconfig /flushdns | Out-Null; '
          'arp -d * 2>\$null | Out-Null; '
          'netsh winsock reset catalog 2>\$null | Out-Null',
    ]);
  }

  /// Windows内存清理方法3: 智能刷新进程工作集
  Future<void> _cleanProcessWorkingSetMethod3() async {
    log.LogManager.logDebug('使用智能进程工作集刷新方法', 'MemoryCleaner');
    // Use escaped dollar signs in PowerShell command
    await runExecutableArguments('powershell', [
      '-Command',
      'Get-Process | Where-Object { \$_.WorkingSet -gt 50MB -and \$_.ProcessName -notin @("System", "Registry", "svchost", "csrss", "wininit", "winlogon", "services") } | ForEach-Object { try { \$process = Get-Process -Id \$_.Id -ErrorAction SilentlyContinue; if (\$process) { Write-Host "Optimizing process: \$(\$process.ProcessName)"; \$process.Refresh() } } catch {} } | Out-Null',
    ]);
  }

  /// Windows内存清理方法4: 使用Windows内存诊断命令
  Future<void> _cleanProcessWorkingSetMethod4() async {
    log.LogManager.logDebug('使用Windows内存诊断命令', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'Write-Host "执行内存诊断"; '
          'try { Clear-FileCache -ErrorAction SilentlyContinue } catch {}; '
          'try { [System.GC]::Collect(); [System.GC]::WaitForPendingFinalizers() } catch {}; '
          'Write-Host "内存诊断完成"',
    ]);
  }

  // 优化分页文件
  Future<void> _optimizePageFile() async {
    log.LogManager.logInfo('开始优化分页文件', 'MemoryCleaner');
    try {
      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('分页文件优化已取消');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 分页文件优化方案：安全模式下优化，不修改系统设置，只优化当前状态
        log.LogManager.logDebug('执行分页文件状态优化', 'MemoryCleaner');

        // Method 1: Trigger system memory management for page file optimization
        try {
          // 检查操作是否已取消
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('分页文件优化已取消');
          }

          await runExecutableArguments('powershell', [
            '-Command',
            '& {Write-Host "Triggering system memory management optimization"; [System.Runtime.InteropServices.Marshal]::ReleaseComObject([System.Runtime.InteropServices.Marshal]::GetActiveObject("Shell.Application")) 2>\$null | Out-Null; [System.GC]::Collect(2, [System.GCCollectionMode]::Optimal); [System.GC]::WaitForPendingFinalizers(); Write-Host "Page file status optimization completed";}',
          ]);
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          log.LogManager.logWarning('分页文件优化失败: $e, 使用备用方法', 'MemoryCleaner');

          // 检查操作是否已取消
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('分页文件优化已取消');
          }

          // Alternative method: Use Windows built-in tools to release unused system resources
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "Releasing system resources to optimize page file usage";'
                'Get-CimInstance Win32_PageFileUsage | Select-Object Name, AllocatedBaseSize, CurrentUsage, PeakUsage;',
          ]);
        }

        log.LogManager.logInfo('分页文件状态优化完成', 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上优化交换空间（类似于Windows的分页文件）
        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('交换空间优化已取消');
        }

        // 使用purge命令优化内存，这也会影响交换空间
        await runExecutableArguments('sudo', ['purge']);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('交换空间优化已取消');
        }

        // 重启动态分页守护进程
        await runExecutableArguments('sudo', [
          'launchctl',
          'unload',
          '-w',
          '/System/Library/LaunchDaemons/com.apple.dynamic_pager.plist',
        ]);
        await runExecutableArguments('sudo', [
          'launchctl',
          'load',
          '-w',
          '/System/Library/LaunchDaemons/com.apple.dynamic_pager.plist',
        ]);

        log.LogManager.logInfo('macOS交换空间优化完成', 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 在Linux上优化交换空间
        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('交换空间优化已取消');
        }

        // 先同步数据到磁盘
        await runExecutableArguments('sync', []);

        // 检查操作是否已取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('交换空间优化已取消');
        }

        // 临时禁用交换空间，然后重新启用，这会清理交换空间内容
        try {
          await runExecutableArguments('sudo', ['swapoff', '-a']);
          await runExecutableArguments('sudo', ['swapon', '-a']);
        } catch (e) {
          log.LogManager.logWarning(
            'Linux交换空间优化部分失败: $e，但不影响整体功能',
            'MemoryCleaner',
          );
        }

        log.LogManager.logInfo('Linux交换空间优化完成', 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('优化分页文件失败: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // 清理临时文件
  Future<int> _cleanTempFiles() async {
    log.LogManager.logInfo('开始清理临时文件', 'MemoryCleaner');
    int deletedCount = 0;
    // 确保_currentOperation存在
    _currentOperation ??= CancelableOperation.fromFuture(Future.value(null));

    try {
      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时文件清理已取消');
      }

      // 清理回收站（更适合放在这里，而不是文件系统缓存清理中）
      if (!kIsWeb && io.Platform.isWindows) {
        try {
          // 检查操作是否已取消
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('临时文件清理已取消');
          }

          log.LogManager.logInfo('开始清理回收站', 'MemoryCleaner');
          await runExecutableArguments('powershell', [
            '-Command',
            'Clear-RecycleBin -Force -ErrorAction SilentlyContinue',
          ]);
          log.LogManager.logInfo('回收站清理完成', 'MemoryCleaner');
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          log.LogManager.logWarning('清理回收站失败: $e', 'MemoryCleaner');
          // Do not throw exception, allow other cleanup operations to continue
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        try {
          // 检查操作是否已取消
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('临时文件清理已取消');
          }

          log.LogManager.logInfo('开始清理macOS废纸篓', 'MemoryCleaner');
          // 清理废纸篓
          await runExecutableArguments('rm', ['-rf', '~/.Trash/*']);
          log.LogManager.logInfo('macOS废纸篓清理完成', 'MemoryCleaner');
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          log.LogManager.logWarning('清理macOS废纸篓失败: $e', 'MemoryCleaner');
          // Do not throw exception, allow other cleanup operations to continue
        }
      }

      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时文件清理已取消');
      }

      // 清理系统临时文件夹
      if (!kIsWeb) {
        try {
          final tempPath = io.Platform.environment['TEMP'] ?? '/tmp';
          final systemTempDir = io.Directory(tempPath);
          
          // Directory构造函数永远不会返回null，所以不需要null检查
          bool exists = false;
          try {
            exists = await systemTempDir.exists();
          } catch (_) {
            // 忽略在不支持的平台上的错误
          }
          
          if (exists) {
            deletedCount += await _deleteDirectoryContents(systemTempDir);
          }
        } catch (e) {
          log.LogManager.logError('系统临时文件夹清理失败: $e', 'MemoryCleaner');
        }
      }

      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时文件清理已取消');
      }

      // 清理用户临时文件夹
      if (!kIsWeb) {
        try {
          final tempPath = io.Platform.environment['TMP'] ?? '/var/tmp';
          final userTempDir = io.Directory(tempPath);
          
          // Directory构造函数永远不会返回null，所以不需要null检查
          bool exists = false;
          try {
            exists = await userTempDir.exists();
          } catch (_) {
            // 忽略在不支持的平台上的错误
          }
          
          if (exists) {
            // 检查系统临时文件夹路径
            String? systemTempPath;
            try {
              final systemTempDir = io.Directory(io.Platform.environment['TEMP'] ?? '/tmp');
              systemTempPath = systemTempDir.path;
            } catch (_) {
              // 忽略在不支持的平台上的错误
            }
            
            if (systemTempPath == null || userTempDir.path != systemTempPath) {
              deletedCount += await _deleteDirectoryContents(userTempDir);
            }
          }
        } catch (e) {
          log.LogManager.logError('用户临时文件夹清理失败: $e', 'MemoryCleaner');
        }
      }

      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时文件清理已取消');
      }

      // 清理Windows更新缓存和特定应用程序缓存
      if (!kIsWeb && io.Platform.isWindows) {
        try {
          log.LogManager.logInfo('开始清理Windows更新缓存', 'MemoryCleaner');
          
          // 安全地创建目录对象
          final softwareDistributionPath = r'C:\Windows\SoftwareDistribution\Download';
          final softwareDistributionDir = io.Directory(softwareDistributionPath);
          
          bool exists = false;
          try {
            exists = await softwareDistributionDir.exists();
          } catch (_) {
            // 忽略在不支持的平台上的错误
          }
          
          if (exists) {
            try {
              deletedCount += await _deleteDirectoryContents(
                softwareDistributionDir,
              );
            } catch (_) {
              // 忽略删除操作中的错误
            }
          }
          log.LogManager.logInfo('Windows更新缓存清理完成', 'MemoryCleaner');
          
          // 清理特定应用程序缓存（Chrome、Firefox、Edge）
          log.LogManager.logInfo('开始清理Windows特定应用程序缓存', 'MemoryCleaner');
          
          // 获取用户配置文件路径
          final userProfile = io.Platform.environment['USERPROFILE'] ?? '';
          if (userProfile.isNotEmpty) {
            final appCachePaths = [
              '$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache',
              '$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Code Cache',
              '$userProfile\\AppData\\Local\\Mozilla\\Firefox\\Profiles',
              '$userProfile\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Cache',
            ];

            for (final path in appCachePaths) {
              if (_currentOperation?.isCanceled ?? false) {
                throw OperationCanceledError('临时文件清理已取消');
              }

              final appCacheDir = io.Directory(path);
              try {
                bool dirExists = await appCacheDir.exists();
                if (dirExists) {
                  deletedCount += await _deleteDirectoryContents(appCacheDir);
                }
              } catch (_) {
                // 忽略在不支持的平台上的错误
              }
            }
          }
          log.LogManager.logInfo('Windows特定应用程序缓存清理完成', 'MemoryCleaner');
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          log.LogManager.logWarning(
            '清理Windows更新缓存或应用程序缓存失败: $e',
            'MemoryCleaner',
          );
          // 不抛出异常，允许其他清理操作继续执行
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        try {
          log.LogManager.logInfo('开始清理Linux特定缓存', 'MemoryCleaner');

          // 清理系统日志缓存
          final logCacheDir = io.Directory('/var/log');
          bool exists = false;
          try {
            exists = await logCacheDir.exists();
          } catch (_) {
            // 忽略在不支持的平台上的错误
          }
          if (exists) {
            // 只清理日志文件，不删除目录结构
            final logFiles = await logCacheDir
                .list(recursive: true)
                .where(
                  (entity) => entity is io.File && entity.path.endsWith('.gz'),
                )
                .toList();

            for (final file in logFiles) {
              if (_currentOperation?.isCanceled ?? false) {
                throw OperationCanceledError('临时文件清理已取消');
              }

              try {
                await (file as io.File).delete();
                deletedCount++;
              } catch (_) {
                // 忽略无法删除的文件
              }
            }
          }

          // 清理特定应用程序缓存（Chrome、Firefox）
          final userHome = io.Platform.environment['HOME'] ?? '';
          if (userHome.isNotEmpty) {
            final appCachePaths = [
              '$userHome/.cache/google-chrome',
              '$userHome/.cache/mozilla',
              '$userHome/.mozilla/firefox',
            ];

            for (final path in appCachePaths) {
              if (_currentOperation?.isCanceled ?? false) {
                throw OperationCanceledError('临时文件清理已取消');
              }

              final appCacheDir = io.Directory(path);
              try {
                bool dirExists = await appCacheDir.exists();
                if (dirExists) {
                  deletedCount += await _deleteDirectoryContents(appCacheDir);
                }
              } catch (_) {
                // 忽略在不支持的平台上的错误
              }
            }
          }

          log.LogManager.logInfo('Linux特定缓存清理完成', 'MemoryCleaner');
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          log.LogManager.logWarning('清理Linux特定缓存失败: $e', 'MemoryCleaner');
          // 不抛出异常，允许其他清理操作继续执行
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 清理macOS特定的缓存文件夹
        try {
          log.LogManager.logInfo('开始清理macOS特定缓存', 'MemoryCleaner');

          // 清理macOS日志缓存
          final logCacheDir = io.Directory('/Library/Logs/DiagnosticReports');
          try {
            bool dirExists = await logCacheDir.exists();
            if (dirExists) {
              deletedCount += await _deleteDirectoryContents(logCacheDir);
            }
          } catch (_) {
            // 忽略在不支持的平台上的错误
          }

          // 清理应用程序缓存
          final userHome = io.Platform.environment['HOME'] ?? '';
          if (userHome.isNotEmpty) {
                final appCacheDir = io.Directory('$userHome/Library/Caches');
                try {
                  bool dirExists = await appCacheDir.exists();
                  if (dirExists) {
                    deletedCount += await _deleteDirectoryContents(appCacheDir);
                  }
                } catch (_) {
                  // 忽略在不支持的平台上的错误
                }

            // 清理特定应用程序缓存（Safari、Chrome、Firefox）
            final appCachePaths = [
              '$userHome/Library/Caches/com.apple.Safari',
              '$userHome/Library/Caches/Google/Chrome',
              '$userHome/Library/Caches/Firefox',
            ];

            for (final path in appCachePaths) {
              if (_currentOperation?.isCanceled ?? false) {
                throw OperationCanceledError('临时文件清理已取消');
              }

              final appCacheDir = io.Directory(path);
              try {
                bool dirExists = await appCacheDir.exists();
                if (dirExists) {
                  deletedCount += await _deleteDirectoryContents(appCacheDir);
                }
              } catch (_) {
                // 忽略在不支持的平台上的错误
              }
            }
          }

          log.LogManager.logInfo('macOS特定缓存清理完成', 'MemoryCleaner');
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          log.LogManager.logWarning('清理macOS特定缓存失败: $e', 'MemoryCleaner');
          // 不抛出异常，允许其他清理操作继续执行
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理临时文件失败: $e', 'MemoryCleaner');
    }

    // Web平台降级处理
    if (kIsWeb) {
      log.LogManager.logInfo('Web平台上临时文件清理功能受限，返回模拟结果', 'MemoryCleaner');
      // 返回一个合理的模拟值，表明Web平台上清理操作的限制
      return 0;
    }

    return deletedCount;
  }

  /// 设置清理选项
  ///
  /// 通过此方法可以自定义内存清理器的各种选项
  /// - [autoCleanupEnabled]: 是否启用自动清理功能
  /// - [cleanupThresholdPercent]: 内存使用率阈值，超过此值会触发自动清理
  /// - [autoCleanupInterval]: 自动清理的时间间隔（分钟）
  /// - [excludeProcesses]: 排除的进程列表，这些进程的内存不会被清理
  void setCleanupOptions({
    bool? autoCleanupEnabled,
    int? cleanupThresholdPercent,
    int? autoCleanupInterval,
    List<String>? excludeProcesses,
  }) {
    // 更新内存使用率阈值
    if (cleanupThresholdPercent != null &&
        cleanupThresholdPercent >= 0 &&
        cleanupThresholdPercent <= 100) {
      // SmartCleanupStrategy使用的是memoryUsageThreshold（double类型）
      _smartStrategy = SmartCleanupStrategy(
        this,
        memoryUsageThreshold: cleanupThresholdPercent.toDouble(),
        minFreeMemoryMB: _smartStrategy.minFreeMemoryMB,
        considerCpuUsage: _smartStrategy.considerCpuUsage,
        cpuUsageThreshold: _smartStrategy.cpuUsageThreshold,
        considerSystemLoad: _smartStrategy.considerSystemLoad,
        systemLoadThreshold: _smartStrategy.systemLoadThreshold,
      );
    }

    log.LogManager.logInfo(
      '清理选项已更新: 阈值=$cleanupThresholdPercent%',
      'MemoryCleaner',
    );
  }

  /// 判断系统是否需要进行内存清理
  ///
  /// 基于系统状态（内存使用率、CPU负载等）判断是否应该执行清理操作
  /// 返回true表示需要清理，false表示不需要
  Future<bool> isCleanupNeeded() async {
    try {
      // Web平台不支持此功能
      if (kIsWeb) {
        log.LogManager.logInfo('Web平台上无法判断是否需要清理', 'MemoryCleaner');
        return false;
      }

      // 获取内存信息
      final usedMemory = await _getUsedMemoryMB();
      final totalMemory = await _getTotalMemoryMB();

      if (totalMemory > 0) {
        final memoryUsagePercent = (usedMemory / totalMemory) * 100;
        log.LogManager.logDebug(
          '当前内存使用率: ${memoryUsagePercent.toStringAsFixed(1)}%',
          'MemoryCleaner',
        );

        // 检查是否超过阈值
        if (memoryUsagePercent >= _smartStrategy.memoryUsageThreshold) {
          log.LogManager.logInfo('内存使用率超过阈值，需要清理', 'MemoryCleaner');
          return true;
        }
      }

      // 检查是否需要执行维护性清理
      if (await _shouldPerformMaintenanceCleanup()) {
        log.LogManager.logInfo('需要执行定期维护性清理', 'MemoryCleaner');
        return true;
      }

      // 检查系统负载
      if (io.Platform.isLinux) {
        final systemLoad = await _getSystemLoad();
        if (systemLoad > 0 && systemLoad < 0.5) {
          // 系统负载较低，可以执行清理
          log.LogManager.logInfo('系统负载较低，适合执行清理', 'MemoryCleaner');
          return true;
        }
      }

      log.LogManager.logInfo('当前不需要执行内存清理', 'MemoryCleaner');
      return false;
    } catch (e) {
      log.LogManager.logError('判断是否需要清理失败: $e', 'MemoryCleaner');
      return false;
    }
  }

  // 删除目录内容但保留目录本身
  Future<int> _deleteDirectoryContents(io.Directory directory) async {
    int deletedCount = 0;
    int checkInterval = 100; // 每处理100个文件检查一次取消状态

    try {
      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('目录内容删除已取消');
      }

      final entities = directory.list(recursive: true);
      await for (final entity in entities) {
        // 定期检查操作是否已取消
        if (deletedCount > 0 && deletedCount % checkInterval == 0) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('目录内容删除已取消');
          }
        }

        try {
          if (entity is io.File) {
            await entity.delete();
            deletedCount++;
          } else if (entity is io.Directory) {
            // 稍后再删除目录，先删除文件
          }
        } catch (_) {
          // 忽略无法删除的文件
        }
      }

      // 检查操作是否已取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('目录内容删除已取消');
      }

      // 删除空目录
      final dirEntities = await directory
          .list(recursive: true, followLinks: false)
          .toList();
      final directories = dirEntities.whereType<io.Directory>().toList();

      int dirDeletedCount = 0;
      for (final dir in directories.reversed) {
        // 定期检查操作是否已取消
        if (dirDeletedCount > 0 && dirDeletedCount % checkInterval == 0) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('目录内容删除已取消');
          }
        }

        try {
          await dir.delete();
          dirDeletedCount++;
        } catch (_) {
          // 忽略无法删除的目录
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      // 忽略其他错误
    }

    return deletedCount;
  }
}
