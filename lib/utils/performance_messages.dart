// lib/utils/performance_messages.dart v1.0.0
//
// 性能优化模块集中文案。
// 代码审查标准 §11：消除散落在 provider 中的硬编码中文串。
// 说明：本仓库已启用 gen-l10n（lib/l10n/*.arb 为源），后续应将这些 key 移入 ARB
// 并改为 AppLocalizations.of(context)!.xxx 调用；此处先集中为单一来源，作为过渡。
class PerformanceMessages {
  const PerformanceMessages._();

  // --- Provider 操作失败提示（原硬编码于 performance_optimizer_provider.dart）---
  static const String loadStatsFailed = '加载性能统计失败';
  static const String cleanupMemoryFailed = '内存清理失败';
  static const String optimizeSystemFailed = '系统优化失败';
  static const String executeActionFailed = '执行优化建议失败';
}
