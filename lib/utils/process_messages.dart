// lib/utils/process_messages.dart v1.0.0
//
// 进程模块集中文案。
// 代码审查标准 §11：消除散落在 provider / UI 中的硬编码中文串。
//
// 说明：本仓库 l10n 仅有生成文件 `lib/l10n/app_localizations.dart`，
// 缺 `.arb` 源与 `l10n.yaml`，尚无法真正走 intl 翻译管线。
// 此处先将文案集中为单一来源，作为迁移到 ARB 之前的过渡：
// 待 `lib/l10n/*.arb` 与 `l10n.yaml` 补齐后，应将这些 key 移入 ARB，
// 并改为 `AppLocalizations.of(context)!.xxx` 调用。
class ProcessMessages {
  const ProcessMessages._();

  // --- Provider 操作失败提示（原硬编码于 process_manager_provider.dart）---
  static const String loadProcessFailed = '加载进程失败';
  static const String terminateProcessFailed = '终止进程失败';
  static const String setPriorityFailed = '设置进程优先级失败';
  static const String suspendFailed = '暂停进程失败';
  static const String resumeFailed = '恢复进程失败';
  static const String analyzeFailed = '分析进程失败';

  // --- UI 层展示用（process_manager_screen.dart 终止结果提示）---
  static const String terminatedPrefix = '已终止进程';
}
