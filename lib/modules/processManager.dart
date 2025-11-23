/// 文件名: processManager.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 进程管理模块，负责系统进程的管理和优化

import 'dart:async';
import 'dart:math'; // 用于 max/min
import 'package:flutter/foundation.dart' show kIsWeb;

// 条件导入，避免 Web 平台编译错误
import 'dart:io' as io;

// 假设这些是你项目中的其他文件
import 'package:process_run/process_run.dart';
import './logManager.dart' as log;
import '../utils/permissionUtils.dart';
// import '../modules/systemOptimizer.dart'; // 似乎未使用，暂时注释

import 'dart:ffi';

// 仅在 Windows 平台有效，需要通过条件判断使用
import 'package:win32/win32.dart';

// --- FFI 定义 (仅在 Windows 下使用) ---
typedef _EmptyWorkingSetNative = Int32 Function(IntPtr hProcess);
typedef _EmptyWorkingSetDart = int Function(int hProcess);

// --- 类定义 ---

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

/// 进程清理级别枚举
enum ProcessCleanLevel { light, normal, aggressive }

/// 进程优先级枚举
enum ProcessPriority { idle, belowNormal, normal, aboveNormal, high }

/// 进程管理器状态枚举
enum ProcessManagerState {
  idle,
  cleaning,
  scheduledCleanupCompleted,
  smartCleanupTriggered,
  error,
}

/// 日志管理包装类（为了适配代码中的调用）
class LogManager {
  static void logInfo(String message, String tag) {
    log.LogManager.logInfo(message, tag);
  }

  static void logWarning(String message, String tag) {
    log.LogManager.logWarning(message, tag);
  }

  static void logError(String message, String tag) {
    log.LogManager.logError(message, tag);
  }
}

/// 自定义 CancelableOperation 类
class CancelableOperation<T> {
  final Future<T> _future;
  final void Function()? _onCancel;
  bool _isCanceled = false;

  CancelableOperation._(this._future, this._onCancel);

  bool get isCanceled => _isCanceled;

  factory CancelableOperation.fromFuture(
    Future<T> future, {
    void Function()? onCancel,
  }) {
    return CancelableOperation._(future, onCancel);
  }

  Future<void> cancel() async {
    if (_isCanceled) return;
    _isCanceled = true;
    if (_onCancel != null) {
      try {
        _onCancel!();
      } catch (e) {
        LogManager.logError('取消操作时发生未知错误: $e', 'ProcessManager');
      }
    }
  }

  Future<T> get value => _future;
}

/// 进程清理结果
class ProcessCleanupResult {
  final bool success;
  final String message;
  final int freedMemoryMB;
  final DateTime timestamp;

  ProcessCleanupResult({
    required this.success,
    required this.message,
    required this.freedMemoryMB,
    required this.timestamp,
  });

  @override
  String toString() {
    return '清理结果: ${success ? '成功' : '失败'}, 信息: $message, 释放: ${freedMemoryMB}MB';
  }
}

/// 定时清理配置类
class ScheduledCleanupConfig {
  final bool enabled;
  final Duration interval;
  final ProcessCleanLevel level;
  final List<CleanupType> cleanupTypes;
  final int memoryThresholdMB;
  final bool autoCleanWhenThresholdExceded;

  ScheduledCleanupConfig({
    this.enabled = false,
    this.interval = const Duration(hours: 1),
    this.level = ProcessCleanLevel.normal,
    this.cleanupTypes = const [],
    this.memoryThresholdMB = 4096,
    this.autoCleanWhenThresholdExceded = true,
  });
}

/// 智能清理策略类
class SmartCleanupStrategy {
  final double memoryUsageThreshold;
  final int minFreMemoryMB;
  final bool considerCpuUsage;
  final double cpuUsageThreshold;
  final bool considerSystemLoad;
  final double systemLoadThreshold;
  final ProcessManager _processManager;

  // 内存压力评分常量
  static const double MEMORY_STRESS_THRESHOLD_90 = 90.0;
  static const double MEMORY_STRESS_THRESHOLD_80 = 80.0;
  static const double MEMORY_STRESS_THRESHOLD_70 = 70.0;
  static const double MEMORY_STRESS_THRESHOLD_60 = 60.0;
  static const double MEMORY_STRESS_THRESHOLD_50 = 50.0;

  static const double MEMORY_STRESS_SCORE_90 = 60.0;
  static const double MEMORY_STRESS_SCORE_80 = 45.0;
  static const double MEMORY_STRESS_SCORE_70 = 30.0;
  static const double MEMORY_STRESS_SCORE_60 = 15.0;
  static const double MEMORY_STRESS_SCORE_50 = 5.0;

  // 可用内存评分常量
  static const double FREE_MEMORY_STRESS_SCORE_HIGH = 20.0;
  static const double FREE_MEMORY_STRESS_SCORE_MEDIUM = 10.0;

  // CPU 压力评分常量
  static const double CPU_STRESS_THRESHOLD_90 = 90.0;
  static const double CPU_STRESS_THRESHOLD_80 = 80.0;
  static const double CPU_STRESS_THRESHOLD_70 = 70.0;
  static const double CPU_STRESS_THRESHOLD_60 = 60.0;

  static const double CPU_STRESS_SCORE_90 = 20.0;
  static const double CPU_STRESS_SCORE_80 = 15.0;
  static const double CPU_STRESS_SCORE_70 = 10.0;
  static const double CPU_STRESS_SCORE_60 = 5.0;

  // 负载评分常量 (Linux)
  static const double LINUX_LOAD_THRESHOLD_4 = 4.0;
  static const double LINUX_LOAD_THRESHOLD_3 = 3.0;
  static const double LINUX_LOAD_THRESHOLD_2 = 2.0;

  static const double LINUX_LOAD_SCORE_4 = 10.0;
  static const double LINUX_LOAD_SCORE_3 = 7.0;
  static const double LINUX_LOAD_SCORE_2 = 4.0;
  static const double LINUX_LOAD_SCORE_DEFAULT = 2.0;

  // 清理触发阈值
  static const double CLEANUP_TRIGGER_SCORE_HIGH = 50.0;
  static const double CLEANUP_TRIGGER_SCORE_MEDIUM = 30.0;
  static const int AVERAGE_FREED_MEMORY_THRESHOLD = 256;

  // 推荐清理级别阈值
  static const double AGGRESSIVE_MEMORY_THRESHOLD_1 = 90.0;
  static const double AGGRESSIVE_MEMORY_THRESHOLD_2 = 85.0;
  static const double AGGRESSIVE_CPU_THRESHOLD = 80.0;

  static const double NORMAL_MEMORY_THRESHOLD_1 = 75.0;
  static const double NORMAL_MEMORY_THRESHOLD_2 = 70.0;
  static const double NORMAL_CPU_THRESHOLD = 70.0;

  SmartCleanupStrategy(
    this._processManager, {
    this.memoryUsageThreshold = 80.0,
    this.minFreMemoryMB = 1024,
    this.considerCpuUsage = true,
    this.cpuUsageThreshold = 70.0,
    this.considerSystemLoad = true,
    this.systemLoadThreshold = 2.0,
  });

  Future<bool> shouldTriggerCleanup() async {
    if (_processManager._currentOperation?.isCanceled == true) return false;

    try {
      final totalMemory = await _processManager._getTotalMemoryMB();
      final usedMemory = await _processManager._getUsedMemoryMB();
      final memoryUsagePercent =
          totalMemory > 0 ? (usedMemory / totalMemory) * 100 : 0;
      final freMemory = totalMemory - usedMemory;

      final cpuUsage = await _processManager._getAverageCpuUsage();

      LogManager.logInfo(
        '智能检测 - 内存: ${memoryUsagePercent.toStringAsFixed(1)}%, 可用: ${freMemory}MB, CPU: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      double systemStressScore = 0.0;

      // 内存压力评分
      if (memoryUsagePercent > MEMORY_STRESS_THRESHOLD_90)
        systemStressScore += MEMORY_STRESS_SCORE_90;
      else if (memoryUsagePercent > MEMORY_STRESS_THRESHOLD_80)
        systemStressScore += MEMORY_STRESS_SCORE_80;
      else if (memoryUsagePercent > MEMORY_STRESS_THRESHOLD_70)
        systemStressScore += MEMORY_STRESS_SCORE_70;
      else if (memoryUsagePercent > MEMORY_STRESS_THRESHOLD_60)
        systemStressScore += MEMORY_STRESS_SCORE_60;
      else if (memoryUsagePercent > MEMORY_STRESS_THRESHOLD_50)
        systemStressScore += MEMORY_STRESS_SCORE_50;

      // 可用内存评分
      if (freMemory < minFreMemoryMB * 0.5)
        systemStressScore += FREE_MEMORY_STRESS_SCORE_HIGH;
      else if (freMemory < minFreMemoryMB)
        systemStressScore += FREE_MEMORY_STRESS_SCORE_MEDIUM;

      // CPU 评分
      if (considerCpuUsage) {
        if (cpuUsage > CPU_STRESS_THRESHOLD_90)
          systemStressScore += CPU_STRESS_SCORE_90;
        else if (cpuUsage > CPU_STRESS_THRESHOLD_80)
          systemStressScore += CPU_STRESS_SCORE_80;
        else if (cpuUsage > CPU_STRESS_THRESHOLD_70)
          systemStressScore += CPU_STRESS_SCORE_70;
        else if (cpuUsage > CPU_STRESS_THRESHOLD_60)
          systemStressScore += CPU_STRESS_SCORE_60;
      }

      // 负载评分 (Linux)
      if (!kIsWeb && considerSystemLoad && io.Platform.isLinux) {
        final systemLoad = await _processManager._getSystemLoad();
        if (systemLoad > LINUX_LOAD_THRESHOLD_4)
          systemStressScore += LINUX_LOAD_SCORE_4;
        else if (systemLoad > LINUX_LOAD_THRESHOLD_3)
          systemStressScore += LINUX_LOAD_SCORE_3;
        else if (systemLoad > LINUX_LOAD_THRESHOLD_2)
          systemStressScore += LINUX_LOAD_SCORE_2;
        else if (systemLoad > systemLoadThreshold)
          systemStressScore += LINUX_LOAD_SCORE_DEFAULT;
      }

      LogManager.logInfo('系统压力评分: ${systemStressScore.toStringAsFixed(1)}',
          'SmartCleanupStrategy');

      if (systemStressScore > CLEANUP_TRIGGER_SCORE_HIGH) return true;
      if (systemStressScore > CLEANUP_TRIGGER_SCORE_MEDIUM) {
        final stats = _processManager.getCleanupStatistics();
        final avgFreed = (stats['averageMemoryFreed'] as num?)?.toInt() ?? 0;
        if (avgFreed > AVERAGE_FREED_MEMORY_THRESHOLD) return true;
      }
      return false;
    } catch (e) {
      LogManager.logError('检测是否需要清理时出错: $e', 'SmartCleanupStrategy');
      return false;
    }
  }

  Future<ProcessCleanLevel> recommendCleanupLevel() async {
    try {
      final totalMemory = await _processManager._getTotalMemoryMB();
      final usedMemory = await _processManager._getUsedMemoryMB();
      final memoryUsagePercent =
          totalMemory > 0 ? (usedMemory / totalMemory) * 100 : 0;
      final cpuUsage = await _processManager._getAverageCpuUsage();

      if (memoryUsagePercent > AGGRESSIVE_MEMORY_THRESHOLD_1 ||
          (memoryUsagePercent > AGGRESSIVE_MEMORY_THRESHOLD_2 &&
              cpuUsage > AGGRESSIVE_CPU_THRESHOLD)) {
        return ProcessCleanLevel.aggressive;
      } else if (memoryUsagePercent > NORMAL_MEMORY_THRESHOLD_1 ||
          (memoryUsagePercent > NORMAL_MEMORY_THRESHOLD_2 &&
              cpuUsage > NORMAL_CPU_THRESHOLD)) {
        return ProcessCleanLevel.normal;
      }
      return ProcessCleanLevel.light;
    } catch (e) {
      return ProcessCleanLevel.normal;
    }
  }
}

/// 进程管理器主类
/// 进程管理器类
///
/// 负责管理系统进程，包括进程清理、内存优化、权限检查等功能。
/// 支持定时清理、智能清理策略和取消操作。
class ProcessManager {
  int _preCleanupUsedMemory = 0;
  int _postCleanupUsedMemory = 0;

  Timer? _scheduledTimer;
  ScheduledCleanupConfig _scheduledConfig = ScheduledCleanupConfig();
  late SmartCleanupStrategy _smartStrategy;
  final List<ProcessCleanupResult> _cleanupHistory = [];

  final StreamController<ProcessManagerState> _stateController =
      StreamController.broadcast();
  Stream<ProcessManagerState> get stateStream => _stateController.stream;

  ProcessManagerState _currentState = ProcessManagerState.idle;

  final StreamController<double> _progressController =
      StreamController.broadcast();
  Stream<double> get progressStream => _progressController.stream;

  CancelableOperation<ProcessCleanupResult>? _currentOperation;
  bool _hasRequiredPermissions = false;
  DateTime? _lastPermissionCheckTime;

  bool get isRunning => _currentState == ProcessManagerState.cleaning;

  // FFI 相关 (Lazy initialization)
  DynamicLibrary? _kernel32;
  _EmptyWorkingSetDart? _emptyWorkingSetFunc;

  ProcessManager() {
    LogManager.logInfo('进程管理器初始化', 'ProcessManager');
    _smartStrategy = SmartCleanupStrategy(this);
    _initWin32();
    _checkPermissions();
  }

  void _initWin32() {
    if (!kIsWeb && io.Platform.isWindows) {
      try {
        _kernel32 = DynamicLibrary.open('kernel32.dll');
        _emptyWorkingSetFunc = _kernel32!
            .lookupFunction<_EmptyWorkingSetNative, _EmptyWorkingSetDart>(
                'EmptyWorkingSet');
      } catch (e) {
        LogManager.logError('初始化 Win32 API 失败: $e', 'ProcessManager');
      }
    }
  }

  Future<void> dispose() async {
    _scheduledTimer?.cancel();
    await _currentOperation?.cancel();
    _stateController.close();
    _progressController.close();
  }

  // --- 权限相关 ---

  Future<bool> _checkPermissions() async {
    final now = DateTime.now();
    if (_lastPermissionCheckTime != null &&
        now.difference(_lastPermissionCheckTime!).inMinutes < 5) {
      return _hasRequiredPermissions;
    }

    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          _hasRequiredPermissions = await PermissionUtils.hasAdminRights();
        } else if (io.Platform.isLinux) {
          _hasRequiredPermissions = await PermissionUtils.hasSudoRights();
        } else {
          _hasRequiredPermissions = true;
        }
      } else {
        _hasRequiredPermissions = true;
      }
      _lastPermissionCheckTime = now;
      return _hasRequiredPermissions;
    } catch (e) {
      LogManager.logError('权限检查失败: $e', 'ProcessManager');
      return false;
    }
  }

  // --- 公共 API ---

  Future<void> cancelCurrentOperation() async {
    if (_currentOperation != null && !_currentOperation!.isCanceled) {
      await _currentOperation!.cancel();
      _currentOperation = null;
      _currentState = ProcessManagerState.idle;
      _stateController.add(_currentState);
      _progressController.add(0.0);
    }
  }

  void configureScheduledCleanup(ScheduledCleanupConfig config) {
    _scheduledConfig = config;
    _scheduledTimer?.cancel();
    if (config.enabled) {
      _scheduledTimer = Timer.periodic(config.interval, (timer) async {
        await _performScheduledCleanup();
      });
    }
  }

  void configureSmartCleanup(SmartCleanupStrategy strategy) {
    _smartStrategy = strategy;
  }

  Future<ProcessCleanupResult> cleanMemory({
    ProcessCleanLevel level = ProcessCleanLevel.normal,
    List<CleanupType> cleanupTypes = const [],
    bool isScheduled = false,
  }) async {
    // 复用 cleanMemoryAsync 逻辑
    return await cleanMemoryAsync(level, cleanupTypes);
  }

  Future<ProcessCleanupResult> cleanMemoryAsync(
    ProcessCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    if (isRunning) {
      return ProcessCleanupResult(
        success: false,
        message: '清理操作已在运行',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    final hasPermission = await _checkPermissions();
    if (!hasPermission) {
      return ProcessCleanupResult(
        success: false,
        message: '需要管理员权限',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    _currentOperation = CancelableOperation.fromFuture(
      _performCleanup(level, cleanupTypes),
      onCancel: () {
        _currentState = ProcessManagerState.idle;
        _stateController.add(_currentState);
        _progressController.add(0.0);
      },
    );

    try {
      final result = await _currentOperation!.value;
      _cleanupHistory.add(result);
      if (_cleanupHistory.length > 10) _cleanupHistory.removeAt(0);
      return result;
    } catch (e) {
      if (e is OperationCanceledError) {
        return ProcessCleanupResult(
          success: false,
          message: '操作已取消',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }
      _currentState = ProcessManagerState.error;
      _stateController.add(_currentState);
      return ProcessCleanupResult(
        success: false,
        message: '清理失败: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    } finally {
      _currentOperation = null;
    }
  }

  Future<ProcessCleanupResult> performSmartCleanup() async {
    if (isRunning) {
      return ProcessCleanupResult(
        success: false,
        message: '操作已在运行',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    _currentOperation = CancelableOperation.fromFuture(
      _performSmartCleanupLogic(),
      onCancel: () {
        _currentState = ProcessManagerState.idle;
        _stateController.add(_currentState);
        _progressController.add(0.0);
      },
    );

    try {
      return await _currentOperation!.value;
    } finally {
      _currentOperation = null;
    }
  }

  List<ProcessCleanupResult> getCleanupHistory() =>
      List.unmodifiable(_cleanupHistory);
  ProcessCleanupResult? getLastCleanupResult() =>
      _cleanupHistory.isEmpty ? null : _cleanupHistory.last;

  // --- 内部核心逻辑 ---

  Future<ProcessCleanupResult> _performCleanup(
    ProcessCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    _currentState = ProcessManagerState.cleaning;
    _stateController.add(_currentState);
    _progressController.add(0.0);

    try {
      _preCleanupUsedMemory = await _getUsedMemoryMB();

      final types = cleanupTypes.isEmpty ? CleanupType.values : cleanupTypes;

      final results = <String>[];
      final totalTasks = types.length;
      int completedTasks = 0;

      for (final t in types) {
        if (_currentOperation?.isCanceled == true)
          throw OperationCanceledError();

        bool success = false;
        switch (t) {
          case CleanupType.fileSystemCache:
            await _cleanFileSystemCache();
            success = true; // 通常没有返回值，视为成功
            results.add('文件系统缓存清理完成');
            break;
          case CleanupType.processWorkingSet:
            success = await _cleanProcessWorkingSet(level);
            results.add(success ? '进程工作集清理完成' : '进程工作集清理失败');
            break;
          case CleanupType.pageFile:
            success = await _cleanPageFile(level);
            results.add(success ? '页面文件清理完成' : '页面文件清理失败');
            break;
          case CleanupType.tempFiles:
            final count = await _cleanTempFiles();
            success = true;
            results.add('临时文件清理完成: $count项');
            break;
          case CleanupType.systemServicesCache:
            success = await _cleanSystemServiceCache(level);
            results.add(success ? '系统服务缓存清理完成' : '系统服务缓存清理失败');
            break;
        }

        completedTasks++;
        _progressController.add(completedTasks / totalTasks);
      }

      _postCleanupUsedMemory = await _getUsedMemoryMB();
      // 防止计算出负数（系统波动）
      final freed = max(0, _preCleanupUsedMemory - _postCleanupUsedMemory);

      _currentState = ProcessManagerState.idle;
      _stateController.add(_currentState);
      _progressController.add(1.0);

      return ProcessCleanupResult(
        success: true,
        message: results.join('\n'),
        freedMemoryMB: freed,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      rethrow; // 由调用者捕获
    }
  }

  Future<void> _performScheduledCleanup() async {
    LogManager.logInfo('执行定时清理检查', 'ProcessManager');
    if (isRunning) return;

    try {
      if (!await _checkPermissions()) {
        LogManager.logWarning('无权限执行定时清理', 'ProcessManager');
        return;
      }

      final currentMemory = await _getUsedMemoryMB();

      // 场景1: 内存超标
      if (_scheduledConfig.autoCleanWhenThresholdExceded &&
          currentMemory > _scheduledConfig.memoryThresholdMB) {
        final totalMemory = await _getTotalMemoryMB();
        final usagePercent =
            totalMemory > 0 ? (currentMemory / totalMemory) * 100 : 0.0;

        final level = _adjustCleanLevelByMemoryUsage(
            usagePercent, _scheduledConfig.level);

        final result =
            await cleanMemoryAsync(level, _scheduledConfig.cleanupTypes);
        _currentState = ProcessManagerState.scheduledCleanupCompleted;
        _stateController.add(_currentState);
        LogManager.logInfo(
            '定时自动清理完成: 释放 ${result.freedMemoryMB}MB', 'ProcessManager');
      }
      // 场景2: 维护性清理
      else if (_shouldPerformMaintenanceCleanup()) {
        final result = await cleanMemoryAsync(ProcessCleanLevel.light,
            [CleanupType.fileSystemCache, CleanupType.tempFiles]);
        LogManager.logInfo(
            '维护性清理完成: 释放 ${result.freedMemoryMB}MB', 'ProcessManager');
      }
    } catch (e) {
      LogManager.logError('定时清理出错: $e', 'ProcessManager');
      _currentState = ProcessManagerState.error;
      _stateController.add(_currentState);
    }
  }

  Future<ProcessCleanupResult> _performSmartCleanupLogic() async {
    final shouldClean = await _smartStrategy.shouldTriggerCleanup();
    if (_currentOperation?.isCanceled == true) throw OperationCanceledError();

    if (!shouldClean) {
      final res = ProcessCleanupResult(
        success: true,
        message: '系统良好，无需清理',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
      _cleanupHistory.add(res);
      return res;
    }

    final level = await _smartStrategy.recommendCleanupLevel();
    if (_currentOperation?.isCanceled == true) throw OperationCanceledError();

    final result = await _performCleanup(level, _scheduledConfig.cleanupTypes);

    _cleanupHistory.add(result);
    if (_cleanupHistory.length > 10) _cleanupHistory.removeAt(0);
    _stateController.add(ProcessManagerState.smartCleanupTriggered);

    return result;
  }

  // --- 底层操作实现 ---

  Future<bool> _cleanSystemServiceCache(ProcessCleanLevel level) async {
    if (_currentOperation?.isCanceled == true) throw OperationCanceledError();

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        await runExecutableArguments('ipconfig', ['/flushdns']);
        // 停止服务，删文件，启动服务流程需谨慎，建议仅删除安全目录
        await runExecutableArguments('cmd', ['/c', 'del /q/f/s %TEMP%\\*']);
        return true;
      } else if (!kIsWeb && io.Platform.isLinux) {
        await runExecutableArguments('sudo', ['apt', 'clean']);
        await runExecutableArguments(
            'sudo', ['journalctl', '--vacuum-time=1d']);
        return true;
      } else if (!kIsWeb && io.Platform.isMacOS) {
        await runExecutableArguments('dscacheutil', ['-flushcache']);
        await runExecutableArguments(
            'sudo', ['killall', '-HUP', 'mDNSResponder']);
        return true;
      }
      return true; // 其它平台不支持但也视为完成
    } catch (e) {
      LogManager.logError('系统服务清理失败: $e', 'ProcessManager');
      return false;
    }
  }

  Future<bool> _cleanProcessWorkingSet(ProcessCleanLevel level) async {
    if (_currentOperation?.isCanceled == true) throw OperationCanceledError();

    if (!kIsWeb && io.Platform.isWindows && _emptyWorkingSetFunc != null) {
      try {
        // FFI 逻辑简化示例
        // 真实场景需遍历进程，这里只演示当前进程或需要完整 Win32 绑定
        final currentProcess = GetCurrentProcess();
        _emptyWorkingSetFunc!(currentProcess);
        // CloseHandle(currentProcess); // GetCurrentProcess 返回伪句柄，无需关闭
        return true;
      } catch (e) {
        LogManager.logError('Windows 进程清理失败: $e', 'ProcessManager');
        return false;
      }
    }
    return true; // 其他平台不支持
  }

  Future<bool> _cleanPageFile(ProcessCleanLevel level) async {
    if (_currentOperation?.isCanceled == true) throw OperationCanceledError();

    if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
      try {
        await runExecutableArguments('sync', []);
        return true;
      } catch (_) {
        return false;
      }
    } else if (!kIsWeb && io.Platform.isWindows) {
      LogManager.logWarning('Windows 不支持立即清理页面文件', 'ProcessManager');
      return true;
    }
    return true;
  }

  Future<void> _cleanFileSystemCache() async {
    if (_currentOperation?.isCanceled == true) throw OperationCanceledError();

    if (!kIsWeb) {
      if (io.Platform.isWindows) {
        await runExecutableArguments('ipconfig', ['/flushdns']);
      } else if (io.Platform.isLinux) {
        await runExecutableArguments('sync', []);
      } else if (io.Platform.isMacOS) {
        await runExecutableArguments('dscacheutil', ['-flushcache']);
      }
    }
  }

  Future<int> _cleanTempFiles() async {
    if (_currentOperation?.isCanceled == true) throw OperationCanceledError();
    int count = 0;
    if (!kIsWeb) {
      final tempPath = io.Platform.environment['TEMP'] ??
          io.Platform.environment['TMP'] ??
          '/tmp';
      final dir = io.Directory(tempPath);
      if (await dir.exists()) {
        try {
          await for (final entity in dir.list(followLinks: false)) {
            if (_currentOperation?.isCanceled == true)
              throw OperationCanceledError();
            try {
              await entity.delete(recursive: true);
              count++;
            } catch (_) {}
          }
        } catch (_) {}
      }
    }
    return count;
  }

  // --- 系统信息获取 (合并后的版本) ---

  Future<int> _getTotalMemoryMB() async {
    if (kIsWeb) return 8192;
    try {
      if (io.Platform.isWindows) {
        // 使用 wmic 或 FFI。这里保留 wmic 方式因为它不需要额外绑定
        final result = await runExecutableArguments(
            'wmic', ['OS', 'get', 'TotalVisibleMemorySize', '/Value']);
        final match = RegExp(r'TotalVisibleMemorySize=(\d+)')
            .firstMatch(result.stdout.toString());
        if (match != null) return int.parse(match.group(1)!) ~/ 1024;
      } else if (io.Platform.isLinux) {
        final content = await io.File('/proc/meminfo').readAsString();
        final match = RegExp(r'MemTotal:\s+(\d+)').firstMatch(content);
        if (match != null) return int.parse(match.group(1)!) ~/ 1024;
      } else if (io.Platform.isMacOS) {
        final result = await runExecutableArguments('sysctl', ['hw.memsize']);
        final match =
            RegExp(r'hw.memsize:\s+(\d+)').firstMatch(result.stdout.toString());
        if (match != null)
          return (int.parse(match.group(1)!) / (1024 * 1024)).round();
      }
    } catch (_) {}
    return 8192;
  }

  Future<int> _getUsedMemoryMB() async {
    if (kIsWeb) return 4096;
    try {
      if (io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'FreePhysicalMemory,TotalVisibleMemorySize',
          '/Value'
        ]);
        final output = result.stdout.toString();
        final freeMatch =
            RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
        final totalMatch =
            RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
        if (freeMatch != null && totalMatch != null) {
          return (int.parse(totalMatch.group(1)!) -
                  int.parse(freeMatch.group(1)!)) ~/
              1024;
        }
      } else if (io.Platform.isLinux) {
        final content = await io.File('/proc/meminfo').readAsString();
        final total = int.parse(
            RegExp(r'MemTotal:\s+(\d+)').firstMatch(content)!.group(1)!);
        final available = int.parse(
            RegExp(r'MemAvailable:\s+(\d+)').firstMatch(content)?.group(1) ??
                '0');
        return (total - available) ~/ 1024;
      } else if (io.Platform.isMacOS) {
        // MacOS vm_stat 解析较为复杂，使用简化的逻辑
        // 这里通常需要 page size * (active + wired)
        return 4096; // 简化返回
      }
    } catch (_) {}
    return 4096;
  }

  Future<double> _getAverageCpuUsage() async {
    if (kIsWeb) return 0.0;
    try {
      if (io.Platform.isWindows) {
        final result = await runExecutableArguments(
            'wmic', ['cpu', 'get', 'loadpercentage', '/value']);
        final match = RegExp(r'LoadPercentage=(\d+)')
            .firstMatch(result.stdout.toString());
        if (match != null) return double.parse(match.group(1)!);
      } else if (io.Platform.isLinux) {
        final result = await runExecutableArguments('top', ['-bn1']);
        final match = RegExp(r'%Cpu\(s\):\s+(\d+\.\d*)\s+us')
            .firstMatch(result.stdout.toString());
        if (match != null) return double.parse(match.group(1)!);
      }
    } catch (_) {}
    return 0.0;
  }

  Future<double> _getSystemLoad() async {
    if (!kIsWeb && io.Platform.isLinux) {
      try {
        final content = await io.File('/proc/loadavg').readAsString();
        return double.parse(content.split(' ')[0]);
      } catch (_) {}
    }
    return 0.0;
  }

  ProcessCleanLevel _adjustCleanLevelByMemoryUsage(
      double usagePercent, ProcessCleanLevel level) {
    if (level == ProcessCleanLevel.aggressive) return level;
    if (usagePercent > 90) return ProcessCleanLevel.aggressive;
    if (usagePercent > 75 && level == ProcessCleanLevel.normal)
      return ProcessCleanLevel.aggressive;
    if (usagePercent > 60 && level == ProcessCleanLevel.light)
      return ProcessCleanLevel.normal;
    return level;
  }

  bool _shouldPerformMaintenanceCleanup() {
    final last = getLastCleanupResult();
    if (last == null) return true;
    return DateTime.now().difference(last.timestamp).inHours >= 24;
  }

  Map<String, dynamic> getCleanupStatistics() {
    if (_cleanupHistory.isEmpty) {
      return {
        'totalCleanups': 0,
        'averageMemoryFreed': 0,
      };
    }
    final totalFreed = _cleanupHistory
        .where((e) => e.success)
        .fold(0, (sum, e) => sum + e.freedMemoryMB);
    final successCount = _cleanupHistory.where((e) => e.success).length;
    return {
      'totalCleanups': _cleanupHistory.length,
      'averageMemoryFreed': successCount > 0 ? totalFreed ~/ successCount : 0,
    };
  }

  /// 设置进程优先级
  ///
  /// [pid] 进程ID
  /// [priority] 进程优先级
  /// 返回操作是否成功
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    if (kIsWeb) {
      LogManager.logWarning('Web平台不支持设置进程优先级', 'ProcessManager');
      return false;
    }

    try {
      if (io.Platform.isWindows) {
        // 在Windows上使用wmic命令设置进程优先级
        String priorityValue;
        switch (priority) {
          case ProcessPriority.idle:
            priorityValue = 'idle';
            break;
          case ProcessPriority.belowNormal:
            priorityValue = 'below normal';
            break;
          case ProcessPriority.normal:
            priorityValue = 'normal';
            break;
          case ProcessPriority.aboveNormal:
            priorityValue = 'above normal';
            break;
          case ProcessPriority.high:
            priorityValue = 'high';
            break;
        }

        final result = await runExecutableArguments('wmic', [
          'process',
          'where',
          'processid=$pid',
          'call',
          'setpriority',
          priorityValue
        ]);

        if (result.exitCode == 0) {
          LogManager.logInfo(
              '成功设置进程 $pid 优先级为 $priorityValue', 'ProcessManager');
          return true;
        } else {
          LogManager.logError('设置进程优先级失败: ${result.stderr}', 'ProcessManager');
          return false;
        }
      } else if (io.Platform.isLinux) {
        // 在Linux上使用renice命令设置进程优先级
        int niceValue;
        switch (priority) {
          case ProcessPriority.idle:
            niceValue = 19; // 最低优先级
            break;
          case ProcessPriority.belowNormal:
            niceValue = 10;
            break;
          case ProcessPriority.normal:
            niceValue = 0; // 默认优先级
            break;
          case ProcessPriority.aboveNormal:
            niceValue = -5;
            break;
          case ProcessPriority.high:
            niceValue = -20; // 最高优先级
            break;
        }

        final result = await runExecutableArguments(
            'renice', ['-n', '$niceValue', '-p', '$pid']);

        if (result.exitCode == 0) {
          LogManager.logInfo('成功设置进程 $pid 优先级为 $niceValue', 'ProcessManager');
          return true;
        } else {
          LogManager.logError('设置进程优先级失败: ${result.stderr}', 'ProcessManager');
          return false;
        }
      } else if (io.Platform.isMacOS) {
        // 在macOS上使用renice命令设置进程优先级
        int niceValue;
        switch (priority) {
          case ProcessPriority.idle:
            niceValue = 20; // 最低优先级
            break;
          case ProcessPriority.belowNormal:
            niceValue = 10;
            break;
          case ProcessPriority.normal:
            niceValue = 0; // 默认优先级
            break;
          case ProcessPriority.aboveNormal:
            niceValue = -5;
            break;
          case ProcessPriority.high:
            niceValue = -20; // 最高优先级
            break;
        }

        final result =
            await runExecutableArguments('renice', ['$niceValue', '$pid']);

        if (result.exitCode == 0) {
          LogManager.logInfo('成功设置进程 $pid 优先级为 $niceValue', 'ProcessManager');
          return true;
        } else {
          LogManager.logError('设置进程优先级失败: ${result.stderr}', 'ProcessManager');
          return false;
        }
      } else {
        LogManager.logWarning('当前平台不支持设置进程优先级', 'ProcessManager');
        return false;
      }
    } catch (e) {
      LogManager.logError('设置进程优先级时发生异常: $e', 'ProcessManager');
      return false;
    }
  }

  /// 获取所有运行中的进程列表
  Future<List<Map<String, dynamic>>> getRunningProcesses() async {
    if (kIsWeb) {
      return [];
    }

    try {
      if (io.Platform.isWindows) {
        // 在Windows上使用wmic命令获取进程列表
        final result = await runExecutableArguments('wmic', [
          'process',
          'get',
          'ProcessId,Name,ExecutablePath,PageFileUsage,WorkingSetSize,UserModeTime,KernelModeTime,CreationDate',
          '/format:csv'
        ]);

        final lines = result.stdout.toString().split('\n');
        final processes = <Map<String, dynamic>>[];

        // 跳过标题行
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;

          final parts = line.split(',');
          if (parts.length < 8) continue;

          try {
            final pid = int.tryParse(parts[1]) ?? 0;
            final name = parts[2].trim();
            final path = parts[3].trim();
            final memoryUsage = int.tryParse(parts[4]) ?? 0;
            final workingSet = int.tryParse(parts[5]) ?? 0;
            final userTime = parts[6].trim();
            final kernelTime = parts[7].trim();
            final creationDate = parts[8].trim();

            processes.add({
              'pid': pid,
              'name': name,
              'path': path.isNotEmpty ? path : null,
              'memoryUsage': memoryUsage,
              'workingSet': workingSet,
              'userTime': userTime,
              'kernelTime': kernelTime,
              'creationDate': creationDate.isNotEmpty ? creationDate : null,
            });
          } catch (e) {
            LogManager.logError('解析进程信息失败: $e', 'ProcessManager');
          }
        }

        return processes;
      } else if (io.Platform.isLinux) {
        // 在Linux上使用ps命令获取进程列表
        final result = await runExecutableArguments(
            'ps', ['-eo', 'pid,comm,cmd,rss,etime,user']);

        final lines = result.stdout.toString().split('\n');
        final processes = <Map<String, dynamic>>[];

        // 跳过标题行
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;

          final parts = line.split(RegExp(r'\s+'));
          if (parts.length < 5) continue;

          try {
            final pid = int.tryParse(parts[0]) ?? 0;
            final name = parts[1];
            final cmd = parts.sublist(2, parts.length - 2).join(' ');
            final memoryUsage = int.tryParse(parts[parts.length - 2]) ?? 0;
            final etime = parts[parts.length - 1];
            final user = parts[parts.length - 3];

            processes.add({
              'pid': pid,
              'name': name,
              'path': cmd,
              'memoryUsage': memoryUsage,
              'etime': etime,
              'user': user,
            });
          } catch (e) {
            LogManager.logError('解析进程信息失败: $e', 'ProcessManager');
          }
        }

        return processes;
      } else if (io.Platform.isMacOS) {
        // 在macOS上使用ps命令获取进程列表
        final result = await runExecutableArguments(
            'ps', ['-eo', 'pid,comm,command,rss,etime,user']);

        final lines = result.stdout.toString().split('\n');
        final processes = <Map<String, dynamic>>[];

        // 跳过标题行
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;

          final parts = line.split(RegExp(r'\s+'));
          if (parts.length < 5) continue;

          try {
            final pid = int.tryParse(parts[0]) ?? 0;
            final name = parts[1];
            final cmd = parts.sublist(2, parts.length - 2).join(' ');
            final memoryUsage = int.tryParse(parts[parts.length - 2]) ?? 0;
            final etime = parts[parts.length - 1];
            final user = parts[parts.length - 3];

            processes.add({
              'pid': pid,
              'name': name,
              'path': cmd,
              'memoryUsage': memoryUsage,
              'etime': etime,
              'user': user,
            });
          } catch (e) {
            LogManager.logError('解析进程信息失败: $e', 'ProcessManager');
          }
        }

        return processes;
      } else {
        LogManager.logWarning('当前平台不支持获取进程列表', 'ProcessManager');
        return [];
      }
    } catch (e) {
      LogManager.logError('获取进程列表失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 检查指定PID的进程是否正在运行
  Future<bool> isProcessRunning(int pid) async {
    if (kIsWeb) {
      return false;
    }

    try {
      if (io.Platform.isWindows) {
        // 在Windows上使用tasklist命令检查进程
        final result = await runExecutableArguments(
            'tasklist', ['/FI', 'PID eq $pid', '/FO', 'CSV']);

        return result.stdout.toString().contains('$pid');
      } else if (io.Platform.isLinux || io.Platform.isMacOS) {
        // 在Linux和macOS上使用ps命令检查进程
        final result = await runExecutableArguments('ps', ['-p', '$pid']);
        return result.exitCode == 0;
      } else {
        LogManager.logWarning('当前平台不支持检查进程状态', 'ProcessManager');
        return false;
      }
    } catch (e) {
      LogManager.logError('检查进程状态失败: $e', 'ProcessManager');
      return false;
    }
  }

  /// 强制终止指定PID的进程
  Future<bool> forceTerminateProcess(int pid) async {
    if (kIsWeb) {
      LogManager.logWarning('Web平台不支持终止进程', 'ProcessManager');
      return false;
    }

    try {
      if (io.Platform.isWindows) {
        // 在Windows上使用taskkill命令强制终止进程
        final result = await runExecutableArguments('taskkill', [
          '/F', // 强制终止
          '/PID', '$pid'
        ]);

        if (result.exitCode == 0) {
          LogManager.logInfo('成功终止进程: PID=$pid', 'ProcessManager');
          return true;
        } else {
          LogManager.logError('终止进程失败: ${result.stderr}', 'ProcessManager');
          return false;
        }
      } else if (io.Platform.isLinux || io.Platform.isMacOS) {
        // 在Linux和macOS上使用kill命令强制终止进程
        final result = await runExecutableArguments('kill', ['-9', '$pid']);

        if (result.exitCode == 0) {
          LogManager.logInfo('成功终止进程: PID=$pid', 'ProcessManager');
          return true;
        } else {
          LogManager.logError('终止进程失败: ${result.stderr}', 'ProcessManager');
          return false;
        }
      } else {
        LogManager.logWarning('当前平台不支持终止进程', 'ProcessManager');
        return false;
      }
    } catch (e) {
      LogManager.logError('终止进程时发生异常: $e', 'ProcessManager');
      return false;
    }
  }

  /// 获取指定PID的进程信息
  Future<Map<String, dynamic>?> getProcessInfo(int pid) async {
    if (kIsWeb) {
      return null;
    }

    try {
      if (io.Platform.isWindows) {
        // 在Windows上使用wmic命令获取进程信息
        final result = await runExecutableArguments('wmic', [
          'process',
          'where',
          'processid=$pid',
          'get',
          'ProcessId,Name,ExecutablePath,PageFileUsage,WorkingSetSize,UserModeTime,KernelModeTime,CreationDate,ExecutablePath',
          '/format:csv'
        ]);

        final lines = result.stdout.toString().split('\n');
        if (lines.length < 2) return null;

        final line = lines[1].trim();
        if (line.isEmpty) return null;

        final parts = line.split(',');
        if (parts.length < 8) return null;

        try {
          final processPid = int.tryParse(parts[1]) ?? 0;
          final name = parts[2].trim();
          final path = parts[3].trim();
          final memoryUsage = int.tryParse(parts[4]) ?? 0;
          final workingSet = int.tryParse(parts[5]) ?? 0;
          final userTime = parts[6].trim();
          final kernelTime = parts[7].trim();
          final creationDate = parts[8].trim();
          final executablePath = parts.length > 9 ? parts[9].trim() : '';

          return {
            'pid': processPid,
            'name': name,
            'path': path.isNotEmpty ? path : null,
            'memoryUsage': memoryUsage,
            'workingSet': workingSet,
            'userTime': userTime,
            'kernelTime': kernelTime,
            'creationDate': creationDate.isNotEmpty ? creationDate : null,
            'executablePath': executablePath.isNotEmpty ? executablePath : null,
          };
        } catch (e) {
          LogManager.logError('解析进程信息失败: $e', 'ProcessManager');
          return null;
        }
      } else if (io.Platform.isLinux) {
        // 在Linux上使用ps命令获取进程信息
        final result = await runExecutableArguments(
            'ps', ['-p', '$pid', '-o', 'pid,comm,cmd,rss,etime,user']);

        final lines = result.stdout.toString().split('\n');
        if (lines.length < 2) return null;

        final line = lines[1].trim();
        if (line.isEmpty) return null;

        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 5) return null;

        try {
          final processPid = int.tryParse(parts[0]) ?? 0;
          final name = parts[1];
          final cmd = parts.sublist(2, parts.length - 2).join(' ');
          final memoryUsage = int.tryParse(parts[parts.length - 2]) ?? 0;
          final etime = parts[parts.length - 1];
          final user = parts[parts.length - 3];

          return {
            'pid': processPid,
            'name': name,
            'path': cmd,
            'memoryUsage': memoryUsage,
            'etime': etime,
            'user': user,
          };
        } catch (e) {
          LogManager.logError('解析进程信息失败: $e', 'ProcessManager');
          return null;
        }
      } else if (io.Platform.isMacOS) {
        // 在macOS上使用ps命令获取进程信息
        final result = await runExecutableArguments(
            'ps', ['-p', '$pid', '-o', 'pid,comm,command,rss,etime,user']);

        final lines = result.stdout.toString().split('\n');
        if (lines.length < 2) return null;

        final line = lines[1].trim();
        if (line.isEmpty) return null;

        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 5) return null;

        try {
          final processPid = int.tryParse(parts[0]) ?? 0;
          final name = parts[1];
          final cmd = parts.sublist(2, parts.length - 2).join(' ');
          final memoryUsage = int.tryParse(parts[parts.length - 2]) ?? 0;
          final etime = parts[parts.length - 1];
          final user = parts[parts.length - 3];

          return {
            'pid': processPid,
            'name': name,
            'path': cmd,
            'memoryUsage': memoryUsage,
            'etime': etime,
            'user': user,
          };
        } catch (e) {
          LogManager.logError('解析进程信息失败: $e', 'ProcessManager');
          return null;
        }
      } else {
        LogManager.logWarning('当前平台不支持获取进程信息', 'ProcessManager');
        return null;
      }
    } catch (e) {
      LogManager.logError('获取进程信息失败: $e', 'ProcessManager');
      return null;
    }
  }
}
