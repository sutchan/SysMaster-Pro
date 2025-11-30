// 文件名: performance_data.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 性能数据相关模型定义

/// CPU性能数据模型
class CpuPerformanceData {
  /// CPU使用率百分比
  final double usage;
  /// 每个CPU核心的使用率
  final List<double> coreUsages;
  /// CPU温度（摄氏度）
  final double temperature;
  /// CPU频率（MHz）
  final int frequency;
  /// 系统启动时间
  final DateTime startTime;
  /// 采样时间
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

/// 内存性能数据模型
class MemoryPerformanceData {
  /// 总物理内存（字节）
  final int totalPhysical;
  /// 已用物理内存（字节）
  final int usedPhysical;
  /// 可用物理内存（字节）
  final int availablePhysical;
  /// 总虚拟内存（字节）
  final int totalVirtual;
  /// 已用虚拟内存（字节）
  final int usedVirtual;
  /// 可用虚拟内存（字节）
  final int availableVirtual;
  /// 内存使用率百分比
  final double usage;
  /// 采样时间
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

/// 磁盘性能数据模型
class DiskPerformanceData {
  /// 磁盘盘符
  final String driveLetter;
  /// 读取速度（字节/秒）
  final double readSpeed;
  /// 写入速度（字节/秒）
  final double writeSpeed;
  /// IOPS（每秒输入输出操作数）
  final int iops;
  /// 磁盘使用率百分比
  final double utilization;
  /// 采样时间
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

/// 网络性能数据模型
class NetworkPerformanceData {
  /// 网络接口名称
  final String interfaceName;
  /// 下载速度（字节/秒）
  final double downloadSpeed;
  /// 上传速度（字节/秒）
  final double uploadSpeed;
  /// 网络使用率百分比
  final double utilization;
  /// 采样时间
  final DateTime timestamp;

  NetworkPerformanceData({
    required this.interfaceName,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.utilization,
    required this.timestamp,
  });
}

/// 系统性能概览模型
class SystemPerformanceOverview {
  /// CPU性能数据
  final CpuPerformanceData cpu;
  /// 内存性能数据
  final MemoryPerformanceData memory;
  /// 磁盘性能数据列表
  final List<DiskPerformanceData> disks;
  /// 网络性能数据列表
  final List<NetworkPerformanceData> networks;
  /// 系统启动时间
  final DateTime startTime;
  /// 采样时间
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

/// 性能历史数据模型
class PerformanceHistoryData {
  /// 历史数据类型
  final PerformanceDataType type;
  /// 历史数据点列表
  final List<PerformanceDataPoint> dataPoints;
  /// 数据采样间隔（毫秒）
  final int interval;
  /// 数据时间范围
  final Duration timeRange;

  PerformanceHistoryData({
    required this.type,
    required this.dataPoints,
    required this.interval,
    required this.timeRange,
  });
}

/// 性能数据类型枚举
enum PerformanceDataType {
  cpu,
  memory,
  diskRead,
  diskWrite,
  networkDownload,
  networkUpload,
}

/// 性能数据点模型
class PerformanceDataPoint {
  /// 数据值
  final double value;
  /// 数据时间戳
  final DateTime timestamp;

  PerformanceDataPoint({
    required this.value,
    required this.timestamp,
  });
}

/// 系统负载模型
class SystemLoad {
  /// 1分钟负载平均值
  final double load1m;
  /// 5分钟负载平均值
  final double load5m;
  /// 15分钟负载平均值
  final double load15m;
  /// 采样时间
  final DateTime timestamp;

  SystemLoad({
    required this.load1m,
    required this.load5m,
    required this.load15m,
    required this.timestamp,
  });
}
