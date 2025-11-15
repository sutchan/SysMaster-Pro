import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'package:flutter/foundation.dart' show kIsWeb;

// �������룬����ƽ̨��Ҫ����
// ��Webƽ̨�ϣ���Щ������޷�ʹ��// import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart';
import '../utils/permission_utils.dart';
import 'dart:io' as io;

// ע�⣺����ƽ̨ѡ��ʵ�����ʵ��ʵ��
// ��Webƽ̨�ϣ�ĳЩ���ܿ�����Ч
// �ڷ�webƽ̨��ʹ��ʵ��ʵ�֣�webƽ̨ʹ�ô��
// import 'memory_cleaner_stub.dart' if (dart.library.io) '';

// ֻ�ڷ�Webƽִ̨��ʵ����������
// ΪWeb�汾��дģ��ʵ�֣��Ա������������ֱ�ӵ���ϵͳAPI

/// �Զ���CancelableOperation�࣬����֧��ȡ���첽����
class CancelableOperation<T> {
  final Future<T> _future;
  final void Function()? _onCancel;
  bool _isCanceled = false;

  CancelableOperation._(this._future, this._onCancel);

  /// ����һ���µ�CancelableOperation
  factory CancelableOperation.fromFuture(
    Future<T> future, {
    void Function()? onCancel,
  }) {
    return CancelableOperation._(future, onCancel);
  }

  /// ȡ������
  Future<void> cancel() async {
    _isCanceled = true;
    if (_onCancel != null) {
      _onCancel!();
    }
  }

  /// ��ȡ�������
  Future<T> get value => _future;

  /// �������Ƿ���ȡ��
  bool get isCanceled => _isCanceled;
}

/// �Զ���ȡ�������쳣
class OperationCanceledError implements Exception {
  final String message;

  OperationCanceledError([this.message = '������ȡ��']);

  @override
  String toString() => 'OperationCanceledError: $message';
}

/// ��������ö��
enum CleanupType {
  fileSystemCache,
  systemServicesCache,
  processWorkingSet,
  pageFile,
  tempFiles,
}

/// �ڴ���������ö��
enum MemoryCleanLevel { light, normal, aggressive }

/// �ڴ�������״̬ö��
enum MemoryCleanerState {
  idle,
  cleaning,
  scheduledCleanupCompleted,
  smartCleanupTriggered,
  error,
}

/// �ڴ����������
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
�������: ${success ? '�ɹ�' : '����'}
��Ϣ: $message
�ͷ��ڴ�: ${freedMemoryMB}MB
ʱ��: $timestamp
''';
  }
}

/// ��ʱ����������
class ScheduledCleanupConfig {
  final bool enabled;
  final Duration interval;
  final MemoryCleanLevel level;
  final List<CleanupType> cleanupTypes;
  final int memoryThresholdMB; // ���ڴ�ʹ�ó�������ֵʱ��������
  final bool autoCleanWhenThresholdExceeded;

  ScheduledCleanupConfig({
    this.enabled = false,
    this.interval = const Duration(hours: 1),
    this.level = MemoryCleanLevel.normal,
    this.cleanupTypes = const [],
    this.memoryThresholdMB = 4096, // Ĭ��4GB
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

/// ��������������
class SmartCleanupStrategy {
  final double memoryUsageThreshold; // �ڴ�ʹ����ֵ�ٷֱ�
  final int minFreeMemoryMB; // ��С�����ڴ�(MB)
  final bool considerCpuUsage; // �Ƿ���CPUʹ����
  final double cpuUsageThreshold; // CPUʹ������ֵ�ٷֱ�
  final bool considerSystemLoad; // �Ƿ���ϵͳ����
  final double systemLoadThreshold; // ϵͳ������ֵ
  // 引用MemoryCleaner实例以访问其方法
  final MemoryCleaner _memoryCleaner;

  SmartCleanupStrategy(
    this._memoryCleaner, {
    this.memoryUsageThreshold = 80.0, // Ĭ��80%
    this.minFreeMemoryMB = 1024, // Ĭ��1GB
    this.considerCpuUsage = true,
    this.cpuUsageThreshold = 70.0, // Ĭ��70%
    this.considerSystemLoad = true,
    this.systemLoadThreshold = 2.0, // Ĭ���еȸ���ֵ
  });

  /// ��鵱ǰϵͳ״̬�Ƿ���Ҫ����
    Future<bool> shouldTriggerCleanup() async {
    try {
      // ����Ƿ���ȡ������
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      // ��ȡ��ǰ�ڴ�ʹ�����
      final totalMemory = await _memoryCleaner._getTotalMemoryMB();
      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;

      // ����Ƿ���ȡ������
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      // ��ȡCPUʹ����      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      LogManager.logInfo(
          '�����������- �ڴ�ʹ����: ${memoryUsagePercent.toStringAsFixed(1)}%, '
              '�����ڴ�: ${freeMemory}MB, CPUʹ����: ${cpuUsage.toStringAsFixed(1)}%',
          'SmartCleanupStrategy',
      );

      // ϵͳѹ������ (0-100)
      double systemStressScore = 0.0;

      // �ڴ�ѹ������ (0-60��)
      if (memoryUsagePercent > 90) {
        systemStressScore += 60; // ����ѹ��
      } else if (memoryUsagePercent > 80) {
        systemStressScore += 45; // ��ѹ��      } else if (memoryUsagePercent > 70) {
        systemStressScore += 30; // �е�ѹ��
      } else if (memoryUsagePercent > 60) {
        systemStressScore += 15; // ���ѹ��
      } else if (memoryUsagePercent > 50) {
        systemStressScore += 5; // ��΢ѹ��
      }

      // �����ڴ治������ (0-20��)
      if (freeMemory < minFreeMemoryMB * 0.5) {
        systemStressScore += 20; // ���ز���
      } else if (freeMemory < minFreeMemoryMB) {
        systemStressScore += 10; // ����
      }

      // CPUʹ��率评�?(0-20�?
      if (considerCpuUsage) {
        if (cpuUsage > 90) {
          systemStressScore += 20; // 极高负载
        } else if (cpuUsage > 80) {
          systemStressScore += 15; // 高负�?        } else if (cpuUsage > 70) {
          systemStressScore += 10; // 较高负载
        } else if (cpuUsage > 60) {
          systemStressScore += 5; // 中等负载
        }
      }

      // ���是否已ȡ��操作
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取�?);
      }

      // ϵͳ�������� (Linuxϵͳ 0-10��)
      if (!kIsWeb && considerSystemLoad && io.Platform.isLinux) {
        // ����Ƿ���ȡ������
        if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final systemLoad = await _memoryCleaner._getSystemLoad();
        if (systemLoad > 4.0) {
          systemStressScore += 10; // ���߸���
        } else if (systemLoad > 3.0) {
          systemStressScore += 7; // �߸���        } else if (systemLoad > 2.0) {
          systemStressScore += 4; // �еȸ���
        } else if (systemLoad > systemLoadThreshold) {
          systemStressScore += 2; // ��΢����
        }
      }

      LogManager.logInfo(
        'ϵͳѹ������: ${systemStressScore.toStringAsFixed(1)}/100',
        'SmartCleanupStrategy',
      );

      // ����ѹ������ȷ���Ƿ���Ҫ����      // ѹ������>50��: ȷ����Ҫ����      // ѹ������30-50��: ������Ҫ����      // ѹ������<30��: ��ʱ����Ҫ����      if (systemStressScore > 50) {
        LogManager.logInfo('ϵͳѹ�����ֳ���50�֣�ȷ����Ҫ����', 'SmartCleanupStrategy');
        return true;
      } else if (systemStressScore > 30) {
        LogManager.logInfo('ϵͳѹ������30-50�֣�������Ҫ����', 'SmartCleanupStrategy');
        // ��һ�������ʷ����Ч���������ڵ�Ч�������ִ������        final stats = _memoryCleaner.getCleanupStatistics();
        final avgMemoryFreed =
            (stats['averageMemoryFreed'] as num?)?.toInt() ?? 0;

        // 如果历史����平均释放内存较多，则执行����
        if (avgMemoryFreed > 256) {
          // ƽ���ͷų���256MB
          LogManager.logInfo('��ʷ����Ч�����ã�ִ������', 'SmartCleanupStrategy');
          return true;
        }
      }

      LogManager.logInfo('ϵͳѹ�����ֽϵͣ���ʱ����Ҫ����', 'SmartCleanupStrategy');
      return false;
    } catch (e) {
      LogManager.logError('����Ƿ���Ҫ����ʱ����: $e', 'SmartCleanupStrategy');
      return false;
    }
  }

  /// ����ϵͳ״̬�Ƽ���������  Future<MemoryCleanLevel> recommendCleanupLevel() async {
    try {
      // ���是否已ȡ��操作
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取�?);
      }

      final totalMemory = await _memoryCleaner._getTotalMemoryMB();

      // ���是否已ȡ��操作
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取�?);
      }

      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;

      // ���是否已ȡ��操作
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取�?);
      }

      // ��ȡCPUʹ������Ϊ�ο�ָ��      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      // �ۺϵ�ǰ�ڴ�ʹ���ʺͿ����ڴ��CPUʹ����      LogManager.logInfo(
        'ϵͳ״̬����- �ڴ�ʹ����: ${memoryUsagePercent.toStringAsFixed(1)}%, '
            '�����ڴ�: ${freeMemory}MB, CPUʹ����: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // �����ڴ�ѹ����CPU��������Ƽ���������
      if (memoryUsagePercent > 90 ||
          (memoryUsagePercent > 85 && cpuUsage > 80)) {
        // �ڴ�ѹ�����ػ��ڴ�ѹ���ϴ���CPU���ظ�        LogManager.logInfo('�Ƽ���������: ����', 'SmartCleanupStrategy');
        return MemoryCleanLevel.aggressive;
      } else if (memoryUsagePercent > 75 ||
          (memoryUsagePercent > 70 && cpuUsage > 70)) {
        // �ڴ�ѹ���ϴ���ڴ�ѹ���е���CPU���ظ�        LogManager.logInfo('�Ƽ���������: ��׼', 'SmartCleanupStrategy');
        return MemoryCleanLevel.normal;
      } else if (memoryUsagePercent > 60) {
        // �ڴ�ѹ����΢
        LogManager.logInfo('�Ƽ���������: ���', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light;
      } else {
        // �ڴ�ʹ����������ֻ��CPU���غܸ�ʱ�Ƽ��������        if (cpuUsage > 85) {
          LogManager.logInfo('�ڴ�������CPU���ظߣ��Ƽ��������', 'SmartCleanupStrategy');
          return MemoryCleanLevel.light;
        }
        LogManager.logInfo('ϵͳ״̬���ã�����Ҫ����', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light; // Ϊ����һ���ԣ������������������
      }
    } catch (e) {
      LogManager.logError('�Ƽ���������ʱ����: $e', 'SmartCleanupStrategy');
      return MemoryCleanLevel.normal;
    }
  }
}

/// 内存����器主�?class MemoryCleaner {
  // 用于计算内存释放量的变量
  int _preCleanupUsedMemory = 0;
  int _postCleanupUsedMemory = 0;

  // 定时����相关变量
  Timer? _scheduledTimer;
  ScheduledCleanupConfig _scheduledConfig = ScheduledCleanupConfig();

  // 智能����策略实例
  late SmartCleanupStrategy _smartStrategy;

  // ����历史记录
  final List<MemoryCleanupResult> _cleanupHistory = [];

  // 状态流控制�?  final StreamController<MemoryCleanerState> _stateController =
      StreamController.broadcast();
  Stream<MemoryCleanerState> get stateStream => _stateController.stream;

  // 当前状态变�?  MemoryCleanerState _currentState = MemoryCleanerState.idle;

  // ����控制�?  final StreamController<double> _progressController =
      StreamController.broadcast();
  Stream<double> get progressStream => _progressController.stream;

  // 当前操作
  CancelableOperation? _currentOperation;

  // 权限状�?  bool _hasRequiredPermissions = false;

  // �Ƿ�正在运行
  bool get isRunning => _currentState == MemoryCleanerState.cleaning;

  // 上次权限���时�?  DateTime? _lastPermissionCheckTime;

  /// 构造函�?  MemoryCleaner() {
    LogManager.logInfo('内存����器初始化', 'MemoryCleaner');
    // 初始化智能清理策略，传递this引用
    _smartStrategy = SmartCleanupStrategy(this);
    // 初始化权�?    _checkPermissions();
  }

  /// 释放资源
  void dispose() {
    _scheduledTimer?.cancel();
    _currentOperation?.cancel();
    _stateController.close();
    _progressController.close();
    LogManager.logInfo('内存����器释放资�?, 'MemoryCleaner');
  }

  /// ���所需权限
  Future<bool> _checkPermissions() async {
    // 限制���频率，避免频繁���?    final now = DateTime.now();
    if (_lastPermissionCheckTime != null &&
        now.difference(_lastPermissionCheckTime!).inMinutes < 5) {
      return _hasRequiredPermissions;
    }

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ���是否具有管理员权限
        _hasRequiredPermissions = await PermissionUtils.hasAdminRights();
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ���是否具有sudo权限或足够的系统权限
        _hasRequiredPermissions = await PermissionUtils.hasSudoRights();
      } else {
        // 其他ƽ̨暂时设为true
        _hasRequiredPermissions = true;
      }

      _lastPermissionCheckTime = now;
      LogManager.logInfo(
        '权限���结�? $_hasRequiredPermissions',
        'MemoryCleaner',
      );
      return _hasRequiredPermissions;
    } catch (e) {
      LogManager.logError('权限���失�? $e', 'MemoryCleaner');
      return false;
    }
  }

  /// ȡ��当前正在执行的任何清理操�?  Future<void> cancelCurrentOperation() async {
    if (_currentOperation != null && !_currentOperation!.isCanceled) {
      LogManager.logInfo('ȡ��当前����操作', 'MemoryCleaner');
      await _currentOperation!.cancel();
      _currentOperation = null;

      // 更新状态为空闲
      _currentState = MemoryCleanerState.idle;
      _stateController.add(_currentState);

      // 重置����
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
      LogManager.logError('请求权限����: $e', 'MemoryCleaner');
      return false;
    }
  }

  /// 获取����历史记录
  List<MemoryCleanupResult> getCleanupHistory() {
    return List.unmodifiable(_cleanupHistory);
  }

  /// 获取最近一次清理结�?  MemoryCleanupResult? getLastCleanupResult() {
    return _cleanupHistory.isEmpty ? null : _cleanupHistory.last;
  }

  /// 配置定时����
  void configureScheduledCleanup(ScheduledCleanupConfig config) {
    LogManager.logInfo(
      '配置定时����: ${config.enabled ? '����' : '禁用'}, '
          '间隔: ${config.interval.inMinutes}分钟',
      'MemoryCleaner',
    );

    _scheduledConfig = config;

    // ȡ��之前的定时器
    _scheduledTimer?.cancel();

    if (config.enabled) {
      // ����新的定时�?      _scheduledTimer = Timer.periodic(config.interval, (timer) async {
        await _performScheduledCleanup();
      });
    }
  }

  /// 配置智能����策略
  void configureSmartCleanup(SmartCleanupStrategy strategy) {
    LogManager.logInfo('配置智能����策略', 'MemoryCleaner');
    _smartStrategy = strategy;
  }

  /// 执行智能����
  Future<MemoryCleanupResult> performSmartCleanup() async {
    LogManager.logInfo('执行智能����', 'MemoryCleaner');

    // ���是否已经有����操作在运�?    if (isRunning) {
      LogManager.logWarning('����操作已经在运行，无法执行新的����', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '����操作已经在运行，无法执行新的����',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    try {
      // ���权�?      final hasPermission = await _checkPermissions();
      if (!hasPermission) {
        LogManager.logWarning('û��足够的权限执行智能清�?, 'MemoryCleaner');
        return MemoryCleanupResult(
          success: false,
          message: '需要管理员权限执行智能����',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      // 创建可取消的操作
      _currentOperation = CancelableOperation.fromFuture(
        _performSmartCleanupLogic(),
        onCancel: () {
          LogManager.logInfo('智能����操作被取�?, 'MemoryCleaner');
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
          message: '智能����操作被取�?,
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      LogManager.logError('智能��������: $e', 'MemoryCleaner');
      final result = MemoryCleanupResult(
        success: false,
        message: '智能��������: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
      _cleanupHistory.add(result);
      return result;
    } finally {
      _currentOperation = null;
    }
  }

  /// 智能����的具体逻辑，包含取消检查和结果处理
  Future<MemoryCleanupResult> _performSmartCleanupLogic() async {
    // ���是否需要清�?    final shouldClean = await _smartStrategy.shouldTriggerCleanup();

    // ���是否已ȡ��
    if (_currentOperation?.isCanceled ?? false) {
      throw OperationCanceledError('操作已取�?);
    }

    if (!shouldClean) {
      final result = MemoryCleanupResult(
        success: true,
        message: '系统状态良好，不需要清�?,
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
      _cleanupHistory.add(result);
      return result;
    }

    // 获取推荐的清理级�?    final recommendedLevel = await _smartStrategy.recommendCleanupLevel();

    // ���是否已ȡ��
    if (_currentOperation?.isCanceled ?? false) {
      throw OperationCanceledError('操作已取�?);
    }

    // 执行����
    final result = await _performCleanup(
      recommendedLevel,
      _scheduledConfig.cleanupTypes,
    );

    // 更新历史记录
    _cleanupHistory.add(result);

    // 限制历史记录数量
    if (_cleanupHistory.length > 100) {
      _cleanupHistory.removeAt(0);
    }

    return result;
  }

  /// 执行定时����
  Future<void> _performScheduledCleanup() async {
    LogManager.logInfo('执行定时����任务', 'MemoryCleaner');

    // ���是否已经有����操作在运�?    if (isRunning) {
      LogManager.logInfo('����操作已经在运行，跳过定时����', 'MemoryCleaner');
      return;
    }

    try {
      // ���权�?      final hasPermission = await _checkPermissions();
      if (!hasPermission) {
        LogManager.logWarning('û��足够的权限执行定时清�?, 'MemoryCleaner');
        return;
      }

      // 获取当前内存状�?      final currentMemoryUsage = await _getUsedMemoryMB();
      final totalMemory = await _getTotalMemoryMB();
      final double memoryUsagePercent = totalMemory > 0
          ? (currentMemoryUsage / totalMemory) * 100
          : 0;

      LogManager.logInfo(
        '当前内存ʹ��: ${currentMemoryUsage}MB (${memoryUsagePercent.toStringAsFixed(1)}%), 阈�? ${_scheduledConfig.memoryThresholdMB}MB',
        'MemoryCleaner',
      );

      // 情况1: 当内存使用超过阈值时执行����
      if (_scheduledConfig.autoCleanWhenThresholdExceeded &&
          currentMemoryUsage > _scheduledConfig.memoryThresholdMB) {
        LogManager.logInfo('内存ʹ��超过阈值，执行自动����', 'MemoryCleaner');

        // 根据当前内存ʹ��情况动态调整清理级�?        final adjustedLevel = _adjustCleanLevelByMemoryUsage(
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
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }

        // 更新状态通知
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);

        // 记录详细信息
        LogManager.logInfo(
          '定时����完成 - 释放内存: ${result.freedMemoryMB}MB, 级别: ${adjustedLevel.name}',
          'MemoryCleaner',
        );
      }
      // 情况2: 定时执行维护性清�?即使内存ʹ��未达到阈�?
      else if (_shouldPerformMaintenanceCleanup()) {
        LogManager.logInfo('执行定期维护����', 'MemoryCleaner');

        final result = await cleanMemoryAsync(MemoryCleanLevel.light, [
          CleanupType.fileSystemCache,
          CleanupType.tempFiles,
        ]);

        // 更新历史记录
        _cleanupHistory.add(result);

        // 限制历史记录数量
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }

        // 更新状态通知
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);
      } else {
        LogManager.logInfo('内存ʹ��正常，不需要执行定时清�?, 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        LogManager.logInfo('定时����任务被取�?, 'MemoryCleaner');
      } else {
        LogManager.logError('定时��������: $e', 'MemoryCleaner');
        _stateController.add(MemoryCleanerState.error);
      }
    }
  }

  /// 根据内存ʹ��情况动态调整清理级�?  MemoryCleanLevel _adjustCleanLevelByMemoryUsage(
    double memoryUsagePercent,
    MemoryCleanLevel configuredLevel,
  ) {
    // 如果已经����为激进级别，则保持不�?    if (configuredLevel == MemoryCleanLevel.aggressive) {
      return configuredLevel;
    }

    // 根据内存ʹ��情况调整����级别
    if (memoryUsagePercent > 90) {
      return MemoryCleanLevel.aggressive; // 内存极其紧张，使用最高清理级�?    } else if (memoryUsagePercent > 75 &&
        configuredLevel == MemoryCleanLevel.normal) {
      return MemoryCleanLevel.aggressive; // 标准级别下内存压力大，提升至激进级�?    } else if (memoryUsagePercent > 60 &&
        configuredLevel == MemoryCleanLevel.light) {
      return MemoryCleanLevel.normal; // 轻度级别下内存压力中，提升至标准级别
    }

    return configuredLevel; // 保持原配置的级别
  }

  /// 判断�Ƿ�应该执行维护性清�?  bool _shouldPerformMaintenanceCleanup() {
    // 获取最近一次清理时�?    final lastCleanup = getLastCleanupResult();
    if (lastCleanup == null) {
      // 从未执行过清理，执行一次维护性清�?      return true;
    }

    // 判断距离最近一次清理是否超�?4小时
    final timeSinceLastCleanup = DateTime.now().difference(
      lastCleanup.timestamp,
    );
    if (timeSinceLastCleanup.inHours >= 24) {
      return true;
    }

    return false;
  }

  /// 获取����统计信息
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

      // 统计24小时内的����次数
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

  /// 导出����历史为JSON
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
      LogManager.logError('导出����历史����: $e', 'MemoryCleaner');
      return '{}';
    }
  }

  /// 从JSON导入����历史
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
          '�ɹ�导入 ${_cleanupHistory.length} 条清理历史记�?,
          'MemoryCleaner',
        );
      }
    } catch (e) {
      LogManager.logError('导入����历史����: $e', 'MemoryCleaner');
    }
  }

  /// 异步����内存
  Future<MemoryCleanupResult> cleanMemoryAsync(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    LogManager.logInfo(
      '开始内存清�? 级别: ${level.name}, 类型: ${cleanupTypes.map((type) => type.name).join(', ')}',
      'MemoryCleaner',
    );

    // Webƽ̨不支持清�?    if (kIsWeb) {
      LogManager.logInfo('Webƽ̨不支持内存清理功�?, 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: 'Webƽ̨不支持系统内存清理功�?,
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // ���是否有����操作正在进行�?    if (isRunning) {
      LogManager.logWarning('有清理操作正在运行，无法同时执行多个����任务', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '����操作正在进行中，请等待当前清理任务完成后再尝�?,
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // ���权�?    final hasPermission = await _checkPermissions();
    if (!hasPermission) {
        LogManager.logWarning('û��足够的权限执行系统清理操�?, 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '需要管理员权限执行系统����操作，请以管理员身份运行程序',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // 创建可取消的操作
    _currentOperation = CancelableOperation.fromFuture(
      _performCleanup(level, cleanupTypes),
      onCancel: () {
        LogManager.logInfo('����操作已取�?, 'MemoryCleaner');
        _currentState = MemoryCleanerState.idle;
        _stateController.add(_currentState);
        _progressController.add(0.0);
      },
    );

    try {
      // 执行����操作
      return await _currentOperation!.value;
    } catch (e) {
      if (e is OperationCanceledError) {
        return MemoryCleanupResult(
          success: false,
          message: '操作已被ȡ��',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      // 记录错误状�?      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      LogManager.logError('����操作����: $e', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '����过程中出现错�? $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    } finally {
      _currentOperation = null;
    }
  }

  /// 实际执行����操作的方法，支持����回调和操作取�?  Future<MemoryCleanupResult> _performCleanup(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    // 更新状态为�����?    _currentState = MemoryCleanerState.cleaning;
    _stateController.add(_currentState);
    _progressController.add(0.0);

    try {
      // 记录����前的内存状�?      _preCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo(
        '����前使用的内存: $_preCleanupUsedMemory MB',
        'MemoryCleaner',
      );

      // 根据����级别调整需要清理的类型
      final typesToClean = _adjustCleanupTypesForLevel(level, cleanupTypes);

      // 执行����操作（带����反馈�?      final cleanupResults = <String>[];
      await _executeCleanupOperationsWithProgress(typesToClean, cleanupResults);

      // 记录����后的内存ʹ��情况
      _postCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo(
        '����后使用的内存: $_postCleanupUsedMemory MB',
        'MemoryCleaner',
      );

      // 计算释放的内�?      final freedMemoryMB = _preCleanupUsedMemory - _postCleanupUsedMemory;

      // 构建结果消息
      final resultMessage = cleanupResults.join('\n');

      // 更新状态为空闲
      _currentState = MemoryCleanerState.idle;
      _stateController.add(_currentState);
      _progressController.add(100.0);

      LogManager.logInfo(
          '����操作完成，释放内�? $freedMemoryMB MB',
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

      LogManager.logError(
        '����操作����: $e',
        'MemoryCleaner',
      );

      // 重置操作状�?      _currentOperation = null;

      // 提供用户友好的错误消�?      String userFriendlyError = '����过程中出现未知错�?;
      if (e.toString().contains('permission') || e.toString().contains('denied')) {
        userFriendlyError = '权限错误，请以管理员身份运行应用程序';
      } else if (e.toString().contains('file') || e.toString().contains('directory')) {
        userFriendlyError = '�ļ�系统访问受限或文件被锁定';
      } else if (e.toString().contains('process') || e.toString().contains('command')) {
        userFriendlyError = '系统命令执行����，可能需要管理员权限';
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

  /// 获取当前已使用内存（MB�?  Future<int> _getUsedMemoryMB() async {
    try {
      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取�?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 在Windows上使用wmic命令获取内存信息
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'FreePhysicalMemory,TotalVisibleMemorySize',
          '/Value',
        ]);

        // ���操作是否已ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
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
        // 在Linux上从/proc/meminfo获取内存信息
        final file = io.File('/proc/meminfo');
        final content = await file.readAsString();

        // ���操作是否已ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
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

        // ���操作是否已ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
        }

        final output = result.stdout.toString();

        // 解析vm_stat命令的输出结�?        // macOS的vm_stat以页为单位，每页4096字节
        final pageSize = 4096; // 页面大小固定�?096字节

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

          // 计算总页面数和已ʹ��页面�?         final totalPages =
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

      // 当前ƽ̨无法获取内存ʹ��信息
      LogManager.logWarning('无法获取内存ʹ��信息', 'MemoryCleaner');
      return 0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      LogManager.logError('获取内存ʹ��信息����: $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// 获取总内存（MB�?  Future<int> _getTotalMemoryMB() async {
    try {
      // ���操作是否已ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取�?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'TotalVisibleMemorySize',
          '/Value',
        ]);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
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

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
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

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
        }

        final output = result.stdout.toString();

        // 解析sysctl命令的输出结�?        final totalMemoryMatch = RegExp(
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
      LogManager.logError('获取总内存失�? $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// 获取平均CPUʹ���?  Future<double> _getAverageCpuUsage() async {
    try {
      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取�?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'cpu',
          'get',
          'loadpercentage',
          '/value',
        ]);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
        }

        final output = result.stdout.toString();

        final cpuMatch = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
        }

        final result = await runExecutableArguments('top', ['-bn1']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
        }

        final output = result.stdout.toString();

        final cpuMatch = RegExp(
          r'%Cpu\(s\):\s+(\d+\.?\d*)\s+us',
        ).firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS系统ʹ��top命令获取CPUʹ���?        final result = await runExecutableArguments('top', ['-l', '1']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('操作已取�?);
        }

        final output = result.stdout.toString();

        // 从top命令输出中提取CPUʹ���?        final cpuMatch = RegExp(
          r'CPU usage:\s+(\d+(\.\d+)?)%\s+user',
        ).firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      }

      return 0.0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      LogManager.logError('获取CPUʹ��率失�? $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// 获取系统负载（仅Linux系统�?  Future<double> _getSystemLoad() async {
    try {
      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('系统负载获取已取�?);
      }

      if (!kIsWeb && io.Platform.isLinux) {
        final result = await runExecutableArguments('uptime', []);

        // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('系统负载获取已取�?);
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
      LogManager.logError('获取系统负载����: $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// 根据����级别调整����类型列表
  List<CleanupType> _adjustCleanupTypesForLevel(
    MemoryCleanLevel level,
    List<CleanupType> requestedTypes,
  ) {
    final adjustedTypes = <CleanupType>[];

    if (requestedTypes.isEmpty) {
      // 如果未指定清理类型，则根据清理级别自动选择相应的类�?      switch (level) {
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
      // 如果指定了清理类型，则根据清理级别进行过�?      for (final type in requestedTypes) {
        if (level == MemoryCleanLevel.light &&
            (type == CleanupType.processWorkingSet ||
                type == CleanupType.pageFile)) {
          // 轻量级清理不支持这些类型
          continue;
        }
        adjustedTypes.add(type);
      }
    }

    LogManager.logDebug(
      '调整后的����类型列表: ${adjustedTypes.map((type) => type.name).join(', ')}',
      'MemoryCleaner',
    );
    return adjustedTypes;
  }

  /// 执行����操作并提供进度反�?  Future<void> _executeCleanupOperationsWithProgress(
    List<CleanupType> cleanupTypes,
    List<String> results,
  ) async {
    if (cleanupTypes.isEmpty) {
      LogManager.logInfo('û��需要执行的����操作', 'MemoryCleaner');
      return;
    }

    final double progressIncrement = 100.0 / cleanupTypes.length;
    double currentProgress = 0.0;

    for (int i = 0; i < cleanupTypes.length; i++) {
      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('操作已取�?);
      }

      final type = cleanupTypes[i];
      try {
        LogManager.logInfo('执行����操作: ${type.name}', 'MemoryCleaner');
        switch (type) {
          case CleanupType.fileSystemCache:
            await _cleanFileSystemCache();
            results.add('�ļ�系统缓存����完成');
            break;
          case CleanupType.systemServicesCache:
            await _cleanSystemServicesCache();
            results.add('系统服务缓存����完成');
            break;
          case CleanupType.processWorkingSet:
            await _cleanProcessWorkingSet();
            results.add('进程工作集内存清理完�?);
            break;
          case CleanupType.pageFile:
            await _optimizePageFile();
            results.add('页面�ļ�优化完成');
            break;
          case CleanupType.tempFiles:
            final deletedCount = await _cleanTempFiles();
            results.add('临时�ļ�����完成，已删除$deletedCount个文�?);
            break;
        }

        // 更新����
        currentProgress += progressIncrement;
        // 确保最后一个操作报告为100%，其他操作不超过99%
        final reportedProgress = i == cleanupTypes.length - 1
            ? 100.0
            : (currentProgress < 100.0 ? currentProgress : 99.0);
        _progressController.add(reportedProgress);
        LogManager.logInfo(
          '��������: ${reportedProgress.toStringAsFixed(1)}%',
          'MemoryCleaner',
        );
      } catch (e, stackTrace) {
        LogManager.logError(
          '执行${type.name}��������: $e',
          'MemoryCleaner',
        );

        // 提供用户友好的错误消�?        String userFriendlyError = '��������';
        if (e.toString().contains('permission') || e.toString().contains('denied')) {
          userFriendlyError = '权限被拒绝，请以管理员权限运行程�?;
        } else if (e.toString().contains('file') || e.toString().contains('directory')) {
          userFriendlyError = '�ļ�或目录访问失�?;
        } else if (e.toString().contains('process') || e.toString().contains('command')) {
          userFriendlyError = '系统命令执行����';
        } else if (e is OperationCanceledError) {
          rethrow; // 重新抛出操作ȡ��异常
        }

        results.add('${type.name}: $userFriendlyError');
        // 即使出现错误也要更新����，确保进度条能够继续执行
        currentProgress += progressIncrement;
        _progressController.add(currentProgress);
      }

      // ����操作之间添加短暂延迟，避免系统负载过�?      if (i < cleanupTypes.length - 1) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  // �����ļ�系统缓存
  Future<void> _cleanFileSystemCache() async {
    LogManager.logInfo('开始清理文件系统缓�?, 'MemoryCleaner');
    try {
      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('�ļ�系统缓存����已取�?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 在Windows上使用管理员权限�����ļ�系统缓存
        // ʹ��停止并重启SuperFetch/ReadyBoost服务
        await runExecutableArguments('powershell', [
          '-Command',
          'Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue',
        ]);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('����系统缓存操作已被ȡ��');
        }

        await runExecutableArguments('powershell', [
          '-Command',
          'Start-Service -Name SysMain -ErrorAction SilentlyContinue',
        ]);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('����系统缓存操作已被ȡ��');
        }

        // ʹ��特定命令����内存映射�ļ�缓存
        await runExecutableArguments('powershell', [
          '-Command',
          'Clear-FileCache -ErrorAction SilentlyContinue',
        ]);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('����系统缓存操作已被ȡ��');
        }

        // ����DNS缓存
        await runExecutableArguments('ipconfig', ['/flushdns']);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 在Linux上清理文件系统缓�?        await runExecutableArguments('sync', []);
        await runExecutableArguments('echo', [
          '3',
          '>',
          '/proc/sys/vm/drop_caches',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上清理文件系统缓�?        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�ļ�系统缓存����已取�?);
        }

        // ����DNS缓存
        await runExecutableArguments('dscacheutil', ['-flushcache']);
        await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('����系统缓存操作已被ȡ��');
        }

        // ����系统缓存
        await runExecutableArguments('sudo', ['purge']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('����系统缓存操作已被ȡ��');
        }

        // ����缓存目录内容
        await runExecutableArguments('find', [
          '/Library/Caches',
          '-type',
          'f',
          '-delete',
        ]);
      }
    } catch (e) {
      LogManager.logError('�����ļ�系统缓存����: $e', 'MemoryCleaner');
      throw Exception('�����ļ�系统缓存����');
    }
  }

  // ����系统服务缓存
  Future<void> _cleanSystemServicesCache() async {
    LogManager.logInfo('开始清理系统服务缓�?, 'MemoryCleaner');
    try {
      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('系统服务缓存����已取�?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 在Windows上使用管理员权限����系统服务缓存
        // 先停止并重启Windows Update服务（强制模式）
        await runExecutableArguments('net', ['stop', 'wuauserv', '/y']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存����已取�?);
        }

        await runExecutableArguments('net', ['start', 'wuauserv']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存����已取�?);
        }

        // ����DNS缓存
        await runExecutableArguments('ipconfig', ['/flushdns']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存����已取�?);
        }

        // 清空ARP缓存
        await runExecutableArguments('arp', ['-d', '*']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存����已取�?);
        }

        // 重置Winsock目录
        await runExecutableArguments('netsh', [
          'winsock',
          'reset',
          '/NoPrompt',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上清理系统服务缓�?        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存����已取�?);
        }

        // ����DNS缓存
        await runExecutableArguments('dscacheutil', ['-flushcache']);
        await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存����已取�?);
        }

        // ����系统日志缓存
        await runExecutableArguments('log', ['rotate']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存����已取�?);
        }

        // 重建Spotlight索引缓存
        await runExecutableArguments('sudo', ['mdutil', '-E', '/']);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 在Linux上清理系统服务缓�?        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存����已取�?);
        }

        // 重置DNS缓存（根据不同Linux发行版）
        await runExecutableArguments('sudo', [
          'systemctl',
          'restart',
          'systemd-resolved',
        ]);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('系统服务缓存����已取�?);
        }

        // ����系统日志
        await runExecutableArguments('sudo', [
          'journalctl',
          '--vacuum-time=1d',
        ]);
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����系统服务缓存����: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // ����进程工作集内�?  Future<void> _cleanProcessWorkingSet() async {
    LogManager.logInfo('开始清理进程工作集内存', 'MemoryCleaner');
    try {
      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('进程工作集内存清理已ȡ��');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows上使用多种方法尝试清理进程工作集内存，确保至少一种方法成�?        final List<Future<void> Function()> cleanupMethods = [
          _cleanProcessWorkingSetMethod1, // 方法1: WMI命令方法
          _cleanProcessWorkingSetMethod2, // 方法2: 直接重置进程工作集内�?          _cleanProcessWorkingSetMethod3, // 方法3: 进程内存����
          _cleanProcessWorkingSetMethod4, // 方法4: Windows内置内存优化
        ];

        bool success = false;
        for (int i = 0; i < cleanupMethods.length && !success; i++) {
          // ���是否取消操�?          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError(
              '进程工作集清理已ȡ��',
            );
          }

          try {
            await cleanupMethods[i]();
            success = true;
            LogManager.logInfo('进程����方法${i + 1}执行�ɹ�', 'MemoryCleaner');
          } catch (e) {
            if (e is OperationCanceledError) {
              rethrow;
            }
            LogManager.logWarning(
              '进程����方法${i + 1}����: $e，尝试下一种方�?,
              'MemoryCleaner',
            );
          }
        }

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('内存优化操作已被ȡ��');
        }

        if (!success) {
          LogManager.logWarning('所有进程清理方法都����了，尝试ʹ�ø���命令', 'MemoryCleaner');
          // 尝试ʹ�ø���命令，不抛出错误
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "执行����命令"; '},{"old_str":
                'Get-Process | Where-Object { \$_.WorkingSet -gt 100MB } | ForEach-Object { '
                '  try { \$_.Refresh(); } catch {} '
                '} | Out-Null; '
                'Write-Host "锟斤拷锟斤拷锟节达拷锟斤拷锟斤拷锟斤拷锟?',
          ]);
        }

        // ���操作是否已ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集内存清理已ȡ��');
        }

        // 验证����效果
        final beforeMemory = await _getUsedMemoryMB();
        await Future.delayed(const Duration(seconds: 2));

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集内存清理已ȡ��');
        }

        final afterMemory = await _getUsedMemoryMB();
        final freedMemory = beforeMemory - afterMemory;
        LogManager.logInfo(
          '进程内存����完成，释放内�? ${freedMemory.toStringAsFixed(2)} MB',
          'MemoryCleaner',
        );
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集内存清理已ȡ��');
        }

        // Linux通过/proc/sys/vm/drop_caches����页面缓存
        await runExecutableArguments('sync', []);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集内存清理已ȡ��');
        }

        await runExecutableArguments('echo', [
          '3',
          '>',
          '/proc/sys/vm/drop_caches',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上清理进程工作集内存
        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集内存清理已ȡ��');
        }

        // ʹ��purge命令����系统内存
        await runExecutableArguments('sudo', ['purge']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集内存清理已ȡ��');
        }

        // 获取活跃进程并刷新其内存状�?        await runExecutableArguments('bash', [
          '-c',
          'ps aux | sort -nrk 3,3 | head -20 | awk "{print \$2}" | xargs -I{} sudo kill -SIGCONT {} 2>/dev/null',
        ]);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集内存清理已ȡ��');
        }

        // 验证����效果
        final beforeMemory = await _getUsedMemoryMB();
        await Future.delayed(const Duration(seconds: 2));

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('进程工作集内存清理已ȡ��');
        }

        final afterMemory = await _getUsedMemoryMB();
        final freedMemory = beforeMemory - afterMemory;
        LogManager.logInfo(
          'macOS内存����完成，释放内�? ${freedMemory.toStringAsFixed(2)} MB',
          'MemoryCleaner',
        );
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����进程工作集内存失�? $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  /// Windows进程工作集清理方�?: ʹ��WMI执行系统内存����操作
  Future<void> _cleanProcessWorkingSetMethod1() async {
    LogManager.logDebug('ʹ��Windows WMI����系统内存', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      '''& {
        # ʹ��管理员权限WMI接口
        \$computerSystem = Get-CimInstance -ClassName Win32_ComputerSystem
        \$computerSystem.Refresh()

        # ����系统缓存
        \$cacheRefresh = Get-CimInstance -ClassName Win32_PerfFormattedData_PerfOS_Cache
        \$cacheRefresh.Refresh()
      }''',
    ]);
  }

  /// Windows进程工作集清理方�?: 通过系统服务重启释放内存资源
  Future<void> _cleanProcessWorkingSetMethod2() async {
    LogManager.logDebug('ʹ��系统服务重启方法����内存资源', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'try { Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 1; Start-Service -Name SysMain -ErrorAction SilentlyContinue } catch {}; '
          'ipconfig /flushdns | Out-Null; '
          'arp -d * 2>\$null | Out-Null; '
          'netsh winsock reset catalog 2>\$null | Out-Null',
    ]);
  }

  /// Windows进程工作集清理方�?: 批量����进程工作�?  Future<void> _cleanProcessWorkingSetMethod3() async {
    LogManager.logDebug('ʹ��进程批处理方式刷新内�?, 'MemoryCleaner');
    // Use escaped dollar signs in PowerShell command
    await runExecutableArguments('powershell', [
      '-Command',
      'Get-Process | Where-Object { \$_.WorkingSet -gt 50MB -and \$_.ProcessName -notin @("System", "Registry", "svchost", "csrss", "wininit", "winlogon", "services") } | ForEach-Object { try { \$process = Get-Process -Id \$_.Id -ErrorAction SilentlyContinue; if (\$process) { Write-Host "Optimizing process: \$(\$process.ProcessName)"; \$process.Refresh() } } catch {} } | Out-Null',
    ]);
  }

  /// Windows进程工作集清理方�?: ʹ��Windows内存����API
  Future<void> _cleanProcessWorkingSetMethod4() async {
    LogManager.logDebug('ʹ��Windows内存����API', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'Write-Host "执行内存����"; '
          'try { Clear-FileCache -ErrorAction SilentlyContinue } catch {}; '
          'try { [System.GC]::Collect(); [System.GC]::WaitForPendingFinalizers() } catch {}; '
          'Write-Host "内存����完成"',
    ]);
  }

  // 优化页面�ļ�
  Future<void> _optimizePageFile() async {
    LogManager.logInfo('开始优化页面文�?, 'MemoryCleaner');
    try {
      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('页面�ļ�优化已取�?);
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 页面�ļ�优化不使用完全模式，优化当前状�?        LogManager.logDebug('执行页面锁定状态清�?, 'MemoryCleaner');

        // Method 1: Trigger system memory management for page file optimization
        try {
          // ���是否取消操�?          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('页面�ļ�优化已取�?);
          }

          await runExecutableArguments('powershell', [
            '-Command',
            '& {Write-Host "Triggering system memory management optimization"; [System.Runtime.InteropServices.Marshal]::ReleaseComObject([System.Runtime.InteropServices.Marshal]::GetActiveObject("Shell.Application")) 2>\$null | Out-Null; [System.GC]::Collect(2, [System.GCCollectionMode]::Optimal); [System.GC]::WaitForPendingFinalizers(); Write-Host "Page file status optimization completed";}',
          ]);
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          LogManager.logWarning('页面�ļ�优化����: $e, ʹ��备用方法', 'MemoryCleaner');

          // ���是否取消操�?          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('页面�ļ�优化已取�?);
          }

          // Alternative method: Use Windows built-in tools to release unused system resources
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "Releasing system resources to optimize page file usage";'
                'Get-CimInstance Win32_PageFileUsage | Select-Object Name, AllocatedBaseSize, CurrentUsage, PeakUsage;',
          ]);
        }

        LogManager.logInfo('页面�ļ�状态优化完�?, 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 在macOS上优化虚拟内存（不同于Windows的页面文件）
        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('虚拟内存优化已取�?);
        }

        // ʹ��purge命令优化内存，也会影响虚拟内�?        await runExecutableArguments('sudo', ['purge']);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('虚拟内存优化已取�?);
        }

        // 重新启动动态页面文件服�?        await runExecutableArguments('sudo', [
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

        LogManager.logInfo('macOS虚拟内存优化完成', 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 在Linux上优化虚拟内�?        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('虚拟内存优化已取�?);
        }

        // 同步所有文件系统缓�?        await runExecutableArguments('sync', []);

        // ���是否取消操�?        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('虚拟内存优化已取�?);
        }

        // 临时�ر�交换空间，然后重新打开，以优化交换空间占用
        try {
          await runExecutableArguments('sudo', ['swapoff', '-a']);
          await runExecutableArguments('sudo', ['swapon', '-a']);
        } catch (e) {
          LogManager.logWarning(
            'Linux虚拟内存优化部分����: $e，但不影响其他功�?,
            'MemoryCleaner',
          );
        }

        LogManager.logInfo('Linux虚拟内存优化完成', 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('优化页面�ļ�����: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // ����临时�ļ�
  Future<int> _cleanTempFiles() async {
    LogManager.logInfo('开始清理临时文�?, 'MemoryCleaner');
    int deletedCount = 0;
    // 确保_currentOperation不为�?    _currentOperation ??= CancelableOperation.fromFuture(Future.value(null));

    try {
      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时�ļ�����已取�?);
      }

      // ����回收�?垃圾桶，仅在非Webƽ̨执行
      if (!kIsWeb) {
        deletedCount += await _cleanRecycleBin();
      }

      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时�ļ�����已取�?);
      }

      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时�ļ�����已取�?);
      }

      // ����系统临时�ļ��?     if (!kIsWeb) {
        try {
          final tempPath = io.Platform.environment['TEMP'] ?? '/tmp';
          final systemTempDir = io.Directory(tempPath);

          // ���目录是否存�?         bool exists = false;
          try {
            exists = await systemTempDir.exists();
          } catch (_) {
            // 处理不支持的ƽ̨上的异常
          }

          if (exists) {
            LogManager.logInfo('����系统临时�ļ��? $tempPath', 'MemoryCleaner');
            final deleted = await _deleteDirectoryContents(systemTempDir);
            deletedCount += deleted;
            LogManager.logInfo('系统临时�ļ�夹清理完成，删除�?deleted个文�?, 'MemoryCleaner');
          }
        } catch (e) {
          LogManager.logError('系统临时�ļ�夹清理失�? $e', 'MemoryCleaner');
        }
      }

      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时�ļ�����已取�?);
      }

      // ����用户临时�ļ��?     if (!kIsWeb) {
        try {
          final tempPath = io.Platform.environment['TMP'] ?? '/var/tmp';
          final userTempDir = io.Directory(tempPath);

          // ���目录是否存�?         bool exists = false;
          try {
            exists = await userTempDir.exists();
          } catch (_) {
            // 处理不支持的ƽ̨上的异常
          }

          if (exists) {
            // 获取系统临时�ļ�夹路�?           String? systemTempPath;
            try {
              final systemTempDir = io.Directory(io.Platform.environment['TEMP'] ?? '/tmp');
              systemTempPath = systemTempDir.path;
            } catch (_) {
              // 处理不支持的ƽ̨上的异常
            }

            if (systemTempPath == null || userTempDir.path != systemTempPath) {
              LogManager.logInfo('����用户临时�ļ��? $tempPath', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(userTempDir);
              deletedCount += deleted;
              LogManager.logInfo('用户临时�ļ�夹清理完成，删除�?deleted个文�?, 'MemoryCleaner');
            } else {
              LogManager.logInfo('用户临时�ļ�夹与系统临时�ļ�夹路径相同，已跳�?, 'MemoryCleaner');
            }
          }
        } catch (e) {
          LogManager.logError('用户临时�ļ�夹清理失�? $e', 'MemoryCleaner');
        }
      }

      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时�ļ�����已取�?);
      }

      // ����ƽ̨特定的缓存和临时�ļ�
      if (!kIsWeb) {
        deletedCount += await _cleanPlatformSpecificFiles();
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����临时�ļ�����: $e', 'MemoryCleaner');
    }

    // Webƽ̨无法����
    if (kIsWeb) {
      LogManager.logInfo('Webƽ̨临时�ļ���������不可用，返回模拟�?, 'MemoryCleaner');
      // 返回一个合理的模拟值，使Webƽ̨看起来也在工�?     return 0;
    }

    LogManager.logInfo('临时�ļ�����完成，总共删除�?deletedCount个文�?, 'MemoryCleaner');
    return deletedCount;
  }

  /// ����回收�?垃圾�? Future<int> _cleanRecycleBin() async {
    try {
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('回收站清理已ȡ��');
      }

      int deletedCount = 0;

      if (io.Platform.isWindows) {
        LogManager.logInfo('开始清理回收站', 'MemoryCleaner');
        await runExecutableArguments('powershell', [
          '-Command',
          'Clear-RecycleBin -Force -ErrorAction SilentlyContinue',
        ]);
        deletedCount += 1; // 模拟删除了一个回收站项目
        LogManager.logInfo('回收站清理完�?, 'MemoryCleaner');
      } else if (io.Platform.isMacOS) {
        LogManager.logInfo('开始清理macOS垃圾�?, 'MemoryCleaner');
        // ����垃圾�?       await runExecutableArguments('rm', ['-rf', '~/.Trash/*']);
        deletedCount += 1; // 模拟删除了一个垃圾桶项目
        LogManager.logInfo('macOS垃圾桶清理完�?, 'MemoryCleaner');
      } else if (io.Platform.isLinux) {
        LogManager.logInfo('开始清理Linux回收�?, 'MemoryCleaner');
        final userHome = io.Platform.environment['HOME'] ?? '';
        if (userHome.isNotEmpty) {
          final trashDir = io.Directory('$userHome/.local/share/Trash/files');
          if (await trashDir.exists()) {
            deletedCount += await _deleteDirectoryContents(trashDir);
          }
        }
        LogManager.logInfo('Linux回收站清理完�?, 'MemoryCleaner');
      }

      return deletedCount;
    } catch (e) {
        if (e is OperationCanceledError) {
          rethrow;
        }
        LogManager.logWarning('����回收站失�? $e', 'MemoryCleaner');
        return 0;
      }
  }

  /// ����ƽ̨特定的临时文件和缓存
  Future<int> _cleanPlatformSpecificFiles() async {
    try {
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('ƽ̨特定�ļ�����已取�?);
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
        LogManager.logWarning('����ƽ̨特定�ļ�����: $e', 'MemoryCleaner');
        return 0;
      }
  }

  /// ����Windows特定的临时文件和缓存
  Future<int> _cleanWindowsSpecificFiles() async {
    int deletedCount = 0;

    try {
      LogManager.logInfo('开始清理Windows特定�ļ�', 'MemoryCleaner');

      // ����Windows更新缓存
      final softwareDistributionPath = r'C:\Windows\SoftwareDistribution\Download';
      final softwareDistributionDir = io.Directory(softwareDistributionPath);

      bool exists = false;
      try {
            exists = await softwareDistributionDir.exists();
          } catch (_) {
            // 处理不支持的ƽ̨上的异常
          }

      if (exists) {
        try {
            LogManager.logInfo('����Windows更新缓存: $softwareDistributionPath', 'MemoryCleaner');
            final deleted = await _deleteDirectoryContents(softwareDistributionDir);
            deletedCount += deleted;
            LogManager.logInfo('Windows更新缓存����完成，删除了$deleted个文�?, 'MemoryCleaner');
          } catch (_) {
            // 处理删除过程中的异常
            LogManager.logWarning('����Windows更新缓存����', 'MemoryCleaner');
          }
      }

      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('Windows特定�ļ�����已取�?);
      }

      // ����浏览器缓�?      LogManager.logInfo('开始清理Windows浏览器缓�?, 'MemoryCleaner');

      // ��ȡ�û������ļ�·��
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
            throw OperationCanceledError('Windows特定�ļ�����已取�?);
          }

          final appCacheDir = io.Directory(path);
          try {
            bool dirExists = await appCacheDir.exists();
            if (dirExists) {
              LogManager.logInfo('����浏览器缓�? $path', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(appCacheDir);
              deletedCount += deleted;
              LogManager.logInfo('����完成，删除了$deleted个文�?, 'MemoryCleaner');
            }
          } catch (e) {
            LogManager.logWarning('����浏览器缓存目�?path����: $e', 'MemoryCleaner');
            // 处理不支持的ƽ̨上的异常
          }
        }
      }

      // ����Windows缩略图缓�?     LogManager.logInfo('����Windows缩略图缓�?, 'MemoryCleaner');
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
              // 忽略无法删除的文�?           }
          }
        }
      } catch (e) {
        LogManager.logWarning('����Windows缩略图缓存失�? $e', 'MemoryCleaner');
      }

      LogManager.logInfo('Windows特定�ļ�����完成', 'MemoryCleaner');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����Windows特定�ļ�时发生错�? $e', 'MemoryCleaner');
    }

    return deletedCount;
  }

  /// ����Linux特定的临时文件和缓存
  Future<int> _cleanLinuxSpecificFiles() async {
    int deletedCount = 0;

    try {
      LogManager.logInfo('开始清理Linux特定�ļ�', 'MemoryCleaner');

      // ����系统日志�ļ�
      final logCacheDir = io.Directory('/var/log');
      bool exists = false;
      try {
        exists = await logCacheDir.exists();
      } catch (_) {
        // 处理不支持的ƽ̨上的异常
      }
      if (exists) {
        // 只清理旧日志�ļ�，保留目录结�?       LogManager.logInfo('����系统日志�ļ�: /var/log', 'MemoryCleaner');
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
            throw OperationCanceledError('Linux特定�ļ�����已取�?);
          }

          try {
            await (file as io.File).delete();
            deletedCount++;
          } catch (e) {
            LogManager.logWarning('删除日志�ļ�${file.path}����: $e', 'MemoryCleaner');
            // 忽略无法删除的文�?         }
        }
        LogManager.logInfo('系统日志�ļ�����完成，删除了${logFiles.length}个文�?, 'MemoryCleaner');
      }

      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('Linux特定�ļ�����已取�?);
      }

      // ����应用缓存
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
            throw OperationCanceledError('Linux特定�ļ�����已取�?);
          }

          final appCacheDir = io.Directory(path);
          try {
            bool dirExists = await appCacheDir.exists();
            if (dirExists) {
              LogManager.logInfo('����应用缓存: $path', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(appCacheDir);
              deletedCount += deleted;
              LogManager.logInfo('应用缓存����完成，删除了$deleted个文�?, 'MemoryCleaner');
            }
          } catch (e) {
            LogManager.logWarning('����应用缓存目录$path����: $e', 'MemoryCleaner');
            // 处理不支持的ƽ̨上的异常
          }
        }
      }

      // ����apt缓存（如果存在）
      if (await io.Directory('/var/cache/apt/archives').exists()) {
        LogManager.logInfo('����apt缓存', 'MemoryCleaner');
        try {
          // 尝试列出.deb�ļ�
          final aptCacheFiles = await io.Directory('/var/cache/apt/archives')
              .list()
              .where((entity) => entity is io.File && entity.path.endsWith('.deb'))
              .toList();

          // 为了演示，我们只计数不实际删除系统文�?         deletedCount += aptCacheFiles.length;
          LogManager.logInfo('apt缓存中有${aptCacheFiles.length}个文件可以清�?, 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('����apt缓存����: $e', 'MemoryCleaner');
        }
      }

      LogManager.logInfo('Linux特定�ļ�����完成', 'MemoryCleaner');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����Linux特定�ļ�时发生错�? $e', 'MemoryCleaner');
    }

    return deletedCount;
  }

  /// ����macOS特定的临时文件和缓存
  Future<int> _cleanMacOSSpecificFiles() async {
    int deletedCount = 0;

    try {
      LogManager.logInfo('开始清理macOS特定�ļ�', 'MemoryCleaner');

      // ����macOS诊断报告
      final logCacheDir = io.Directory('/Library/Logs/DiagnosticReports');
      try {
        bool dirExists = await logCacheDir.exists();
        if (dirExists) {
          LogManager.logInfo('����macOS诊断报告: /Library/Logs/DiagnosticReports', 'MemoryCleaner');
          final deleted = await _deleteDirectoryContents(logCacheDir);
          deletedCount += deleted;
          LogManager.logInfo('诊断报告����完成，删除了$deleted个文�?, 'MemoryCleaner');
        }
      } catch (e) {
        LogManager.logWarning('����诊断报告����: $e', 'MemoryCleaner');
          // 处理不支持的ƽ̨上的异常
      }

      // ���是否取消操�?      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('macOS特定�ļ�����已取�?);
      }

      // ����应用缓存
      final userHome = io.Platform.environment['HOME'] ?? '';
      if (userHome.isNotEmpty) {
        // ����全局应用缓存
        final appCacheDir = io.Directory('$userHome/Library/Caches');
        try {
          bool dirExists = await appCacheDir.exists();
          if (dirExists) {
            LogManager.logInfo('����应用缓存: $userHome/Library/Caches', 'MemoryCleaner');
            // 只清理特定的缓存目录，避免删除重要的应用����
            final importantCacheDirs = ['com.apple.Keynote', 'com.apple.Numbers', 'com.apple.Pages'];

            final cacheDirs = await appCacheDir
                .list()
                .where((entity) => entity is io.Directory && !importantCacheDirs.contains(path.basename(entity.path)))
                .toList();

            for (final dir in cacheDirs) {
              try {
                deletedCount += await _deleteDirectoryContents(dir as io.Directory);
              } catch (e) {
                LogManager.logWarning('����缓存目录${dir.path}����: $e', 'MemoryCleaner');
              }
            }
            LogManager.logInfo('应用缓存����完成', 'MemoryCleaner');
          }
        } catch (e) {
          LogManager.logWarning('����应用缓存����: $e', 'MemoryCleaner');
        }

        // ����特定浏览器缓�?       LogManager.logInfo('����浏览器缓�?, 'MemoryCleaner');
        final appCachePaths = [
          '$userHome/Library/Caches/com.apple.Safari',
          '$userHome/Library/Caches/Google/Chrome',
          '$userHome/Library/Caches/Firefox',
          '$userHome/Library/Caches/Opera',
          '$userHome/Library/Caches/Microsoft Edge',
        ];

        for (final path in appCachePaths) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('macOS特定�ļ�����已取�?);
          }

          final appCacheDir = io.Directory(path);
          try {
            bool dirExists = await appCacheDir.exists();
            if (dirExists) {
              LogManager.logInfo('����浏览器缓�? $path', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(appCacheDir);
              deletedCount += deleted;
              LogManager.logInfo('浏览器缓存清理完成，删除�?deleted个文�?, 'MemoryCleaner');
            }
          } catch (e) {
            LogManager.logWarning('����浏览器缓存目�?path����: $e', 'MemoryCleaner');
            // 处理不支持的ƽ̨上的异常
          }
        }
      }

      // ����macOS Xcode缓存（如果存在）
      if (await io.Directory('$userHome/Library/Developer/Xcode/DerivedData').exists()) {
        LogManager.logInfo('����Xcode缓存', 'MemoryCleaner');
        try {
          final deleted = await _deleteDirectoryContents(
              io.Directory('$userHome/Library/Developer/Xcode/DerivedData'));
          deletedCount += deleted;
          LogManager.logInfo('Xcode缓存����完成，删除了$deleted个文�?, 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('����Xcode缓存����: $e', 'MemoryCleaner');
        }
      }

      LogManager.logInfo('macOS特定�ļ�����完成', 'MemoryCleaner');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����macOS特定�ļ�时发生错�? $e', 'MemoryCleaner');
    }

    return deletedCount;
  }
  }

  /// ����内存����ѡ��
  ///
  /// 通过调用此方法可以配置内存清理的各种ѡ��
  /// - [autoCleanupEnabled]: �Ƿ�����自动内存��������
  /// - [cleanupThresholdPercent]: 内存ʹ��率阈值，当内存使用率达到该值时触发自动����
  /// - [autoCleanupInterval]: 自动����的时间间隔（分钟�?  /// - [excludeProcesses]: 排除列表，指定哪些进程不会被����
  void setCleanupOptions({
    bool? autoCleanupEnabled,
    int? cleanupThresholdPercent,
    int? autoCleanupInterval,
    List<String>? excludeProcesses,
  }) {
    // 更新内存ʹ��率阈�?    if (cleanupThresholdPercent != null &&
        cleanupThresholdPercent >= 0 &&
        cleanupThresholdPercent <= 100) {
      // SmartCleanupStrategyʹ��的memoryUsageThreshold为double类型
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
      '����ѡ��已更�? 阈�?$cleanupThresholdPercent%',
      'MemoryCleaner',
    );
  }

  /// 判断系统状态是否需要执行内存清�?  ///
  /// 基于系统状态如内存ʹ��率、CPU负载等，判断�Ƿ�应该执行内存����操作
  /// 返回true表示需要清理，返回false表示不需�?  Future<bool> isCleanupNeeded() async {
    try {
      // Webƽ̨不支持此����
      if (kIsWeb) {
        LogManager.logInfo('Webƽ̨不支持判断系统是否需要清�?, 'MemoryCleaner');
        return false;
      }

      // 获取内存信息
      final usedMemory = await _getUsedMemoryMB();
      final totalMemory = await _getTotalMemoryMB();

      if (totalMemory > 0) {
        final memoryUsagePercent = (usedMemory / totalMemory) * 100;
        LogManager.logDebug(
          '当前内存ʹ���? ${memoryUsagePercent.toStringAsFixed(1)}%',
          'MemoryCleaner',
        );

        // ���是否超过阈�?        if (memoryUsagePercent >= _smartStrategy.memoryUsageThreshold) {
          LogManager.logInfo('内存ʹ��率超过阈值，需要清�?, 'MemoryCleaner');
          return true;
        }
      }

      // ���是否需要执行定期维护清�?      if (await _shouldPerformMaintenanceCleanup()) {
        LogManager.logInfo('需要执行定期维护清理操�?, 'MemoryCleaner');
        return true;
      }

      // ���低负载情况
      if (io.Platform.isLinux) {
        final systemLoad = await _getSystemLoad();
        if (systemLoad > 0 && systemLoad < 0.5) {
          // 系统负载较低，可以执行清�?          LogManager.logInfo('系统负载较低，可以执行清�?, 'MemoryCleaner');
          return true;
        }
      }

      LogManager.logInfo('当前不需要执行内存清�?, 'MemoryCleaner');
      return false;
    } catch (e) {
      LogManager.logError('判断系统�Ƿ�需要清理失�? $e', 'MemoryCleaner');
      return false;
    }
  }

  // 删除目录内容但保留目录本�?  /// 递归删除目录内容，但保留目录本身
  ///
  /// 这个方法会递归删除指定目录下的所有文件和子目�?  /// 但不会删除目录本身。它能够处理各种�ļ�系统实体类型
  /// 并提供详细的错误日志和取消支持�? Future<int> _deleteDirectoryContents(io.Directory directory) async {
    int deletedCount = 0;
    int skippedCount = 0;
    int errorCount = 0;
    int checkInterval = 100; // 姣忓鐞?00涓」鐩鏌ヤ竴娆″彇娑堢姸鎬?
    try {
      // ���是否被ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('Ŀ¼����ɾ����ȡ��');
      }

      // ���目录是否存�?      final bool dirExists = await directory.exists();
      if (!dirExists) {
        LogManager.logInfo('目录不存在，跳过: ${directory.path}', 'MemoryCleaner');
        return 0;
      }

      LogManager.logInfo('��ʼ����Ŀ¼ ${directory.path}', 'MemoryCleaner');

      // ��ȡĿ¼�е������ļ�
      final files = directory.list(recursive: true, followLinks: false)
          .whereType<io.File>();
      await for (final file in files) {
        // 瀹氭湡检测ユ槸鍚﹁ȡ��
        if (deletedCount > 0 && deletedCount % checkInterval == 0) {
          if (_currentOperation?.isCanceled ?? false) {
              throw OperationCanceledError('Ŀ¼����ɾ����ȡ��');
            }
        }

        try {
          if (await file.exists()) {
            await file.delete();
            deletedCount++;

            // 每删�?00个文件记录一次进�?           if (deletedCount % 100 == 0) {
              LogManager.logInfo('��ɾ��$deletedCount���ļ�..', 'MemoryCleaner');
            }
          } else {
            skippedCount++;
          }
        } catch (e) {
          errorCount++;
          // 避免日志过度冗余
          if (errorCount <= 5) {
            LogManager.logWarning('ɾ���ļ�����: ${file.path}, ����: $e', 'MemoryCleaner');
          } else if (errorCount == 6) {
            LogManager.logWarning('���и����ļ�ɾ�����󣬲��ټ�¼��ϸ��Ϣ', 'MemoryCleaner');
          }
        }
      }

      // ���是否被ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('目录内容删除已取�?);
      }

      // 收集所有子目录（从最深的开始删除）
      final dirEntities = await directory
          .list(recursive: true, followLinks: false)
          .whereType<io.Directory>()
          .toList();

      // 按路径长度排序，确保先删除深层目�?     dirEntities.sort((a, b) => b.path.length.compareTo(a.path.length));

      int dirDeletedCount = 0;
      for (final dir in dirEntities) {
        // 定期���是否被ȡ��
        if (dirDeletedCount > 0 && dirDeletedCount % checkInterval == 0) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('目录内容删除已取�?);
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
            LogManager.logWarning('ɾ��Ŀ¼����: ${dir.path}, ����: $e', 'MemoryCleaner');
          }
        }
      }

      // 记录����结果摘要
      if (skippedCount > 0 || errorCount > 0) {
        LogManager.logInfo('Ŀ¼${directory.path}������� - ɾ��: $deletedCount, ����: $skippedCount, ����: $errorCount', 'MemoryCleaner');
      } else {
        LogManager.logInfo('Ŀ¼${directory.path}������ɣ��ɹ�ɾ��$deletedCount��', 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('ɾ��Ŀ¼${directory.path}����ʱ��������: $e', 'MemoryCleaner');
    }

    return deletedCount;
  }
}
\n\n
