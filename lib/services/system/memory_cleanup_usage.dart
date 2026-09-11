// 内存清理·用量模型组：内存使用与清理结果。
part of 'memory_cleanup_models.dart';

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
