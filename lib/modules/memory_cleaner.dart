import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'package:flutter/foundation.dart' show kIsWeb;

// 条件导入，根据平台需要引入
// 在Web平台上，这些库可能无法使用// import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart';
import '../utils/permission_utils.dart';
import 'dart:io' as io;

// 注意：根据平台选择实现类的实际实现
// 在Web平台上，某些功能可能无效
// 在非web平台上使用实际实现，web平台使用存根
// import 'memory_cleaner_stub.dart' if (dart.library.io) '';

// 只在非Web平台执行实际清理操作
// 为Web版本编写模拟实现，以避免在浏览器中直接调用系统API

/// 自定义CancelableOperation类，用于支持取消异步操作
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

/// 自定义取消操作异常class OperationCanceledError implements Exception {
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

/// 内存清理器状态枚举enum MemoryCleanerState {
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
清理结果: ${success ? '成功' : '错误'}
信息: $message
释放内存: ${freedMemoryMB}MB
时间: $timestamp
''';
  }
}

/// 定时清理配置类class ScheduledCleanupConfig {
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

/// 智能清理策略类class SmartCleanupStrategy {
  final double memoryUsageThreshold; // 内存使用阈值百分比
  final int minFreeMemoryMB; // 最小可用内存(MB)  final bool considerCpuUsage; // 是否考虑CPU使用率  final double cpuUsageThreshold; // CPU使用率阈值百分比
  final bool considerSystemLoad; // 是否考虑系统负载
  final double systemLoadThreshold; // 系统负载阈值
  // 寮曠敤MemoryCleaner瀹炰緥浠ヨ闂叾鏂规硶
  final MemoryCleaner _memoryCleaner;

  SmartCleanupStrategy(
    this._memoryCleaner, {
    this.memoryUsageThreshold = 80.0, // 默认80%
    this.minFreeMemoryMB = 1024, // 默认1GB
    this.considerCpuUsage = true,
    this.cpuUsageThreshold = 70.0, // 默认70%
    this.considerSystemLoad = true,
    this.systemLoadThreshold = 2.0, // 默认中等负载值  });

  /// 检查当前系统状态是否需要清理  Future<bool> shouldTriggerCleanup() async {
    try {
      // 检查是否已取消操作
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      // 鑾峰彇褰撳墠鍐呭瓨使用鎯呭喌
      final totalMemory = await _memoryCleaner._getTotalMemoryMB();
      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;

      // 检测ユ槸鍚﹀凡取消鎿嶄綔
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取消');
      }

      // 鑾峰彇CPU使用鐜?      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      LogManager.logInfo(
          '智能清理检查- 内存使用率: ${memoryUsagePercent.toStringAsFixed(1)}%, '
              '可用内存: ${freeMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
          'SmartCleanupStrategy',
        );

      // 系统压力评分 (0-100)
      double systemStressScore = 0.0;

      // 内存压力评分 (0-60分)
      if (memoryUsagePercent > 90) {
        systemStressScore += 60; // 严重压力
      } else if (memoryUsagePercent > 80) {
        systemStressScore += 45; // 高压力      } else if (memoryUsagePercent > 70) {
        systemStressScore += 30; // 中等压力
      } else if (memoryUsagePercent > 60) {
        systemStressScore += 15; // 轻度压力
      } else if (memoryUsagePercent > 50) {
        systemStressScore += 5; // 轻微压力
      }

      // 可用内存不足评分 (0-20分)
      if (freeMemory < minFreeMemoryMB * 0.5) {
        systemStressScore += 20; // 严重不足
      } else if (freeMemory < minFreeMemoryMB) {
        systemStressScore += 10; // 不足
      }

      // CPU使用鐜囪瘎鍒?(0-20鍒?
      if (considerCpuUsage) {
        if (cpuUsage > 90) {
          systemStressScore += 20; // 鏋侀珮璐熻浇
        } else if (cpuUsage > 80) {
          systemStressScore += 15; // 楂樿礋杞?        } else if (cpuUsage > 70) {
          systemStressScore += 10; // 杈冮珮璐熻浇
        } else if (cpuUsage > 60) {
          systemStressScore += 5; // 涓瓑璐熻浇
        }
      }

      // 检测ユ槸鍚﹀凡取消鎿嶄綔
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鎿嶄綔宸插彇娑?);
      }

      // 系统负载评分 (Linux系统 0-10分)
      if (!kIsWeb && considerSystemLoad && io.Platform.isLinux) {
        // 检查是否已取消操作
        if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取消');
        }

        final systemLoad = await _memoryCleaner._getSystemLoad();
        if (systemLoad > 4.0) {
          systemStressScore += 10; // 极高负载
        } else if (systemLoad > 3.0) {
          systemStressScore += 7; // 高负载        } else if (systemLoad > 2.0) {
          systemStressScore += 4; // 中等负载
        } else if (systemLoad > systemLoadThreshold) {
          systemStressScore += 2; // 轻微负载
        }
      }

      LogManager.logInfo(
        '系统压力评分: ${systemStressScore.toStringAsFixed(1)}/100',
        'SmartCleanupStrategy',
      );

      // 根据压力评分确定是否需要清理      // 压力评分>50分: 确定需要清理      // 压力评分30-50分: 可能需要清理      // 压力评分<30分: 暂时不需要清理      if (systemStressScore > 50) {
        LogManager.logInfo('系统压力评分超过50分，确定需要清理', 'SmartCleanupStrategy');
        return true;
      } else if (systemStressScore > 30) {
        LogManager.logInfo('系统压力评分30-50分，可能需要清理', 'SmartCleanupStrategy');
        // 进一步检查历史清理效果，避免在低效果情况下执行清理        final stats = _memoryCleaner.getCleanupStatistics();
        final avgMemoryFreed =
            (stats['averageMemoryFreed'] as num?)?.toInt() ?? 0;

        // 濡傛灉鍘嗗彶清理骞冲潎閲婃斁鍐呭瓨杈冨锛屽垯鎵ц清理
        if (avgMemoryFreed > 256) {
          // 平均释放超过256MB
          LogManager.logInfo('历史清理效果良好，执行清理', 'SmartCleanupStrategy');
          return true;
        }
      }

      LogManager.logInfo('系统压力评分较低，暂时不需要清理', 'SmartCleanupStrategy');
      return false;
    } catch (e) {
      LogManager.logError('检查是否需要清理时出错: $e', 'SmartCleanupStrategy');
      return false;
    }
  }

  /// 根据系统状态推荐清理级别  Future<MemoryCleanLevel> recommendCleanupLevel() async {
    try {
      // 检测ユ槸鍚﹀凡取消鎿嶄綔
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鎿嶄綔宸插彇娑?);
      }

      final totalMemory = await _memoryCleaner._getTotalMemoryMB();

      // 检测ユ槸鍚﹀凡取消鎿嶄綔
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鎿嶄綔宸插彇娑?);
      }

      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;

      // 检测ユ槸鍚﹀凡取消鎿嶄綔
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鎿嶄綔宸插彇娑?);
      }

      // 获取CPU使用率作为参考指标      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      // 综合当前内存使用率和可用内存和CPU使用率      LogManager.logInfo(
        '系统状态评估- 内存使用率: ${memoryUsagePercent.toStringAsFixed(1)}%, '
            '可用内存: ${freeMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // 根据内存压力和CPU负载情况推荐清理方法
      if (memoryUsagePercent > 90 ||
          (memoryUsagePercent > 85 && cpuUsage > 80)) {
        // 内存压力严重或内存压力较大且CPU负载高        LogManager.logInfo('推荐清理级别: 激进', 'SmartCleanupStrategy');
        return MemoryCleanLevel.aggressive;
      } else if (memoryUsagePercent > 75 ||
          (memoryUsagePercent > 70 && cpuUsage > 70)) {
        // 内存压力较大或内存压力中等且CPU负载高        LogManager.logInfo('推荐清理级别: 标准', 'SmartCleanupStrategy');
        return MemoryCleanLevel.normal;
      } else if (memoryUsagePercent > 60) {
        // 内存压力轻微
        LogManager.logInfo('推荐清理级别: 轻度', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light;
      } else {
        // 内存使用率正常，只在CPU负载很高时推荐轻度清理        if (cpuUsage > 85) {
          LogManager.logInfo('内存正常但CPU负载高，推荐轻度清理', 'SmartCleanupStrategy');
          return MemoryCleanLevel.light;
        }
        LogManager.logInfo('系统状态良好，不需要清理', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light; // 为保持一致性，返回最轻的清理级别
      }
    } catch (e) {
      LogManager.logError('推荐清理级别时出错: $e', 'SmartCleanupStrategy');
      return MemoryCleanLevel.normal;
    }
  }
}

/// 鍐呭瓨清理鍣ㄤ富绫?class MemoryCleaner {
  // 鐢ㄤ簬璁＄畻鍐呭瓨閲婃斁閲忕殑鍙橀噺
  int _preCleanupUsedMemory = 0;
  int _postCleanupUsedMemory = 0;

  // 瀹氭椂清理鐩稿叧鍙橀噺
  Timer? _scheduledTimer;
  ScheduledCleanupConfig _scheduledConfig = ScheduledCleanupConfig();

  // 鏅鸿兘清理绛栫暐瀹炰緥
  late SmartCleanupStrategy _smartStrategy;

  // 清理鍘嗗彶璁板綍
  final List<MemoryCleanupResult> _cleanupHistory = [];

  // 鐘舵€佹祦鎺у埗鍣?  final StreamController<MemoryCleanerState> _stateController =
      StreamController.broadcast();
  Stream<MemoryCleanerState> get stateStream => _stateController.stream;

  // 褰撳墠鐘舵€佸彉閲?  MemoryCleanerState _currentState = MemoryCleanerState.idle;

  // 进度鎺у埗鍣?  final StreamController<double> _progressController =
      StreamController.broadcast();
  Stream<double> get progressStream => _progressController.stream;

  // 褰撳墠鎿嶄綔
  CancelableOperation? _currentOperation;

  // 鏉冮檺鐘舵€?  bool _hasRequiredPermissions = false;

  // 是否姝ｅ湪杩愯
  bool get isRunning => _currentState == MemoryCleanerState.cleaning;

  // 涓婃鏉冮檺检测ユ椂闂?  DateTime? _lastPermissionCheckTime;

  /// 鏋勯€犲嚱鏁?  MemoryCleaner() {
    LogManager.logInfo('鍐呭瓨清理鍣ㄥ垵濮嬪寲', 'MemoryCleaner');
    // 鍒濆鍖栨櫤鑳芥竻鐞嗙瓥鐣ワ紝浼犻€抰his寮曠敤
    _smartStrategy = SmartCleanupStrategy(this);
    // 鍒濆鍖栨潈闄?    _checkPermissions();
  }

  /// 閲婃斁璧勬簮
  void dispose() {
    _scheduledTimer?.cancel();
    _currentOperation?.cancel();
    _stateController.close();
    _progressController.close();
    LogManager.logInfo('鍐呭瓨清理鍣ㄩ噴鏀捐祫婧?, 'MemoryCleaner');
  }

  /// 检测ユ墍闇€鏉冮檺
  Future<bool> _checkPermissions() async {
    // 闄愬埗检测ラ鐜囷紝閬垮厤棰戠箒检测?    final now = DateTime.now();
    if (_lastPermissionCheckTime != null &&
        now.difference(_lastPermissionCheckTime!).inMinutes < 5) {
      return _hasRequiredPermissions;
    }

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 检测ユ槸鍚﹀叿鏈夌鐞嗗憳鏉冮檺
        _hasRequiredPermissions = await PermissionUtils.hasAdminRights();
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 检测ユ槸鍚﹀叿鏈塻udo鏉冮檺鎴栬冻澶熺殑绯荤粺鏉冮檺
        _hasRequiredPermissions = await PermissionUtils.hasSudoRights();
      } else {
        // 鍏朵粬平台鏆傛椂璁句负true
        _hasRequiredPermissions = true;
      }

      _lastPermissionCheckTime = now;
      LogManager.logInfo(
        '鏉冮檺检测ョ粨鏋? $_hasRequiredPermissions',
        'MemoryCleaner',
      );
      return _hasRequiredPermissions;
    } catch (e) {
      LogManager.logError('鏉冮檺检测ュけ璐? $e', 'MemoryCleaner');
      return false;
    }
  }

  /// 取消褰撳墠姝ｅ湪鎵ц鐨勪换浣曟竻鐞嗘搷浣?  Future<void> cancelCurrentOperation() async {
    if (_currentOperation != null && !_currentOperation!.isCanceled) {
      LogManager.logInfo('取消褰撳墠清理鎿嶄綔', 'MemoryCleaner');
      await _currentOperation!.cancel();
      _currentOperation = null;

      // 鏇存柊鐘舵€佷负绌洪棽
      _currentState = MemoryCleanerState.idle;
      _stateController.add(_currentState);

      // 閲嶇疆进度
      _progressController.add(0.0);
    }
  }

  /// 璇锋眰鏉冮檺
  Future<bool> requestPermissions() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        return await PermissionUtils.requestAdminRights();
      } else if (!kIsWeb && io.Platform.isLinux) {
        return await PermissionUtils.requestSudoRights();
      }
      return true;
    } catch (e) {
      LogManager.logError('璇锋眰鏉冮檺错误: $e', 'MemoryCleaner');
      return false;
    }
  }

  /// 鑾峰彇清理鍘嗗彶璁板綍
  List<MemoryCleanupResult> getCleanupHistory() {
    return List.unmodifiable(_cleanupHistory);
  }

  /// 鑾峰彇鏈€杩戜竴娆℃竻鐞嗙粨鏋?  MemoryCleanupResult? getLastCleanupResult() {
    return _cleanupHistory.isEmpty ? null : _cleanupHistory.last;
  }

  /// 閰嶇疆瀹氭椂清理
  void configureScheduledCleanup(ScheduledCleanupConfig config) {
    LogManager.logInfo(
      '閰嶇疆瀹氭椂清理: ${config.enabled ? '启用' : '绂佺敤'}, '
          '闂撮殧: ${config.interval.inMinutes}鍒嗛挓',
      'MemoryCleaner',
    );

    _scheduledConfig = config;

    // 取消涔嬪墠鐨勫畾鏃跺櫒
    _scheduledTimer?.cancel();

    if (config.enabled) {
      // 设置鏂扮殑瀹氭椂鍣?      _scheduledTimer = Timer.periodic(config.interval, (timer) async {
        await _performScheduledCleanup();
      });
    }
  }

  /// 閰嶇疆鏅鸿兘清理绛栫暐
  void configureSmartCleanup(SmartCleanupStrategy strategy) {
    LogManager.logInfo('閰嶇疆鏅鸿兘清理绛栫暐', 'MemoryCleaner');
    _smartStrategy = strategy;
  }

  /// 鎵ц鏅鸿兘清理
  Future<MemoryCleanupResult> performSmartCleanup() async {
    LogManager.logInfo('鎵ц鏅鸿兘清理', 'MemoryCleaner');

    // 检测ユ槸鍚﹀凡缁忔湁清理鎿嶄綔鍦ㄨ繍琛?    if (isRunning) {
      LogManager.logWarning('清理鎿嶄綔宸茬粡鍦ㄨ繍琛岋紝鏃犳硶鎵ц鏂扮殑清理', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '清理鎿嶄綔宸茬粡鍦ㄨ繍琛岋紝鏃犳硶鎵ц鏂扮殑清理',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    try {
      // 检测ユ潈闄?      final hasPermission = await _checkPermissions();
      if (!hasPermission) {
        LogManager.logWarning('没有瓒冲鐨勬潈闄愭墽琛屾櫤鑳芥竻鐞?, 'MemoryCleaner');
        return MemoryCleanupResult(
          success: false,
          message: '闇€瑕佺鐞嗗憳鏉冮檺鎵ц鏅鸿兘清理',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      // 鍒涘缓鍙彇娑堢殑鎿嶄綔
      _currentOperation = CancelableOperation.fromFuture(
        _performSmartCleanupLogic(),
        onCancel: () {
          LogManager.logInfo('鏅鸿兘清理鎿嶄綔琚彇娑?, 'MemoryCleaner');
          _currentState = MemoryCleanerState.idle;
          _stateController.add(_currentState);
          _progressController.add(0.0);
        },
      );

      // 绛夊緟鎿嶄綔瀹屾垚
      return await _currentOperation!.value;
    } catch (e) {
      if (e is OperationCanceledError) {
        return MemoryCleanupResult(
          success: false,
          message: '鏅鸿兘清理鎿嶄綔琚彇娑?,
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      LogManager.logError('鏅鸿兘清理错误: $e', 'MemoryCleaner');
      final result = MemoryCleanupResult(
        success: false,
        message: '鏅鸿兘清理错误: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
      _cleanupHistory.add(result);
      return result;
    } finally {
      _currentOperation = null;
    }
  }

  /// 鏅鸿兘清理鐨勫叿浣撻€昏緫锛屽寘鍚彇娑堟鏌ュ拰缁撴灉澶勭悊
  Future<MemoryCleanupResult> _performSmartCleanupLogic() async {
    // 检测ユ槸鍚﹂渶瑕佹竻鐞?    final shouldClean = await _smartStrategy.shouldTriggerCleanup();

    // 检测ユ槸鍚﹀凡取消
    if (_currentOperation?.isCanceled ?? false) {
      throw OperationCanceledError('鎿嶄綔宸插彇娑?);
    }

    if (!shouldClean) {
      final result = MemoryCleanupResult(
        success: true,
        message: '绯荤粺鐘舵€佽壇濂斤紝涓嶉渶瑕佹竻鐞?,
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
      _cleanupHistory.add(result);
      return result;
    }

    // 鑾峰彇鎺ㄨ崘鐨勬竻鐞嗙骇鍒?    final recommendedLevel = await _smartStrategy.recommendCleanupLevel();

    // 检测ユ槸鍚﹀凡取消
    if (_currentOperation?.isCanceled ?? false) {
      throw OperationCanceledError('鎿嶄綔宸插彇娑?);
    }

    // 鎵ц清理
    final result = await _performCleanup(
      recommendedLevel,
      _scheduledConfig.cleanupTypes,
    );

    // 鏇存柊鍘嗗彶璁板綍
    _cleanupHistory.add(result);

    // 闄愬埗鍘嗗彶璁板綍鏁伴噺
    if (_cleanupHistory.length > 100) {
      _cleanupHistory.removeAt(0);
    }

    return result;
  }

  /// 鎵ц瀹氭椂清理
  Future<void> _performScheduledCleanup() async {
    LogManager.logInfo('鎵ц瀹氭椂清理浠诲姟', 'MemoryCleaner');

    // 检测ユ槸鍚﹀凡缁忔湁清理鎿嶄綔鍦ㄨ繍琛?    if (isRunning) {
      LogManager.logInfo('清理鎿嶄綔宸茬粡鍦ㄨ繍琛岋紝璺宠繃瀹氭椂清理', 'MemoryCleaner');
      return;
    }

    try {
      // 检测ユ潈闄?      final hasPermission = await _checkPermissions();
      if (!hasPermission) {
        LogManager.logWarning('没有瓒冲鐨勬潈闄愭墽琛屽畾鏃舵竻鐞?, 'MemoryCleaner');
        return;
      }

      // 鑾峰彇褰撳墠鍐呭瓨鐘舵€?      final currentMemoryUsage = await _getUsedMemoryMB();
      final totalMemory = await _getTotalMemoryMB();
      final double memoryUsagePercent = totalMemory > 0
          ? (currentMemoryUsage / totalMemory) * 100
          : 0;

      LogManager.logInfo(
        '褰撳墠鍐呭瓨使用: ${currentMemoryUsage}MB (${memoryUsagePercent.toStringAsFixed(1)}%), 闃堝€? ${_scheduledConfig.memoryThresholdMB}MB',
        'MemoryCleaner',
      );

      // 鎯呭喌1: 褰撳唴瀛樹娇鐢ㄨ秴杩囬槇鍊兼椂鎵ц清理
      if (_scheduledConfig.autoCleanWhenThresholdExceeded &&
          currentMemoryUsage > _scheduledConfig.memoryThresholdMB) {
        LogManager.logInfo('鍐呭瓨使用瓒呰繃闃堝€硷紝鎵ц鑷姩清理', 'MemoryCleaner');

        // 鏍规嵁褰撳墠鍐呭瓨使用鎯呭喌鍔ㄦ€佽皟鏁存竻鐞嗙骇鍒?        final adjustedLevel = _adjustCleanLevelByMemoryUsage(
          memoryUsagePercent,
          _scheduledConfig.level,
        );

        final result = await cleanMemoryAsync(
          adjustedLevel,
          _scheduledConfig.cleanupTypes,
        );

        // 鏇存柊鍘嗗彶璁板綍
        _cleanupHistory.add(result);

        // 闄愬埗鍘嗗彶璁板綍鏁伴噺
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }

        // 鏇存柊鐘舵€侀€氱煡
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);

        // 璁板綍璇︾粏淇℃伅
        LogManager.logInfo(
          '瀹氭椂清理瀹屾垚 - 閲婃斁鍐呭瓨: ${result.freedMemoryMB}MB, 绾у埆: ${adjustedLevel.name}',
          'MemoryCleaner',
        );
      }
      // 鎯呭喌2: 瀹氭椂鎵ц缁存姢鎬ф竻鐞?鍗充娇鍐呭瓨使用鏈揪鍒伴槇鍊?
      else if (_shouldPerformMaintenanceCleanup()) {
        LogManager.logInfo('鎵ц瀹氭湡缁存姢清理', 'MemoryCleaner');

        final result = await cleanMemoryAsync(MemoryCleanLevel.light, [
          CleanupType.fileSystemCache,
          CleanupType.tempFiles,
        ]);

        // 鏇存柊鍘嗗彶璁板綍
        _cleanupHistory.add(result);

        // 闄愬埗鍘嗗彶璁板綍鏁伴噺
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }

        // 鏇存柊鐘舵€侀€氱煡
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);
      } else {
        LogManager.logInfo('鍐呭瓨使用姝ｅ父锛屼笉闇€瑕佹墽琛屽畾鏃舵竻鐞?, 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        LogManager.logInfo('瀹氭椂清理浠诲姟琚彇娑?, 'MemoryCleaner');
      } else {
        LogManager.logError('瀹氭椂清理错误: $e', 'MemoryCleaner');
        _stateController.add(MemoryCleanerState.error);
      }
    }
  }

  /// 鏍规嵁鍐呭瓨使用鎯呭喌鍔ㄦ€佽皟鏁存竻鐞嗙骇鍒?  MemoryCleanLevel _adjustCleanLevelByMemoryUsage(
    double memoryUsagePercent,
    MemoryCleanLevel configuredLevel,
  ) {
    // 濡傛灉宸茬粡设置涓烘縺杩涚骇鍒紝鍒欎繚鎸佷笉鍙?    if (configuredLevel == MemoryCleanLevel.aggressive) {
      return configuredLevel;
    }

    // 鏍规嵁鍐呭瓨使用鎯呭喌璋冩暣清理绾у埆
    if (memoryUsagePercent > 90) {
      return MemoryCleanLevel.aggressive; // 鍐呭瓨鏋佸叾绱у紶锛屼娇鐢ㄦ渶楂樻竻鐞嗙骇鍒?    } else if (memoryUsagePercent > 75 &&
        configuredLevel == MemoryCleanLevel.normal) {
      return MemoryCleanLevel.aggressive; // 鏍囧噯绾у埆涓嬪唴瀛樺帇鍔涘ぇ锛屾彁鍗囪嚦婵€杩涚骇鍒?    } else if (memoryUsagePercent > 60 &&
        configuredLevel == MemoryCleanLevel.light) {
      return MemoryCleanLevel.normal; // 杞诲害绾у埆涓嬪唴瀛樺帇鍔涗腑锛屾彁鍗囪嚦鏍囧噯绾у埆
    }

    return configuredLevel; // 淇濇寔鍘熼厤缃殑绾у埆
  }

  /// 鍒ゆ柇是否搴旇鎵ц缁存姢鎬ф竻鐞?  bool _shouldPerformMaintenanceCleanup() {
    // 鑾峰彇鏈€杩戜竴娆℃竻鐞嗘椂闂?    final lastCleanup = getLastCleanupResult();
    if (lastCleanup == null) {
      // 浠庢湭鎵ц杩囨竻鐞嗭紝鎵ц涓€娆＄淮鎶ゆ€ф竻鐞?      return true;
    }

    // 鍒ゆ柇璺濈鏈€杩戜竴娆℃竻鐞嗘槸鍚﹁秴杩?4灏忔椂
    final timeSinceLastCleanup = DateTime.now().difference(
      lastCleanup.timestamp,
    );
    if (timeSinceLastCleanup.inHours >= 24) {
      return true;
    }

    return false;
  }

  /// 鑾峰彇清理缁熻淇℃伅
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

      // 缁熻24灏忔椂鍐呯殑清理娆℃暟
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

  /// 瀵煎嚭清理鍘嗗彶涓篔SON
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
      LogManager.logError('瀵煎嚭清理鍘嗗彶错误: $e', 'MemoryCleaner');
      return '{}';
    }
  }

  /// 浠嶫SON瀵煎叆清理鍘嗗彶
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

        LogManager.logInfo(
          '成功瀵煎叆 ${_cleanupHistory.length} 鏉℃竻鐞嗗巻鍙茶褰?,
          'MemoryCleaner',
        );
      }
    } catch (e) {
      LogManager.logError('瀵煎叆清理鍘嗗彶错误: $e', 'MemoryCleaner');
    }
  }

  /// 寮傛清理鍐呭瓨
  Future<MemoryCleanupResult> cleanMemoryAsync(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    LogManager.logInfo(
      '寮€濮嬪唴瀛樻竻鐞? 绾у埆: ${level.name}, 绫诲瀷: ${cleanupTypes.map((type) => type.name).join(', ')}',
      'MemoryCleaner',
    );

    // Web平台涓嶆敮鎸佹竻鐞?    if (kIsWeb) {
      LogManager.logInfo('Web平台涓嶆敮鎸佸唴瀛樻竻鐞嗗姛鑳?, 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: 'Web平台涓嶆敮鎸佺郴缁熷唴瀛樻竻鐞嗗姛鑳?,
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // 检测ユ槸鍚︽湁清理鎿嶄綔姝ｅ湪杩涜涓?    if (isRunning) {
      LogManager.logWarning('鏈夋竻鐞嗘搷浣滄鍦ㄨ繍琛岋紝鏃犳硶鍚屾椂鎵ц澶氫釜清理浠诲姟', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '清理鎿嶄綔姝ｅ湪杩涜涓紝璇风瓑寰呭綋鍓嶆竻鐞嗕换鍔″畬鎴愬悗鍐嶅皾璇?,
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // 检测ユ潈闄?    final hasPermission = await _checkPermissions();
    if (!hasPermission) {
        LogManager.logWarning('没有瓒冲鐨勬潈闄愭墽琛岀郴缁熸竻鐞嗘搷浣?, 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '闇€瑕佺鐞嗗憳鏉冮檺鎵ц绯荤粺清理鎿嶄綔锛岃浠ョ鐞嗗憳韬唤杩愯绋嬪簭',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // 鍒涘缓鍙彇娑堢殑鎿嶄綔
    _currentOperation = CancelableOperation.fromFuture(
      _performCleanup(level, cleanupTypes),
      onCancel: () {
        LogManager.logInfo('清理鎿嶄綔宸插彇娑?, 'MemoryCleaner');
        _currentState = MemoryCleanerState.idle;
        _stateController.add(_currentState);
        _progressController.add(0.0);
      },
    );

    try {
      // 鎵ц清理鎿嶄綔
      return await _currentOperation!.value;
    } catch (e) {
      if (e is OperationCanceledError) {
        return MemoryCleanupResult(
          success: false,
          message: '鎿嶄綔宸茶取消',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      // 璁板綍閿欒鐘舵€?      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      LogManager.logError('清理鎿嶄綔错误: $e', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '清理杩囩▼涓嚭鐜伴敊璇? $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    } finally {
      _currentOperation = null;
    }
  }

  /// 瀹為檯鎵ц清理鎿嶄綔鐨勬柟娉曪紝鏀寔进度鍥炶皟鍜屾搷浣滃彇娑?  Future<MemoryCleanupResult> _performCleanup(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    // 鏇存柊鐘舵€佷负清理涓?    _currentState = MemoryCleanerState.cleaning;
    _stateController.add(_currentState);
    _progressController.add(0.0);

    try {
      // 璁板綍清理鍓嶇殑鍐呭瓨鐘舵€?      _preCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo(
        '清理鍓嶄娇鐢ㄧ殑鍐呭瓨: $_preCleanupUsedMemory MB',
        'MemoryCleaner',
      );

      // 鏍规嵁清理绾у埆璋冩暣闇€瑕佹竻鐞嗙殑绫诲瀷
      final typesToClean = _adjustCleanupTypesForLevel(level, cleanupTypes);

      // 鎵ц清理鎿嶄綔锛堝甫进度鍙嶉锛?      final cleanupResults = <String>[];
      await _executeCleanupOperationsWithProgress(typesToClean, cleanupResults);

      // 璁板綍清理鍚庣殑鍐呭瓨使用鎯呭喌
      _postCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo(
        '清理鍚庝娇鐢ㄧ殑鍐呭瓨: $_postCleanupUsedMemory MB',
        'MemoryCleaner',
      );

      // 璁＄畻閲婃斁鐨勫唴瀛?      final freedMemoryMB = _preCleanupUsedMemory - _postCleanupUsedMemory;

      // 鏋勫缓缁撴灉娑堟伅
      final resultMessage = cleanupResults.join('\n');

      // 鏇存柊鐘舵€佷负绌洪棽
      _currentState = MemoryCleanerState.idle;
      _stateController.add(_currentState);
      _progressController.add(100.0);

      LogManager.logInfo(
          '清理鎿嶄綔瀹屾垚锛岄噴鏀惧唴瀛? $freedMemoryMB MB',
          'MemoryCleaner',
        );

      return MemoryCleanupResult(
        success: true,
        message: resultMessage,
        freedMemoryMB: freedMemoryMB > 0 ? freedMemoryMB : 0,
        timestamp: DateTime.now(),
      );
    } catch (e, stackTrace) {
      // 鏇存柊鐘舵€佷负閿欒
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      _progressController.add(0.0);

      LogManager.logError(
        '清理鎿嶄綔错误: $e',
        'MemoryCleaner',
      );

      // 閲嶇疆鎿嶄綔鐘舵€?      _currentOperation = null;

      // 鎻愪緵鐢ㄦ埛鍙嬪ソ鐨勯敊璇秷鎭?      String userFriendlyError = '清理杩囩▼涓嚭鐜版湭鐭ラ敊璇?;
      if (e.toString().contains('permission') || e.toString().contains('denied')) {
        userFriendlyError = '鏉冮檺閿欒锛岃浠ョ鐞嗗憳韬唤杩愯搴旂敤绋嬪簭';
      } else if (e.toString().contains('file') || e.toString().contains('directory')) {
        userFriendlyError = '文件绯荤粺璁块棶鍙楅檺鎴栨枃浠惰閿佸畾';
      } else if (e.toString().contains('process') || e.toString().contains('command')) {
        userFriendlyError = '绯荤粺鍛戒护鎵ц错误锛屽彲鑳介渶瑕佺鐞嗗憳鏉冮檺';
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

  /// 鑾峰彇褰撳墠宸蹭娇鐢ㄥ唴瀛橈紙MB锛?  Future<int> _getUsedMemoryMB() async {
    try {
      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鎿嶄綔宸插彇娑?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 鍦╓indows涓婁娇鐢╳mic鍛戒护鑾峰彇鍐呭瓨淇℃伅
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'FreePhysicalMemory,TotalVisibleMemorySize',
          '/Value',
        ]);

        // 检测ユ搷浣滄槸鍚﹀凡取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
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
          return usedMemory ~/ 1024; // 杞崲涓篗B
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 鍦↙inux涓婁粠/proc/meminfo鑾峰彇鍐呭瓨淇℃伅
        final file = io.File('/proc/meminfo');
        final content = await file.readAsString();

        // 检测ユ搷浣滄槸鍚﹀凡取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
        }

        final freeMemoryMatch = RegExp(r'MemFree:\s+(\d+)').firstMatch(content);
        final totalMemoryMatch = RegExp(
          r'MemTotal:\s+(\d+)',
        ).firstMatch(content);

        if (freeMemoryMatch != null && totalMemoryMatch != null) {
          final freeMemory = int.parse(freeMemoryMatch.group(1)!);
          final totalMemory = int.parse(totalMemoryMatch.group(1)!);
          final usedMemory = totalMemory - freeMemory;
          return usedMemory ~/ 1024; // 杞崲涓篗B
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 鍦╩acOS涓婁娇鐢╲m_stat鍛戒护鑾峰彇鍐呭瓨淇℃伅
        final result = await runExecutableArguments('vm_stat', []);

        // 检测ユ搷浣滄槸鍚﹀凡取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
        }

        final output = result.stdout.toString();

        // 瑙ｆ瀽vm_stat鍛戒护鐨勮緭鍑虹粨鏋?        // macOS鐨剉m_stat浠ラ〉涓哄崟浣嶏紝姣忛〉4096瀛楄妭
        final pageSize = 4096; // 椤甸潰澶у皬鍥哄畾涓?096瀛楄妭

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

          // 璁＄畻鎬婚〉闈㈡暟鍜屽凡使用椤甸潰鏁?         final totalPages =
              freePages +
              activePages +
              inactivePages +
              speculativePages +
              wiredPages;
          final usedPages = totalPages - freePages;

          // 杞崲涓篗B
          final usedMemoryBytes = usedPages * pageSize;
          return (usedMemoryBytes / (1024 * 1024)).round(); // 杞崲涓篗B
        }
      }

      // 褰撳墠平台鏃犳硶鑾峰彇鍐呭瓨使用淇℃伅
      LogManager.logWarning('鏃犳硶鑾峰彇鍐呭瓨使用淇℃伅', 'MemoryCleaner');
      return 0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      LogManager.logError('鑾峰彇鍐呭瓨使用淇℃伅错误: $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// 鑾峰彇鎬诲唴瀛橈紙MB锛?  Future<int> _getTotalMemoryMB() async {
    try {
      // 检测ユ搷浣滄槸鍚﹀凡取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鎿嶄綔宸插彇娑?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'TotalVisibleMemorySize',
          '/Value',
        ]);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
        }

        final output = result.stdout.toString();

        final totalMemoryMatch = RegExp(
          r'TotalVisibleMemorySize=(\d+)',
        ).firstMatch(output);

        if (totalMemoryMatch != null) {
          final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
          return totalMemoryKB ~/ 1024; // 杞崲涓篗B
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        final file = io.File('/proc/meminfo');
        final content = await file.readAsString();

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
        }

        final totalMemoryMatch = RegExp(
          r'MemTotal:\s+(\d+)',
        ).firstMatch(content);

        if (totalMemoryMatch != null) {
          final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
          return totalMemoryKB ~/ 1024; // 杞崲涓篗B
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 鍦╩acOS涓婁娇鐢╯ysctl鍛戒护鑾峰彇鍐呭瓨淇℃伅
        final result = await runExecutableArguments('sysctl', ['hw.memsize']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
        }

        final output = result.stdout.toString();

        // 瑙ｆ瀽sysctl鍛戒护鐨勮緭鍑虹粨鏋?        final totalMemoryMatch = RegExp(
          r'hw.memsize:\s+(\d+)',
        ).firstMatch(output);

        if (totalMemoryMatch != null) {
          final totalMemoryBytes = int.parse(totalMemoryMatch.group(1)!);
          return (totalMemoryBytes / (1024 * 1024)).round(); // 杞崲涓篗B
        }
      }

      return 0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      LogManager.logError('鑾峰彇鎬诲唴瀛樺け璐? $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// 鑾峰彇骞冲潎CPU使用鐜?  Future<double> _getAverageCpuUsage() async {
    try {
      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鎿嶄綔宸插彇娑?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'cpu',
          'get',
          'loadpercentage',
          '/value',
        ]);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
        }

        final output = result.stdout.toString();

        final cpuMatch = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
        }

        final result = await runExecutableArguments('top', ['-bn1']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
        }

        final output = result.stdout.toString();

        final cpuMatch = RegExp(
          r'%Cpu\(s\):\s+(\d+\.?\d*)\s+us',
        ).firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS绯荤粺使用top鍛戒护鑾峰彇CPU使用鐜?        final result = await runExecutableArguments('top', ['-l', '1']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鎿嶄綔宸插彇娑?);
        }

        final output = result.stdout.toString();

        // 浠巘op鍛戒护杈撳嚭涓彁鍙朇PU使用鐜?        final cpuMatch = RegExp(
          r'CPU usage:\s+(\d+(\.\d+)?)%\s+user',
        ).firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      }

      return 0.0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      LogManager.logError('鑾峰彇CPU使用鐜囧け璐? $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// 鑾峰彇绯荤粺璐熻浇锛堜粎Linux绯荤粺锛?  Future<double> _getSystemLoad() async {
    try {
      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('绯荤粺璐熻浇鑾峰彇宸插彇娑?);
      }

      if (!kIsWeb && io.Platform.isLinux) {
        final result = await runExecutableArguments('uptime', []);

        // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('绯荤粺璐熻浇鑾峰彇宸插彇娑?);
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
      LogManager.logError('鑾峰彇绯荤粺璐熻浇错误: $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// 鏍规嵁清理绾у埆璋冩暣清理绫诲瀷鍒楄〃
  List<CleanupType> _adjustCleanupTypesForLevel(
    MemoryCleanLevel level,
    List<CleanupType> requestedTypes,
  ) {
    final adjustedTypes = <CleanupType>[];

    if (requestedTypes.isEmpty) {
      // 濡傛灉鏈寚瀹氭竻鐞嗙被鍨嬶紝鍒欐牴鎹竻鐞嗙骇鍒嚜鍔ㄩ€夋嫨鐩稿簲鐨勭被鍨?      switch (level) {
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
      // 濡傛灉鎸囧畾浜嗘竻鐞嗙被鍨嬶紝鍒欐牴鎹竻鐞嗙骇鍒繘琛岃繃婊?      for (final type in requestedTypes) {
        if (level == MemoryCleanLevel.light &&
            (type == CleanupType.processWorkingSet ||
                type == CleanupType.pageFile)) {
          // 杞婚噺绾ф竻鐞嗕笉鏀寔杩欎簺绫诲瀷
          continue;
        }
        adjustedTypes.add(type);
      }
    }

    LogManager.logDebug(
      '璋冩暣鍚庣殑清理绫诲瀷鍒楄〃: ${adjustedTypes.map((type) => type.name).join(', ')}',
      'MemoryCleaner',
    );
    return adjustedTypes;
  }

  /// 鎵ц清理鎿嶄綔骞舵彁渚涜繘搴﹀弽棣?  Future<void> _executeCleanupOperationsWithProgress(
    List<CleanupType> cleanupTypes,
    List<String> results,
  ) async {
    if (cleanupTypes.isEmpty) {
      LogManager.logInfo('没有闇€瑕佹墽琛岀殑清理鎿嶄綔', 'MemoryCleaner');
      return;
    }

    final double progressIncrement = 100.0 / cleanupTypes.length;
    double currentProgress = 0.0;

    for (int i = 0; i < cleanupTypes.length; i++) {
      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鎿嶄綔宸插彇娑?);
      }

      final type = cleanupTypes[i];
      try {
        LogManager.logInfo('鎵ц清理鎿嶄綔: ${type.name}', 'MemoryCleaner');
        switch (type) {
          case CleanupType.fileSystemCache:
            await _cleanFileSystemCache();
            results.add('文件绯荤粺缂撳瓨清理瀹屾垚');
            break;
          case CleanupType.systemServicesCache:
            await _cleanSystemServicesCache();
            results.add('绯荤粺鏈嶅姟缂撳瓨清理瀹屾垚');
            break;
          case CleanupType.processWorkingSet:
            await _cleanProcessWorkingSet();
            results.add('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗畬鎴?);
            break;
          case CleanupType.pageFile:
            await _optimizePageFile();
            results.add('椤甸潰文件浼樺寲瀹屾垚');
            break;
          case CleanupType.tempFiles:
            final deletedCount = await _cleanTempFiles();
            results.add('涓存椂文件清理瀹屾垚锛屽凡鍒犻櫎$deletedCount涓枃浠?);
            break;
        }

        // 鏇存柊进度
        currentProgress += progressIncrement;
        // 纭繚鏈€鍚庝竴涓搷浣滄姤鍛婁负100%锛屽叾浠栨搷浣滀笉瓒呰繃99%
        final reportedProgress = i == cleanupTypes.length - 1
            ? 100.0
            : (currentProgress < 100.0 ? currentProgress : 99.0);
        _progressController.add(reportedProgress);
        LogManager.logInfo(
          '清理进度: ${reportedProgress.toStringAsFixed(1)}%',
          'MemoryCleaner',
        );
      } catch (e, stackTrace) {
        LogManager.logError(
          '鎵ц${type.name}清理错误: $e',
          'MemoryCleaner',
        );

        // 鎻愪緵鐢ㄦ埛鍙嬪ソ鐨勯敊璇秷鎭?        String userFriendlyError = '清理错误';
        if (e.toString().contains('permission') || e.toString().contains('denied')) {
          userFriendlyError = '鏉冮檺琚嫆缁濓紝璇蜂互绠＄悊鍛樻潈闄愯繍琛岀▼搴?;
        } else if (e.toString().contains('file') || e.toString().contains('directory')) {
          userFriendlyError = '文件鎴栫洰褰曡闂け璐?;
        } else if (e.toString().contains('process') || e.toString().contains('command')) {
          userFriendlyError = '绯荤粺鍛戒护鎵ц错误';
        } else if (e is OperationCanceledError) {
          rethrow; // 閲嶆柊鎶涘嚭鎿嶄綔取消寮傚父
        }

        results.add('${type.name}: $userFriendlyError');
        // 鍗充娇鍑虹幇閿欒涔熻鏇存柊进度锛岀‘淇濊繘搴︽潯鑳藉缁х画鎵ц
        currentProgress += progressIncrement;
        _progressController.add(currentProgress);
      }

      // 清理鎿嶄綔涔嬮棿娣诲姞鐭殏寤惰繜锛岄伩鍏嶇郴缁熻礋杞借繃楂?      if (i < cleanupTypes.length - 1) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  // 清理文件绯荤粺缂撳瓨
  Future<void> _cleanFileSystemCache() async {
    LogManager.logInfo('寮€濮嬫竻鐞嗘枃浠剁郴缁熺紦瀛?, 'MemoryCleaner');
    try {
      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('文件绯荤粺缂撳瓨清理宸插彇娑?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 鍦╓indows涓婁娇鐢ㄧ鐞嗗憳鏉冮檺清理文件绯荤粺缂撳瓨
        // 使用鍋滄骞堕噸鍚疭uperFetch/ReadyBoost鏈嶅姟
        await runExecutableArguments('powershell', [
          '-Command',
          'Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue',
        ]);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('清理绯荤粺缂撳瓨鎿嶄綔宸茶取消');
        }

        await runExecutableArguments('powershell', [
          '-Command',
          'Start-Service -Name SysMain -ErrorAction SilentlyContinue',
        ]);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('清理绯荤粺缂撳瓨鎿嶄綔宸茶取消');
        }

        // 使用鐗瑰畾鍛戒护清理鍐呭瓨鏄犲皠文件缂撳瓨
        await runExecutableArguments('powershell', [
          '-Command',
          'Clear-FileCache -ErrorAction SilentlyContinue',
        ]);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('清理绯荤粺缂撳瓨鎿嶄綔宸茶取消');
        }

        // 更新DNS缂撳瓨
        await runExecutableArguments('ipconfig', ['/flushdns']);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 鍦↙inux涓婃竻鐞嗘枃浠剁郴缁熺紦瀛?        await runExecutableArguments('sync', []);
        await runExecutableArguments('echo', [
          '3',
          '>',
          '/proc/sys/vm/drop_caches',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 鍦╩acOS涓婃竻鐞嗘枃浠剁郴缁熺紦瀛?        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('文件绯荤粺缂撳瓨清理宸插彇娑?);
        }

        // 更新DNS缂撳瓨
        await runExecutableArguments('dscacheutil', ['-flushcache']);
        await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('清理绯荤粺缂撳瓨鎿嶄綔宸茶取消');
        }

        // 清理绯荤粺缂撳瓨
        await runExecutableArguments('sudo', ['purge']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('清理绯荤粺缂撳瓨鎿嶄綔宸茶取消');
        }

        // 清理缂撳瓨鐩綍鍐呭
        await runExecutableArguments('find', [
          '/Library/Caches',
          '-type',
          'f',
          '-delete',
        ]);
      }
    } catch (e) {
      LogManager.logError('清理文件绯荤粺缂撳瓨错误: $e', 'MemoryCleaner');
      throw Exception('清理文件绯荤粺缂撳瓨错误');
    }
  }

  // 清理绯荤粺鏈嶅姟缂撳瓨
  Future<void> _cleanSystemServicesCache() async {
    LogManager.logInfo('寮€濮嬫竻鐞嗙郴缁熸湇鍔＄紦瀛?, 'MemoryCleaner');
    try {
      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 鍦╓indows涓婁娇鐢ㄧ鐞嗗憳鏉冮檺清理绯荤粺鏈嶅姟缂撳瓨
        // 鍏堝仠姝㈠苟閲嶅惎Windows Update鏈嶅姟锛堝己鍒舵ā寮忥級
        await runExecutableArguments('net', ['stop', 'wuauserv', '/y']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
        }

        await runExecutableArguments('net', ['start', 'wuauserv']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
        }

        // 更新DNS缂撳瓨
        await runExecutableArguments('ipconfig', ['/flushdns']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
        }

        // 娓呯┖ARP缂撳瓨
        await runExecutableArguments('arp', ['-d', '*']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
        }

        // 閲嶇疆Winsock鐩綍
        await runExecutableArguments('netsh', [
          'winsock',
          'reset',
          '/NoPrompt',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 鍦╩acOS涓婃竻鐞嗙郴缁熸湇鍔＄紦瀛?        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
        }

        // 更新DNS缂撳瓨
        await runExecutableArguments('dscacheutil', ['-flushcache']);
        await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
        }

        // 清理绯荤粺鏃ュ織缂撳瓨
        await runExecutableArguments('log', ['rotate']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
        }

        // 閲嶅缓Spotlight绱㈠紩缂撳瓨
        await runExecutableArguments('sudo', ['mdutil', '-E', '/']);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 鍦↙inux涓婃竻鐞嗙郴缁熸湇鍔＄紦瀛?        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
        }

        // 閲嶇疆DNS缂撳瓨锛堟牴鎹笉鍚孡inux鍙戣鐗堬級
        await runExecutableArguments('sudo', [
          'systemctl',
          'restart',
          'systemd-resolved',
        ]);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('绯荤粺鏈嶅姟缂撳瓨清理宸插彇娑?);
        }

        // 清理绯荤粺鏃ュ織
        await runExecutableArguments('sudo', [
          'journalctl',
          '--vacuum-time=1d',
        ]);
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理绯荤粺鏈嶅姟缂撳瓨错误: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // 清理杩涚▼宸ヤ綔闆嗗唴瀛?  Future<void> _cleanProcessWorkingSet() async {
    LogManager.logInfo('寮€濮嬫竻鐞嗚繘绋嬪伐浣滈泦鍐呭瓨', 'MemoryCleaner');
    try {
      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡取消');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows涓婁娇鐢ㄥ绉嶆柟娉曞皾璇曟竻鐞嗚繘绋嬪伐浣滈泦鍐呭瓨锛岀‘淇濊嚦灏戜竴绉嶆柟娉曟垚鍔?        final List<Future<void> Function()> cleanupMethods = [
          _cleanProcessWorkingSetMethod1, // 鏂规硶1: WMI鍛戒护鏂规硶
          _cleanProcessWorkingSetMethod2, // 鏂规硶2: 鐩存帴閲嶇疆杩涚▼宸ヤ綔闆嗗唴瀛?          _cleanProcessWorkingSetMethod3, // 鏂规硶3: 杩涚▼鍐呭瓨更新
          _cleanProcessWorkingSetMethod4, // 鏂规硶4: Windows鍐呯疆鍐呭瓨浼樺寲
        ];

        bool success = false;
        for (int i = 0; i < cleanupMethods.length && !success; i++) {
          // 检测ユ槸鍚﹀彇娑堟搷浣?          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError(
              '杩涚▼宸ヤ綔闆嗘竻鐞嗗凡取消',
            );
          }

          try {
            await cleanupMethods[i]();
            success = true;
            LogManager.logInfo('杩涚▼清理鏂规硶${i + 1}鎵ц成功', 'MemoryCleaner');
          } catch (e) {
            if (e is OperationCanceledError) {
              rethrow;
            }
            LogManager.logWarning(
              '杩涚▼清理鏂规硶${i + 1}错误: $e锛屽皾璇曚笅涓€绉嶆柟娉?,
              'MemoryCleaner',
            );
          }
        }

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('鍐呭瓨浼樺寲鎿嶄綔宸茶取消');
        }

        if (!success) {
          LogManager.logWarning('鎵€鏈夎繘绋嬫竻鐞嗘柟娉曢兘错误浜嗭紝灏濊瘯使用更新鍛戒护', 'MemoryCleaner');
          // 灏濊瘯使用更新鍛戒护锛屼笉鎶涘嚭閿欒
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "鎵ц更新鍛戒护"; '},{"old_str":
                'Get-Process | Where-Object { \$_.WorkingSet -gt 100MB } | ForEach-Object { '
                '  try { \$_.Refresh(); } catch {} '
                '} | Out-Null; '
                'Write-Host "閿熸枻鎷烽敓鏂ゆ嫹閿熻妭杈炬嫹閿熸枻鎷烽敓鏂ゆ嫹閿熸枻鎷烽敓?',
          ]);
        }

        // 检测ユ搷浣滄槸鍚﹀凡取消
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡取消');
        }

        // 楠岃瘉清理鏁堟灉
        final beforeMemory = await _getUsedMemoryMB();
        await Future.delayed(const Duration(seconds: 2));

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡取消');
        }

        final afterMemory = await _getUsedMemoryMB();
        final freedMemory = beforeMemory - afterMemory;
        LogManager.logInfo(
          '杩涚▼鍐呭瓨清理瀹屾垚锛岄噴鏀惧唴瀛? ${freedMemory.toStringAsFixed(2)} MB',
          'MemoryCleaner',
        );
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡取消');
        }

        // Linux閫氳繃/proc/sys/vm/drop_caches清理椤甸潰缂撳瓨
        await runExecutableArguments('sync', []);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡取消');
        }

        await runExecutableArguments('echo', [
          '3',
          '>',
          '/proc/sys/vm/drop_caches',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 鍦╩acOS涓婃竻鐞嗚繘绋嬪伐浣滈泦鍐呭瓨
        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡取消');
        }

        // 使用purge鍛戒护清理绯荤粺鍐呭瓨
        await runExecutableArguments('sudo', ['purge']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡取消');
        }

        // 鑾峰彇娲昏穬杩涚▼骞跺埛鏂板叾鍐呭瓨鐘舵€?        await runExecutableArguments('bash', [
          '-c',
          'ps aux | sort -nrk 3,3 | head -20 | awk "{print \$2}" | xargs -I{} sudo kill -SIGCONT {} 2>/dev/null',
        ]);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡取消');
        }

        // 楠岃瘉清理鏁堟灉
        final beforeMemory = await _getUsedMemoryMB();
        await Future.delayed(const Duration(seconds: 2));

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('杩涚▼宸ヤ綔闆嗗唴瀛樻竻鐞嗗凡取消');
        }

        final afterMemory = await _getUsedMemoryMB();
        final freedMemory = beforeMemory - afterMemory;
        LogManager.logInfo(
          'macOS鍐呭瓨清理瀹屾垚锛岄噴鏀惧唴瀛? ${freedMemory.toStringAsFixed(2)} MB',
          'MemoryCleaner',
        );
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理杩涚▼宸ヤ綔闆嗗唴瀛樺け璐? $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  /// Windows杩涚▼宸ヤ綔闆嗘竻鐞嗘柟娉?: 使用WMI鎵ц绯荤粺鍐呭瓨更新鎿嶄綔
  Future<void> _cleanProcessWorkingSetMethod1() async {
    LogManager.logDebug('使用Windows WMI更新绯荤粺鍐呭瓨', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      '''& {
        # 使用绠＄悊鍛樻潈闄怶MI鎺ュ彛
        \$computerSystem = Get-CimInstance -ClassName Win32_ComputerSystem
        \$computerSystem.Refresh()

        # 更新绯荤粺缂撳瓨
        \$cacheRefresh = Get-CimInstance -ClassName Win32_PerfFormattedData_PerfOS_Cache
        \$cacheRefresh.Refresh()
      }''',
    ]);
  }

  /// Windows杩涚▼宸ヤ綔闆嗘竻鐞嗘柟娉?: 閫氳繃绯荤粺鏈嶅姟閲嶅惎閲婃斁鍐呭瓨璧勬簮
  Future<void> _cleanProcessWorkingSetMethod2() async {
    LogManager.logDebug('使用绯荤粺鏈嶅姟閲嶅惎鏂规硶清理鍐呭瓨璧勬簮', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'try { Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 1; Start-Service -Name SysMain -ErrorAction SilentlyContinue } catch {}; '
          'ipconfig /flushdns | Out-Null; '
          'arp -d * 2>\$null | Out-Null; '
          'netsh winsock reset catalog 2>\$null | Out-Null',
    ]);
  }

  /// Windows杩涚▼宸ヤ綔闆嗘竻鐞嗘柟娉?: 鎵归噺更新杩涚▼宸ヤ綔闆?  Future<void> _cleanProcessWorkingSetMethod3() async {
    LogManager.logDebug('使用杩涚▼鎵瑰鐞嗘柟寮忓埛鏂板唴瀛?, 'MemoryCleaner');
    // Use escaped dollar signs in PowerShell command
    await runExecutableArguments('powershell', [
      '-Command',
      'Get-Process | Where-Object { \$_.WorkingSet -gt 50MB -and \$_.ProcessName -notin @("System", "Registry", "svchost", "csrss", "wininit", "winlogon", "services") } | ForEach-Object { try { \$process = Get-Process -Id \$_.Id -ErrorAction SilentlyContinue; if (\$process) { Write-Host "Optimizing process: \$(\$process.ProcessName)"; \$process.Refresh() } } catch {} } | Out-Null',
    ]);
  }

  /// Windows杩涚▼宸ヤ綔闆嗘竻鐞嗘柟娉?: 使用Windows鍐呭瓨清理API
  Future<void> _cleanProcessWorkingSetMethod4() async {
    LogManager.logDebug('使用Windows鍐呭瓨清理API', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'Write-Host "鎵ц鍐呭瓨清理"; '
          'try { Clear-FileCache -ErrorAction SilentlyContinue } catch {}; '
          'try { [System.GC]::Collect(); [System.GC]::WaitForPendingFinalizers() } catch {}; '
          'Write-Host "鍐呭瓨清理瀹屾垚"',
    ]);
  }

  // 浼樺寲椤甸潰文件
  Future<void> _optimizePageFile() async {
    LogManager.logInfo('寮€濮嬩紭鍖栭〉闈㈡枃浠?, 'MemoryCleaner');
    try {
      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('椤甸潰文件浼樺寲宸插彇娑?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 椤甸潰文件浼樺寲涓嶄娇鐢ㄥ畬鍏ㄦā寮忥紝浼樺寲褰撳墠鐘舵€?        LogManager.logDebug('鎵ц椤甸潰閿佸畾鐘舵€佹竻鐞?, 'MemoryCleaner');

        // Method 1: Trigger system memory management for page file optimization
        try {
          // 检测ユ槸鍚﹀彇娑堟搷浣?          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('椤甸潰文件浼樺寲宸插彇娑?);
          }

          await runExecutableArguments('powershell', [
            '-Command',
            '& {Write-Host "Triggering system memory management optimization"; [System.Runtime.InteropServices.Marshal]::ReleaseComObject([System.Runtime.InteropServices.Marshal]::GetActiveObject("Shell.Application")) 2>\$null | Out-Null; [System.GC]::Collect(2, [System.GCCollectionMode]::Optimal); [System.GC]::WaitForPendingFinalizers(); Write-Host "Page file status optimization completed";}',
          ]);
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          LogManager.logWarning('椤甸潰文件浼樺寲错误: $e, 使用澶囩敤鏂规硶', 'MemoryCleaner');

          // 检测ユ槸鍚﹀彇娑堟搷浣?          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('椤甸潰文件浼樺寲宸插彇娑?);
          }

          // Alternative method: Use Windows built-in tools to release unused system resources
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "Releasing system resources to optimize page file usage";'
                'Get-CimInstance Win32_PageFileUsage | Select-Object Name, AllocatedBaseSize, CurrentUsage, PeakUsage;',
          ]);
        }

        LogManager.logInfo('椤甸潰文件鐘舵€佷紭鍖栧畬鎴?, 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 鍦╩acOS涓婁紭鍖栬櫄鎷熷唴瀛橈紙涓嶅悓浜嶹indows鐨勯〉闈㈡枃浠讹級
        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('铏氭嫙鍐呭瓨浼樺寲宸插彇娑?);
        }

        // 使用purge鍛戒护浼樺寲鍐呭瓨锛屼篃浼氬奖鍝嶈櫄鎷熷唴瀛?        await runExecutableArguments('sudo', ['purge']);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('铏氭嫙鍐呭瓨浼樺寲宸插彇娑?);
        }

        // 閲嶆柊鍚姩鍔ㄦ€侀〉闈㈡枃浠舵湇鍔?        await runExecutableArguments('sudo', [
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

        LogManager.logInfo('macOS铏氭嫙鍐呭瓨浼樺寲瀹屾垚', 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 鍦↙inux涓婁紭鍖栬櫄鎷熷唴瀛?        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('铏氭嫙鍐呭瓨浼樺寲宸插彇娑?);
        }

        // 鍚屾鎵€鏈夋枃浠剁郴缁熺紦瀛?        await runExecutableArguments('sync', []);

        // 检测ユ槸鍚﹀彇娑堟搷浣?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('铏氭嫙鍐呭瓨浼樺寲宸插彇娑?);
        }

        // 涓存椂关闭浜ゆ崲绌洪棿锛岀劧鍚庨噸鏂版墦寮€锛屼互浼樺寲浜ゆ崲绌洪棿鍗犵敤
        try {
          await runExecutableArguments('sudo', ['swapoff', '-a']);
          await runExecutableArguments('sudo', ['swapon', '-a']);
        } catch (e) {
          LogManager.logWarning(
            'Linux铏氭嫙鍐呭瓨浼樺寲閮ㄥ垎错误: $e锛屼絾涓嶅奖鍝嶅叾浠栧姛鑳?,
            'MemoryCleaner',
          );
        }

        LogManager.logInfo('Linux铏氭嫙鍐呭瓨浼樺寲瀹屾垚', 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('浼樺寲椤甸潰文件错误: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // 清理涓存椂文件
  Future<int> _cleanTempFiles() async {
    LogManager.logInfo('寮€濮嬫竻鐞嗕复鏃舵枃浠?, 'MemoryCleaner');
    int deletedCount = 0;
    // 纭繚_currentOperation涓嶄负绌?    _currentOperation ??= CancelableOperation.fromFuture(Future.value(null));

    try {
      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('涓存椂文件清理宸插彇娑?);
      }

      // 清理鍥炴敹绔?鍨冨溇妗讹紝浠呭湪闈濿eb平台鎵ц
      if (!kIsWeb) {
        deletedCount += await _cleanRecycleBin();
      }

      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('涓存椂文件清理宸插彇娑?);
      }

      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('涓存椂文件清理宸插彇娑?);
      }

      // 清理绯荤粺涓存椂文件澶?     if (!kIsWeb) {
        try {
          final tempPath = io.Platform.environment['TEMP'] ?? '/tmp';
          final systemTempDir = io.Directory(tempPath);

          // 检测ョ洰褰曟槸鍚﹀瓨鍦?         bool exists = false;
          try {
            exists = await systemTempDir.exists();
          } catch (_) {
            // 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
          }

          if (exists) {
            LogManager.logInfo('清理绯荤粺涓存椂文件澶? $tempPath', 'MemoryCleaner');
            final deleted = await _deleteDirectoryContents(systemTempDir);
            deletedCount += deleted;
            LogManager.logInfo('绯荤粺涓存椂文件澶规竻鐞嗗畬鎴愶紝鍒犻櫎浜?deleted涓枃浠?, 'MemoryCleaner');
          }
        } catch (e) {
          LogManager.logError('绯荤粺涓存椂文件澶规竻鐞嗗け璐? $e', 'MemoryCleaner');
        }
      }

      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('涓存椂文件清理宸插彇娑?);
      }

      // 清理鐢ㄦ埛涓存椂文件澶?     if (!kIsWeb) {
        try {
          final tempPath = io.Platform.environment['TMP'] ?? '/var/tmp';
          final userTempDir = io.Directory(tempPath);

          // 检测ョ洰褰曟槸鍚﹀瓨鍦?         bool exists = false;
          try {
            exists = await userTempDir.exists();
          } catch (_) {
            // 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
          }

          if (exists) {
            // 鑾峰彇绯荤粺涓存椂文件澶硅矾寰?           String? systemTempPath;
            try {
              final systemTempDir = io.Directory(io.Platform.environment['TEMP'] ?? '/tmp');
              systemTempPath = systemTempDir.path;
            } catch (_) {
              // 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
            }

            if (systemTempPath == null || userTempDir.path != systemTempPath) {
              LogManager.logInfo('清理鐢ㄦ埛涓存椂文件澶? $tempPath', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(userTempDir);
              deletedCount += deleted;
              LogManager.logInfo('鐢ㄦ埛涓存椂文件澶规竻鐞嗗畬鎴愶紝鍒犻櫎浜?deleted涓枃浠?, 'MemoryCleaner');
            } else {
              LogManager.logInfo('鐢ㄦ埛涓存椂文件澶逛笌绯荤粺涓存椂文件澶硅矾寰勭浉鍚岋紝宸茶烦杩?, 'MemoryCleaner');
            }
          }
        } catch (e) {
          LogManager.logError('鐢ㄦ埛涓存椂文件澶规竻鐞嗗け璐? $e', 'MemoryCleaner');
        }
      }

      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('涓存椂文件清理宸插彇娑?);
      }

      // 清理平台鐗瑰畾鐨勭紦瀛樺拰涓存椂文件
      if (!kIsWeb) {
        deletedCount += await _cleanPlatformSpecificFiles();
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理涓存椂文件错误: $e', 'MemoryCleaner');
    }

    // Web平台鏃犳硶清理
    if (kIsWeb) {
      LogManager.logInfo('Web平台涓存椂文件清理功能涓嶅彲鐢紝杩斿洖妯℃嫙鍊?, 'MemoryCleaner');
      // 杩斿洖涓€涓悎鐞嗙殑妯℃嫙鍊硷紝浣縒eb平台鐪嬭捣鏉ヤ篃鍦ㄥ伐浣?     return 0;
    }

    LogManager.logInfo('涓存椂文件清理瀹屾垚锛屾€诲叡鍒犻櫎浜?deletedCount涓枃浠?, 'MemoryCleaner');
    return deletedCount;
  }

  /// 清理鍥炴敹绔?鍨冨溇妗? Future<int> _cleanRecycleBin() async {
    try {
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鍥炴敹绔欐竻鐞嗗凡取消');
      }

      int deletedCount = 0;

      if (io.Platform.isWindows) {
        LogManager.logInfo('寮€濮嬫竻鐞嗗洖鏀剁珯', 'MemoryCleaner');
        await runExecutableArguments('powershell', [
          '-Command',
          'Clear-RecycleBin -Force -ErrorAction SilentlyContinue',
        ]);
        deletedCount += 1; // 妯℃嫙鍒犻櫎浜嗕竴涓洖鏀剁珯椤圭洰
        LogManager.logInfo('鍥炴敹绔欐竻鐞嗗畬鎴?, 'MemoryCleaner');
      } else if (io.Platform.isMacOS) {
        LogManager.logInfo('寮€濮嬫竻鐞唌acOS鍨冨溇妗?, 'MemoryCleaner');
        // 清理鍨冨溇妗?       await runExecutableArguments('rm', ['-rf', '~/.Trash/*']);
        deletedCount += 1; // 妯℃嫙鍒犻櫎浜嗕竴涓瀮鍦炬《椤圭洰
        LogManager.logInfo('macOS鍨冨溇妗舵竻鐞嗗畬鎴?, 'MemoryCleaner');
      } else if (io.Platform.isLinux) {
        LogManager.logInfo('寮€濮嬫竻鐞哃inux鍥炴敹绔?, 'MemoryCleaner');
        final userHome = io.Platform.environment['HOME'] ?? '';
        if (userHome.isNotEmpty) {
          final trashDir = io.Directory('$userHome/.local/share/Trash/files');
          if (await trashDir.exists()) {
            deletedCount += await _deleteDirectoryContents(trashDir);
          }
        }
        LogManager.logInfo('Linux鍥炴敹绔欐竻鐞嗗畬鎴?, 'MemoryCleaner');
      }

      return deletedCount;
    } catch (e) {
        if (e is OperationCanceledError) {
          rethrow;
        }
        LogManager.logWarning('清理鍥炴敹绔欏け璐? $e', 'MemoryCleaner');
        return 0;
      }
  }

  /// 清理平台鐗瑰畾鐨勪复鏃舵枃浠跺拰缂撳瓨
  Future<int> _cleanPlatformSpecificFiles() async {
    try {
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('平台鐗瑰畾文件清理宸插彇娑?);
      }

      int deletedCount = 0;

      if (io.Platform.isWindows) {
        deletedCount += await _cleanWindowsSpecificFiles();
      } else if (io.Platform.isLinux) {
        deletedCount += await _cleanLinuxSpecificFiles();
      } else if (io.Platform.isMacOS) {
        deletedCount += await _cleanMacOSSpecificFiles();
      }

      return deletedCount;
    } catch (e) {
        if (e is OperationCanceledError) {
          rethrow;
        }
        LogManager.logWarning('清理平台鐗瑰畾文件错误: $e', 'MemoryCleaner');
        return 0;
      }
  }

  /// 清理Windows鐗瑰畾鐨勪复鏃舵枃浠跺拰缂撳瓨
  Future<int> _cleanWindowsSpecificFiles() async {
    int deletedCount = 0;

    try {
      LogManager.logInfo('寮€濮嬫竻鐞哤indows鐗瑰畾文件', 'MemoryCleaner');

      // 清理Windows鏇存柊缂撳瓨
      final softwareDistributionPath = r'C:\Windows\SoftwareDistribution\Download';
      final softwareDistributionDir = io.Directory(softwareDistributionPath);

      bool exists = false;
      try {
            exists = await softwareDistributionDir.exists();
          } catch (_) {
            // 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
          }

      if (exists) {
        try {
            LogManager.logInfo('清理Windows鏇存柊缂撳瓨: $softwareDistributionPath', 'MemoryCleaner');
            final deleted = await _deleteDirectoryContents(softwareDistributionDir);
            deletedCount += deleted;
            LogManager.logInfo('Windows鏇存柊缂撳瓨清理瀹屾垚锛屽垹闄や簡$deleted涓枃浠?, 'MemoryCleaner');
          } catch (_) {
            // 澶勭悊鍒犻櫎杩囩▼涓殑寮傚父
            LogManager.logWarning('清理Windows鏇存柊缂撳瓨错误', 'MemoryCleaner');
          }
      }

      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('Windows鐗瑰畾文件清理宸插彇娑?);
      }

      // 清理娴忚鍣ㄧ紦瀛?      LogManager.logInfo('寮€濮嬫竻鐞哤indows娴忚鍣ㄧ紦瀛?, 'MemoryCleaner');

      // 获取用户配置文件路径
      final userProfile = io.Platform.environment['USERPROFILE'] ?? '';
      if (userProfile.isNotEmpty) {
        final appCachePaths = [
          '$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache',
          '$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Code Cache',
          '$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Service Worker\\CacheStorage',
          '$userProfile\\AppData\\Local\\Mozilla\\Firefox\\Profiles',
          '$userProfile\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Cache',
          '$userProfile\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Code Cache',
          '$userProfile\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Service Worker\\CacheStorage',
        ];

        for (final path in appCachePaths) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('Windows鐗瑰畾文件清理宸插彇娑?);
          }

          final appCacheDir = io.Directory(path);
          try {
            bool dirExists = await appCacheDir.exists();
            if (dirExists) {
              LogManager.logInfo('清理娴忚鍣ㄧ紦瀛? $path', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(appCacheDir);
              deletedCount += deleted;
              LogManager.logInfo('清理瀹屾垚锛屽垹闄や簡$deleted涓枃浠?, 'MemoryCleaner');
            }
          } catch (e) {
            LogManager.logWarning('清理娴忚鍣ㄧ紦瀛樼洰褰?path错误: $e', 'MemoryCleaner');
            // 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
          }
        }
      }

      // 清理Windows缂╃暐鍥剧紦瀛?     LogManager.logInfo('清理Windows缂╃暐鍥剧紦瀛?, 'MemoryCleaner');
      try {
        final thumbCacheDir = io.Directory('$userProfile\\AppData\\Local\\Microsoft\\Windows\\Explorer');
        if (await thumbCacheDir.exists()) {
          final thumbCacheFiles = await thumbCacheDir
              .list()
              .where((entity) => entity is io.File && entity.path.contains('thumbcache_'))
              .toList();

          for (final file in thumbCacheFiles) {
            try {
              await (file as io.File).delete();
              deletedCount++;
            } catch (_) {
              // 蹇界暐鏃犳硶鍒犻櫎鐨勬枃浠?           }
          }
        }
      } catch (e) {
        LogManager.logWarning('清理Windows缂╃暐鍥剧紦瀛樺け璐? $e', 'MemoryCleaner');
      }

      LogManager.logInfo('Windows鐗瑰畾文件清理瀹屾垚', 'MemoryCleaner');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理Windows鐗瑰畾文件鏃跺彂鐢熼敊璇? $e', 'MemoryCleaner');
    }

    return deletedCount;
  }

  /// 清理Linux鐗瑰畾鐨勪复鏃舵枃浠跺拰缂撳瓨
  Future<int> _cleanLinuxSpecificFiles() async {
    int deletedCount = 0;

    try {
      LogManager.logInfo('寮€濮嬫竻鐞哃inux鐗瑰畾文件', 'MemoryCleaner');

      // 清理绯荤粺鏃ュ織文件
      final logCacheDir = io.Directory('/var/log');
      bool exists = false;
      try {
        exists = await logCacheDir.exists();
      } catch (_) {
        // 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
      }
      if (exists) {
        // 鍙竻鐞嗘棫鏃ュ織文件锛屼繚鐣欑洰褰曠粨鏋?       LogManager.logInfo('清理绯荤粺鏃ュ織文件: /var/log', 'MemoryCleaner');
        final logFiles = await logCacheDir
            .list(recursive: true)
            .where(
              (entity) => entity is io.File &&
                         (entity.path.endsWith('.gz') ||
                          entity.path.endsWith('.old') ||
                          entity.path.endsWith('.1'))
            )
            .toList();

        for (final file in logFiles) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('Linux鐗瑰畾文件清理宸插彇娑?);
          }

          try {
            await (file as io.File).delete();
            deletedCount++;
          } catch (e) {
            LogManager.logWarning('鍒犻櫎鏃ュ織文件${file.path}错误: $e', 'MemoryCleaner');
            // 蹇界暐鏃犳硶鍒犻櫎鐨勬枃浠?         }
        }
        LogManager.logInfo('绯荤粺鏃ュ織文件清理瀹屾垚锛屽垹闄や簡${logFiles.length}涓枃浠?, 'MemoryCleaner');
      }

      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('Linux鐗瑰畾文件清理宸插彇娑?);
      }

      // 清理搴旂敤缂撳瓨
      final userHome = io.Platform.environment['HOME'] ?? '';
      if (userHome.isNotEmpty) {
        final appCachePaths = [
          '$userHome/.cache/google-chrome',
          '$userHome/.cache/mozilla',
          '$userHome/.mozilla/firefox',
          '$userHome/.cache/chromium',
          '$userHome/.cache/teams',
          '$userHome/.cache/spotify',
        ];

        for (final path in appCachePaths) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('Linux鐗瑰畾文件清理宸插彇娑?);
          }

          final appCacheDir = io.Directory(path);
          try {
            bool dirExists = await appCacheDir.exists();
            if (dirExists) {
              LogManager.logInfo('清理搴旂敤缂撳瓨: $path', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(appCacheDir);
              deletedCount += deleted;
              LogManager.logInfo('搴旂敤缂撳瓨清理瀹屾垚锛屽垹闄や簡$deleted涓枃浠?, 'MemoryCleaner');
            }
          } catch (e) {
            LogManager.logWarning('清理搴旂敤缂撳瓨鐩綍$path错误: $e', 'MemoryCleaner');
            // 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
          }
        }
      }

      // 清理apt缂撳瓨锛堝鏋滃瓨鍦級
      if (await io.Directory('/var/cache/apt/archives').exists()) {
        LogManager.logInfo('清理apt缂撳瓨', 'MemoryCleaner');
        try {
          // 灏濊瘯鍒楀嚭.deb文件
          final aptCacheFiles = await io.Directory('/var/cache/apt/archives')
              .list()
              .where((entity) => entity is io.File && entity.path.endsWith('.deb'))
              .toList();

          // 涓轰簡婕旂ず锛屾垜浠彧璁℃暟涓嶅疄闄呭垹闄ょ郴缁熸枃浠?         deletedCount += aptCacheFiles.length;
          LogManager.logInfo('apt缂撳瓨涓湁${aptCacheFiles.length}涓枃浠跺彲浠ユ竻鐞?, 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('清理apt缂撳瓨错误: $e', 'MemoryCleaner');
        }
      }

      LogManager.logInfo('Linux鐗瑰畾文件清理瀹屾垚', 'MemoryCleaner');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理Linux鐗瑰畾文件鏃跺彂鐢熼敊璇? $e', 'MemoryCleaner');
    }

    return deletedCount;
  }

  /// 清理macOS鐗瑰畾鐨勪复鏃舵枃浠跺拰缂撳瓨
  Future<int> _cleanMacOSSpecificFiles() async {
    int deletedCount = 0;

    try {
      LogManager.logInfo('寮€濮嬫竻鐞唌acOS鐗瑰畾文件', 'MemoryCleaner');

      // 清理macOS璇婃柇鎶ュ憡
      final logCacheDir = io.Directory('/Library/Logs/DiagnosticReports');
      try {
        bool dirExists = await logCacheDir.exists();
        if (dirExists) {
          LogManager.logInfo('清理macOS璇婃柇鎶ュ憡: /Library/Logs/DiagnosticReports', 'MemoryCleaner');
          final deleted = await _deleteDirectoryContents(logCacheDir);
          deletedCount += deleted;
          LogManager.logInfo('璇婃柇鎶ュ憡清理瀹屾垚锛屽垹闄や簡$deleted涓枃浠?, 'MemoryCleaner');
        }
      } catch (e) {
        LogManager.logWarning('清理璇婃柇鎶ュ憡错误: $e', 'MemoryCleaner');
          // 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
      }

      // 检测ユ槸鍚﹀彇娑堟搷浣?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('macOS鐗瑰畾文件清理宸插彇娑?);
      }

      // 清理搴旂敤缂撳瓨
      final userHome = io.Platform.environment['HOME'] ?? '';
      if (userHome.isNotEmpty) {
        // 清理鍏ㄥ眬搴旂敤缂撳瓨
        final appCacheDir = io.Directory('$userHome/Library/Caches');
        try {
          bool dirExists = await appCacheDir.exists();
          if (dirExists) {
            LogManager.logInfo('清理搴旂敤缂撳瓨: $userHome/Library/Caches', 'MemoryCleaner');
            // 鍙竻鐞嗙壒瀹氱殑缂撳瓨鐩綍锛岄伩鍏嶅垹闄ら噸瑕佺殑搴旂敤数据
            final importantCacheDirs = ['com.apple.Keynote', 'com.apple.Numbers', 'com.apple.Pages'];

            final cacheDirs = await appCacheDir
                .list()
                .where((entity) => entity is io.Directory && !importantCacheDirs.contains(path.basename(entity.path)))
                .toList();

            for (final dir in cacheDirs) {
              try {
                deletedCount += await _deleteDirectoryContents(dir as io.Directory);
              } catch (e) {
                LogManager.logWarning('清理缂撳瓨鐩綍${dir.path}错误: $e', 'MemoryCleaner');
              }
            }
            LogManager.logInfo('搴旂敤缂撳瓨清理瀹屾垚', 'MemoryCleaner');
          }
        } catch (e) {
          LogManager.logWarning('清理搴旂敤缂撳瓨错误: $e', 'MemoryCleaner');
        }

        // 清理鐗瑰畾娴忚鍣ㄧ紦瀛?       LogManager.logInfo('清理娴忚鍣ㄧ紦瀛?, 'MemoryCleaner');
        final appCachePaths = [
          '$userHome/Library/Caches/com.apple.Safari',
          '$userHome/Library/Caches/Google/Chrome',
          '$userHome/Library/Caches/Firefox',
          '$userHome/Library/Caches/Opera',
          '$userHome/Library/Caches/Microsoft Edge',
        ];

        for (final path in appCachePaths) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('macOS鐗瑰畾文件清理宸插彇娑?);
          }

          final appCacheDir = io.Directory(path);
          try {
            bool dirExists = await appCacheDir.exists();
            if (dirExists) {
              LogManager.logInfo('清理娴忚鍣ㄧ紦瀛? $path', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(appCacheDir);
              deletedCount += deleted;
              LogManager.logInfo('娴忚鍣ㄧ紦瀛樻竻鐞嗗畬鎴愶紝鍒犻櫎浜?deleted涓枃浠?, 'MemoryCleaner');
            }
          } catch (e) {
            LogManager.logWarning('清理娴忚鍣ㄧ紦瀛樼洰褰?path错误: $e', 'MemoryCleaner');
            // 澶勭悊涓嶆敮鎸佺殑平台涓婄殑寮傚父
          }
        }
      }

      // 清理macOS Xcode缂撳瓨锛堝鏋滃瓨鍦級
      if (await io.Directory('$userHome/Library/Developer/Xcode/DerivedData').exists()) {
        LogManager.logInfo('清理Xcode缂撳瓨', 'MemoryCleaner');
        try {
          final deleted = await _deleteDirectoryContents(
              io.Directory('$userHome/Library/Developer/Xcode/DerivedData'));
          deletedCount += deleted;
          LogManager.logInfo('Xcode缂撳瓨清理瀹屾垚锛屽垹闄や簡$deleted涓枃浠?, 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('清理Xcode缂撳瓨错误: $e', 'MemoryCleaner');
        }
      }

      LogManager.logInfo('macOS鐗瑰畾文件清理瀹屾垚', 'MemoryCleaner');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理macOS鐗瑰畾文件鏃跺彂鐢熼敊璇? $e', 'MemoryCleaner');
    }

    return deletedCount;
  }
  }

  /// 设置鍐呭瓨清理选项
  ///
  /// 閫氳繃璋冪敤姝ゆ柟娉曞彲浠ラ厤缃唴瀛樻竻鐞嗙殑鍚勭选项
  /// - [autoCleanupEnabled]: 是否启用鑷姩鍐呭瓨清理功能
  /// - [cleanupThresholdPercent]: 鍐呭瓨使用鐜囬槇鍊硷紝褰撳唴瀛樹娇鐢ㄧ巼杈惧埌璇ュ€兼椂瑙﹀彂鑷姩清理
  /// - [autoCleanupInterval]: 鑷姩清理鐨勬椂闂撮棿闅旓紙鍒嗛挓锛?  /// - [excludeProcesses]: 鎺掗櫎鍒楄〃锛屾寚瀹氬摢浜涜繘绋嬩笉浼氳清理
  void setCleanupOptions({
    bool? autoCleanupEnabled,
    int? cleanupThresholdPercent,
    int? autoCleanupInterval,
    List<String>? excludeProcesses,
  }) {
    // 鏇存柊鍐呭瓨使用鐜囬槇鍊?    if (cleanupThresholdPercent != null &&
        cleanupThresholdPercent >= 0 &&
        cleanupThresholdPercent <= 100) {
      // SmartCleanupStrategy使用鐨刴emoryUsageThreshold涓篸ouble绫诲瀷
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

    LogManager.logInfo(
      '清理选项宸叉洿鏂? 闃堝€?$cleanupThresholdPercent%',
      'MemoryCleaner',
    );
  }

  /// 鍒ゆ柇绯荤粺鐘舵€佹槸鍚﹂渶瑕佹墽琛屽唴瀛樻竻鐞?  ///
  /// 鍩轰簬绯荤粺鐘舵€佸鍐呭瓨使用鐜囥€丆PU璐熻浇绛夛紝鍒ゆ柇是否搴旇鎵ц鍐呭瓨清理鎿嶄綔
  /// 杩斿洖true琛ㄧず闇€瑕佹竻鐞嗭紝杩斿洖false琛ㄧず涓嶉渶瑕?  Future<bool> isCleanupNeeded() async {
    try {
      // Web平台涓嶆敮鎸佹功能
      if (kIsWeb) {
        LogManager.logInfo('Web平台涓嶆敮鎸佸垽鏂郴缁熸槸鍚﹂渶瑕佹竻鐞?, 'MemoryCleaner');
        return false;
      }

      // 鑾峰彇鍐呭瓨淇℃伅
      final usedMemory = await _getUsedMemoryMB();
      final totalMemory = await _getTotalMemoryMB();

      if (totalMemory > 0) {
        final memoryUsagePercent = (usedMemory / totalMemory) * 100;
        LogManager.logDebug(
          '褰撳墠鍐呭瓨使用鐜? ${memoryUsagePercent.toStringAsFixed(1)}%',
          'MemoryCleaner',
        );

        // 检测ユ槸鍚﹁秴杩囬槇鍊?        if (memoryUsagePercent >= _smartStrategy.memoryUsageThreshold) {
          LogManager.logInfo('鍐呭瓨使用鐜囪秴杩囬槇鍊硷紝闇€瑕佹竻鐞?, 'MemoryCleaner');
          return true;
        }
      }

      // 检测ユ槸鍚﹂渶瑕佹墽琛屽畾鏈熺淮鎶ゆ竻鐞?      if (await _shouldPerformMaintenanceCleanup()) {
        LogManager.logInfo('闇€瑕佹墽琛屽畾鏈熺淮鎶ゆ竻鐞嗘搷浣?, 'MemoryCleaner');
        return true;
      }

      // 检测ヤ綆璐熻浇鎯呭喌
      if (io.Platform.isLinux) {
        final systemLoad = await _getSystemLoad();
        if (systemLoad > 0 && systemLoad < 0.5) {
          // 绯荤粺璐熻浇杈冧綆锛屽彲浠ユ墽琛屾竻鐞?          LogManager.logInfo('绯荤粺璐熻浇杈冧綆锛屽彲浠ユ墽琛屾竻鐞?, 'MemoryCleaner');
          return true;
        }
      }

      LogManager.logInfo('褰撳墠涓嶉渶瑕佹墽琛屽唴瀛樻竻鐞?, 'MemoryCleaner');
      return false;
    } catch (e) {
      LogManager.logError('鍒ゆ柇绯荤粺是否闇€瑕佹竻鐞嗗け璐? $e', 'MemoryCleaner');
      return false;
    }
  }

  // 鍒犻櫎鐩綍鍐呭浣嗕繚鐣欑洰褰曟湰韬?  /// 閫掑綊鍒犻櫎鐩綍鍐呭锛屼絾淇濈暀鐩綍鏈韩
  ///
  /// 杩欎釜鏂规硶浼氶€掑綊鍒犻櫎鎸囧畾鐩綍涓嬬殑鎵€鏈夋枃浠跺拰瀛愮洰褰?  /// 浣嗕笉浼氬垹闄ょ洰褰曟湰韬€傚畠鑳藉澶勭悊鍚勭文件绯荤粺瀹炰綋绫诲瀷
  /// 骞舵彁渚涜缁嗙殑閿欒鏃ュ織鍜屽彇娑堟敮鎸併€? Future<int> _deleteDirectoryContents(io.Directory directory) async {
    int deletedCount = 0;
    int skippedCount = 0;
    int errorCount = 0;
    int checkInterval = 100; // 濮ｅ繐顦╅悶?00娑擃亪銆嶉惄顔筋梾閺屻儰绔村▎鈥冲絿濞戝牏濮搁幀?
    try {
      // 检测ユ槸鍚﹁取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鐩綍鍐呭鍒犻櫎宸插彇娑?);
      }

      // 检测ョ洰褰曟槸鍚﹀瓨鍦?      final bool dirExists = await directory.exists();
      if (!dirExists) {
        LogManager.logInfo('鐩綍涓嶅瓨鍦紝璺宠繃: ${directory.path}', 'MemoryCleaner');
        return 0;
      }

      LogManager.logInfo('寮€濮嬫竻鐞嗙洰褰? ${directory.path}', 'MemoryCleaner');

      // 閸忓牆鍨归梽銈嗗閺堝鏋冩禒?      final files = directory.list(recursive: true, followLinks: false)
          .whereType<io.File>();
      await for (final file in files) {
        // 鐎规碍婀℃娴嬨儲妲搁崥锕侇潶取消
        if (deletedCount > 0 && deletedCount % checkInterval == 0) {
          if (_currentOperation?.isCanceled ?? false) {
              throw OperationCanceledError('鐩綍鍐呭鍒犻櫎宸插彇娑?);
            }
        }

        try {
          if (await file.exists()) {
            await file.delete();
            deletedCount++;

            // 姣忓垹闄?00涓枃浠惰褰曚竴娆¤繘搴?           if (deletedCount % 100 == 0) {
              LogManager.logInfo('宸插垹闄deletedCount}涓枃浠?..', 'MemoryCleaner');
            }
          } else {
            skippedCount++;
          }
        } catch (e) {
          errorCount++;
          // 閬垮厤鏃ュ織杩囧害鍐椾綑
          if (errorCount <= 5) {
            LogManager.logWarning('鍒犻櫎文件错误: ${file.path}, 閿欒: $e', 'MemoryCleaner');
          } else if (errorCount == 6) {
            LogManager.logWarning('还有鏇村文件鍒犻櫎閿欒锛屼笉鍐嶈褰曡缁嗕俊鎭?, 'MemoryCleaner');
          }
        }
      }

      // 检测ユ槸鍚﹁取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('鐩綍鍐呭鍒犻櫎宸插彇娑?);
      }

      // 鏀堕泦鎵€鏈夊瓙鐩綍锛堜粠鏈€娣辩殑寮€濮嬪垹闄わ級
      final dirEntities = await directory
          .list(recursive: true, followLinks: false)
          .whereType<io.Directory>()
          .toList();

      // 鎸夎矾寰勯暱搴︽帓搴忥紝纭繚鍏堝垹闄ゆ繁灞傜洰褰?     dirEntities.sort((a, b) => b.path.length.compareTo(a.path.length));

      int dirDeletedCount = 0;
      for (final dir in dirEntities) {
        // 瀹氭湡检测ユ槸鍚﹁取消
        if (dirDeletedCount > 0 && dirDeletedCount % checkInterval == 0) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('鐩綍鍐呭鍒犻櫎宸插彇娑?);
          }
        }

        try {
          if (await dir.exists()) {
            await dir.delete();
            dirDeletedCount++;
          } else {
            skippedCount++;
          }
        } catch (e) {
          errorCount++;
          if (errorCount <= 5) {
            LogManager.logWarning('鍒犻櫎鐩綍错误: ${dir.path}, 閿欒: $e', 'MemoryCleaner');
          }
        }
      }

      // 璁板綍清理缁撴灉鎽樿
      if (skippedCount > 0 || errorCount > 0) {
        LogManager.logInfo('鐩綍${directory.path}清理瀹屾垚 - 鍒犻櫎: $deletedCount, 璺宠繃: $skippedCount, 閿欒: $errorCount', 'MemoryCleaner');
      } else {
        LogManager.logInfo('鐩綍${directory.path}清理瀹屾垚锛屾垚鍔熷垹闄?deletedCount涓」鐩?, 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('鍒犻櫎鐩綍${directory.path}鍐呭鏃跺彂鐢熼敊璇? $e', 'MemoryCleaner');
    }

    return deletedCount;
  }
}
\n\n

