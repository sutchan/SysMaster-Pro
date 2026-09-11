// 清理核心·注册表模型组：注册表清理结果与问题类型。
part of 'cleanup_core.dart';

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
