// 磁盘分析与趋势数据模型（从 system_cleanup.dart 抽离）。

import 'package:sysmaster_pro/utils/value_equality.dart';

// 磁盘分析结果类
class DiskAnalysisResult with ValueEquality {
  final String driveLetter;
  final int totalSize;
  final int usedSize;
  final int freeSize;
  final List<FileTypeDistribution> fileTypeDistribution;
  final List<LargeFile> largeFiles;
  final List<DuplicateFileGroup> duplicateFiles;
  final DirectorySizeInfo directoryInfo;

  DiskAnalysisResult({
    required this.driveLetter,
    required this.totalSize,
    required this.usedSize,
    required this.freeSize,
    required this.fileTypeDistribution,
    required this.largeFiles,
    required this.duplicateFiles,
    required this.directoryInfo,
  });

  @override
  List<Object?> get props => [
    driveLetter,
    totalSize,
    usedSize,
    freeSize,
    fileTypeDistribution,
    largeFiles,
    duplicateFiles,
    directoryInfo,
  ];

  @override
  String toString() =>
      'DiskAnalysisResult{driveLetter: $driveLetter, totalSize: $totalSize, usedSize: $usedSize}';
}

// 文件类型分布类
class FileTypeDistribution with ValueEquality {
  final String extension;
  final String description;
  final int totalSize;
  final int count;
  final FileTypeCategory category;

  FileTypeDistribution({
    required this.extension,
    required this.description,
    required this.totalSize,
    required this.count,
    required this.category,
  });

  @override
  List<Object?> get props => [
    extension,
    description,
    totalSize,
    count,
    category,
  ];

  @override
  String toString() =>
      'FileTypeDistribution{extension: $extension, totalSize: $totalSize, count: $count}';
}

// 文件类型分类枚举
enum FileTypeCategory {
  document,
  image,
  video,
  audio,
  archive,
  executable,
  system,
  other,
}

// 大文件类
class LargeFile {
  final String path;
  final String name;
  final int size;
  final DateTime modifiedTime;
  final String fileType;

  LargeFile({
    required this.path,
    required this.name,
    required this.size,
    required this.modifiedTime,
    required this.fileType,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LargeFile &&
          other.path == path &&
          other.name == name &&
          other.size == size &&
          other.modifiedTime == modifiedTime &&
          other.fileType == fileType;

  @override
  int get hashCode => Object.hash(path, name, size, modifiedTime, fileType);

  @override
  String toString() => 'LargeFile{name: $name, path: $path, size: $size}';
}

// 重复文件组类
class DuplicateFileGroup {
  final String hash;
  final int size;
  final List<LargeFile> files;

  DuplicateFileGroup({
    required this.hash,
    required this.size,
    required this.files,
  });

  // 值相等以「内容哈希 + 文件大小」为业务键：同一 hash 的两组在语义上即同一组
  // 重复文件。刻意不对 files 做深比较——该列表由扫描生成，顺序可能变化，
  // 深比较会使同一组被判为不等，反而破坏 selectedDuplicateFiles 的
  // contains/remove 成员判定。
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DuplicateFileGroup && other.hash == hash && other.size == size;

  @override
  int get hashCode => Object.hash(hash, size);

  @override
  String toString() =>
      'DuplicateFileGroup{hash: $hash, size: $size, fileCount: ${files.length}}';
}

// 目录大小信息类
class DirectorySizeInfo with ValueEquality {
  final String path;
  final String name;
  final int size;
  final int fileCount;
  final int subdirectoryCount;
  final List<DirectorySizeInfo> children;

  DirectorySizeInfo({
    required this.path,
    required this.name,
    required this.size,
    required this.fileCount,
    required this.subdirectoryCount,
    this.children = const [],
  });

  @override
  List<Object?> get props => [
    path,
    name,
    size,
    fileCount,
    subdirectoryCount,
    children,
  ];

  @override
  String toString() =>
      'DirectorySizeInfo{name: $name, path: $path, size: $size}';
}

// 磁盘使用情况类
class DiskUsage with ValueEquality {
  final String driveLetter;
  final int totalSize;
  final int usedSize;
  final int freeSize;
  final double usagePercentage;

  DiskUsage({
    required this.driveLetter,
    required this.totalSize,
    required this.usedSize,
    required this.freeSize,
  }) : usagePercentage = totalSize > 0 ? (usedSize / totalSize) * 100 : 0.0;

  // usagePercentage 由其余字段计算得出，不参与相等性判断
  @override
  List<Object?> get props => [driveLetter, totalSize, usedSize, freeSize];

  @override
  String toString() =>
      'DiskUsage{driveLetter: $driveLetter, usagePercentage: $usagePercentage}';
}

// 磁盘分析报告类
class DiskAnalysisReport with ValueEquality {
  final DateTime generatedAt;
  final DiskAnalysisResult result;
  final String reportId;
  final ReportFormat format;

  DiskAnalysisReport({
    required this.generatedAt,
    required this.result,
    required this.reportId,
    required this.format,
  });

  @override
  List<Object?> get props => [generatedAt, result, reportId, format];

  @override
  String toString() =>
      'DiskAnalysisReport{reportId: $reportId, generatedAt: $generatedAt}';
}

// 报告格式枚举
enum ReportFormat { html, pdf, json, txt }

// 磁盘使用趋势类
class DiskUsageTrend with ValueEquality {
  final String driveLetter;
  final List<DiskUsageTrendPoint> points;
  final TrendPeriod period;

  DiskUsageTrend({
    required this.driveLetter,
    required this.points,
    required this.period,
  });

  @override
  List<Object?> get props => [driveLetter, points, period];

  @override
  String toString() =>
      'DiskUsageTrend{driveLetter: $driveLetter, period: $period, pointCount: ${points.length}}';
}

// 磁盘使用趋势数据点类
class DiskUsageTrendPoint with ValueEquality {
  final DateTime timestamp;
  final int usedSpace;
  final int freeSpace;
  final double usagePercentage;

  DiskUsageTrendPoint({
    required this.timestamp,
    required this.usedSpace,
    required this.freeSpace,
  }) : usagePercentage = (usedSpace + freeSpace) > 0
           ? (usedSpace / (usedSpace + freeSpace)) * 100
           : 0.0;

  // usagePercentage 由其余字段计算得出，不参与相等性判断
  @override
  List<Object?> get props => [timestamp, usedSpace, freeSpace];

  @override
  String toString() =>
      'DiskUsageTrendPoint{timestamp: $timestamp, usagePercentage: $usagePercentage}';
}

// 趋势周期枚举
enum TrendPeriod { last24Hours, last7Days, last30Days, last90Days, lastYear }
