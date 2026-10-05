// 日志归档 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/log_archive.dart v1.8.155
//
// 对应任务 T-16 续：**只读**统计符合归档条件的日志文件数量与体积。
// 本轮刻意**不实现删除/移动**：删除策略（回收站软删除 vs 直删）尚未定案，
// 在策略确定前实现真实删除属不可逆风险操作。
export 'log_archive_web.dart'
    if (dart.library.io) 'log_archive_io.dart';

/// 日志归档扫描结果。
class LogArchiveResult {
  /// 是否成功完成扫描。
  final bool ok;

  /// 命中归档条件（早于保留期）的文件数量。
  final int expiredFileCount;

  /// 命中文件的总大小（MB）。
  final double expiredSizeMB;

  /// 人类可读结论，用于写入审计日志。
  final String message;

  const LogArchiveResult({
    required this.ok,
    required this.expiredFileCount,
    required this.expiredSizeMB,
    required this.message,
  });
}
