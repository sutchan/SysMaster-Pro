// lib/models/memory_cleanup.dart v1.6.1
// 内存清理/优化/告警相关模型（从 memory_models.dart 抽离）。
import 'memory_usage.dart';

// 内存清理结果模型
class MemoryCleanupResult {
  final bool success;
  final int freedMemory;
  final int beforeCleanupAvailable;
  final int afterCleanupAvailable;
  final String message;
  final DateTime startTime;
  final DateTime endTime;
  final CleanupLevel level;

  MemoryCleanupResult({
    required this.success,
    required this.freedMemory,
    required this.beforeCleanupAvailable,
    required this.afterCleanupAvailable,
    required this.message,
    required this.startTime,
    required this.endTime,
    required this.level,
  });

  factory MemoryCleanupResult.fromMap(Map<String, dynamic> map) {
    return MemoryCleanupResult(
      success: map['success'] as bool,
      freedMemory: map['freedMemory'] as int,
      beforeCleanupAvailable: map['beforeCleanupAvailable'] as int,
      afterCleanupAvailable: map['afterCleanupAvailable'] as int,
      message: map['message'] as String,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
      level: CleanupLevel.values[map['level'] as int],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'freedMemory': freedMemory,
      'beforeCleanupAvailable': beforeCleanupAvailable,
      'afterCleanupAvailable': afterCleanupAvailable,
      'message': message,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
      'level': level.index,
    };
  }
}

// 内存优化结果模型
class MemoryOptimizationResult {
  final bool success;
  final String optimizationType;
  final String message;
  final List<String> changesMade;
  final DateTime startTime;
  final DateTime endTime;

  MemoryOptimizationResult({
    required this.success,
    required this.optimizationType,
    required this.message,
    required this.changesMade,
    required this.startTime,
    required this.endTime,
  });

  factory MemoryOptimizationResult.fromMap(Map<String, dynamic> map) {
    return MemoryOptimizationResult(
      success: map['success'] as bool,
      optimizationType: map['optimizationType'] as String,
      message: map['message'] as String,
      changesMade: List<String>.from(map['changesMade'] as List),
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'optimizationType': optimizationType,
      'message': message,
      'changesMade': changesMade,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
    };
  }
}

// 内存碎片整理结果模型
class MemoryDefragResult {
  final bool success;
  final int fragmentedMemoryBefore;
  final int fragmentedMemoryAfter;
  final int defragmentedMemory;
  final String message;
  final DateTime startTime;
  final DateTime endTime;

  MemoryDefragResult({
    required this.success,
    required this.fragmentedMemoryBefore,
    required this.fragmentedMemoryAfter,
    required this.defragmentedMemory,
    required this.message,
    required this.startTime,
    required this.endTime,
  });

  factory MemoryDefragResult.fromMap(Map<String, dynamic> map) {
    return MemoryDefragResult(
      success: map['success'] as bool,
      fragmentedMemoryBefore: map['fragmentedMemoryBefore'] as int,
      fragmentedMemoryAfter: map['fragmentedMemoryAfter'] as int,
      defragmentedMemory: map['defragmentedMemory'] as int,
      message: map['message'] as String,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'fragmentedMemoryBefore': fragmentedMemoryBefore,
      'fragmentedMemoryAfter': fragmentedMemoryAfter,
      'defragmentedMemory': defragmentedMemory,
      'message': message,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
    };
  }
}

// 定时清理设置模型
class ScheduledCleanupSettings {
  final bool enabled;
  final int intervalMinutes;
  final CleanupLevel level;
  final bool runAtStartup;
  final List<int> excludedProcesses;
  final bool onlyWhenIdle;

  ScheduledCleanupSettings({
    required this.enabled,
    required this.intervalMinutes,
    required this.level,
    required this.runAtStartup,
    required this.excludedProcesses,
    required this.onlyWhenIdle,
  });

  factory ScheduledCleanupSettings.fromMap(Map<String, dynamic> map) {
    return ScheduledCleanupSettings(
      enabled: map['enabled'] as bool,
      intervalMinutes: map['intervalMinutes'] as int,
      level: CleanupLevel.values[map['level'] as int],
      runAtStartup: map['runAtStartup'] as bool,
      excludedProcesses: List<int>.from(map['excludedProcesses'] as List),
      onlyWhenIdle: map['onlyWhenIdle'] as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'enabled': enabled,
      'intervalMinutes': intervalMinutes,
      'level': level.index,
      'runAtStartup': runAtStartup,
      'excludedProcesses': excludedProcesses,
      'onlyWhenIdle': onlyWhenIdle,
    };
  }
}

// 内存告警设置模型
class MemoryAlertSettings {
  final bool enabled;
  final double thresholdPercent;
  final bool autoCleanup;
  final CleanupLevel autoCleanupLevel;
  final bool showNotification;
  final bool playSound;
  final String soundFile;

  MemoryAlertSettings({
    required this.enabled,
    required this.thresholdPercent,
    required this.autoCleanup,
    required this.autoCleanupLevel,
    required this.showNotification,
    required this.playSound,
    required this.soundFile,
  });

  factory MemoryAlertSettings.fromMap(Map<String, dynamic> map) {
    return MemoryAlertSettings(
      enabled: map['enabled'] as bool,
      thresholdPercent: map['thresholdPercent'] as double,
      autoCleanup: map['autoCleanup'] as bool,
      autoCleanupLevel: CleanupLevel.values[map['autoCleanupLevel'] as int],
      showNotification: map['showNotification'] as bool,
      playSound: map['playSound'] as bool,
      soundFile: map['soundFile'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'enabled': enabled,
      'thresholdPercent': thresholdPercent,
      'autoCleanup': autoCleanup,
      'autoCleanupLevel': autoCleanupLevel.index,
      'showNotification': showNotification,
      'playSound': playSound,
      'soundFile': soundFile,
    };
  }
}
