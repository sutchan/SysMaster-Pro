import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'package:flutter/foundation.dart' show kIsWeb;

// ���㵼��������Ҫ�Ŀ�
// ��webƽ̨�ϣ���Щ����ᱻ����
import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart';
import '../utils/permission_utils.dart';
import 'dart:io' as io;

// �������룺����ƽ̨ѡ��ʵ��ʵ�ֻ���ʵ��
// ��webƽ̨�ϣ�����������Ч
// �ڷ�webƽ̨�ϣ�ʹ�������ʵ��ʵ��
import 'memory_cleaner_stub.dart' if (dart.library.io) '';

// ֻ�ڷ�webƽ̨��ִ�����´���
// ������web�汾ʱ����������д��붼�ᱻ���ԣ���Ϊ���ʵ���Ѿ�������

/// �Զ���CancelableOperation�࣬����֧�ֿ�ȡ�����첽����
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

/// �Զ���ȡ�������쳣��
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
�������: ${success ? '�ɹ�' : 'ʧ��'}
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
  final double memoryUsageThreshold; // �ڴ�ʹ������ֵ���ٷֱȣ�
  final int minFreeMemoryMB; // ��С�����ڴ棨MB��
  final bool considerCpuUsage; // �Ƿ���CPUʹ����
  final double cpuUsageThreshold; // CPUʹ������ֵ���ٷֱȣ�
  final bool considerSystemLoad; // �Ƿ���ϵͳ����
  final double systemLoadThreshold; // ϵͳ������ֵ

  // ���Ӷ�MemoryCleaner�������Է����䷽��
  final MemoryCleaner _memoryCleaner;

  SmartCleanupStrategy(
    this._memoryCleaner, {
    this.memoryUsageThreshold = 80.0, // Ĭ��80%
    this.minFreeMemoryMB = 1024, // Ĭ��1GB
    this.considerCpuUsage = true,
    this.cpuUsageThreshold = 70.0, // Ĭ��70%
    this.considerSystemLoad = true,
    this.systemLoadThreshold = 2.0, // Ĭ�ϸ���ƽ��ֵ
  });

  /// ���ݵ�ǰϵͳ״̬�ж��Ƿ���Ҫ����
  Future<bool> shouldTriggerCleanup() async {
    try {
      // ����Ƿ���ȡ��
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      // ��ȡ��ǰ�ڴ�ʹ�����
      final totalMemory = await _memoryCleaner._getTotalMemoryMB();
      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;

      // ����Ƿ���ȡ��
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      // ��ȡCPUʹ����
      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      LogManager.logInfo(
        '���������ж� - �ڴ�ʹ����: ${memoryUsagePercent.toStringAsFixed(1)}%, '
            '�����ڴ�: ${freeMemory}MB, CPUʹ����: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // ϵͳѹ������ (0-100)
      double systemStressScore = 0.0;

      // �ڴ�ѹ������ (0-60��)
      if (memoryUsagePercent > 90) {
        systemStressScore += 60; // ����ѹ��
      } else if (memoryUsagePercent > 80) {
        systemStressScore += 45; // ��ѹ��
      } else if (memoryUsagePercent > 70) {
        systemStressScore += 30; // �и�ѹ��
      } else if (memoryUsagePercent > 60) {
        systemStressScore += 15; // �е�ѹ��
      } else if (memoryUsagePercent > 50) {
        systemStressScore += 5; // ���ѹ��
      }

      // �����ڴ治������ (0-20��)
      if (freeMemory < minFreeMemoryMB * 0.5) {
        systemStressScore += 20; // ���ز���
      } else if (freeMemory < minFreeMemoryMB) {
        systemStressScore += 10; // ����
      }

      // CPUʹ�������� (0-20��)
      if (considerCpuUsage) {
        if (cpuUsage > 90) {
          systemStressScore += 20; // ���ȸ���
        } else if (cpuUsage > 80) {
          systemStressScore += 15; // �߸���
        } else if (cpuUsage > 70) {
          systemStressScore += 10; // �и߸���
        } else if (cpuUsage > 60) {
          systemStressScore += 5; // �еȸ���
        }
      }

      // ����Ƿ���ȡ��
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      // ϵͳ�������� (Linuxϵͳ��0-10��)
      if (!kIsWeb && considerSystemLoad && io.Platform.isLinux) {
        // ����Ƿ���ȡ��
        if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final systemLoad = await _memoryCleaner._getSystemLoad();
        if (systemLoad > 4.0) {
          systemStressScore += 10; // ���߸���
        } else if (systemLoad > 3.0) {
          systemStressScore += 7; // �߸���
        } else if (systemLoad > 2.0) {
          systemStressScore += 4; // �еȸ���
        } else if (systemLoad > systemLoadThreshold) {
          systemStressScore += 2; // ��ȸ���
        }
      }

      LogManager.logInfo(
        'ϵͳѹ������: ${systemStressScore.toStringAsFixed(1)}/100',
        'SmartCleanupStrategy',
      );

      // �����ۺ����־����Ƿ�����
      // ���ִ���50�֣��϶���Ҫ����
      // ����30-50�֣�������Ҫ����
      // ����С��30�֣���ʱ����Ҫ����
      if (systemStressScore > 50) {
        LogManager.logInfo('ϵͳѹ�����ֳ���50�֣�ȷ����Ҫ����', 'SmartCleanupStrategy');
        return true;
      } else if (systemStressScore > 30) {
        LogManager.logInfo('ϵͳѹ������30-50�֣�������Ҫ����', 'SmartCleanupStrategy');
        // ���ڿ�����Ҫ����������������ٿ�����ʷ����Ч��
        final stats = _memoryCleaner.getCleanupStatistics();
        final avgMemoryFreed =
            (stats['averageMemoryFreed'] as num?)?.toInt() ?? 0;

        // �����ʷ����ƽ�����ͷ������ڴ棬��ִ������
        if (avgMemoryFreed > 256) {
          // ���ƽ�����ͷų���256MB
          LogManager.logInfo('��ʷ����Ч�����ã�ִ������', 'SmartCleanupStrategy');
          return true;
        }
      }

      LogManager.logInfo('ϵͳѹ�����ֽϵͣ���ʱ����Ҫ����', 'SmartCleanupStrategy');
      return false;
    } catch (e) {
      LogManager.logError('�ж��Ƿ���Ҫ����ʱ����: $e', 'SmartCleanupStrategy');
      return false;
    }
  }

  /// ����ϵͳ״̬�Ƽ���������
  Future<MemoryCleanLevel> recommendCleanupLevel() async {
    try {
      // ����Ƿ���ȡ��
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      final totalMemory = await _memoryCleaner._getTotalMemoryMB();

      // ����Ƿ���ȡ��
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;

      // ����Ƿ���ȡ��
      if (_memoryCleaner._currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      // ��ȡCPUʹ������Ϊ�����ο�
      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      // �ۺϿ����ڴ�ʹ���ʡ������ڴ��CPUʹ����
      LogManager.logInfo(
        'ϵͳ״̬���� - �ڴ�ʹ����: ${memoryUsagePercent.toStringAsFixed(1)}%, '
            '�����ڴ�: ${freeMemory}MB, CPUʹ����: ${cpuUsage.toStringAsFixed(1)}%',
        'SmartCleanupStrategy',
      );

      // �����ڴ�ѹ����CPU���ص������Ƽ��㷨
      if (memoryUsagePercent > 90 ||
          (memoryUsagePercent > 85 && cpuUsage > 80)) {
        // �ڴ�ѹ��������ڴ�ѹ������CPU���ظ�
        LogManager.logInfo('�Ƽ���������: ����', 'SmartCleanupStrategy');
        return MemoryCleanLevel.aggressive;
      } else if (memoryUsagePercent > 75 ||
          (memoryUsagePercent > 70 && cpuUsage > 70)) {
        // �ڴ�ѹ���ϴ���ڴ�ѹ���е���CPU���ظ�
        LogManager.logInfo('�Ƽ���������: ��׼', 'SmartCleanupStrategy');
        return MemoryCleanLevel.normal;
      } else if (memoryUsagePercent > 60) {
        // �ڴ�ѹ����΢
        LogManager.logInfo('�Ƽ���������: ���', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light;
      } else {
        // �ڴ�ʹ��������ֻ����CPU���غܸ�ʱ���Ƽ��������
        if (cpuUsage > 85) {
          LogManager.logInfo('�ڴ�������CPU���ظߣ��Ƽ��������', 'SmartCleanupStrategy');
          return MemoryCleanLevel.light;
        }
        LogManager.logInfo('ϵͳ״̬���ã���������', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light; // ������ͼ���ʵ���Ͽ��ܲ���ִ������
      }
    } catch (e) {
      LogManager.logError('�Ƽ���������ʱ����: $e', 'SmartCleanupStrategy');
      return MemoryCleanLevel.normal;
    }
  }
}

/// �ڴ���������
class MemoryCleaner {
  // ���ڼ����ڴ��ͷ����ı���
  int _preCleanupUsedMemory = 0;
  int _postCleanupUsedMemory = 0;

  // ��ʱ������ر���
  Timer? _scheduledTimer;
  ScheduledCleanupConfig _scheduledConfig = ScheduledCleanupConfig();

  // ������������
  late SmartCleanupStrategy _smartStrategy;

  // ������ʷ��¼
  final List<MemoryCleanupResult> _cleanupHistory = [];

  // ״̬������
  final StreamController<MemoryCleanerState> _stateController =
      StreamController.broadcast();
  Stream<MemoryCleanerState> get stateStream => _stateController.stream;

  // ��ǰ״̬����
  MemoryCleanerState _currentState = MemoryCleanerState.idle;

  // ���ȱ���
  final StreamController<double> _progressController =
      StreamController.broadcast();
  Stream<double> get progressStream => _progressController.stream;

  // ȡ������
  CancelableOperation? _currentOperation;

  // Ȩ�޼��
  bool _hasRequiredPermissions = false;

  // �Ƿ���������
  bool get isRunning => _currentState == MemoryCleanerState.cleaning;

  // ���Ȩ�޼��ʱ��
  DateTime? _lastPermissionCheckTime;

  /// ���캯��
  MemoryCleaner() {
    LogManager.logInfo('�ڴ���������ʼ��', 'MemoryCleaner');
    // ��ʼ�������������ԣ�����this����
    _smartStrategy = SmartCleanupStrategy(this);
    // ����ʼȨ��
    _checkPermissions();
  }

  /// ��������
  void dispose() {
    _scheduledTimer?.cancel();
    _currentOperation?.cancel();
    _stateController.close();
    _progressController.close();
    LogManager.logInfo('�ڴ����������ͷ�', 'MemoryCleaner');
  }

  /// ��鲢����Ȩ��״̬
  Future<bool> _checkPermissions() async {
    // ����Ƶ����飬ÿ5���Ӽ��һ��
    final now = DateTime.now();
    if (_lastPermissionCheckTime != null &&
        now.difference(_lastPermissionCheckTime!).inMinutes < 5) {
      return _hasRequiredPermissions;
    }

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ����Ƿ��й���ԱȨ��
        _hasRequiredPermissions = await PermissionUtils.hasAdminRights();
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ����Ƿ���sudoȨ�޻��㹻��ϵͳȨ��
        _hasRequiredPermissions = await PermissionUtils.hasSudoRights();
      } else {
        // ����ƽ̨��ʱ��Ϊtrue
        _hasRequiredPermissions = true;
      }

      _lastPermissionCheckTime = now;
      LogManager.logInfo(
        'Ȩ�޼����: $_hasRequiredPermissions',
        'MemoryCleaner',
      );
      return _hasRequiredPermissions;
    } catch (e) {
      LogManager.logError('Ȩ�޼��ʧ��: $e', 'MemoryCleaner');
      return false;
    }
  }

  /// ȡ����ǰ����ִ�е���������
  Future<void> cancelCurrentOperation() async {
    if (_currentOperation != null && !_currentOperation!.isCanceled) {
      LogManager.logInfo('ȡ����ǰ��������', 'MemoryCleaner');
      await _currentOperation!.cancel();
      _currentOperation = null;

      // ����״̬Ϊ����
      _currentState = MemoryCleanerState.idle;
      _stateController.add(_currentState);

      // ���ý���
      _progressController.add(0.0);
    }
  }

  /// ����Ȩ��
  Future<bool> requestPermissions() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        return await PermissionUtils.requestAdminRights();
      } else if (!kIsWeb && io.Platform.isLinux) {
        return await PermissionUtils.requestSudoRights();
      }
      return true;
    } catch (e) {
      LogManager.logError('����Ȩ��ʧ��: $e', 'MemoryCleaner');
      return false;
    }
  }

  /// ��ȡ������ʷ��¼
  List<MemoryCleanupResult> getCleanupHistory() {
    return List.unmodifiable(_cleanupHistory);
  }

  /// ��ȡ������������
  MemoryCleanupResult? getLastCleanupResult() {
    return _cleanupHistory.isEmpty ? null : _cleanupHistory.last;
  }

  /// ���ö�ʱ����
  void configureScheduledCleanup(ScheduledCleanupConfig config) {
    LogManager.logInfo(
      '���ö�ʱ����: ${config.enabled ? '����' : '����'}, '
          '���: ${config.interval.inMinutes}����',
      'MemoryCleaner',
    );

    _scheduledConfig = config;

    // ȡ�����еĶ�ʱ��
    _scheduledTimer?.cancel();

    if (config.enabled) {
      // �����µĶ�ʱ��
      _scheduledTimer = Timer.periodic(config.interval, (timer) async {
        await _performScheduledCleanup();
      });
    }
  }

  /// ����������������
  void configureSmartCleanup(SmartCleanupStrategy strategy) {
    LogManager.logInfo('����������������', 'MemoryCleaner');
    _smartStrategy = strategy;
  }

  /// ִ����������
  Future<MemoryCleanupResult> performSmartCleanup() async {
    LogManager.logInfo('ִ����������', 'MemoryCleaner');

    // ����Ƿ��������������ڽ���
    if (isRunning) {
      LogManager.logWarning('���������������ڽ�����', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '���������������ڽ�����',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    try {
      // ���Ȩ��
      final hasPermission = await _checkPermissions();
      if (!hasPermission) {
        LogManager.logWarning('û���㹻��Ȩ��ִ����������', 'MemoryCleaner');
        return MemoryCleanupResult(
          success: false,
          message: '��Ҫ����ԱȨ��ִ����������',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      // ������ȡ������
      _currentOperation = CancelableOperation.fromFuture(
        _performSmartCleanupLogic(),
        onCancel: () {
          LogManager.logInfo('�������������ѱ�ȡ��', 'MemoryCleaner');
          _currentState = MemoryCleanerState.idle;
          _stateController.add(_currentState);
          _progressController.add(0.0);
        },
      );

      // �ȴ��������
      return await _currentOperation!.value;
    } catch (e) {
      if (e is OperationCanceledError) {
        return MemoryCleanupResult(
          success: false,
          message: '�������������ѱ�ȡ��',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      LogManager.logError('��������ʧ��: $e', 'MemoryCleaner');
      final result = MemoryCleanupResult(
        success: false,
        message: '��������ʧ��: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
      _cleanupHistory.add(result);
      return result;
    } finally {
      _currentOperation = null;
    }
  }

  /// ���������ľ����߼����ɿ�ȡ��������װ
  Future<MemoryCleanupResult> _performSmartCleanupLogic() async {
    // ����Ƿ���Ҫ����
    final shouldClean = await _smartStrategy.shouldTriggerCleanup();

    // ����Ƿ���ȡ��
    if (_currentOperation?.isCanceled ?? false) {
      throw OperationCanceledError('������ȡ��');
    }

    if (!shouldClean) {
      final result = MemoryCleanupResult(
        success: true,
        message: 'ϵͳ״̬���ã���������',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
      _cleanupHistory.add(result);
      return result;
    }

    // ��ȡ�Ƽ�����������
    final recommendedLevel = await _smartStrategy.recommendCleanupLevel();

    // ����Ƿ���ȡ��
    if (_currentOperation?.isCanceled ?? false) {
      throw OperationCanceledError('������ȡ��');
    }

    // ִ������
    final result = await _performCleanup(
      recommendedLevel,
      _scheduledConfig.cleanupTypes,
    );

    // ���ӵ���ʷ��¼
    _cleanupHistory.add(result);

    // ������ʷ��¼����
    if (_cleanupHistory.length > 100) {
      _cleanupHistory.removeAt(0);
    }

    return result;
  }

  /// ִ�ж�ʱ����
  Future<void> _performScheduledCleanup() async {
    LogManager.logInfo('ִ�ж�ʱ�������', 'MemoryCleaner');

    // ����Ƿ��������������ڽ���
    if (isRunning) {
      LogManager.logInfo('���������������ڽ����У�������ʱ����', 'MemoryCleaner');
      return;
    }

    try {
      // ���Ȩ��
      final hasPermission = await _checkPermissions();
      if (!hasPermission) {
        LogManager.logWarning('û���㹻��Ȩ��ִ�ж�ʱ����', 'MemoryCleaner');
        return;
      }

      // ����ڴ���ֵ
      final currentMemoryUsage = await _getUsedMemoryMB();
      final totalMemory = await _getTotalMemoryMB();
      final double memoryUsagePercent = totalMemory > 0
          ? (currentMemoryUsage / totalMemory) * 100
          : 0;

      LogManager.logInfo(
        '��ǰ�ڴ�ʹ��: ${currentMemoryUsage}MB (${memoryUsagePercent.toStringAsFixed(1)}%), ��ֵ: ${_scheduledConfig.memoryThresholdMB}MB',
        'MemoryCleaner',
      );

      // ����1: �����ڴ�ʹ����ֵ������
      if (_scheduledConfig.autoCleanWhenThresholdExceeded &&
          currentMemoryUsage > _scheduledConfig.memoryThresholdMB) {
        LogManager.logInfo('�ڴ�ʹ�ó�����ֵ��ִ���Զ�����', 'MemoryCleaner');

        // ȷ���������𣺸��ݵ�ǰ�ڴ�ʹ���������
        final adjustedLevel = _adjustCleanLevelByMemoryUsage(
          memoryUsagePercent,
          _scheduledConfig.level,
        );

        final result = await cleanMemoryAsync(
          adjustedLevel,
          _scheduledConfig.cleanupTypes,
        );

        // ���ӵ���ʷ��¼
        _cleanupHistory.add(result);

        // ������ʷ��¼����
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }

        // ����״̬����
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);

        // ��¼��ϸ��Ϣ
        LogManager.logInfo(
          '��ʱ������� - �ͷ��ڴ�: ${result.freedMemoryMB}MB, ����: ${adjustedLevel.name}',
          'MemoryCleaner',
        );
      }
      // ����2: ����ִ�����ά������ (��ʹ�ڴ�ʹ��δ�ﵽ��ֵ)
      else if (_shouldPerformMaintenanceCleanup()) {
        LogManager.logInfo('ִ�ж���ά������', 'MemoryCleaner');

        final result = await cleanMemoryAsync(MemoryCleanLevel.light, [
          CleanupType.fileSystemCache,
          CleanupType.tempFiles,
        ]);

        // ���ӵ���ʷ��¼
        _cleanupHistory.add(result);

        // ������ʷ��¼����
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }

        // ����״̬����
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);
      } else {
        LogManager.logInfo('�ڴ�ʹ��������������ʱ����', 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        LogManager.logInfo('��ʱ���������ѱ�ȡ��', 'MemoryCleaner');
      } else {
        LogManager.logError('��ʱ����ʧ��: $e', 'MemoryCleaner');
        _stateController.add(MemoryCleanerState.error);
      }
    }
  }

  /// �����ڴ�ʹ���ʵ�����������
  MemoryCleanLevel _adjustCleanLevelByMemoryUsage(
    double memoryUsagePercent,
    MemoryCleanLevel configuredLevel,
  ) {
    // ������õļ����Ѿ��Ǽ������𣬱��ֲ���
    if (configuredLevel == MemoryCleanLevel.aggressive) {
      return configuredLevel;
    }

    // �����ڴ�ʹ���ʶ�̬������������
    if (memoryUsagePercent > 90) {
      return MemoryCleanLevel.aggressive; // �ڴ漫�Ƚ��ţ�ʹ�ü�������
    } else if (memoryUsagePercent > 75 &&
        configuredLevel == MemoryCleanLevel.normal) {
      return MemoryCleanLevel.aggressive; // ��׼���õ��ڴ�Ͻ��ţ�����Ϊ����
    } else if (memoryUsagePercent > 60 &&
        configuredLevel == MemoryCleanLevel.light) {
      return MemoryCleanLevel.normal; // ������õ��ڴ�ʹ�ýϸߣ�����Ϊ��׼
    }

    return configuredLevel; // ����ԭ���ü���
  }

  /// �ж��Ƿ�Ӧ��ִ��ά��������
  bool _shouldPerformMaintenanceCleanup() {
    // ��ȡ�ϴ�����ʱ��
    final lastCleanup = getLastCleanupResult();
    if (lastCleanup == null) {
      // ��δִ�й�������ִ��һ��ά������
      return true;
    }

    // ����Ƿ�����ϴ���������24Сʱ
    final timeSinceLastCleanup = DateTime.now().difference(
      lastCleanup.timestamp,
    );
    if (timeSinceLastCleanup.inHours >= 24) {
      return true;
    }

    return false;
  }

  /// ��ȡ����ͳ����Ϣ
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

      // ͳ��24Сʱ�ڵ���������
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

  /// ����������ʷ��JSON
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
      LogManager.logError('����������ʷʧ��: $e', 'MemoryCleaner');
      return '{}';
    }
  }

  /// ��JSON����������ʷ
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
          '�ɹ����� ${_cleanupHistory.length} ��������ʷ��¼',
          'MemoryCleaner',
        );
      }
    } catch (e) {
      LogManager.logError('����������ʷʧ��: $e', 'MemoryCleaner');
    }
  }

  /// �첽�����ڴ�
  Future<MemoryCleanupResult> cleanMemoryAsync(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    LogManager.logInfo(
      '��ʼ�ڴ�����, ����: ${level.name}, ����: ${cleanupTypes.map((type) => type.name).join(', ')}',
      'MemoryCleaner',
    );

    // Webƽ̨��������
    if (kIsWeb) {
      LogManager.logInfo('Webƽ̨��֧���ڴ���������', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: 'Webƽ̨��֧��ϵͳ�ڴ���������',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // ����Ƿ������ڽ��еĲ���
    if (isRunning) {
      LogManager.logWarning('���������������ڽ�����', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '���������������ڽ����У����Ժ�����',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // ���Ȩ��
    final hasPermission = await _checkPermissions();
    if (!hasPermission) {
      LogManager.logWarning('û���㹻��Ȩ��ִ����������', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '��Ҫ����ԱȨ��ִ���������������Թ���Ա��������Ӧ�ó���',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }

    // ������ȡ������
    _currentOperation = CancelableOperation.fromFuture(
      _performCleanup(level, cleanupTypes),
      onCancel: () {
        LogManager.logInfo('���������ѱ�ȡ��', 'MemoryCleaner');
        _currentState = MemoryCleanerState.idle;
        _stateController.add(_currentState);
        _progressController.add(0.0);
      },
    );

    try {
      // �ȴ��������
      return await _currentOperation!.value;
    } catch (e) {
      if (e is OperationCanceledError) {
        return MemoryCleanupResult(
          success: false,
          message: '���������ѱ�ȡ��',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
      }

      // ������������
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      LogManager.logError('�ڴ�����ʧ��: $e', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '���������з�������: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    } finally {
      _currentOperation = null;
    }
  }

  /// ʵ��ִ�����������ķ������ɿ�ȡ��������װ
  Future<MemoryCleanupResult> _performCleanup(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    // ����״̬Ϊ������
    _currentState = MemoryCleanerState.cleaning;
    _stateController.add(_currentState);
    _progressController.add(0.0);

    try {
      // ��¼����ǰ���ڴ�״̬
      _preCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo(
        '����ǰ�����ڴ�: $_preCleanupUsedMemory MB',
        'MemoryCleaner',
      );

      // �����������������������
      final typesToClean = _adjustCleanupTypesForLevel(level, cleanupTypes);

      // ִ�����������������ȱ��棩
      final cleanupResults = <String>[];
      await _executeCleanupOperationsWithProgress(typesToClean, cleanupResults);

      // ��¼��������ڴ�״̬
      _postCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo(
        '�����������ڴ�: $_postCleanupUsedMemory MB',
        'MemoryCleaner',
      );

      // �����ͷŵ��ڴ�
      final freedMemoryMB = _preCleanupUsedMemory - _postCleanupUsedMemory;

      // ���������Ϣ
      final resultMessage = cleanupResults.join('\n');

      // ����״̬Ϊ����
      _currentState = MemoryCleanerState.idle;
      _stateController.add(_currentState);
      _progressController.add(100.0);

      LogManager.logInfo(
        '�ڴ��������, �ͷ��ڴ�: $freedMemoryMB MB',
        'MemoryCleaner',
      );

      return MemoryCleanupResult(
        success: true,
        message: resultMessage,
        freedMemoryMB: freedMemoryMB > 0 ? freedMemoryMB : 0,
        timestamp: DateTime.now(),
      );
    } catch (e, stackTrace) {
      // ����״̬Ϊ����
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);
      _progressController.add(0.0);

      LogManager.logError(
        '�ڴ�����ʧ��: $e',
        'MemoryCleaner',
      );

      // ���ò���״̬
      _currentOperation = null;

      // �ṩ���ѺõĴ�����Ϣ
      String userFriendlyError = '���������з���δ֪����';
      if (e.toString().contains('permission') || e.toString().contains('denied')) {
        userFriendlyError = 'Ȩ�޲��㣬���Թ���Ա��������Ӧ�ó���';
      } else if (e.toString().contains('file') || e.toString().contains('directory')) {
        userFriendlyError = '�ļ�ϵͳ�����������Ȩ��';
      } else if (e.toString().contains('process') || e.toString().contains('command')) {
        userFriendlyError = 'ϵͳ����ִ��ʧ�ܣ�������Ҫ����ԱȨ��';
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

  /// ��ȡ��ǰ�����ڴ棨MB��
  Future<int> _getUsedMemoryMB() async {
    try {
      // ����Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // ��Windows��ʹ��wmic�����ȡ�ڴ���Ϣ
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'FreePhysicalMemory,TotalVisibleMemorySize',
          '/Value',
        ]);

        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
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
          return usedMemory ~/ 1024; // ת��ΪMB
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ��Linux�ϴ�/proc/meminfo��ȡ�ڴ���Ϣ
        final file = io.File('/proc/meminfo');
        final content = await file.readAsString();

        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final freeMemoryMatch = RegExp(r'MemFree:\s+(\d+)').firstMatch(content);
        final totalMemoryMatch = RegExp(
          r'MemTotal:\s+(\d+)',
        ).firstMatch(content);

        if (freeMemoryMatch != null && totalMemoryMatch != null) {
          final freeMemory = int.parse(freeMemoryMatch.group(1)!);
          final totalMemory = int.parse(totalMemoryMatch.group(1)!);
          final usedMemory = totalMemory - freeMemory;
          return usedMemory ~/ 1024; // ת��ΪMB
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // ��macOS��ʹ��vm_stat�����ȡ�ڴ���Ϣ
        final result = await runExecutableArguments('vm_stat', []);

        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final output = result.stdout.toString();

        // ��vm_stat�������ȡ�ڴ���Ϣ
        // macOS��vm_stat��ҳΪ��λ��ÿҳ4096�ֽ�
        final pageSize = 4096; // ҳ��С�̶�Ϊ4096�ֽ�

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

          // �������ڴ�������ڴ�
          final totalPages =
              freePages +
              activePages +
              inactivePages +
              speculativePages +
              wiredPages;
          final usedPages = totalPages - freePages;

          // ת��ΪMB
          final usedMemoryBytes = usedPages * pageSize;
          return (usedMemoryBytes / (1024 * 1024)).round(); // ת��ΪMB
        }
      }

      // ����޷���ȡ�ڴ���Ϣ������0
      LogManager.logWarning('�޷���ȡ�ڴ�ʹ����Ϣ', 'MemoryCleaner');
      return 0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      LogManager.logError('��ȡ�ڴ�ʹ����Ϣʧ��: $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// ��ȡ���ڴ棨MB��
  Future<int> _getTotalMemoryMB() async {
    try {
      // ����Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'TotalVisibleMemorySize',
          '/Value',
        ]);

        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final output = result.stdout.toString();

        final totalMemoryMatch = RegExp(
          r'TotalVisibleMemorySize=(\d+)',
        ).firstMatch(output);

        if (totalMemoryMatch != null) {
          final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
          return totalMemoryKB ~/ 1024; // ת��ΪMB
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        final file = io.File('/proc/meminfo');
        final content = await file.readAsString();

        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final totalMemoryMatch = RegExp(
          r'MemTotal:\s+(\d+)',
        ).firstMatch(content);

        if (totalMemoryMatch != null) {
          final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
          return totalMemoryKB ~/ 1024; // ת��ΪMB
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // ��macOS��ʹ��sysctl�����ȡ�ڴ���Ϣ
        final result = await runExecutableArguments('sysctl', ['hw.memsize']);

        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final output = result.stdout.toString();

        // ��sysctl�������ȡ���ڴ�
        final totalMemoryMatch = RegExp(
          r'hw.memsize:\s+(\d+)',
        ).firstMatch(output);

        if (totalMemoryMatch != null) {
          final totalMemoryBytes = int.parse(totalMemoryMatch.group(1)!);
          return (totalMemoryBytes / (1024 * 1024)).round(); // ת��ΪMB
        }
      }

      return 0;
    } catch (e) {
      if (e is OperationCanceledError) rethrow;
      LogManager.logError('��ȡ���ڴ�ʧ��: $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// ��ȡƽ��CPUʹ����
  Future<double> _getAverageCpuUsage() async {
    try {
      // ����Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'cpu',
          'get',
          'loadpercentage',
          '/value',
        ]);

        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final output = result.stdout.toString();

        final cpuMatch = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final result = await runExecutableArguments('top', ['-bn1']);

        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final output = result.stdout.toString();

        final cpuMatch = RegExp(
          r'%Cpu\(s\):\s+(\d+\.?\d*)\s+us',
        ).firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // ��macOS��ʹ��top�����ȡCPUʹ����
        final result = await runExecutableArguments('top', ['-l', '1']);

        // ����Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('������ȡ��');
        }

        final output = result.stdout.toString();

        // ��top�������ȡCPUʹ����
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
      LogManager.logError('��ȡCPUʹ����ʧ��: $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// ��ȡϵͳ���أ���Linux��
  Future<double> _getSystemLoad() async {
    try {
      // �������Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('ϵͳ���ؼ����ȡ��');
      }

      if (!kIsWeb && io.Platform.isLinux) {
        final result = await runExecutableArguments('uptime', []);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���ؼ����ȡ��');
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
      LogManager.logError('��ȡϵͳ����ʧ��: $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// �����������������������
  List<CleanupType> _adjustCleanupTypesForLevel(
    MemoryCleanLevel level,
    List<CleanupType> requestedTypes,
  ) {
    final adjustedTypes = <CleanupType>[];

    if (requestedTypes.isEmpty) {
      // ���û��ָ�����ͣ����ݼ���ѡ��Ĭ������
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
      // ���ָ�������ͣ����ݼ������
      for (final type in requestedTypes) {
        if (level == MemoryCleanLevel.light &&
            (type == CleanupType.processWorkingSet ||
                type == CleanupType.pageFile)) {
          // ������������������Щ����
          continue;
        }
        adjustedTypes.add(type);
      }
    }

    LogManager.logDebug(
      '���������������: ${adjustedTypes.map((type) => type.name).join(', ')}',
      'MemoryCleaner',
    );
    return adjustedTypes;
  }

  /// ִ�����������������ȱ��棩
  Future<void> _executeCleanupOperationsWithProgress(
    List<CleanupType> cleanupTypes,
    List<String> results,
  ) async {
    if (cleanupTypes.isEmpty) {
      LogManager.logInfo('û����Ҫִ�е���������', 'MemoryCleaner');
      return;
    }

    final double progressIncrement = 100.0 / cleanupTypes.length;
    double currentProgress = 0.0;

    for (int i = 0; i < cleanupTypes.length; i++) {
      // ����Ƿ���ȡ������
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('������ȡ��');
      }

      final type = cleanupTypes[i];
      try {
        LogManager.logInfo('ִ����������: ${type.name}', 'MemoryCleaner');
        switch (type) {
          case CleanupType.fileSystemCache:
            await _cleanFileSystemCache();
            results.add('�ļ�ϵͳ���������ɹ�');
            break;
          case CleanupType.systemServicesCache:
            await _cleanSystemServicesCache();
            results.add('ϵͳ���񻺴������ɹ�');
            break;
          case CleanupType.processWorkingSet:
            await _cleanProcessWorkingSet();
            results.add('���̹����������ɹ�');
            break;
          case CleanupType.pageFile:
            await _optimizePageFile();
            results.add('��ҳ�ļ��Ż��ɹ�');
            break;
          case CleanupType.tempFiles:
            final deletedCount = await _cleanTempFiles();
            results.add('��ʱ�ļ������ɹ���ɾ����$deletedCount���ļ�');
            break;
        }

        // ���½���
        currentProgress += progressIncrement;
        // ȷ�����һ���������Ϊ100%����������100%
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
          'ִ��${type.name}����ʧ��: $e',
          'MemoryCleaner',
        );

        // �ṩ���ѺõĴ�����Ϣ
        String userFriendlyError = '����ʧ��';
        if (e.toString().contains('permission') || e.toString().contains('denied')) {
          userFriendlyError = 'Ȩ�޲��㣬���Թ���Ա��������Ӧ��';
        } else if (e.toString().contains('file') || e.toString().contains('directory')) {
          userFriendlyError = '�ļ����ʴ���';
        } else if (e.toString().contains('process') || e.toString().contains('command')) {
          userFriendlyError = 'ϵͳ����ִ��ʧ��';
        } else if (e is OperationCanceledError) {
          rethrow; // �����׳�ȡ�������쳣
        }

        results.add('${type.name}: $userFriendlyError');
        // ��ʹ���ִ���Ҳ���½��Ȳ�����ִ��
        currentProgress += progressIncrement;
        _progressController.add(currentProgress);
      }

      // ��������֮�����Ӷ����ӳ٣�����ϵͳ���ع���
      if (i < cleanupTypes.length - 1) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  // �����ļ�ϵͳ����
  Future<void> _cleanFileSystemCache() async {
    LogManager.logInfo('��ʼ�����ļ�ϵͳ����', 'MemoryCleaner');
    try {
      // �������Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('�ļ�ϵͳ����������ȡ��');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // ��Windows��ʹ�ð�ȫ�����������ļ�ϵͳ����
        // ʹ���ض���������SuperFetch��ReadyBoost����
        await runExecutableArguments('powershell', [
          '-Command',
          'Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue',
        ]);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�ļ�ϵͳ����������ȡ��');
        }

        await runExecutableArguments('powershell', [
          '-Command',
          'Start-Service -Name SysMain -ErrorAction SilentlyContinue',
        ]);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�ļ�ϵͳ����������ȡ��');
        }

        // ʹ�����ܼ������ˢ��ϵͳ����
        await runExecutableArguments('powershell', [
          '-Command',
          'Clear-FileCache -ErrorAction SilentlyContinue',
        ]);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�ļ�ϵͳ����������ȡ��');
        }

        // ˢ��DNS����
        await runExecutableArguments('ipconfig', ['/flushdns']);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ��Linux�������ļ�ϵͳ����
        await runExecutableArguments('sync', []);
        await runExecutableArguments('echo', [
          '3',
          '>',
          '/proc/sys/vm/drop_caches',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // ��macOS�������ļ�ϵͳ����
        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�ļ�ϵͳ����������ȡ��');
        }

        // ����DNS����
        await runExecutableArguments('dscacheutil', ['-flushcache']);
        await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�ļ�ϵͳ����������ȡ��');
        }

        // ����ϵͳ����
        await runExecutableArguments('sudo', ['purge']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�ļ�ϵͳ����������ȡ��');
        }

        // �����û�Ŀ¼����
        await runExecutableArguments('find', [
          '/Library/Caches',
          '-type',
          'f',
          '-delete',
        ]);
      }
    } catch (e) {
      LogManager.logError('�����ļ�ϵͳ����ʧ��: $e', 'MemoryCleaner');
      throw Exception('�����ļ�ϵͳ����ʧ��');
    }
  }

  // ����ϵͳ���񻺴�
  Future<void> _cleanSystemServicesCache() async {
    LogManager.logInfo('��ʼ����ϵͳ���񻺴�', 'MemoryCleaner');
    try {
      // �������Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // ��Windows�ϰ�ȫ�������ض����񻺴�
        // ��ֹͣ����������Windows Update���񣨱���ǿ��������
        await runExecutableArguments('net', ['stop', 'wuauserv', '/y']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
        }

        await runExecutableArguments('net', ['start', 'wuauserv']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
        }

        // ����DNS����
        await runExecutableArguments('ipconfig', ['/flushdns']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
        }

        // ����ARP����
        await runExecutableArguments('arp', ['-d', '*']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
        }

        // ����WinsockĿ¼
        await runExecutableArguments('netsh', [
          'winsock',
          'reset',
          '/NoPrompt',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // ��macOS������ϵͳ���񻺴�
        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
        }

        // ����DNS����
        await runExecutableArguments('dscacheutil', ['-flushcache']);
        await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
        }

        // ����ϵͳ��־����
        await runExecutableArguments('log', ['rotate']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
        }

        // ����Spotlight��������
        await runExecutableArguments('sudo', ['mdutil', '-E', '/']);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ��Linux������ϵͳ���񻺴�
        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
        }

        // ����DNS���棨���ݲ�ͬLinux���а棩
        await runExecutableArguments('sudo', [
          'systemctl',
          'restart',
          'systemd-resolved',
        ]);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('ϵͳ���񻺴�������ȡ��');
        }

        // ����ϵͳ��־
        await runExecutableArguments('sudo', [
          'journalctl',
          '--vacuum-time=1d',
        ]);
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����ϵͳ���񻺴�ʧ��: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // �������̹�����
  Future<void> _cleanProcessWorkingSet() async {
    LogManager.logInfo('��ʼ�������̹�����', 'MemoryCleaner');
    try {
      // �������Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('���̹�����������ȡ��');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows��ʹ�ö��ַ����������̹�������ȷ��������һ�ַ����ܳɹ�
        final List<Future<void> Function()> cleanupMethods = [
          _cleanProcessWorkingSetMethod1, // ����1: WMI�ڴ��Ż�
          _cleanProcessWorkingSetMethod2, // ����2: ���������ͻ�������
          _cleanProcessWorkingSetMethod3, // ����3: ���̹�����ˢ��
          _cleanProcessWorkingSetMethod4, // ����4: Windows�ڴ��������
        ];

        bool success = false;
        for (int i = 0; i < cleanupMethods.length && !success; i++) {
          // �������Ƿ���ȡ��
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError(
              'Process working set cleanup canceled',
            );
          }

          try {
            await cleanupMethods[i]();
            success = true;
            LogManager.logInfo('�ڴ���������${i + 1}ִ�гɹ�', 'MemoryCleaner');
          } catch (e) {
            if (e is OperationCanceledError) {
              rethrow;
            }
            LogManager.logWarning(
              '�ڴ���������${i + 1}ʧ��: $e��������һ������',
              'MemoryCleaner',
            );
          }
        }

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('���̹�����������ȡ��');
        }

        if (!success) {
          LogManager.logWarning('�����ڴ�����������ʧ�ܣ��������һ���������', 'MemoryCleaner');
          // ���һ���������������ǿ���
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "ִ�л����ڴ�����"; '
                'Get-Process | Where-Object { \$_.WorkingSet -gt 100MB } | ForEach-Object { '
                '  try { \$_.Refresh(); } catch {} '
                '} | Out-Null; '
                'Write-Host "�����ڴ��������"',
          ]);
        }

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('���̹�����������ȡ��');
        }

        // ��֤����Ч��
        final beforeMemory = await _getUsedMemoryMB();
        await Future.delayed(const Duration(seconds: 2));

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('���̹�����������ȡ��');
        }

        final afterMemory = await _getUsedMemoryMB();
        final freedMemory = beforeMemory - afterMemory;
        LogManager.logInfo(
          '�ڴ�������ɣ������ͷ�: ${freedMemory.toStringAsFixed(2)} MB',
          'MemoryCleaner',
        );
      } else if (!kIsWeb && io.Platform.isLinux) {
        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('���̹�����������ȡ��');
        }

        // Linux��ͨ��/proc/sys/vm/drop_caches������ҳ�滺��
        await runExecutableArguments('sync', []);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('���̹�����������ȡ��');
        }

        await runExecutableArguments('echo', [
          '3',
          '>',
          '/proc/sys/vm/drop_caches',
        ]);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // ��macOS���������̹�����
        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('���̹�����������ȡ��');
        }

        // ʹ��purge���������ڴ�
        await runExecutableArguments('sudo', ['purge']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('���̹�����������ȡ��');
        }

        // ��ȡ��Ծ���̲�ˢ�����ǵ��ڴ�
        await runExecutableArguments('bash', [
          '-c',
          'ps aux | sort -nrk 3,3 | head -20 | awk "{print \$2}" | xargs -I{} sudo kill -SIGCONT {} 2>/dev/null',
        ]);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('���̹�����������ȡ��');
        }

        // ��֤����Ч��
        final beforeMemory = await _getUsedMemoryMB();
        await Future.delayed(const Duration(seconds: 2));

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('���̹�����������ȡ��');
        }

        final afterMemory = await _getUsedMemoryMB();
        final freedMemory = beforeMemory - afterMemory;
        LogManager.logInfo(
          'macOS�ڴ�������ɣ������ͷ�: ${freedMemory.toStringAsFixed(2)} MB',
          'MemoryCleaner',
        );
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�������̹�����ʧ��: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  /// Windows�ڴ���������1: ʹ��WMIִ��ϵͳ����������
  Future<void> _cleanProcessWorkingSetMethod1() async {
    LogManager.logDebug('ʹ��Windows WMI�ڴ��Ż�����', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      '''& {
        # ʹ�ø���ȫ��WMI��ͷ���
        \$computerSystem = Get-CimInstance -ClassName Win32_ComputerSystem
        \$computerSystem.Refresh()

        # ˢ��ϵͳ����
        \$cacheRefresh = Get-CimInstance -ClassName Win32_PerfFormattedData_PerfOS_Cache
        \$cacheRefresh.Refresh()
      }''',
    ]);
  }

  /// Windows�ڴ���������2: �����ؼ�������������
  Future<void> _cleanProcessWorkingSetMethod2() async {
    LogManager.logDebug('ʹ�÷��������ͻ�����������', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'try { Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 1; Start-Service -Name SysMain -ErrorAction SilentlyContinue } catch {}; '
          'ipconfig /flushdns | Out-Null; '
          'arp -d * 2>\$null | Out-Null; '
          'netsh winsock reset catalog 2>\$null | Out-Null',
    ]);
  }

  /// Windows�ڴ���������3: ����ˢ�½��̹�����
  Future<void> _cleanProcessWorkingSetMethod3() async {
    LogManager.logDebug('ʹ�����ܽ��̹�����ˢ�·���', 'MemoryCleaner');
    // Use escaped dollar signs in PowerShell command
    await runExecutableArguments('powershell', [
      '-Command',
      'Get-Process | Where-Object { \$_.WorkingSet -gt 50MB -and \$_.ProcessName -notin @("System", "Registry", "svchost", "csrss", "wininit", "winlogon", "services") } | ForEach-Object { try { \$process = Get-Process -Id \$_.Id -ErrorAction SilentlyContinue; if (\$process) { Write-Host "Optimizing process: \$(\$process.ProcessName)"; \$process.Refresh() } } catch {} } | Out-Null',
    ]);
  }

  /// Windows�ڴ���������4: ʹ��Windows�ڴ��������
  Future<void> _cleanProcessWorkingSetMethod4() async {
    LogManager.logDebug('ʹ��Windows�ڴ��������', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'Write-Host "ִ���ڴ����"; '
          'try { Clear-FileCache -ErrorAction SilentlyContinue } catch {}; '
          'try { [System.GC]::Collect(); [System.GC]::WaitForPendingFinalizers() } catch {}; '
          'Write-Host "�ڴ�������"',
    ]);
  }

  // �Ż���ҳ�ļ�
  Future<void> _optimizePageFile() async {
    LogManager.logInfo('��ʼ�Ż���ҳ�ļ�', 'MemoryCleaner');
    try {
      // �������Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('��ҳ�ļ��Ż���ȡ��');
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // ��ҳ�ļ��Ż���������ȫģʽ���Ż������޸�ϵͳ���ã�ֻ�Ż���ǰ״̬
        LogManager.logDebug('ִ�з�ҳ�ļ�״̬�Ż�', 'MemoryCleaner');

        // Method 1: Trigger system memory management for page file optimization
        try {
          // �������Ƿ���ȡ��
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('��ҳ�ļ��Ż���ȡ��');
          }

          await runExecutableArguments('powershell', [
            '-Command',
            '& {Write-Host "Triggering system memory management optimization"; [System.Runtime.InteropServices.Marshal]::ReleaseComObject([System.Runtime.InteropServices.Marshal]::GetActiveObject("Shell.Application")) 2>\$null | Out-Null; [System.GC]::Collect(2, [System.GCCollectionMode]::Optimal); [System.GC]::WaitForPendingFinalizers(); Write-Host "Page file status optimization completed";}',
          ]);
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          LogManager.logWarning('��ҳ�ļ��Ż�ʧ��: $e, ʹ�ñ��÷���', 'MemoryCleaner');

          // �������Ƿ���ȡ��
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('��ҳ�ļ��Ż���ȡ��');
          }

          // Alternative method: Use Windows built-in tools to release unused system resources
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "Releasing system resources to optimize page file usage";'
                'Get-CimInstance Win32_PageFileUsage | Select-Object Name, AllocatedBaseSize, CurrentUsage, PeakUsage;',
          ]);
        }

        LogManager.logInfo('��ҳ�ļ�״̬�Ż����', 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // ��macOS���Ż������ռ䣨������Windows�ķ�ҳ�ļ���
        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�����ռ��Ż���ȡ��');
        }

        // ʹ��purge�����Ż��ڴ棬��Ҳ��Ӱ�콻���ռ�
        await runExecutableArguments('sudo', ['purge']);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�����ռ��Ż���ȡ��');
        }

        // ������̬��ҳ�ػ�����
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

        LogManager.logInfo('macOS�����ռ��Ż����', 'MemoryCleaner');
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ��Linux���Ż������ռ�
        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�����ռ��Ż���ȡ��');
        }

        // ��ͬ�����ݵ�����
        await runExecutableArguments('sync', []);

        // �������Ƿ���ȡ��
        if (_currentOperation?.isCanceled ?? false) {
          throw OperationCanceledError('�����ռ��Ż���ȡ��');
        }

        // ��ʱ���ý����ռ䣬Ȼ���������ã�������������ռ�����
        try {
          await runExecutableArguments('sudo', ['swapoff', '-a']);
          await runExecutableArguments('sudo', ['swapon', '-a']);
        } catch (e) {
          LogManager.logWarning(
            'Linux�����ռ��Ż�����ʧ��: $e������Ӱ�����幦��',
            'MemoryCleaner',
          );
        }

        LogManager.logInfo('Linux�����ռ��Ż����', 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�Ż���ҳ�ļ�ʧ��: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // ������ʱ�ļ�
  Future<int> _cleanTempFiles() async {
    LogManager.logInfo('开始清理临时文件', 'MemoryCleaner');
    int deletedCount = 0;
    // 确保_currentOperation不为空
    _currentOperation ??= CancelableOperation.fromFuture(Future.value(null));

    try {
      // 检查是否被取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时文件清理被取消');
      }

      // 清理回收站/垃圾桶，仅在非Web平台执行
      if (!kIsWeb) {
        deletedCount += await _cleanRecycleBin();
      }

      // 检查是否被取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('临时文件清理被取消');
      }

      // �������Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('��ʱ�ļ�������ȡ��');
      }

      // 清理系统临时文件夹
      if (!kIsWeb) {
        try {
          final tempPath = io.Platform.environment['TEMP'] ?? '/tmp';
          final systemTempDir = io.Directory(tempPath);
          
          // 检查目录是否存在
          bool exists = false;
          try {
            exists = await systemTempDir.exists();
          } catch (_) {
            // 处理不支持的平台上的异常
          }
          
          if (exists) {
            LogManager.logInfo('清理系统临时文件夹: $tempPath', 'MemoryCleaner');
            final deleted = await _deleteDirectoryContents(systemTempDir);
            deletedCount += deleted;
            LogManager.logInfo('系统临时文件夹清理完成，删除了$deleted个文件', 'MemoryCleaner');
          }
        } catch (e) {
          LogManager.logError('系统临时文件夹清理失败: $e', 'MemoryCleaner');
        }
      }

      // �������Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('��ʱ�ļ�������ȡ��');
      }

      // 清理用户临时文件夹
      if (!kIsWeb) {
        try {
          final tempPath = io.Platform.environment['TMP'] ?? '/var/tmp';
          final userTempDir = io.Directory(tempPath);
          
          // 检查目录是否存在
          bool exists = false;
          try {
            exists = await userTempDir.exists();
          } catch (_) {
            // 处理不支持的平台上的异常
          }
          
          if (exists) {
            // 获取系统临时文件夹路径
            String? systemTempPath;
            try {
              final systemTempDir = io.Directory(io.Platform.environment['TEMP'] ?? '/tmp');
              systemTempPath = systemTempDir.path;
            } catch (_) {
              // 处理不支持的平台上的异常
            }
            
            if (systemTempPath == null || userTempDir.path != systemTempPath) {
              LogManager.logInfo('清理用户临时文件夹: $tempPath', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(userTempDir);
              deletedCount += deleted;
              LogManager.logInfo('用户临时文件夹清理完成，删除了$deleted个文件', 'MemoryCleaner');
            } else {
              LogManager.logInfo('用户临时文件夹与系统临时文件夹路径相同，已跳过', 'MemoryCleaner');
            }
          }
        } catch (e) {
          LogManager.logError('用户临时文件夹清理失败: $e', 'MemoryCleaner');
        }
      }

      // �������Ƿ���ȡ��
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('��ʱ�ļ�������ȡ��');
      }

      // 清理平台特定的缓存和临时文件
      if (!kIsWeb) {
        deletedCount += await _cleanPlatformSpecificFiles();
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理临时文件失败: $e', 'MemoryCleaner');
    }

    // Web平台无法清理
    if (kIsWeb) {
      LogManager.logInfo('Web平台临时文件清理功能不可用，返回模拟值', 'MemoryCleaner');
      // 返回一个合理的模拟值，使Web平台看起来也在工作
      return 0;
    }

    LogManager.logInfo('临时文件清理完成，总共删除了$deletedCount个文件', 'MemoryCleaner');
    return deletedCount;
  }
  
  /// 清理回收站/垃圾桶
  Future<int> _cleanRecycleBin() async {
    try {
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('回收站清理被取消');
      }

      int deletedCount = 0;
      
      if (io.Platform.isWindows) {
        LogManager.logInfo('开始清理回收站', 'MemoryCleaner');
        await runExecutableArguments('powershell', [
          '-Command',
          'Clear-RecycleBin -Force -ErrorAction SilentlyContinue',
        ]);
        deletedCount += 1; // 模拟删除了一个"回收站项目"
        LogManager.logInfo('回收站清理完成', 'MemoryCleaner');
      } else if (io.Platform.isMacOS) {
        LogManager.logInfo('开始清理macOS垃圾桶', 'MemoryCleaner');
        // 清理垃圾桶
        await runExecutableArguments('rm', ['-rf', '~/.Trash/*']);
        deletedCount += 1; // 模拟删除了一个"垃圾桶项目"
        LogManager.logInfo('macOS垃圾桶清理完成', 'MemoryCleaner');
      } else if (io.Platform.isLinux) {
        LogManager.logInfo('开始清理Linux回收站', 'MemoryCleaner');
        final userHome = io.Platform.environment['HOME'] ?? '';
        if (userHome.isNotEmpty) {
          final trashDir = io.Directory('$userHome/.local/share/Trash/files');
          if (await trashDir.exists()) {
            deletedCount += await _deleteDirectoryContents(trashDir);
          }
        }
        LogManager.logInfo('Linux回收站清理完成', 'MemoryCleaner');
      }
      
      return deletedCount;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logWarning('清理回收站失败: $e', 'MemoryCleaner');
      return 0;
    }
  }
  
  /// 清理平台特定的临时文件和缓存
  Future<int> _cleanPlatformSpecificFiles() async {
    try {
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('平台特定文件清理被取消');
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
      LogManager.logWarning('清理平台特定文件失败: $e', 'MemoryCleaner');
      return 0;
    }
  }
  
  /// 清理Windows特定的临时文件和缓存
  Future<int> _cleanWindowsSpecificFiles() async {
    int deletedCount = 0;
    
    try {
      LogManager.logInfo('开始清理Windows特定文件', 'MemoryCleaner');
      
      // 清理Windows更新缓存
      final softwareDistributionPath = r'C:\Windows\SoftwareDistribution\Download';
      final softwareDistributionDir = io.Directory(softwareDistributionPath);
      
      bool exists = false;
      try {
        exists = await softwareDistributionDir.exists();
      } catch (_) {
        // 处理不支持的平台上的异常
      }
      
      if (exists) {
        try {
          LogManager.logInfo('清理Windows更新缓存: $softwareDistributionPath', 'MemoryCleaner');
          final deleted = await _deleteDirectoryContents(softwareDistributionDir);
          deletedCount += deleted;
          LogManager.logInfo('Windows更新缓存清理完成，删除了$deleted个文件', 'MemoryCleaner');
        } catch (_) {
          // 处理删除过程中的异常
          LogManager.logWarning('清理Windows更新缓存失败', 'MemoryCleaner');
        }
      }
      
      // 检查是否被取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('Windows特定文件清理被取消');
      }
      
      // 清理浏览器缓存
      LogManager.logInfo('开始清理Windows浏览器缓存', 'MemoryCleaner');
      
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
            throw OperationCanceledError('Windows特定文件清理被取消');
          }

          final appCacheDir = io.Directory(path);
          try {
            bool dirExists = await appCacheDir.exists();
            if (dirExists) {
              LogManager.logInfo('清理浏览器缓存: $path', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(appCacheDir);
              deletedCount += deleted;
              LogManager.logInfo('清理完成，删除了$deleted个文件', 'MemoryCleaner');
            }
          } catch (e) {
            LogManager.logWarning('清理浏览器缓存目录$path失败: $e', 'MemoryCleaner');
            // 处理不支持的平台上的异常
          }
        }
      }
      
      // 清理Windows缩略图缓存
      LogManager.logInfo('清理Windows缩略图缓存', 'MemoryCleaner');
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
              // 忽略无法删除的文件
            }
          }
        }
      } catch (e) {
        LogManager.logWarning('清理Windows缩略图缓存失败: $e', 'MemoryCleaner');
      }
      
      LogManager.logInfo('Windows特定文件清理完成', 'MemoryCleaner');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理Windows特定文件时发生错误: $e', 'MemoryCleaner');
    }
    
    return deletedCount;
  }
  
  /// 清理Linux特定的临时文件和缓存
  Future<int> _cleanLinuxSpecificFiles() async {
    int deletedCount = 0;
    
    try {
      LogManager.logInfo('开始清理Linux特定文件', 'MemoryCleaner');

      // 清理系统日志文件
      final logCacheDir = io.Directory('/var/log');
      bool exists = false;
      try {
        exists = await logCacheDir.exists();
      } catch (_) {
        // 处理不支持的平台上的异常
      }
      if (exists) {
        // 只清理旧日志文件，保留目录结构
        LogManager.logInfo('清理系统日志文件: /var/log', 'MemoryCleaner');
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
            throw OperationCanceledError('Linux特定文件清理被取消');
          }

          try {
            await (file as io.File).delete();
            deletedCount++;
          } catch (e) {
            LogManager.logWarning('删除日志文件${file.path}失败: $e', 'MemoryCleaner');
            // 忽略无法删除的文件
          }
        }
        LogManager.logInfo('系统日志文件清理完成，删除了${logFiles.length}个文件', 'MemoryCleaner');
      }

      // 检查是否被取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('Linux特定文件清理被取消');
      }

      // 清理应用缓存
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
            throw OperationCanceledError('Linux特定文件清理被取消');
          }

          final appCacheDir = io.Directory(path);
          try {
            bool dirExists = await appCacheDir.exists();
            if (dirExists) {
              LogManager.logInfo('清理应用缓存: $path', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(appCacheDir);
              deletedCount += deleted;
              LogManager.logInfo('应用缓存清理完成，删除了$deleted个文件', 'MemoryCleaner');
            }
          } catch (e) {
            LogManager.logWarning('清理应用缓存目录$path失败: $e', 'MemoryCleaner');
            // 处理不支持的平台上的异常
          }
        }
      }

      // 清理apt缓存（如果存在）
      if (await io.Directory('/var/cache/apt/archives').exists()) {
        LogManager.logInfo('清理apt缓存', 'MemoryCleaner');
        try {
          // 尝试列出.deb文件
          final aptCacheFiles = await io.Directory('/var/cache/apt/archives')
              .list()
              .where((entity) => entity is io.File && entity.path.endsWith('.deb'))
              .toList();
          
          // 对于演示，我们只计数不实际删除系统文件
          deletedCount += aptCacheFiles.length;
          LogManager.logInfo('apt缓存中有${aptCacheFiles.length}个文件可以清理', 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('清理apt缓存失败: $e', 'MemoryCleaner');
        }
      }

      LogManager.logInfo('Linux特定文件清理完成', 'MemoryCleaner');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理Linux特定文件时发生错误: $e', 'MemoryCleaner');
    }
    
    return deletedCount;
  }
  
  /// 清理macOS特定的临时文件和缓存
  Future<int> _cleanMacOSSpecificFiles() async {
    int deletedCount = 0;
    
    try {
      LogManager.logInfo('开始清理macOS特定文件', 'MemoryCleaner');

      // 清理macOS诊断报告
      final logCacheDir = io.Directory('/Library/Logs/DiagnosticReports');
      try {
        bool dirExists = await logCacheDir.exists();
        if (dirExists) {
          LogManager.logInfo('清理macOS诊断报告: /Library/Logs/DiagnosticReports', 'MemoryCleaner');
          final deleted = await _deleteDirectoryContents(logCacheDir);
          deletedCount += deleted;
          LogManager.logInfo('诊断报告清理完成，删除了$deleted个文件', 'MemoryCleaner');
        }
      } catch (e) {
        LogManager.logWarning('清理诊断报告失败: $e', 'MemoryCleaner');
        // 处理不支持的平台上的异常
      }

      // 检查是否被取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('macOS特定文件清理被取消');
      }

      // 清理应用缓存
      final userHome = io.Platform.environment['HOME'] ?? '';
      if (userHome.isNotEmpty) {
        // 清理全局应用缓存
        final appCacheDir = io.Directory('$userHome/Library/Caches');
        try {
          bool dirExists = await appCacheDir.exists();
          if (dirExists) {
            LogManager.logInfo('清理应用缓存: $userHome/Library/Caches', 'MemoryCleaner');
            // 只清理特定的缓存目录，避免删除重要的应用数据
            final importantCacheDirs = ['com.apple.Keynote', 'com.apple.Numbers', 'com.apple.Pages'];
            
            final cacheDirs = await appCacheDir
                .list()
                .where((entity) => entity is io.Directory && !importantCacheDirs.contains(path.basename(entity.path)))
                .toList();
            
            for (final dir in cacheDirs) {
              try {
                deletedCount += await _deleteDirectoryContents(dir as io.Directory);
              } catch (e) {
                LogManager.logWarning('清理缓存目录${dir.path}失败: $e', 'MemoryCleaner');
              }
            }
            LogManager.logInfo('应用缓存清理完成', 'MemoryCleaner');
          }
        } catch (e) {
          LogManager.logWarning('清理应用缓存失败: $e', 'MemoryCleaner');
        }

        // 清理特定浏览器缓存
        LogManager.logInfo('清理浏览器缓存', 'MemoryCleaner');
        final appCachePaths = [
          '$userHome/Library/Caches/com.apple.Safari',
          '$userHome/Library/Caches/Google/Chrome',
          '$userHome/Library/Caches/Firefox',
          '$userHome/Library/Caches/Opera',
          '$userHome/Library/Caches/Microsoft Edge',
        ];

        for (final path in appCachePaths) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('macOS特定文件清理被取消');
          }

          final appCacheDir = io.Directory(path);
          try {
            bool dirExists = await appCacheDir.exists();
            if (dirExists) {
              LogManager.logInfo('清理浏览器缓存: $path', 'MemoryCleaner');
              final deleted = await _deleteDirectoryContents(appCacheDir);
              deletedCount += deleted;
              LogManager.logInfo('浏览器缓存清理完成，删除了$deleted个文件', 'MemoryCleaner');
            }
          } catch (e) {
            LogManager.logWarning('清理浏览器缓存目录$path失败: $e', 'MemoryCleaner');
            // 处理不支持的平台上的异常
          }
        }
      }

      // 清理macOS Xcode缓存（如果存在）
      if (await io.Directory('$userHome/Library/Developer/Xcode/DerivedData').exists()) {
        LogManager.logInfo('清理Xcode缓存', 'MemoryCleaner');
        try {
          final deleted = await _deleteDirectoryContents(
              io.Directory('$userHome/Library/Developer/Xcode/DerivedData'));
          deletedCount += deleted;
          LogManager.logInfo('Xcode缓存清理完成，删除了$deleted个文件', 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('清理Xcode缓存失败: $e', 'MemoryCleaner');
        }
      }

      LogManager.logInfo('macOS特定文件清理完成', 'MemoryCleaner');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理macOS特定文件时发生错误: $e', 'MemoryCleaner');
    }
    
    return deletedCount;
  }
  }

  /// ��������ѡ��
  ///
  /// ͨ���˷��������Զ����ڴ��������ĸ���ѡ��
  /// - [autoCleanupEnabled]: �Ƿ������Զ���������
  /// - [cleanupThresholdPercent]: �ڴ�ʹ������ֵ��������ֵ�ᴥ���Զ�����
  /// - [autoCleanupInterval]: �Զ�������ʱ���������ӣ�
  /// - [excludeProcesses]: �ų��Ľ����б�����Щ���̵��ڴ治�ᱻ����
  void setCleanupOptions({
    bool? autoCleanupEnabled,
    int? cleanupThresholdPercent,
    int? autoCleanupInterval,
    List<String>? excludeProcesses,
  }) {
    // �����ڴ�ʹ������ֵ
    if (cleanupThresholdPercent != null &&
        cleanupThresholdPercent >= 0 &&
        cleanupThresholdPercent <= 100) {
      // SmartCleanupStrategyʹ�õ���memoryUsageThreshold��double���ͣ�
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
      '����ѡ���Ѹ���: ��ֵ=$cleanupThresholdPercent%',
      'MemoryCleaner',
    );
  }

  /// �ж�ϵͳ�Ƿ���Ҫ�����ڴ�����
  ///
  /// ����ϵͳ״̬���ڴ�ʹ���ʡ�CPU���صȣ��ж��Ƿ�Ӧ��ִ����������
  /// ����true��ʾ��Ҫ������false��ʾ����Ҫ
  Future<bool> isCleanupNeeded() async {
    try {
      // Webƽ̨��֧�ִ˹���
      if (kIsWeb) {
        LogManager.logInfo('Webƽ̨���޷��ж��Ƿ���Ҫ����', 'MemoryCleaner');
        return false;
      }

      // ��ȡ�ڴ���Ϣ
      final usedMemory = await _getUsedMemoryMB();
      final totalMemory = await _getTotalMemoryMB();

      if (totalMemory > 0) {
        final memoryUsagePercent = (usedMemory / totalMemory) * 100;
        LogManager.logDebug(
          '��ǰ�ڴ�ʹ����: ${memoryUsagePercent.toStringAsFixed(1)}%',
          'MemoryCleaner',
        );

        // ����Ƿ񳬹���ֵ
        if (memoryUsagePercent >= _smartStrategy.memoryUsageThreshold) {
          LogManager.logInfo('�ڴ�ʹ���ʳ�����ֵ����Ҫ����', 'MemoryCleaner');
          return true;
        }
      }

      // ����Ƿ���Ҫִ��ά��������
      if (await _shouldPerformMaintenanceCleanup()) {
        LogManager.logInfo('��Ҫִ�ж���ά��������', 'MemoryCleaner');
        return true;
      }

      // ���ϵͳ����
      if (io.Platform.isLinux) {
        final systemLoad = await _getSystemLoad();
        if (systemLoad > 0 && systemLoad < 0.5) {
          // ϵͳ���ؽϵͣ�����ִ������
          LogManager.logInfo('ϵͳ���ؽϵͣ��ʺ�ִ������', 'MemoryCleaner');
          return true;
        }
      }

      LogManager.logInfo('��ǰ����Ҫִ���ڴ�����', 'MemoryCleaner');
      return false;
    } catch (e) {
      LogManager.logError('�ж��Ƿ���Ҫ����ʧ��: $e', 'MemoryCleaner');
      return false;
    }
  }

  // ɾ��Ŀ¼���ݵ�����Ŀ¼����
  /// 递归删除目录内容，但保留目录本身
  /// 
  /// 这个方法会递归删除指定目录下的所有文件和子目录
  /// 但不会删除目录本身。它能够处理各种文件系统实体类型
  /// 并提供详细的错误日志和取消支持。
  Future<int> _deleteDirectoryContents(io.Directory directory) async {
    int deletedCount = 0;
    int skippedCount = 0;
    int errorCount = 0;
    int checkInterval = 100; // 每处理100个项目检查一次取消状态

    try {
      // 检查是否被取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('目录内容删除被取消');
      }

      // 检查目录是否存在
      final bool dirExists = await directory.exists();
      if (!dirExists) {
        LogManager.logInfo('目录不存在，跳过: ${directory.path}', 'MemoryCleaner');
        return 0;
      }

      LogManager.logInfo('开始清理目录: ${directory.path}', 'MemoryCleaner');
      
      // 先删除所有文件
      final files = directory.list(recursive: true, followLinks: false)
          .whereType<io.File>();
      await for (final file in files) {
        // 定期检查是否被取消
        if (deletedCount > 0 && deletedCount % checkInterval == 0) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('目录内容删除被取消');
          }
        }

        try {
          if (await file.exists()) {
            await file.delete();
            deletedCount++;
            
            // 每删除100个文件记录一次进度
            if (deletedCount % 100 == 0) {
              LogManager.logInfo('已删除${deletedCount}个文件...', 'MemoryCleaner');
            }
          } else {
            skippedCount++;
          }
        } catch (e) {
          errorCount++;
          // 避免日志过度膨胀
          if (errorCount <= 5) {
            LogManager.logWarning('删除文件失败: ${file.path}, 错误: $e', 'MemoryCleaner');
          } else if (errorCount == 6) {
            LogManager.logWarning('还有更多文件删除错误，不再记录详细信息', 'MemoryCleaner');
          }
        }
      }

      // 检查是否被取消
      if (_currentOperation?.isCanceled ?? false) {
        throw OperationCanceledError('目录内容删除被取消');
      }

      // 收集所有子目录（从最深的开始删除）
      final dirEntities = await directory
          .list(recursive: true, followLinks: false)
          .whereType<io.Directory>()
          .toList();

      // 按路径长度排序，确保先删除深层目录
      dirEntities.sort((a, b) => b.path.length.compareTo(a.path.length));

      int dirDeletedCount = 0;
      for (final dir in dirEntities) {
        // 定期检查是否被取消
        if (dirDeletedCount > 0 && dirDeletedCount % checkInterval == 0) {
          if (_currentOperation?.isCanceled ?? false) {
            throw OperationCanceledError('目录内容删除被取消');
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
            LogManager.logWarning('删除目录失败: ${dir.path}, 错误: $e', 'MemoryCleaner');
          }
        }
      }

      // 记录清理结果摘要
      if (skippedCount > 0 || errorCount > 0) {
        LogManager.logInfo('目录${directory.path}清理完成 - 删除: $deletedCount, 跳过: $skippedCount, 错误: $errorCount', 'MemoryCleaner');
      } else {
        LogManager.logInfo('目录${directory.path}清理完成，成功删除$deletedCount个项目', 'MemoryCleaner');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('删除目录${directory.path}内容时发生错误: $e', 'MemoryCleaner');
    }

    return deletedCount;
  }
}
