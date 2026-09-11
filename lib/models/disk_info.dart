// 磁盘信息数据模型。
// 与磁盘分析域共用的类型（LargeFile / DirectorySizeInfo / DuplicateFileGroup /
// FileTypeDistribution / FileTypeCategory）统一由 disk_analysis.dart 定义，
// 本文件仅做转发导出，避免同名类型在两个文件中重复定义。
import 'package:sysmaster_pro/utils/value_equality.dart';

export 'package:sysmaster_pro/models/disk_analysis.dart'
    show
        LargeFile,
        DirectorySizeInfo,
        DuplicateFileGroup,
        FileTypeDistribution,
        FileTypeCategory;

// 磁盘基本信息类
class DiskInfo with ValueEquality {
  // 驱动器盘符
  final String driveLetter;
  // 磁盘名称
  final String name;
  // 文件系统类型
  final String fileSystem;
  // 总容量(字节)
  final int totalSize;
  // 已使用容量(字节)
  final int usedSize;
  // 可用空间(字节)
  final int freeSize;
  // 使用率百分比
  final double usagePercent;

  DiskInfo({
    required this.driveLetter,
    required this.name,
    required this.fileSystem,
    required this.totalSize,
    required this.usedSize,
    required this.freeSize,
  }) : usagePercent = totalSize > 0 ? (usedSize / totalSize) * 100 : 0;

  // usagePercent 由其余字段计算得出，不参与相等性判断
  @override
  List<Object?> get props => [
    driveLetter,
    name,
    fileSystem,
    totalSize,
    usedSize,
    freeSize,
  ];
}

// 磁盘类型枚举
enum DiskType {
  hdd, // 机械硬盘
  ssd, // 固态硬盘
  hybrid, // 混合硬盘
  usb, // USB存储设备
  network, // 网络驱动器
  virtual, // 虚拟磁盘
  unknown, // 未知类型
}

// 磁盘状态枚举
enum DiskStatus {
  healthy, // 健康
  warning, // 警告
  error, // 错误
  unknown, // 未知状态
}

// 磁盘性能信息类
class DiskPerformanceInfo with ValueEquality {
  // 驱动器盘符
  final String driveLetter;
  // 读取速度(MB/s)
  final double readSpeed;
  // 写入速度(MB/s)
  final double writeSpeed;
  // IOPS(每秒读写次数)
  final int iops;
  // 使用率百分比
  final double utilization;
  // 平均读取延迟(毫秒)
  final double avgReadLatency;
  // 平均写入延迟(毫秒)
  final double avgWriteLatency;

  DiskPerformanceInfo({
    required this.driveLetter,
    required this.readSpeed,
    required this.writeSpeed,
    required this.iops,
    required this.utilization,
    required this.avgReadLatency,
    required this.avgWriteLatency,
  });

  @override
  List<Object?> get props => [
    driveLetter,
    readSpeed,
    writeSpeed,
    iops,
    utilization,
    avgReadLatency,
    avgWriteLatency,
  ];
}

// 单个文件类型统计信息
// 注意：fileCount/totalSize 当前为可变累加字段，实例不应放入 Set/Map 键。
class FileTypeInfo with ValueEquality {
  // 文件扩展名
  final String extension;
  // 文件数量
  int fileCount;
  // 总大小(字节)
  int totalSize;

  FileTypeInfo({
    required this.extension,
    required this.fileCount,
    required this.totalSize,
  });

  @override
  List<Object?> get props => [extension, fileCount, totalSize];
}

// 回收站信息
class RecycleBinInfo with ValueEquality {
  // 回收站占用大小(字节)
  final int size;

  const RecycleBinInfo({required this.size});

  @override
  List<Object?> get props => [size];
}
