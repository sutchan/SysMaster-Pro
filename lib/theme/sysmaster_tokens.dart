// 设计令牌·基础组：SysMasterTokens（shadcn/ui 基础色板）。
part of 'sysmaster_theme.dart';

class SysMasterTokens {
  const SysMasterTokens._();

  // ---------- 间距（8pt 模数） ----------
  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;
  static const double space8 = 32;
  static const double space12 = 48;

  // ---------- 圆角（基于 --radius: 0.65rem ≈ 10.4px） ----------
  static const double radius = 10.4;
  static const double radiusSm = 6.4; // radius - 4px
  static const double radiusMd = 8.4; // radius - 2px
  static const double radiusLg = 14.6; // radius * 1.4
  static const double radiusFull = 999;

  // ---------- 字体 ----------
  static const String fontSans = 'Inter';
  static const String fontMono = 'JetBrains Mono';

  // ---------- 动效时长（与原型一致） ----------
  static const Duration hover = Duration(milliseconds: 150);
  static const Duration transition = Duration(milliseconds: 200);
  static const Duration enter = Duration(milliseconds: 350);

  // ---------- 品牌渐变端点（用于 Logo / 强调） ----------
  static const List<double> brand = [221, 83, 53];
  static const List<double> brand2 = [262, 83, 58];
  static const List<double> brand3 = [188, 86, 53];
}
