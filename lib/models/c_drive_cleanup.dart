// C盘扫描/清理数据模型（从 system_cleanup.dart 抽离）。
import 'package:sysmaster_pro/models/cleanup_core.dart';
import 'package:sysmaster_pro/models/disk_analysis.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

// C盘扫描结果类
class CDriveScanResult with ValueEquality {
  final List<JunkFile> tempFiles;
  final List<JunkFile> cacheFiles;
  final List<JunkFile> logFiles;
  final List<JunkFile> browserCache;
  final List<JunkFile> windowsUpdateTemp;
  final List<JunkFile> appTempFiles;
  final List<LargeFile> largeFiles;
  final List<DuplicateFileGroup> duplicateFiles;
  final int recycleBinSize;
  final int totalJunkSize;
  final int totalFiles;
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

  @override
  List<Object?> get props => [
    tempFiles,
    cacheFiles,
    logFiles,
    browserCache,
    windowsUpdateTemp,
    appTempFiles,
    largeFiles,
    duplicateFiles,
    recycleBinSize,
    totalJunkSize,
    totalFiles,
    scanTime,
  ];

  int get tempFilesSize => tempFiles.fold(0, (sum, file) => sum + file.size);
  int get cacheFilesSize => cacheFiles.fold(0, (sum, file) => sum + file.size);
  int get logFilesSize => logFiles.fold(0, (sum, file) => sum + file.size);
  int get browserCacheSize =>
      browserCache.fold(0, (sum, file) => sum + file.size);
  int get windowsUpdateTempSize =>
      windowsUpdateTemp.fold(0, (sum, file) => sum + file.size);
  int get appTempFilesSize =>
      appTempFiles.fold(0, (sum, file) => sum + file.size);
  int get largeFilesSize => largeFiles.fold(0, (sum, file) => sum + file.size);
  int get duplicateFilesSize =>
      duplicateFiles.fold(0, (sum, group) => sum + group.size);
}

// C盘清理选项类
class CDriveCleanupOptions with ValueEquality {
  final bool cleanTempFiles;
  final bool cleanCacheFiles;
  final bool cleanLogFiles;
  final bool cleanBrowserCache;
  final bool cleanWindowsUpdateTemp;
  final bool cleanAppTempFiles;
  final bool cleanLargeFiles;
  final bool cleanDuplicateFiles;
  final bool emptyRecycleBin;
  final List<JunkFile> tempFiles;
  final List<JunkFile> cacheFiles;
  final List<JunkFile> logFiles;
  final List<JunkFile> browserCache;
  final List<JunkFile> windowsUpdateTemp;
  final List<JunkFile> appTempFiles;
  final List<LargeFile> largeFiles;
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

  @override
  List<Object?> get props => [
    cleanTempFiles,
    cleanCacheFiles,
    cleanLogFiles,
    cleanBrowserCache,
    cleanWindowsUpdateTemp,
    cleanAppTempFiles,
    cleanLargeFiles,
    cleanDuplicateFiles,
    emptyRecycleBin,
    tempFiles,
    cacheFiles,
    logFiles,
    browserCache,
    windowsUpdateTemp,
    appTempFiles,
    largeFiles,
    duplicateFiles,
  ];
}

// C盘清理结果类（用于CDriveCleanerService）
class CDriveCleanupResult with ValueEquality {
  final int totalFreedSpace;
  final int totalFilesCleaned;
  final int totalFailed;
  final List<String> errors;
  final Duration cleanupTime;

  CDriveCleanupResult({
    required this.totalFreedSpace,
    required this.totalFilesCleaned,
    required this.totalFailed,
    required this.errors,
    required this.cleanupTime,
  });

  @override
  List<Object?> get props => [
    totalFreedSpace,
    totalFilesCleaned,
    totalFailed,
    errors,
    cleanupTime,
  ];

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
class CDriveCleanResult with ValueEquality {
  final bool cleanTempFiles;
  final bool cleanCacheFiles;
  final bool cleanLogFiles;
  final bool cleanBrowserCache;
  final bool cleanWindowsUpdateTemp;
  final bool cleanAppTempFiles;
  final bool cleanLargeFiles;
  final bool cleanDuplicateFiles;
  final bool cleanRecycleBin;
  final List<JunkFile> tempFiles;
  final List<JunkFile> cacheFiles;
  final List<JunkFile> logFiles;
  final List<JunkFile> browserCache;
  final List<JunkFile> windowsUpdateTemp;
  final List<JunkFile> appTempFiles;
  final List<LargeFile> largeFiles;
  final List<DuplicateFileGroup> duplicateFiles;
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

  @override
  List<Object?> get props => [
    cleanTempFiles,
    cleanCacheFiles,
    cleanLogFiles,
    cleanBrowserCache,
    cleanWindowsUpdateTemp,
    cleanAppTempFiles,
    cleanLargeFiles,
    cleanDuplicateFiles,
    cleanRecycleBin,
    tempFiles,
    cacheFiles,
    logFiles,
    browserCache,
    windowsUpdateTemp,
    appTempFiles,
    largeFiles,
    duplicateFiles,
    selectedFiles,
  ];
}
