// 内存整理 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/memory_trim.dart v1.8.153
//
// 对应任务 T-16：把「内存整理」改为真实调用 kernel32!EmptyWorkingSet
// 回收进程工作集。平台实现见 memory_trim_io.dart / memory_trim_web.dart。
export 'memory_trim_web.dart'
    if (dart.library.io) 'memory_trim_io.dart';

/// 内存整理（工作集回收）结果。
class MemoryTrimResult {
  /// 是否真实执行成功；false 时不伪造释放量。
  final bool ok;

  /// 实际释放的工作集大小（GB）；失败时为 0。
  final double freedGB;

  /// 人类可读结论：成功为释放描述，失败为原因。
  final String message;

  const MemoryTrimResult({
    required this.ok,
    required this.freedGB,
    required this.message,
  });
}
