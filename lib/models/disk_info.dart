/// 文件名: disk_info.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-04

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

///

class DiskInfo {

  ///

  final String driveLetter;

  ///

  final String name;

  ///

  final String fileSystem;

  /// ()

  final int totalSize;

  /// ()

  final int usedSize;

  /// ()

  final int freeSize;

  ///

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

///

enum DiskType {

  hdd, //

  ssd, //

  hybrid, //

  usb, // USB

  network, //

  virtual, //

  unknown, //

}

///

enum DiskStatus {

  healthy, //

  warning, //

  error, //

  unknown, //

}

///

class DiskPerformanceInfo {

  ///

  final String driveLetter;

  /// (/)

  final double readSpeed;

  /// (/)

  final double writeSpeed;

  /// IOPS()

  final int iops;

  ///

  final double utilization;

  /// ()

  final double avgReadLatency;

  /// ()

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

///

class DiskPartition {

  ///

  final String driveLetter;

  ///

  final String volumeName;

  ///

  final String fileSystem;

  /// ()

  final int totalSize;

  /// ()

  final int usedSize;

  /// ()

  final int freeSize;

  ///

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

///

enum PartitionType {

  primary, //

  extended, //

  logical, //

  recovery, //

  system, //

  unknown, //

}

///

class LargeFile {

  ///

  final String path;

  ///

  final String name;

  /// ()

  final int size;

  ///

  final DateTime modifiedTime;

  LargeFile({

    required this.path,

    required this.name,

    required this.size,

    required this.modifiedTime,

  });

}

///

class DirectorySizeInfo {

  ///

  final String path;

  ///

  final String name;

  /// ()

  final int size;

  ///

  final int subdirectoryCount;

  ///

  final int fileCount;

  ///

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

///

class DuplicateFileGroup {

  /// ()

  final int size;

  ///

  final String hash;

  ///

  final List<LargeFile> files;

  DuplicateFileGroup({

    required this.size,

    required this.hash,

    required this.files,

  });

}

///

class FileTypeDistribution {

  ///

  final String extension;

  ///

  final String description;

  /// ()

  final int totalSize;

  ///

  final int count;

  ///

  final FileTypeCategory category;

  FileTypeDistribution({

    required this.extension,

    required this.description,

    required this.totalSize,

    required this.count,

    required this.category,

  });

}

///

enum FileTypeCategory {

  document, //

  image, //

  video, //

  audio, //

  archive, //

  executable, //

  system, //

  other, //

}
