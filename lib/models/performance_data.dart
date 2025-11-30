// ? performance_data.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : 

/// CPU
class CpuPerformanceData {
  /// CPU
  final double usage;
  /// CPU
  final List<double> coreUsages;
  /// CPU?  final double temperature;
  /// CPUHz?  final int frequency;
  /// 
  final DateTime startTime;
  /// 
  final DateTime timestamp;

  CpuPerformanceData({
    required this.usage,
    required this.coreUsages,
    required this.temperature,
    required this.frequency,
    required this.startTime,
    required this.timestamp,
  });
}

/// 
class MemoryPerformanceData {
  /// ?  final int totalPhysical;
  /// 
  final int usedPhysical;
  /// 
  final int availablePhysical;
  /// ?  final int totalVirtual;
  /// 
  final int usedVirtual;
  /// 
  final int availableVirtual;
  /// 
  final double usage;
  /// 
  final DateTime timestamp;

  MemoryPerformanceData({
    required this.totalPhysical,
    required this.usedPhysical,
    required this.availablePhysical,
    required this.totalVirtual,
    required this.usedVirtual,
    required this.availableVirtual,
    required this.usage,
    required this.timestamp,
  });
}

/// 
class DiskPerformanceData {
  /// 
  final String driveLetter;
  /// ?
  final double readSpeed;
  /// ?
  final double writeSpeed;
  /// IOPS?  final int iops;
  /// 
  final double utilization;
  /// 
  final DateTime timestamp;

  DiskPerformanceData({
    required this.driveLetter,
    required this.readSpeed,
    required this.writeSpeed,
    required this.iops,
    required this.utilization,
    required this.timestamp,
  });
}

/// 
class NetworkPerformanceData {
  /// 
  final String interfaceName;
  /// ?
  final double downloadSpeed;
  /// ?
  final double uploadSpeed;
  /// 
  final double utilization;
  /// 
  final DateTime timestamp;

  NetworkPerformanceData({
    required this.interfaceName,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.utilization,
    required this.timestamp,
  });
}

/// 
class SystemPerformanceOverview {
  /// CPU
  final CpuPerformanceData cpu;
  /// 
  final MemoryPerformanceData memory;
  /// 
  final List<DiskPerformanceData> disks;
  /// 
  final List<NetworkPerformanceData> networks;
  /// 
  final DateTime startTime;
  /// 
  final DateTime timestamp;

  SystemPerformanceOverview({
    required this.cpu,
    required this.memory,
    required this.disks,
    required this.networks,
    required this.startTime,
    required this.timestamp,
  });
}

/// 
class PerformanceHistoryData {
  /// 
  final PerformanceDataType type;
  /// ?  final List<PerformanceDataPoint> dataPoints;
  /// 
  final int interval;
  /// 
  final Duration timeRange;

  PerformanceHistoryData({
    required this.type,
    required this.dataPoints,
    required this.interval,
    required this.timeRange,
  });
}

/// 
enum PerformanceDataType {
  cpu,
  memory,
  diskRead,
  diskWrite,
  networkDownload,
  networkUpload,
}

/// ?class PerformanceDataPoint {
  /// ?  final double value;
  /// ?  final DateTime timestamp;

  PerformanceDataPoint({
    required this.value,
    required this.timestamp,
  });
}

/// 
class SystemLoad {
  /// 1?  final double load1m;
  /// 5?  final double load5m;
  /// 15?  final double load15m;
  /// 
  final DateTime timestamp;

  SystemLoad({
    required this.load1m,
    required this.load5m,
    required this.load15m,
    required this.timestamp,
  });
}

