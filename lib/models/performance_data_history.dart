// 性能数据·历史与扩展组：历史数据/GPU/数据点/系统负载。
part of 'performance_data.dart';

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
