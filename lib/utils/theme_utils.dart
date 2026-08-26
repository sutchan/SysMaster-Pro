// lib/utils/theme_utils.dart v1.6.3 → v4.0 (shadcn/ui 令牌桥接)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

// 主题模式枚举
enum AppThemeMode {
  light,
  dark,
  system,
}

// 应用主题配置类
//
// 自 v4.0 起，所有颜色 / 字体均以 [SysMasterTheme] 的设计令牌为唯一来源，
// 与高保真原型 [prototype/prototype.html] 的 shadcn/ui 令牌 1:1 对齐。
// 旧代码对 [AppTheme.primaryColor] 等静态色的引用无需修改即可获得新配色。
class AppTheme {
  // 主色调（取自 light 令牌 primary；变体为其加深版本）
  static Color get primaryColor => SysMasterTheme.light('primary');
  static Color get primaryColorVariant1 =>
      Color.lerp(primaryColor, Colors.black, 0.12)!;
  static Color get primaryColorVariant2 =>
      Color.lerp(primaryColor, Colors.black, 0.24)!;

  // 语义辅助色（取自 ExtraTokens，浅色基准）
  static Color get successColor => SysMasterTheme.lightExtra.success;
  static Color get warningColor => SysMasterTheme.lightExtra.warning;
  static Color get errorColor => SysMasterTheme.light('destructive');
  static Color get infoColor => SysMasterTheme.lightExtra.info;

  // 浅色主题颜色
  static Color get lightBackgroundColor => SysMasterTheme.light('background');
  static Color get lightCardBackgroundColor => SysMasterTheme.light('card');
  static Color get lightTextColor => SysMasterTheme.light('foreground');
  static Color get lightSecondaryTextColor =>
      SysMasterTheme.light('mutedForeground');
  static Color get lightBorderColor => SysMasterTheme.light('border');
  static Color get lightDisabledColor => SysMasterTheme.light('muted');

  // 深色主题颜色
  static Color get darkBackgroundColor => SysMasterTheme.dark('background');
  static Color get darkCardBackgroundColor => SysMasterTheme.dark('card');
  static Color get darkTextColor => SysMasterTheme.dark('foreground');
  static Color get darkSecondaryTextColor =>
      SysMasterTheme.dark('mutedForeground');
  static Color get darkBorderColor => SysMasterTheme.dark('border');

  // 字体（与 SysMasterTokens.fontSans 一致）
  static String get fontFamily => SysMasterTokens.fontSans;

  // 根据主题模式返回 [SysMasterTheme] 的 [ThemeData]，实现全应用 shadcn/ui 换肤。
  static ThemeData getThemeData(AppThemeMode themeMode) {
    return themeMode == AppThemeMode.dark
        ? SysMasterTheme.darkTheme
        : SysMasterTheme.lightTheme;
  }
}
