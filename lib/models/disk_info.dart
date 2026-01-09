// 鏂囦欢鍚? disk_info.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-04
// 浣滆€? Sut
// 鎻忚堪: 纾佺洏淇℃伅鐩稿叧鏁版嵁绫诲瀷锛屽寘鎷鐩樺熀鏈俊鎭€佹€ц兘鏁版嵁銆佸垎鍖轰俊鎭瓑

// 纾佺洏鍩烘湰淇℃伅绫?
class DiskInfo {
  // 椹卞姩鍣ㄧ洏绗?
  final String driveLetter;
  // 纾佺洏鍚嶇О
  final String name;
  // 鏂囦欢绯荤粺绫诲瀷
  final String fileSystem;
  // 鎬诲閲?瀛楄妭)
  final int totalSize;
  // 宸蹭娇鐢ㄥ閲?瀛楄妭)
  final int usedSize;
  // 鍙敤瀹归噺(瀛楄妭)
  final int freeSize;
  // 浣跨敤鐜囩櫨鍒嗘瘮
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

// 纾佺洏绫诲瀷鏋氫妇
enum DiskType {
  hdd, // 鏈烘纭洏
  ssd, // 鍥烘€佺‖鐩?
  hybrid, // 娣峰悎纭洏
  usb, // USB瀛樺偍璁惧
  network, // 缃戠粶椹卞姩鍣?
  virtual, // 铏氭嫙纾佺洏
  unknown, // 鏈煡绫诲瀷
}

// 纾佺洏鐘舵€佹灇涓?
enum DiskStatus {
  healthy, // 鍋ュ悍
  warning, // 璀﹀憡
  error, // 閿欒
  unknown, // 鏈煡鐘舵€?
}

// 纾佺洏鎬ц兘淇℃伅绫?
class DiskPerformanceInfo {
  // 椹卞姩鍣ㄧ洏绗?
  final String driveLetter;
  // 璇诲彇閫熷害(MB/s)
  final double readSpeed;
  // 鍐欏叆閫熷害(MB/s)
  final double writeSpeed;
  // IOPS(姣忕杈撳叆杈撳嚭鎿嶄綔鏁?
  final int iops;
  // 浣跨敤鐜囩櫨鍒嗘瘮
  final double utilization;
  // 骞冲潎璇诲彇寤惰繜(姣)
  final double avgReadLatency;
  // 骞冲潎鍐欏叆寤惰繜(姣)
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

// 纾佺洏鍒嗗尯淇℃伅绫?
class DiskPartition {
  // 椹卞姩鍣ㄧ洏绗?
  final String driveLetter;
  // 鍗锋爣鍚嶇О
  final String volumeName;
  // 鏂囦欢绯荤粺绫诲瀷
  final String fileSystem;
  // 鎬诲閲?瀛楄妭)
  final int totalSize;
  // 宸蹭娇鐢ㄥ閲?瀛楄妭)
  final int usedSize;
  // 鍙敤瀹归噺(瀛楄妭)
  final int freeSize;
  // 鍒嗗尯绫诲瀷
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

// 鍒嗗尯绫诲瀷鏋氫妇
enum PartitionType {
  primary, // 涓诲垎鍖?
  extended, // 鎵╁睍鍒嗗尯
  logical, // 閫昏緫鍒嗗尯
  recovery, // 鎭㈠鍒嗗尯
  system, // 绯荤粺鍒嗗尯
  unknown, // 鏈煡绫诲瀷
}

// 澶ф枃浠朵俊鎭被
class LargeFile {
  // 鏂囦欢璺緞
  final String path;
  // 鏂囦欢鍚?
  final String name;
  // 鏂囦欢澶у皬(瀛楄妭)
  final int size;
  // 淇敼鏃堕棿
  final DateTime modifiedTime;

  LargeFile({
    required this.path,
    required this.name,
    required this.size,
    required this.modifiedTime,
  });
}

// 鐩綍澶у皬淇℃伅绫?
class DirectorySizeInfo {
  // 鐩綍璺緞
  final String path;
  // 鐩綍鍚嶇О
  final String name;
  // 鐩綍澶у皬(瀛楄妭)
  final int size;
  // 瀛愮洰褰曟暟閲?
  final int subdirectoryCount;
  // 鏂囦欢鏁伴噺
  final int fileCount;
  // 瀛愮洰褰曞垪琛?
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

// 閲嶅鏂囦欢缁勭被
class DuplicateFileGroup {
  // 鏂囦欢澶у皬(瀛楄妭)
  final int size;
  // 鏂囦欢鍝堝笇鍊?
  final String hash;
  // 閲嶅鏂囦欢鍒楄〃
  final List<LargeFile> files;

  DuplicateFileGroup({
    required this.size,
    required this.hash,
    required this.files,
  });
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
}

// 鏂囦欢绫诲瀷鍒嗙被鏋氫妇
enum FileTypeCategory {
  document, // 鏂囨。
  image, // 鍥剧墖
  video, // 瑙嗛
  audio, // 闊抽
  archive, // 鍘嬬缉鏂囦欢
  executable, // 鍙墽琛屾枃浠?
  system, // 绯荤粺鏂囦欢
  other, // 鍏朵粬鏂囦欢
}

