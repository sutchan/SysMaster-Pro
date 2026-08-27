// lib/services/system/memory_cleanup_models.dart v1.8.51
import 'package:sysmaster_pro/models/cleanup_history.dart'
    show CleanupLevel, CleanupType, CleanupHistory;


// 内存使用情况类
class MemoryUsage {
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

class MemoryCleanupResult {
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
}

// 内存回收结果（真实工作集回收，区别于逻辑清理）
class MemoryReclaimResult {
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
}

class MemoryDetails {
  final List<MemoryModule> memoryModules;
  MemoryDetails({required this.memoryModules});
}

class MemoryModule {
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
}

class ProcessMemoryUsage {
  final String name;
  final int pid;
  final int memoryUsage;

  ProcessMemoryUsage({
    required this.name,
    required this.pid,
    required this.memoryUsage,
  });
}

class MemoryOptimizationResult {
  final bool success;
  final String message;

  MemoryOptimizationResult({required this.success, required this.message});
}

class MemoryDefragResult {
  final bool success;
  final String message;

  MemoryDefragResult({required this.success, required this.message});
}

class ScheduledCleanupSettings {
  final Duration interval;
  final CleanupLevel cleanupLevel;
  final bool enabled;

  ScheduledCleanupSettings({
    required this.interval,
    required this.cleanupLevel,
    required this.enabled,
  });

  @override
  String toString() {
    return 'ScheduledCleanupSettings{interval: $interval, cleanupLevel: $cleanupLevel, enabled: $enabled}';
  }
}
