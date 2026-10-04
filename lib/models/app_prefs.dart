// lib/models/app_prefs.dart v1.8.149
// 应用级偏好枚举：界面模式与主题外观。
// 由 MainShell 持有、经 MainShell 透传给需要它的 screen。

/// 界面模式：极简（核心功能）/ 专家（全功能，含 PRO 标记项）。
enum UiMode {
  simple,
  expert,
}

/// 主题外观：浅色 / 深色 / 高对比。
enum AppThemeMode {
  light,
  dark,
  highContrast,
}
