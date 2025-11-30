/// 文件名: performance_data.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 性能监控数据模型，包含CPU、内存、磁盘和网络性能数据
/// 作者: Sut

/// CPU性能数据模型
class CpuPerformance {
  /// CPU使用率（百分比）
  final double usage;
  
  /// CPU温度（摄氏度）
  final double temperature;
  
  /// 每个核心的使用率
  final List<double> coreUsages;
  
  /// 采集时间
  final DateTime timestamp;

  CpuPerformance({
    required this.usage,
    required this.temperature,
    required this.coreUsages,
    required this.timestamp,
  });
}

/// 内存使用数据模型
class MemoryUsage {
  /// 总内存（字节）
  final int total;
  
  /// 已使用内存（字节）
  final int used;
  
  /// 可用内存（字节）
  final int available;
  
  /// 使用率（百分比）
  final double usagePercentage;
  
  /// 虚拟内存总大小（字节）
  final int virtualTotal;
  
  /// 已使用虚拟内存（字节）
  final int virtualUsed;
  
  /// 采集时间
  final DateTime timestamp;

  MemoryUsage({
    required this.total,
    required this.used,
    required this.available,
    required this.usagePercentage,
    required this.virtualTotal,
    required this.virtualUsed,
    required this.timestamp,
  });
}

/// 磁盘使用数据模型
class DiskUsage {
  /// 磁盘名称
  final String name;
  
  /// 磁盘路径
  final String path;
  
  /// 总容量（字节）
  final int total;
  
  /// 已使用容量（字节）
  final int used;
  
  /// 可用容量（字节）
  final int available;
  
  /// 使用率（百分比）
  final double usagePercentage;
  
  /// 读取速度（字节/秒）
  final double readSpeed;
  
  /// 写入速度（字节/秒）
  final double writeSpeed;
  
  /// 采集时间
  final DateTime timestamp;

  DiskUsage({
    required this.name,
    required this.path,
    required this.total,
    required this.used,
    required this.available,
    required this.usagePercentage,
    required this.readSpeed,
    required this.writeSpeed,
    required this.timestamp,
  });
}

/// 网络速度数据模型
class NetworkSpeed {
  /// 网络接口名称
  final String interfaceName;
  
  /// 上传速度（字节/秒）
  final double uploadSpeed;
  
  /// 下载速度（字节/秒）
  final double downloadSpeed;
  
  /// 总上传流量（字节）
  final int totalUpload;
  
  /// 总下载流量（字节）
  final int totalDownload;
  
  /// 连接状态
  final bool isConnected;
  
  /// 采集时间
  final DateTime timestamp;

  NetworkSpeed({
    required this.interfaceName,
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.totalUpload,
    required this.totalDownload,
    required this.isConnected,
    required this.timestamp,
  });
}

/// 性能数据汇总模型
class PerformanceData {
  /// CPU性能数据
  final CpuPerformance cpu;
  
  /// 内存使用数据
  final MemoryUsage memory;
  
  /// 磁盘使用数据列表
  final List<DiskUsage> disks;
  
  /// 网络速度数据列表
  final List<NetworkSpeed> networks;
  
  /// 采集时间
  final DateTime timestamp;

  PerformanceData({
    required this.cpu,
    required this.memory,
    required this.disks,
    required this.networks,
    required this.timestamp,
  });
}