// CPU性能数据类型
import 'package:sysmaster_pro/utils/value_equality.dart';

class CpuPerformanceData with ValueEquality {
  // CPU使用率百分比
  final double usage;
  // 各个核心的使用率
  final List<double> coreUsages;
  // CPU温度（摄氏度）
  final double temperature;
  // CPU频率（Hz）
  final int frequency;
  // 数据收集开始时间
  final DateTime startTime;
  // 数据收集时间戳
  final DateTime timestamp;

  CpuPerformanceData({
    required this.usage,
    required this.coreUsages,
    required this.temperature,
    required this.frequency,
    required this.startTime,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    usage,
    coreUsages,
    temperature,
    frequency,
    startTime,
    timestamp,
  ];
}

// 内存性能数据类型
class MemoryPerformanceData with ValueEquality {
  // 总物理内存（字节）
  final int totalPhysical;
  // 已使用物理内存（字节）
  final int usedPhysical;
  // 可用物理内存（字节）
  final int availablePhysical;
  // 总虚拟内存（字节）
  final int totalVirtual;
  // 已使用虚拟内存（字节）
  final int usedVirtual;
  // 可用虚拟内存（字节）
  final int availableVirtual;
  // 内存使用率百分比
  final double usage;
  // 数据收集时间戳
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

  @override
  List<Object?> get props => [
    totalPhysical,
    usedPhysical,
    availablePhysical,
    totalVirtual,
    usedVirtual,
    availableVirtual,
    usage,
    timestamp,
  ];
}

// 磁盘性能数据类型
class DiskPerformanceData with ValueEquality {
  // 驱动器盘符（例如：C:）
  final String driveLetter;
  // 磁盘读取速度（MB/秒）
  final double readSpeed;
  // 磁盘写入速度（MB/秒）
  final double writeSpeed;
  // 每秒输入输出操作数
  final int iops;
  // 磁盘使用率百分比
  final double utilization;
  // 数据收集时间戳
  final DateTime timestamp;

  DiskPerformanceData({
    required this.driveLetter,
    required this.readSpeed,
    required this.writeSpeed,
    required this.iops,
    required this.utilization,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    driveLetter,
    readSpeed,
    writeSpeed,
    iops,
    utilization,
    timestamp,
  ];
}

// 网络性能数据类型
class NetworkPerformanceData with ValueEquality {
  // 网络接口名称
  final String interfaceName;
  // 网络下载速度（MB/秒）
  final double downloadSpeed;
  // 网络上传速度（MB/秒）
  final double uploadSpeed;
  // 网络使用率百分比
  final double utilization;
  // 数据收集时间戳
  final DateTime timestamp;

  NetworkPerformanceData({
    required this.interfaceName,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.utilization,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    interfaceName,
    downloadSpeed,
    uploadSpeed,
    utilization,
    timestamp,
  ];
}

// 系统性能概览类型
class SystemPerformanceOverview with ValueEquality {
  // CPU性能数据
  final CpuPerformanceData cpu;
  // 内存性能数据
  final MemoryPerformanceData memory;
  // 磁盘性能数据列表
  final List<DiskPerformanceData> disks;
  // 网络性能数据列表
  final List<NetworkPerformanceData> networks;
  // 数据收集开始时间
  final DateTime startTime;
  // 数据收集时间戳
  final DateTime timestamp;

  SystemPerformanceOverview({
    required this.cpu,
    required this.memory,
    required this.disks,
    required this.networks,
    required this.startTime,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    cpu,
    memory,
    disks,
    networks,
    startTime,
    timestamp,
  ];
}

// 性能历史数据类型
class PerformanceHistoryData with ValueEquality {
  // 性能数据类型
  final PerformanceDataType type;
  // 性能数据点列表
  final List<PerformanceDataPoint> dataPoints;
  // 数据收集间隔（秒）
  final int interval;
  // 历史数据的时间范围
  final Duration timeRange;

  PerformanceHistoryData({
    required this.type,
    required this.dataPoints,
    required this.interval,
    required this.timeRange,
  });

  @override
  List<Object?> get props => [type, dataPoints, interval, timeRange];
}

// 性能数据类型枚举
enum PerformanceDataType {
  cpu, // CPU性能
  memory, // 内存性能
  diskRead, // 磁盘读取
  diskWrite, // 磁盘写入
  networkDownload, // 网络下载
  networkUpload, // 网络上传
  gpu, // GPU性能
}

// GPU性能数据类型
class GpuPerformanceData with ValueEquality {
  // GPU使用率百分比
  final double usage;
  // GPU温度（摄氏度）
  final double temperature;
  // GPU频率（Hz）
  final int frequency;
  // 显存总容量（字节）
  final int totalMemory;
  // 已使用显存（字节）
  final int usedMemory;
  // 可用显存（字节）
  final int availableMemory;
  // 数据收集时间戳
  final DateTime timestamp;

  GpuPerformanceData({
    required this.usage,
    required this.temperature,
    required this.frequency,
    required this.totalMemory,
    required this.usedMemory,
    required this.availableMemory,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    usage,
    temperature,
    frequency,
    totalMemory,
    usedMemory,
    availableMemory,
    timestamp,
  ];
}

// 性能数据点类型
class PerformanceDataPoint with ValueEquality {
  // 数据值
  final double value;
  // 数据时间戳
  final DateTime timestamp;

  PerformanceDataPoint({required this.value, required this.timestamp});

  @override
  List<Object?> get props => [value, timestamp];
}

// 系统负载数据类型
class SystemLoad with ValueEquality {
  // 1分钟系统平均负载
  final double load1m;
  // 5分钟系统平均负载
  final double load5m;
  // 15分钟系统平均负载
  final double load15m;
  // 数据收集时间戳
  final DateTime timestamp;

  SystemLoad({
    required this.load1m,
    required this.load5m,
    required this.load15m,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [load1m, load5m, load15m, timestamp];
}
