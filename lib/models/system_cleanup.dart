// 鏂囦欢鍚? system_cleanup.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-02
// 浣滆€? Sut
// 鎻忚堪: 绯荤粺娓呯悊妯″潡鐩稿叧鏁版嵁妯″瀷锛屽畾涔夊瀮鍦炬枃浠躲€佹竻鐞嗙粨鏋滅瓑鏁版嵁缁撴瀯

// 鍨冨溇鏂囦欢绫诲瀷鏋氫妇
enum JunkType {
  // 涓存椂鏂囦欢
  temporaryFiles,
  // 缂撳瓨鏂囦欢
  cacheFiles,
  // 鏃ュ織鏂囦欢
  logFiles,
  // 鍥炴敹绔欐枃浠?
  recycleBin,
  // 娴忚鍣ㄧ紦瀛?
  browserCache,
  // 绯荤粺鏇存柊涓存椂鏂囦欢
  windowsUpdateTemp,
  // 搴旂敤绋嬪簭涓存椂鏂囦欢
  appTempFiles,
  // 璇婃柇鏃ュ織
  diagnosticLogs,
  // 浜嬩欢鏃ュ織
  eventLogs,
  // 涓嬭浇缂撳瓨
  downloadCache,
}

// 鍨冨溇鏂囦欢淇℃伅绫?
class JunkFile {
  // 鏂囦欢璺緞
  final String path;
  // 鏂囦欢鍚?
  final String name;
  // 鏂囦欢澶у皬
  final int size;
  // 鍨冨溇绫诲瀷
  final JunkType type;
  // 鏈€鍚庝慨鏀规椂闂?
  final DateTime lastModified;
  // 鏄惁鍙垹闄?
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

// 娓呯悊缁撴灉绫?
class CleanupResult {
  // 娓呯悊鐨勬枃浠舵暟閲?
  final int fileCount;
  // 閲婃斁鐨勭┖闂?瀛楄妭)
  final int freedSpace;
  // 鎴愬姛娓呯悊鐨勬枃浠舵暟閲?
  final int successCount;
  // 閿欒娓呯悊鐨勬枃浠舵暟閲?
  final int failedCount;
  // 娓呯悊鐨勫瀮鍦剧被鍨?
  final List<JunkType> cleanedTypes;
  // 娓呯悊寮€濮嬫椂闂?
  final DateTime startTime;
  // 娓呯悊缁撴潫鏃堕棿
  final DateTime endTime;
  // 閿欒淇℃伅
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

  // 鑾峰彇娓呯悊鑰楁椂
  Duration get duration => endTime.difference(startTime);

  @override
  String toString() {
    return 'CleanupResult{fileCount: $fileCount, freedSpace: $freedSpace, duration: $duration}';
  }
}

// 娓呯悊鍘嗗彶璁板綍绫?
class CleanupHistory {
  // 鍘嗗彶璁板綍ID
  final String id;
  // 娓呯悊鏃堕棿
  final DateTime timestamp;
  // 娓呯悊缁撴灉
  final CleanupResult result;
  // 娓呯悊妯″紡
  final String mode;
  // 鏄惁鎵嬪姩鎵ц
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

// 纾佺洏鍒嗘瀽缁撴灉绫?
class DiskAnalysisResult {
  // 椹卞姩鍣ㄧ洏绗?
  final String driveLetter;
  // 鎬诲ぇ灏?瀛楄妭)
  final int totalSize;
  // 宸蹭娇鐢ㄧ┖闂?瀛楄妭)
  final int usedSize;
  // 鍙敤绌洪棿(瀛楄妭)
  final int freeSize;
  // 鏂囦欢绫诲瀷鍒嗗竷
  final List<FileTypeDistribution> fileTypeDistribution;
  // 澶ф枃浠跺垪琛?
  final List<LargeFile> largeFiles;
  // 閲嶅鏂囦欢缁勫垪琛?
  final List<DuplicateFileGroup> duplicateFiles;
  // 鐩綍澶у皬淇℃伅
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

// 鏂囦欢绫诲瀷鍒嗗竷绫?
class FileTypeDistribution {
  // 鏂囦欢鎵╁睍鍚?
  final String extension;
  // 鏂囦欢绫诲瀷鎻忚堪
  final String description;
  // 鎬诲ぇ灏?瀛楄妭)
  final int totalSize;
  // 鏂囦欢鏁伴噺
  final int count;
  // 鏂囦欢绫诲瀷鍒嗙被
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

// 鏂囦欢绫诲瀷鍒嗙被鏋氫妇
enum FileTypeCategory {
  // 鏂囨。鏂囦欢
  document,
  // 鍥剧墖鏂囦欢
  image,
  // 瑙嗛鏂囦欢
  video,
  // 闊抽鏂囦欢
  audio,
  // 鍘嬬缉鏂囦欢
  archive,
  // 鍙墽琛屾枃浠?
  executable,
  // 绯荤粺鏂囦欢
  system,
  // 鍏朵粬鏂囦欢
  other,
}

// 澶ф枃浠剁被
class LargeFile {
  // 鏂囦欢璺緞
  final String path;
  // 鏂囦欢鍚?
  final String name;
  // 鏂囦欢澶у皬
  final int size;
  // 鏈€鍚庝慨鏀规椂闂?
  final DateTime modifiedTime;
  // 鏂囦欢绫诲瀷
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

// 閲嶅鏂囦欢缁勭被
class DuplicateFileGroup {
  // 鏂囦欢鍝堝笇鍊?
  final String hash;
  // 鏂囦欢澶у皬
  final int size;
  // 閲嶅鏂囦欢鍒楄〃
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

// 鐩綍澶у皬淇℃伅绫?
class DirectorySizeInfo {
  // 鐩綍璺緞
  final String path;
  // 鐩綍鍚嶇О
  final String name;
  // 鎬诲ぇ灏?瀛楄妭)
  final int size;
  // 鏂囦欢鏁伴噺
  final int fileCount;
  // 瀛愮洰褰曟暟閲?
  final int subdirectoryCount;
  // 瀛愮洰褰曚俊鎭?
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

// 娉ㄥ唽琛ㄦ竻鐞嗙粨鏋滅被
class RegistryCleanupResult {
  // 娓呯悊鐨勯」鐩暟閲?
  final int itemCount;
  // 鎴愬姛娓呯悊鐨勬暟閲?
  final int successCount;
  // 閿欒娓呯悊鐨勬暟閲?
  final int failedCount;
  // 娓呯悊寮€濮嬫椂闂?
  final DateTime startTime;
  // 娓呯悊缁撴潫鏃堕棿
  final DateTime endTime;
  // 閿欒淇℃伅
  final List<String> errors;

  RegistryCleanupResult({
    required this.itemCount,
    required this.successCount,
    required this.failedCount,
    required this.startTime,
    required this.endTime,
    this.errors = const [],
  });

  // 鑾峰彇娓呯悊鑰楁椂
  Duration get duration => endTime.difference(startTime);

  @override
  String toString() {
    return 'RegistryCleanupResult{itemCount: $itemCount, successCount: $successCount, failedCount: $failedCount}';
  }
}

// 娉ㄥ唽琛ㄩ棶棰樼被
class RegistryIssue {
  // 娉ㄥ唽琛ㄨ矾寰?
  final String path;
  // 闂绫诲瀷
  final RegistryIssueType type;
  // 闂鎻忚堪
  final String description;
  // 鏄惁鍙慨澶?
  final bool isFixable;
  // 涓ラ噸绋嬪害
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

// 娉ㄥ唽琛ㄩ棶棰樼被鍨嬫灇涓?
enum RegistryIssueType {
  // 鏃犳晥鐨勬枃浠跺叧鑱?
  invalidFileAssociation,
  // 鏃犳晥鐨勫簲鐢ㄧ▼搴忚矾寰?
  invalidAppPath,
  // 鏃犳晥鐨勭被娉ㄥ唽
  invalidClassRegistration,
  // 鏃犳晥鐨勫嵏杞戒俊鎭?
  invalidUninstallInfo,
  // 鏃犳晥鐨勫揩鎹锋柟寮?
  invalidShortcut,
  // 娈嬬暀鐨勬敞鍐岃〃椤?
  leftoverRegistryKey,
  // 閲嶅鐨勬敞鍐岃〃椤?
  duplicateRegistryKey,
  // 鍏朵粬闂
  other,
}

// 娉ㄥ唽琛ㄩ棶棰樹弗閲嶇▼搴︽灇涓?
enum RegistryIssueSeverity {
  // 浣庝弗閲嶇▼搴?
  low,
  // 涓弗閲嶇▼搴?
  medium,
  // 楂樹弗閲嶇▼搴?
  high,
}

// 纾佺洏浣跨敤鎯呭喌绫?
class DiskUsage {
  // 椹卞姩鍣ㄧ洏绗?
  final String driveLetter;
  // 鎬诲ぇ灏?瀛楄妭)
  final int totalSize;
  // 宸蹭娇鐢ㄧ┖闂?瀛楄妭)
  final int usedSize;
  // 鍙敤绌洪棿(瀛楄妭)
  final int freeSize;
  // 浣跨敤鐜?鐧惧垎姣?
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

// 纾佺洏鍒嗘瀽鎶ュ憡绫?
class DiskAnalysisReport {
  // 鎶ュ憡鐢熸垚鏃堕棿
  final DateTime generatedAt;
  // 纾佺洏鍒嗘瀽缁撴灉
  final DiskAnalysisResult result;
  // 鎶ュ憡ID
  final String reportId;
  // 鎶ュ憡鏍煎紡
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

// 鎶ュ憡鏍煎紡鏋氫妇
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

// 纾佺洏浣跨敤瓒嬪娍绫?
class DiskUsageTrend {
  // 椹卞姩鍣ㄧ洏绗?
  final String driveLetter;
  // 瓒嬪娍鏁版嵁鐐?
  final List<DiskUsageTrendPoint> points;
  // 瓒嬪娍鍛ㄦ湡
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

// 纾佺洏浣跨敤瓒嬪娍鏁版嵁鐐圭被
class DiskUsageTrendPoint {
  // 鏃堕棿鎴?
  final DateTime timestamp;
  // 宸蹭娇鐢ㄧ┖闂?瀛楄妭)
  final int usedSpace;
  // 鍙敤绌洪棿(瀛楄妭)
  final int freeSpace;
  // 浣跨敤鐜?鐧惧垎姣?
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

// 瓒嬪娍鍛ㄦ湡鏋氫妇
enum TrendPeriod {
  // 24灏忔椂
  last24Hours,
  // 7澶?
  last7Days,
  // 30澶?
  last30Days,
  // 90澶?
  last90Days,
  // 1骞?
  lastYear,
}

