// 自启巡检 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/startup_inspection.dart v1.8.155
//
// 对应任务 T-16 续：**只读**巡检注册表 Run 键与启动文件夹，统计自启项数量。
// 全程不写注册表、不禁用任何自启项——巡检只负责「如实报数」，处置动作
// 交由用户在「启动项管理」页显式操作。
export 'startup_inspection_web.dart'
    if (dart.library.io) 'startup_inspection_io.dart';

/// 自启巡检结果。
class StartupInspectionResult {
  /// 是否成功完成巡检（无法读取时为 false）。
  final bool ok;

  /// 注册表 Run 键中的自启项数量（HKLM + WOW6432Node + HKCU）。
  final int runKeyCount;

  /// 启动文件夹中的快捷方式数量。
  final int startupLinkCount;

  /// 人类可读结论，用于写入审计日志。
  final String message;

  const StartupInspectionResult({
    required this.ok,
    required this.runKeyCount,
    required this.startupLinkCount,
    required this.message,
  });
}
