// 垃圾清理核心数据模型与枚举（从 system_cleanup.dart 抽离）。
// 包含垃圾类型、清理结果、清理历史、注册表清理相关数据。

import 'package:sysmaster_pro/utils/value_equality.dart';

// 垃圾文件类型枚举
enum JunkType {
  temporaryFiles,
  cacheFiles,
  logFiles,
  recycleBin,
  browserCache,
  windowsUpdateTemp,
  appTempFiles,
  diagnosticLogs,
  eventLogs,
  downloadCache,
}

// 垃圾文件信息类
class JunkFile with ValueEquality {
  final String path;
  final String name;
  final int size;
  final JunkType type;
  final DateTime lastModified;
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
  List<Object?> get props => [
    path,
    name,
    size,
    type,
    lastModified,
    isDeletable,
  ];

  @override
  String toString() =>
      'JunkFile{name: $name, path: $path, size: $size, type: $type}';
}

// 清理结果类
class CleanupResult with ValueEquality {
  final int fileCount;
  final int freedSpace;
  final int successCount;
  final int failedCount;
  final List<JunkType> cleanedTypes;
  final DateTime startTime;
  final DateTime endTime;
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

  Duration get duration => endTime.difference(startTime);

  @override
  List<Object?> get props => [
    fileCount,
    freedSpace,
    successCount,
    failedCount,
    cleanedTypes,
    startTime,
    endTime,
    errors,
  ];

  @override
  String toString() =>
      'CleanupResult{fileCount: $fileCount, freedSpace: $freedSpace, duration: $duration}';
}

// 清理历史记录类（注意：与 models/cleanup_history.dart 的 CleanupHistory 同名不同义，
// 本类仅描述单次清理的结果快照，故重命名为 JunkCleanupRecord 以消除跨文件歧义）
class JunkCleanupRecord with ValueEquality {
  final String id;
  final DateTime timestamp;
  final CleanupResult result;
  final String mode;
  final bool isManual;

  JunkCleanupRecord({
    required this.id,
    required this.timestamp,
    required this.result,
    required this.mode,
    required this.isManual,
  });

  @override
  List<Object?> get props => [id, timestamp, result, mode, isManual];

  @override
  String toString() =>
      'JunkCleanupRecord{id: $id, timestamp: $timestamp, result: $result}';
}

// 注册表清理结果类
class RegistryCleanupResult with ValueEquality {
  final int itemCount;
  final int successCount;
  final int failedCount;
  final DateTime startTime;
  final DateTime endTime;
  final List<String> errors;

  RegistryCleanupResult({
    required this.itemCount,
    required this.successCount,
    required this.failedCount,
    required this.startTime,
    required this.endTime,
    this.errors = const [],
  });

  Duration get duration => endTime.difference(startTime);

  @override
  List<Object?> get props => [
    itemCount,
    successCount,
    failedCount,
    startTime,
    endTime,
    errors,
  ];

  @override
  String toString() =>
      'RegistryCleanupResult{itemCount: $itemCount, successCount: $successCount, failedCount: $failedCount}';
}

// 注册表问题类
class RegistryIssue with ValueEquality {
  final String path;
  final RegistryIssueType type;
  final String description;
  final bool isFixable;
  final RegistryIssueSeverity severity;

  RegistryIssue({
    required this.path,
    required this.type,
    required this.description,
    this.isFixable = true,
    required this.severity,
  });

  @override
  List<Object?> get props => [path, type, description, isFixable, severity];

  @override
  String toString() =>
      'RegistryIssue{path: $path, type: $type, severity: $severity}';
}

// 注册表问题类型枚举
enum RegistryIssueType {
  invalidFileAssociation,
  invalidAppPath,
  invalidClassRegistration,
  invalidUninstallInfo,
  invalidShortcut,
  leftoverRegistryKey,
  duplicateRegistryKey,
  other,
}

// 注册表问题严重程度枚举
enum RegistryIssueSeverity { low, medium, high }

// 系统优化类型枚举
enum OptimizationType {
  // 磁盘碎片整理
  defragmentDisk,
  // 注册表清理
  cleanRegistry,
  // 服务优化
  optimizeServices,
  // 启动项优化
  optimizeStartup,
}
