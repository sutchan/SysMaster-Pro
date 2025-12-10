/// 文件名: performance_data.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-01

/// 作者: Sut

/// 描述: Performance data models

/// CPU performance data model

class CpuPerformanceData {

  /// CPU usage percentage

  final double usage;

  /// Individual core usages

  final List<double> coreUsages;

  /// CPU temperature in Celsius

  final double temperature;

  /// CPU frequency in Hz

  final int frequency;

  /// Data collection start time

  final DateTime startTime;

  /// Data collection timestamp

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

/// Memory performance data model

class MemoryPerformanceData {

  /// Total physical memory in bytes

  final int totalPhysical;

  /// Used physical memory in bytes

  final int usedPhysical;

  /// Available physical memory in bytes

  final int availablePhysical;

  /// Total virtual memory in bytes

  final int totalVirtual;

  /// Used virtual memory in bytes

  final int usedVirtual;

  /// Available virtual memory in bytes

  final int availableVirtual;

  /// Memory usage percentage

  final double usage;

  /// Data collection timestamp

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

/// Disk performance data model

class DiskPerformanceData {

  /// Drive letter (e.g., C:)

  final String driveLetter;

  /// Disk read speed in MB/s

  final double readSpeed;

  /// Disk write speed in MB/s

  final double writeSpeed;

  /// Input/Output Operations Per Second

  final int iops;

  /// Disk utilization percentage

  final double utilization;

  /// Data collection timestamp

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

/// Network performance data model

class NetworkPerformanceData {

  /// Network interface name

  final String interfaceName;

  /// Network download speed in MB/s

  final double downloadSpeed;

  /// Network upload speed in MB/s

  final double uploadSpeed;

  /// Network utilization percentage

  final double utilization;

  /// Data collection timestamp

  final DateTime timestamp;

  NetworkPerformanceData({

    required this.interfaceName,

    required this.downloadSpeed,

    required this.uploadSpeed,

    required this.utilization,

    required this.timestamp,

  });

}

/// System performance overview model

class SystemPerformanceOverview {

  /// CPU performance data

  final CpuPerformanceData cpu;

  /// Memory performance data

  final MemoryPerformanceData memory;

  /// List of disk performance data

  final List<DiskPerformanceData> disks;

  /// List of network performance data

  final List<NetworkPerformanceData> networks;

  /// Data collection start time

  final DateTime startTime;

  /// Data collection timestamp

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

/// Performance history data model

class PerformanceHistoryData {

  /// Type of performance data

  final PerformanceDataType type;

  /// List of performance data points

  final List<PerformanceDataPoint> dataPoints;

  /// Data collection interval in seconds

  final int interval;

  /// Time range for the history data

  final Duration timeRange;

  PerformanceHistoryData({

    required this.type,

    required this.dataPoints,

    required this.interval,

    required this.timeRange,

  });

}

/// Performance data type enumeration

enum PerformanceDataType {

  cpu,

  memory,

  diskRead,

  diskWrite,

  networkDownload,

  networkUpload,

}

/// Performance data point model

class PerformanceDataPoint {

  /// Data value

  final double value;

  /// Data timestamp

  final DateTime timestamp;

  PerformanceDataPoint({

    required this.value,

    required this.timestamp,

  });

}

/// System load data model

class SystemLoad {

  /// System load average over 1 minute

  final double load1m;

  /// System load average over 5 minutes

  final double load5m;

  /// System load average over 15 minutes

  final double load15m;

  /// Data collection timestamp

  final DateTime timestamp;

  SystemLoad({

    required this.load1m,

    required this.load5m,

    required this.load15m,

    required this.timestamp,

  });

}
