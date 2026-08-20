// lib/models/disk_info.dart v1.8.4

// 磁盘基本信息类
class DiskInfo {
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
class DiskPerformanceInfo {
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
}

// 磁盘分区信息类
class DiskPartition {
  // 驱动器盘符
  final String driveLetter;
  // 分区名称
  final String volumeName;
  // 文件系统类型
  final String fileSystem;
  // 总容量(字节)
  final int totalSize;
  // 已使用容量(字节)
  final int usedSize;
  // 可用空间(字节)
  final int freeSize;
  // 分区类型
  final PartitionType type;

  DiskPartition({
    required this.driveLetter,
    required this.volumeName,
    required this.fileSystem,
    required this.totalSize,
    required this.usedSize,
    required this.freeSize,
    required this.type,
  });
}

// 分区类型枚举
enum PartitionType {
  primary, // 主分区
  extended, // 扩展分区
  logical, // 逻辑分区
  recovery, // 恢复分区
  system, // 系统分区
  unknown, // 未知类型
}

// 大文件信息类
class LargeFile {
  // 文件路径
  final String path;
  // 文件名
  final String name;
  // 文件大小(字节)
  final int size;
  // 修改时间
  final DateTime modifiedTime;

  LargeFile({
    required this.path,
    required this.name,
    required this.size,
    required this.modifiedTime,
  });
}

// 目录大小信息类
class DirectorySizeInfo {
  // 目录路径
  final String path;
  // 目录名称
  final String name;
  // 目录大小(字节)
  final int size;
  // 子目录数量
  final int subdirectoryCount;
  // 文件数量
  final int fileCount;
  // 子目录列表
  final List<DirectorySizeInfo> children;

  DirectorySizeInfo({
    required this.path,
    required this.name,
    required this.size,
    required this.subdirectoryCount,
    required this.fileCount,
    this.children = const [],
  });
}

// 重复文件组类
class DuplicateFileGroup {
  // 文件大小(字节)
  final int size;
  // 文件哈希值
  final String hash;
  // 重复文件列表
  final List<LargeFile> files;

  DuplicateFileGroup({
    required this.size,
    required this.hash,
    required this.files,
  });
}

// 文件类型分布类
class FileTypeDistribution {
  // 文件扩展名
  final String extension;
  // 文件类型描述
  final String description;
  // 总大小(字节)
  final int totalSize;
  // 文件数量
  final int count;
  // 文件类型分类
  final FileTypeCategory category;

  FileTypeDistribution({
    required this.extension,
    required this.description,
    required this.totalSize,
    required this.count,
    required this.category,
  });
}

// 文件类型分类枚举
enum FileTypeCategory {
  document, // 文档
  image, // 图片
  video, // 视频
  audio, // 音频
  archive, // 压缩文件
  executable, // 可执行文件
  system, // 系统文件
  other, // 其他文件
}

// 单个文件类型统计信息
class FileTypeInfo {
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
}

// 文件类型分布统计
class FileCategoryStats {
  // 文件总数
  final int totalFiles;
  // 文件总大小(字节)
  final int totalSize;
  // 各文件类型统计
  final List<FileTypeInfo> fileTypes;

  FileCategoryStats({
    required this.totalFiles,
    required this.totalSize,
    required this.fileTypes,
  });
}

// 回收站信息
class RecycleBinInfo {
  // 回收站占用大小(字节)
  final int size;

  const RecycleBinInfo({required this.size});
}
