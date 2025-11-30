/// 文件名: performance_data.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 性能数据模型
/// 作者: Sut

import 'dart:core';

/// CPU性能数据类
class CpuPerformance {
  final double usage; // CPU使用率百分比
  final double temperature; // CPU温度
  final List<double> coreUsages; // 各核心使用率
  final DateTime timestamp; // 数据采集时间

  CpuPerformance({
    required this.usage,
    required this.temperature,
    required this.coreUsages,
    required this.timestamp,
  });
}

/// 内存使用数据类
class MemoryUsage {
  final int total; // 总内存(字节)
  final int used; // 已使用内存(字节)
  final int available; // 可用内存(字节)
  final double usagePercentage; // 内存使用率百分比
  final int virtualTotal; // 虚拟内存总量(字节)
  final int virtualUsed; // 已使用虚拟内存(字节)
  final DateTime timestamp; // 数据采集时间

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

/// 磁盘使用数据类
class DiskUsage {
  final String name; // 磁盘名称
  final String path; // 磁盘路径
  final int total; // 总容量(字节)
  final int used; // 已使用容量(字节)
  final int available; // 可用容量(字节)
  final double usagePercentage; // 使用率百分比
  final int readSpeed; // 读取速度(字节/秒)
  final int writeSpeed; // 写入速度(字节/秒)
  final DateTime timestamp; // 数据采集时间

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

/// 网络速度数据类
class NetworkSpeed {
  final String interfaceName; // 网络接口名称
  final int uploadSpeed; // 上传速度(字节/秒)
  final int downloadSpeed; // 下载速度(字节/秒)
  final int totalUpload; // 总上传量(字节)
  final int totalDownload; // 总下载量(字节)
  final bool isConnected; // 是否连接
  final DateTime timestamp; // 数据采集时间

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

/// 性能数据主类
class PerformanceData {
  final CpuPerformance cpu; // CPU性能数据
  final MemoryUsage memory; // 内存使用数据
  final List<DiskUsage> disks; // 磁盘使用数据列表
  final List<NetworkSpeed> networks; // 网络速度数据列表
  final DateTime timestamp; // 数据采集时间

  PerformanceData({
    required this.cpu,
    required this.memory,
    required this.disks,
    required this.networks,
    required this.timestamp,
  });
}