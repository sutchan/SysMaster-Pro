// 文件名:版本: 1.0.8
// 更新日期: 2025-12-02
// 作者: Sut
// 描述: 系统清理模块类型绫伙, 瀹氫箟鍨冨溇文件銆佹竻鐞嗙粨鏋滅瓑数据结构
// 鍨冨溇文件类型鏋氫妇
enum JunkType {
  // 涓存椂文件
  temporaryFiles,
  // 缂撳瓨文件
  cacheFiles,
  // 鏃織文件
  logFiles,
  // 鍥炴敹绔欐枃浠
  recycleBin,
  // 娴忚鍣紦瀛
  browserCache,
  // 系统更新涓存椂文件
  windowsUpdateTemp,
  // 应用绋嬪簭涓存椂文件
  appTempFiles,
  // 璇婃柇鏃織
  diagnosticLogs,
  // 事件鏃織
  eventLogs,
  // 下载缂撳瓨
  downloadCache,
}
// 鍨冨溇文件信息类
class JunkFile {
  /// 文件名:final String path;
  /// 文件名:final String name;
  /// 文件名:final int size;
  // 鍨冨溇类型
  final JunkType type;
  // 鏈鍚庝慨鏀规椂闂
  final DateTime lastModified;
  // 鏄惁鍙垹闄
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
  // 清理鐨勬枃浠舵暟閲
  final int fileCount;
  // 释放鐨勭闂达紙瀛楄妭锛
  final int freedSpace;
  // 鎴愬姛清理鐨勬枃浠舵暟閲
  final int successCount;
  // 错误清理鐨勬枃浠舵暟閲
  final int failedCount;
  // 清理鐨勫瀮鍦剧被鍨
  final List<JunkType> cleanedTypes;
  // 清理寮濮嬫椂闂
  final DateTime startTime;
  // 清理缁撴潫时间
  final DateTime endTime;
  // 閿欒信息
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
  // 鑾峰彇清理鑰楁椂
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
  // 清理妯紡
  final String mode;
  // 鏄惁鎵嬪姩瑙彂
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
  // 椹卞姩鍣洏绗
  final String driveLetter;
  // 鎬诲閲忥紙瀛楄妭锛
  final int totalSize;
  // 宸茬敤绌洪棿锛堝瓧鑺傦級
  final int usedSize;
  // 鍙敤绌洪棿锛堝瓧鑺傦級
  final int freeSize;
  /// 文件名:final List<FileTypeDistribution> fileTypeDistribution;
  // 澶枃浠跺垪琛
  final List<LargeFile> largeFiles;
  // 閲嶅文件缁勫垪琛
  final List<DuplicateFileGroup> duplicateFiles;
  // 鐩綍澶皬信息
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
/// 文件名:{
  /// 文件名:final String extension;
  /// 文件名:final String description;
  // 鎬诲灏忥紙瀛楄妭锛
  final int totalSize;
  /// 文件名:final int count;
  /// 文件名:final FileTypeCategory category;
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
/// 文件名:{
  // 鏂囨文件
  document,
  // 鍥剧墖文件
  image,
  // 瑙嗛文件
  video,
  // 闊抽文件
  audio,
  // 鍘嬬缉文件
  archive,
  // 鍙墽琛屾枃浠
  executable,
  // 系统文件
  system,
  // 鍏朵粬文件
  other,
}
// 澶枃浠剁被
class LargeFile {
  /// 文件名:final String path;
  /// 文件名:final String name;
  /// 文件名:final int size;
  // 鏈鍚庝慨鏀规椂闂
  final DateTime modifiedTime;
  /// 文件名:final String fileType;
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
// 閲嶅文件缁勭被
class DuplicateFileGroup {
  /// 文件名:final String hash;
  /// 文件名:final int size;
  // 閲嶅文件鍒楄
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
// 鐩綍澶皬信息类
class DirectorySizeInfo {
  // 鐩綍璺緞
  final String path;
  // 鐩綍鍚嶇
  final String name;
  // 鎬诲灏忥紙瀛楄妭锛
  final int size;
  /// 文件名:final int fileCount;
  // 瀛愮洰褰曟暟閲
  final int subdirectoryCount;
  // 瀛愮洰褰曚俊鎭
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
// 娉唽琛竻鐞嗙粨鏋滅被
class RegistryCleanupResult {
  // 清理鐨勬敞鍐岃椤规暟閲
  final int itemCount;
  // 鎴愬姛清理鐨勬暟閲
  final int successCount;
  // 错误清理鐨勬暟閲
  final int failedCount;
  // 清理寮濮嬫椂闂
  final DateTime startTime;
  // 清理缁撴潫时间
  final DateTime endTime;
  // 閿欒信息
  final List<String> errors;
  RegistryCleanupResult({
    required this.itemCount,
    required this.successCount,
    required this.failedCount,
    required this.startTime,
    required this.endTime,
    this.errors = const [],
  });
  // 鑾峰彇清理鑰楁椂
  Duration get duration => endTime.difference(startTime);
  @override
  String toString() {
    return 'RegistryCleanupResult{itemCount: $itemCount, successCount: $successCount, failedCount: $failedCount}';
  }
}
// 娉唽琛棶棰樼被
class RegistryIssue {
  // 娉唽琛矾寰
  final String path;
  // 闂类型
  final RegistryIssueType type;
  // 闂描述
  final String description;
  // 鏄惁鍙慨澶
  final bool isFixable;
  // 涓噸绋嬪害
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
// 娉唽琛棶棰樼被鍨嬫灇涓
enum RegistryIssueType {
  // 鏃犳晥鐨勬枃浠跺叧鑱
  invalidFileAssociation,
  // 鏃犳晥鐨勫簲鐢搴忚矾寰
  invalidAppPath,
  // 鏃犳晥鐨勭被娉唽
  invalidClassRegistration,
  // 鏃犳晥鐨勫嵏杞戒俊鎭
  invalidUninstallInfo,
  // 鏃犳晥鐨勫揩鎹锋柟寮
  invalidShortcut,
  // 娈嬬暀鐨勬敞鍐岃椤
  leftoverRegistryKey,
  // 閲嶅鐨勬敞鍐岃椤
  duplicateRegistryKey,
  // 鍏朵粬闂
  other,
}
// 娉唽琛棶棰樹弗閲嶇搴灇涓
enum RegistryIssueSeverity {
  // 浣庝弗閲嶇搴
  low,
  // 涓弗閲嶇搴
  medium,
  // 楂樹弗閲嶇搴
  high,
}
// 磁盘使用鎯呭喌类
class DiskUsage {
  // 椹卞姩鍣洏绗
  final String driveLetter;
  // 鎬诲閲忥紙瀛楄妭锛
  final int totalSize;
  // 宸茬敤绌洪棿锛堝瓧鑺傦級
  final int usedSize;
  // 鍙敤绌洪棿锛堝瓧鑺傦級
  final int freeSize;
  // 使用鐜囷紙鐧惧垎姣旓級
  final double usagePercentage;
  DiskUsage({
    required this.driveLetter,
    required this.totalSize,
    required this.usedSize,
    required this.freeSize,
  }) : usagePercentage = totalSize > 0  (usedSize / totalSize) * 100 : 0.0;
  @override
  String toString() {
    return 'DiskUsage{driveLetter: $driveLetter, usagePercentage: $usagePercentage}';
  }
}
// 磁盘分析鎶憡类
class DiskAnalysisReport {
  // 鎶憡生成时间
  final DateTime generatedAt;
  // 磁盘分析结果
  final DiskAnalysisResult result;
  // 鎶憡ID
  final String reportId;
  // 鎶憡鏍煎紡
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
// 鎶憡鏍煎紡鏋氫妇
enum ReportFormat {
  // HTML鏍煎紡
  html,
  // PDF鏍煎紡
  pdf,
  // JSON鏍煎紡
  json,
  // TXT鏍煎紡
  txt,
}
// 磁盘使用瓒嬪娍类
class DiskUsageTrend {
  // 椹卞姩鍣洏绗
  final String driveLetter;
  // 瓒嬪娍数据鐐
  final List<DiskUsageTrendPoint> points;
  // 瓒嬪娍鍛湡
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
// 磁盘使用瓒嬪娍数据鐐圭被
class DiskUsageTrendPoint {
  // 时间鎴
  final DateTime timestamp;
  // 宸茬敤绌洪棿锛堝瓧鑺傦級
  final int usedSpace;
  // 鍙敤绌洪棿锛堝瓧鑺傦級
  final int freeSpace;
  // 使用鐜囷紙鐧惧垎姣旓級
  final double usagePercentage;
  DiskUsageTrendPoint({
    required this.timestamp,
    required this.usedSpace,
    required this.freeSpace,
  }) : usagePercentage = (usedSpace + freeSpace) > 0
             (usedSpace / (usedSpace + freeSpace)) * 100
            : 0.0;
  @override
  String toString() {
    return 'DiskUsageTrendPoint{timestamp: $timestamp, usagePercentage: $usagePercentage}';
  }
}
// 瓒嬪娍鍛湡鏋氫妇
enum TrendPeriod {
  // 24灏忔椂
  last24Hours,
  // 7澶
  last7Days,
  // 30澶
  last30Days,
  // 90澶
  last90Days,
  // 1骞
  lastYear,
}
