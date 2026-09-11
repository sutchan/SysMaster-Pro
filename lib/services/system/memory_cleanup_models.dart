import 'package:sysmaster_pro/models/cleanup_history.dart' show CleanupLevel;
import 'package:sysmaster_pro/utils/value_equality.dart';

part 'memory_cleanup_usage.dart';

// 内存使用情况类

// 内存回收结果（真实工作集回收，区别于逻辑清理）
class MemoryReclaimResult with ValueEquality {
  final bool success;
  final int freedBytes;
  final MemoryUsage beforeUsage;
  final MemoryUsage afterUsage;
  final Duration duration;
  final bool deep;
  final String message;

  MemoryReclaimResult({
    required this.success,
    required this.freedBytes,
    required this.beforeUsage,
    required this.afterUsage,
    required this.duration,
    required this.deep,
    required this.message,
  });

  @override
  List<Object?> get props => [
    success,
    freedBytes,
    beforeUsage,
    afterUsage,
    duration,
    deep,
    message,
  ];
}

class MemoryDetails with ValueEquality {
  final List<MemoryModule> memoryModules;
  MemoryDetails({required this.memoryModules});

  @override
  List<Object?> get props => [memoryModules];
}

class MemoryModule with ValueEquality {
  final int capacity;
  final String manufacturer;
  final String partNumber;
  final int speed;

  MemoryModule({
    required this.capacity,
    required this.manufacturer,
    required this.partNumber,
    required this.speed,
  });

  @override
  List<Object?> get props => [capacity, manufacturer, partNumber, speed];
}

class ProcessMemoryUsage with ValueEquality {
  final String name;
  final int pid;
  final int memoryUsage;

  ProcessMemoryUsage({
    required this.name,
    required this.pid,
    required this.memoryUsage,
  });

  @override
  List<Object?> get props => [name, pid, memoryUsage];
}

class MemoryOptimizationResult with ValueEquality {
  final bool success;
  final String message;

  MemoryOptimizationResult({required this.success, required this.message});

  @override
  List<Object?> get props => [success, message];
}

class MemoryDefragResult with ValueEquality {
  final bool success;
  final String message;

  MemoryDefragResult({required this.success, required this.message});

  @override
  List<Object?> get props => [success, message];
}

class ScheduledCleanupSettings with ValueEquality {
  final Duration interval;
  final CleanupLevel cleanupLevel;
  final bool enabled;

  ScheduledCleanupSettings({
    required this.interval,
    required this.cleanupLevel,
    required this.enabled,
  });

  @override
  List<Object?> get props => [interval, cleanupLevel, enabled];

  @override
  String toString() {
    return 'ScheduledCleanupSettings{interval: $interval, cleanupLevel: $cleanupLevel, enabled: $enabled}';
  }
}
