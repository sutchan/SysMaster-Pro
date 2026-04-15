// 文件名: system_cleanup.dart
// 版本: 1.0.8
// 更新日期: 2026-01-10 10:50
// 作者: Sut
// 描述: 系统清理模块相关数据类型，定义垃圾文件、清理结果等数据结构

// 垃圾文件类型枚举
enum JunkType {
  // 临时文件
  temporaryFiles,
  // 缓存文件
  cacheFiles,
  // 日志文件
  logFiles,
  // 回收站文件
  recycleBin,
  // 浏览器缓存
  browserCache,
  // 系统更新临时文件
  windowsUpdateTemp,
  // 应用程序临时文件
  appTempFiles,
  // 诊断日志
  diagnosticLogs,
  // 事件日志
  eventLogs,
  // 下载缓存
  downloadCache,
}

// 垃圾文件信息类
class JunkFile {
  // 文件路径
  final String path;
  // 文件名
  final String name;
  // 文件大小
  final int size;
  // 垃圾类型
  final JunkType type;
  // 最后修改时间
  final DateTime lastModified;
  // 是否可删除
  final bool isDeletable;

  JunkFile({
    required this.path,
    required this.name,
    required this.size,
    required this.type,
    required this.lastModified,
    this.isDeletable = true,
  });

  @override
  String toString() {
    return 'JunkFile{name: $name, path: $path, size: $size, type: $type}';
  }
}

// 清理结果类
class CleanupResult {
  // 清理的文件数量
  final int fileCount;
  // 释放的空间(字节)
  final int freedSpace;
  // 成功清理的文件数量
  final int successCount;
  // 错误清理的文件数量
  final int failedCount;
  // 清理的垃圾类型
  final List<JunkType> cleanedTypes;
  // 清理开始时间
  final DateTime startTime;
  // 清理结束时间
  final DateTime endTime;
  // 错误信息
  final List<String> errors;

  CleanupResult({
    required this.fileCount,
    required this.freedSpace,
    required this.successCount,
    required this.failedCount,
    required this.cleanedTypes,
    required this.startTime,
    required this.endTime,
    this.errors = const [],
  });

  // 获取清理耗时
  Duration get duration => endTime.difference(startTime);

  @override
  String toString() {
    return 'CleanupResult{fileCount: $fileCount, freedSpace: $freedSpace, duration: $duration}';
  }
}

// 清理历史记录类
class CleanupHistory {
  // 历史记录ID
  final String id;
  // 清理时间
  final DateTime timestamp;
  // 清理结果
  final CleanupResult result;
  // 清理模式
  final String mode;
  // 是否手动执行
  final bool isManual;

  CleanupHistory({
    required this.id,
    required this.timestamp,
    required this.result,
    required this.mode,
    required this.isManual,
  });

  @override
  String toString() {
    return 'CleanupHistory{id: $id, timestamp: $timestamp, result: $result}';
  }
}

// 磁盘分析结果类
class DiskAnalysisResult {
  // 驱动器盘符
  final String driveLetter;
  // 总大小(字节)
  final int totalSize;
  // 已使用空间(字节)
  final int usedSize;
  // 可用空间(字节)
  final int freeSize;
  // 文件类型分布
  final List<FileTypeDistribution> fileTypeDistribution;
  // 大文件列表
  final List<LargeFile> largeFiles;
  // 重复文件组列表
  final List<DuplicateFileGroup> duplicateFiles;
  // 目录大小信息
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
  String toString() {
    return 'DiskAnalysisResult{driveLetter: $driveLetter, totalSize: $totalSize, usedSize: $usedSize}';
  }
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

  @override
  String toString() {
    return 'FileTypeDistribution{extension: $extension, totalSize: $totalSize, count: $count}';
  }
}

// 文件类型分类枚举
enum FileTypeCategory {
  // 文档文件
  document,
  // 图片文件
  image,
  // 视频文件
  video,
  // 音频文件
  audio,
  // 压缩文件
  archive,
  // 可执行文件
  executable,
  // 系统文件
  system,
  // 其他文件
  other,
}

// 大文件类
class LargeFile {
  // 文件路径
  final String path;
  // 文件名
  final String name;
  // 文件大小
  final int size;
  // 最后修改时间
  final DateTime modifiedTime;
  // 文件类型
  final String fileType;

  LargeFile({
    required this.path,
    required this.name,
    required this.size,
    required this.modifiedTime,
    required this.fileType,
  });

  @override
  String toString() {
    return 'LargeFile{name: $name, path: $path, size: $size}';
  }
}

// 重复文件组类
class DuplicateFileGroup {
  // 文件哈希
  final String hash;
  // 文件大小
  final int size;
  // 重复文件列表
  final List<LargeFile> files;

  DuplicateFileGroup({
    required this.hash,
    required this.size,
    required this.files,
  });

  @override
  String toString() {
    return 'DuplicateFileGroup{hash: $hash, size: $size, fileCount: ${files.length}}';
  }
}

// 目录大小信息类
class DirectorySizeInfo {
  // 目录路径
  final String path;
  // 目录名称
  final String name;
  // 总大小(字节)
  final int size;
  // 文件数量
  final int fileCount;
  // 子目录数量
  final int subdirectoryCount;
  // 子目录信息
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
  String toString() {
    return 'DirectorySizeInfo{name: $name, path: $path, size: $size}';
  }
}

// 注册表清理结果类
class RegistryCleanupResult {
  // 清理的项目数量
  final int itemCount;
  // 成功清理的数量
  final int successCount;
  // 错误清理的数量
  final int failedCount;
  // 清理开始时间
  final DateTime startTime;
  // 清理结束时间
  final DateTime endTime;
  // 错误信息
  final List<String> errors;

  RegistryCleanupResult({
    required this.itemCount,
    required this.successCount,
    required this.failedCount,
    required this.startTime,
    required this.endTime,
    this.errors = const [],
  });

  // 获取清理耗时
  Duration get duration => endTime.difference(startTime);

  @override
  String toString() {
    return 'RegistryCleanupResult{itemCount: $itemCount, successCount: $successCount, failedCount: $failedCount}';
  }
}

// 注册表问题类
class RegistryIssue {
  // 注册表路径
  final String path;
  // 问题类型
  final RegistryIssueType type;
  // 问题描述
  final String description;
  // 是否可修复
  final bool isFixable;
  // 严重程度
  final RegistryIssueSeverity severity;

  RegistryIssue({
    required this.path,
    required this.type,
    required this.description,
    this.isFixable = true,
    required this.severity,
  });

  @override
  String toString() {
    return 'RegistryIssue{path: $path, type: $type, severity: $severity}';
  }
}

// 注册表问题类型枚举
enum RegistryIssueType {
  // 无效的文件关联
  invalidFileAssociation,
  // 无效的应用程序路径
  invalidAppPath,
  // 无效的类注册
  invalidClassRegistration,
  // 无效的卸载信息
  invalidUninstallInfo,
  // 无效的快捷方式
  invalidShortcut,
  // 残留的注册表项
  leftoverRegistryKey,
  // 重复的注册表项
  duplicateRegistryKey,
  // 其他问题
  other,
}

// 注册表问题严重程度枚举
enum RegistryIssueSeverity {
  // 低严重程度
  low,
  // 中等严重程度
  medium,
  // 高严重程度
  high,
}

// 磁盘使用情况类
class DiskUsage {
  // 驱动器盘符
  final String driveLetter;
  // 总大小(字节)
  final int totalSize;
  // 已使用空间(字节)
  final int usedSize;
  // 可用空间(字节)
  final int freeSize;
  // 使用率百分比
  final double usagePercentage;

  DiskUsage({
    required this.driveLetter,
    required this.totalSize,
    required this.usedSize,
    required this.freeSize,
  }) : usagePercentage = totalSize > 0 ? (usedSize / totalSize) * 100 : 0.0;

  @override
  String toString() {
    return 'DiskUsage{driveLetter: $driveLetter, usagePercentage: $usagePercentage}';
  }
}

// 磁盘分析报告类
class DiskAnalysisReport {
  // 报告生成时间
  final DateTime generatedAt;
  // 磁盘分析结果
  final DiskAnalysisResult result;
  // 报告ID
  final String reportId;
  // 报告格式
  final ReportFormat format;

  DiskAnalysisReport({
    required this.generatedAt,
    required this.result,
    required this.reportId,
    required this.format,
  });

  @override
  String toString() {
    return 'DiskAnalysisReport{reportId: $reportId, generatedAt: $generatedAt}';
  }
}

// 报告格式枚举
enum ReportFormat {
  // HTML格式
  html,
  // PDF格式
  pdf,
  // JSON格式
  json,
  // TXT格式
  txt,
}

// 磁盘使用趋势类
class DiskUsageTrend {
  // 驱动器盘符
  final String driveLetter;
  // 趋势数据点
  final List<DiskUsageTrendPoint> points;
  // 趋势周期
  final TrendPeriod period;

  DiskUsageTrend({
    required this.driveLetter,
    required this.points,
    required this.period,
  });

  @override
  String toString() {
    return 'DiskUsageTrend{driveLetter: $driveLetter, period: $period, pointCount: ${points.length}}';
  }
}

// 磁盘使用趋势数据点类
class DiskUsageTrendPoint {
  // 时间戳
  final DateTime timestamp;
  // 已使用空间(字节)
  final int usedSpace;
  // 可用空间(字节)
  final int freeSpace;
  // 使用率百分比
  final double usagePercentage;

  DiskUsageTrendPoint({
    required this.timestamp,
    required this.usedSpace,
    required this.freeSpace,
  }) : usagePercentage = (usedSpace + freeSpace) > 0
            ? (usedSpace / (usedSpace + freeSpace)) * 100
            : 0.0;

  @override
  String toString() {
    return 'DiskUsageTrendPoint{timestamp: $timestamp, usagePercentage: $usagePercentage}';
  }
}

// 趋势周期枚举
enum TrendPeriod {
  // 24小时
  last24Hours,
  // 7天
  last7Days,
  // 30天
  last30Days,
  // 90天
  last90Days,
  // 1年
  lastYear,
}

// C盘扫描结果类
class CDriveScanResult {
  // 临时文件
  final List<JunkFile> tempFiles;
  // 缓存文件
  final List<JunkFile> cacheFiles;
  // 日志文件
  final List<JunkFile> logFiles;
  // 浏览器缓存
  final List<JunkFile> browserCache;
  // 系统更新临时文件
  final List<JunkFile> windowsUpdateTemp;
  // 应用临时文件
  final List<JunkFile> appTempFiles;
  // 大文件
  final List<LargeFile> largeFiles;
  // 重复文件
  final List<DuplicateFileGroup> duplicateFiles;
  // 回收站大小
  final int recycleBinSize;
  // 总垃圾大小
  final int totalJunkSize;
  // 总文件数
  final int totalFiles;
  // 扫描时间
  final Duration scanTime;

  CDriveScanResult({
    required this.tempFiles,
    required this.cacheFiles,
    required this.logFiles,
    required this.browserCache,
    required this.windowsUpdateTemp,
    required this.appTempFiles,
    required this.largeFiles,
    required this.duplicateFiles,
    required this.recycleBinSize,
    required this.totalJunkSize,
    required this.totalFiles,
    required this.scanTime,
  });

  // 计算各类文件大小
  int get tempFilesSize => tempFiles.fold(0, (sum, file) => sum + file.size);
  int get cacheFilesSize => cacheFiles.fold(0, (sum, file) => sum + file.size);
  int get logFilesSize => logFiles.fold(0, (sum, file) => sum + file.size);
  int get browserCacheSize => browserCache.fold(0, (sum, file) => sum + file.size);
  int get windowsUpdateTempSize => windowsUpdateTemp.fold(0, (sum, file) => sum + file.size);
  int get appTempFilesSize => appTempFiles.fold(0, (sum, file) => sum + file.size);
  int get largeFilesSize => largeFiles.fold(0, (sum, file) => sum + file.size);
  int get duplicateFilesSize => duplicateFiles.fold(0, (sum, group) => sum + group.size);
}

// C盘清理选项类
class CDriveCleanupOptions {
  // 是否清理临时文件
  final bool cleanTempFiles;
  // 是否清理缓存文件
  final bool cleanCacheFiles;
  // 是否清理日志文件
  final bool cleanLogFiles;
  // 是否清理浏览器缓存
  final bool cleanBrowserCache;
  // 是否清理系统更新临时文件
  final bool cleanWindowsUpdateTemp;
  // 是否清理应用临时文件
  final bool cleanAppTempFiles;
  // 是否清理大文件
  final bool cleanLargeFiles;
  // 是否清理重复文件
  final bool cleanDuplicateFiles;
  // 是否清空回收站
  final bool emptyRecycleBin;
  // 临时文件列表
  final List<JunkFile> tempFiles;
  // 缓存文件列表
  final List<JunkFile> cacheFiles;
  // 日志文件列表
  final List<JunkFile> logFiles;
  // 浏览器缓存列表
  final List<JunkFile> browserCache;
  // 系统更新临时文件列表
  final List<JunkFile> windowsUpdateTemp;
  // 应用临时文件列表
  final List<JunkFile> appTempFiles;
  // 大文件列表
  final List<LargeFile> largeFiles;
  // 重复文件列表
  final List<DuplicateFileGroup> duplicateFiles;

  CDriveCleanupOptions({
    required this.cleanTempFiles,
    required this.cleanCacheFiles,
    required this.cleanLogFiles,
    required this.cleanBrowserCache,
    required this.cleanWindowsUpdateTemp,
    required this.cleanAppTempFiles,
    required this.cleanLargeFiles,
    required this.cleanDuplicateFiles,
    required this.emptyRecycleBin,
    required this.tempFiles,
    required this.cacheFiles,
    required this.logFiles,
    required this.browserCache,
    required this.windowsUpdateTemp,
    required this.appTempFiles,
    required this.largeFiles,
    required this.duplicateFiles,
  });
}

// C盘清理结果类
class CDriveCleanupResult {
  // 总释放空间
  final int totalFreedSpace;
  // 总清理文件数
  final int totalFilesCleaned;
  // 总失败文件数
  final int totalFailed;
  // 错误信息
  final List<String> errors;
  // 清理时间
  final Duration cleanupTime;

  CDriveCleanupResult({
    required this.totalFreedSpace,
    required this.totalFilesCleaned,
    required this.totalFailed,
    required this.errors,
    required this.cleanupTime,
  });

  // 获取释放空间的格式化字符串
  String get freedSpaceString {
    if (totalFreedSpace < 1024) {
      return '$totalFreedSpace B';
    } else if (totalFreedSpace < 1024 * 1024) {
      return '${(totalFreedSpace / 1024).toStringAsFixed(2)} KB';
    } else if (totalFreedSpace < 1024 * 1024 * 1024) {
      return '${(totalFreedSpace / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(totalFreedSpace / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

// C盘清理结果类（用于CDriveCleaner）
class CDriveCleanResult {
  // 是否清理临时文件
  final bool cleanTempFiles;
  // 是否清理缓存文件
  final bool cleanCacheFiles;
  // 是否清理日志文件
  final bool cleanLogFiles;
  // 是否清理浏览器缓存
  final bool cleanBrowserCache;
  // 是否清理系统更新临时文件
  final bool cleanWindowsUpdateTemp;
  // 是否清理应用临时文件
  final bool cleanAppTempFiles;
  // 是否清理大文件
  final bool cleanLargeFiles;
  // 是否清理重复文件
  final bool cleanDuplicateFiles;
  // 是否清理回收站
  final bool cleanRecycleBin;
  // 临时文件列表
  final List<JunkFile> tempFiles;
  // 缓存文件列表
  final List<JunkFile> cacheFiles;
  // 日志文件列表
  final List<JunkFile> logFiles;
  // 浏览器缓存列表
  final List<JunkFile> browserCache;
  // 系统更新临时文件列表
  final List<JunkFile> windowsUpdateTemp;
  // 应用临时文件列表
  final List<JunkFile> appTempFiles;
  // 大文件列表
  final List<LargeFile> largeFiles;
  // 重复文件列表
  final List<DuplicateFileGroup> duplicateFiles;
  // 选中的文件路径列表
  final List<String> selectedFiles;

  CDriveCleanResult({
    required this.cleanTempFiles,
    required this.cleanCacheFiles,
    required this.cleanLogFiles,
    required this.cleanBrowserCache,
    required this.cleanWindowsUpdateTemp,
    required this.cleanAppTempFiles,
    required this.cleanLargeFiles,
    required this.cleanDuplicateFiles,
    required this.cleanRecycleBin,
    required this.tempFiles,
    required this.cacheFiles,
    required this.logFiles,
    required this.browserCache,
    required this.windowsUpdateTemp,
    required this.appTempFiles,
    required this.largeFiles,
    required this.duplicateFiles,
    required this.selectedFiles,
  });
}
