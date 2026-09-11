import 'package:sysmaster_pro/models/cleanup_history.dart' show CleanupLevel;
import 'package:sysmaster_pro/utils/value_equality.dart';

// 内存使用情况类
class MemoryUsage with ValueEquality {
  final int totalPhysical;
  final int freePhysical;
  final int usedPhysical;
  final int totalVirtual;
  final int freeVirtual;
  final int usedVirtual;

  double get physicalUsagePercent =>
      totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;
  double get virtualUsagePercent =>
      totalVirtual > 0 ? (usedVirtual / totalVirtual) * 100 : 0.0;

  MemoryUsage({
    required this.totalPhysical,
    required this.freePhysical,
    required this.usedPhysical,
    required this.totalVirtual,
    required this.freeVirtual,
    required this.usedVirtual,
  });

  // 两个使用率百分比为计算字段，不参与相等性判断
  @override
  List<Object?> get props => [
    totalPhysical,
    freePhysical,
    usedPhysical,
    totalVirtual,
    freeVirtual,
    usedVirtual,
  ];

  factory MemoryUsage.empty() => MemoryUsage(
    totalPhysical: 0,
    freePhysical: 0,
    usedPhysical: 0,
    totalVirtual: 0,
    freeVirtual: 0,
    usedVirtual: 0,
  );

  static String formatSize(int bytes) {
    if (bytes == 0) return '0 B';
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(1)} ${units[i]}';
  }

  @override
  String toString() {
    return 'MemoryUsage{totalPhysical: $totalPhysical, freePhysical: $freePhysical, usedPhysical: $usedPhysical, totalVirtual: $totalVirtual, freeVirtual: $freeVirtual, usedVirtual: $usedVirtual}';
  }
}

class MemoryCleanupResult with ValueEquality {
  final bool success;
  final int freedMemory;
  final MemoryUsage beforeUsage;
  final MemoryUsage afterUsage;
  final Duration duration;
  final CleanupLevel cleanupLevel;

  MemoryCleanupResult({
    required this.success,
    required this.freedMemory,
    required this.beforeUsage,
    required this.afterUsage,
    required this.duration,
    required this.cleanupLevel,
  });

  @override
  List<Object?> get props => [
    success,
    freedMemory,
    beforeUsage,
    afterUsage,
    duration,
    cleanupLevel,
  ];
}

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
