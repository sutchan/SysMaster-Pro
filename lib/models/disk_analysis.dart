// lib/models/disk_analysis.dart v1.6.3
// 磁盘分析与趋势数据模型（从 system_cleanup.dart 抽离）。

// 磁盘分析结果类
class DiskAnalysisResult {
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
  String toString() =>
      'DiskAnalysisResult{driveLetter: $driveLetter, totalSize: $totalSize, usedSize: $usedSize}';
}

// 文件类型分布类
class FileTypeDistribution {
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

  @override
  String toString() =>
      'DuplicateFileGroup{hash: $hash, size: $size, fileCount: ${files.length}}';
}

// 目录大小信息类
class DirectorySizeInfo {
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
  String toString() =>
      'DirectorySizeInfo{name: $name, path: $path, size: $size}';
}

// 磁盘使用情况类
class DiskUsage {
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

  @override
  String toString() =>
      'DiskUsage{driveLetter: $driveLetter, usagePercentage: $usagePercentage}';
}

// 磁盘分析报告类
class DiskAnalysisReport {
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
  String toString() =>
      'DiskAnalysisReport{reportId: $reportId, generatedAt: $generatedAt}';
}

// 报告格式枚举
enum ReportFormat {
  html,
  pdf,
  json,
  txt,
}

// 磁盘使用趋势类
class DiskUsageTrend {
  final String driveLetter;
  final List<DiskUsageTrendPoint> points;
  final TrendPeriod period;

  DiskUsageTrend({
    required this.driveLetter,
    required this.points,
    required this.period,
  });

  @override
  String toString() =>
      'DiskUsageTrend{driveLetter: $driveLetter, period: $period, pointCount: ${points.length}}';
}

// 磁盘使用趋势数据点类
class DiskUsageTrendPoint {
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

  @override
  String toString() =>
      'DiskUsageTrendPoint{timestamp: $timestamp, usagePercentage: $usagePercentage}';
}

// 趋势周期枚举
enum TrendPeriod {
  last24Hours,
  last7Days,
  last30Days,
  last90Days,
  lastYear,
}
