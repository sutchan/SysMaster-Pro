// lib/utils/startup_messages.dart v1.0.0
//
// 启动项模块集中文案。
// 代码审查标准 §11：消除散落在 provider 中的硬编码中文串。
// 过渡说明同 performance_messages.dart。
class StartupMessages {
  const StartupMessages._();

  // --- Provider 操作失败提示（原硬编码于 startup_manager_provider.dart）---
  static const String loadStartupFailed = '加载启动项失败';
  static const String toggleStartupFailed = '切换启动项失败';
}
