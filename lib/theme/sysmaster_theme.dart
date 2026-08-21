import 'package:flutter/material.dart';

/// SysMaster-Pro 设计令牌（Design Tokens）
///
/// 与高保真原型 [prototype/prototype.html] 的 shadcn/ui 令牌保持 1:1 对齐。
/// 所有颜色以 HSL 声明，使用 [HSLColor.fromAHSL] 还原，便于主题叠加与透明度控制。
///
/// 对应规范：
/// - `docs/design/design_system.md`（色彩 / 字体 / 间距 / 圆角 / 动效）
/// - `docs/design/component_library.md`
///
/// 使用方式：
/// ```dart
/// MaterialApp(
///   theme: SysMasterTheme.lightTheme,
///   darkTheme: SysMasterTheme.darkTheme,
///   themeMode: ThemeMode.system,
/// );
///
/// // 在 widget 中获取业务语义色：
/// final extra = Theme.of(context).extension<ExtraTokens>()!;
/// Container(color: extra.success);
/// ```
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

/// 业务语义色扩展（success / warning / info / border / ring / muted 等）。
/// ColorScheme 仅内置 primary / secondary / error / tertiary，
/// 其余语义色通过 [ThemeExtension] 暴露，避免硬编码。
///
/// 品牌渐变端点 brand / brand2 / brand3 与原型 tokens.css
/// `--brand` / `--brand-2` / `--brand-3` 对齐，用于 logo / 强调渐变。
@immutable
class ExtraTokens extends ThemeExtension<ExtraTokens> {
  final Color success;
  final Color warning;
  final Color info;
  final Color border;
  final Color input;
  final Color ring;
  final Color muted;
  final Color mutedForeground;
  final Color card;
  final Color cardForeground;
  final Color brand;
  final Color brand2;
  final Color brand3;
  final double radius;

  const ExtraTokens({
    required this.success,
    required this.warning,
    required this.info,
    required this.border,
    required this.input,
    required this.ring,
    required this.muted,
    required this.mutedForeground,
    required this.card,
    required this.cardForeground,
    required this.brand,
    required this.brand2,
    required this.brand3,
    this.radius = SysMasterTokens.radius,
  });

  /// 品牌对角渐变（135°），对应原型 `.brand-mark` 的 `linear-gradient(135deg, brand, brand2)`。
  LinearGradient get brandGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [brand, brand2],
      );

  /// 三端品牌渐变（135°），对应原型 `.bg-brand`。
  LinearGradient get brandTripleGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [brand, brand2, brand3],
      );

  @override
  ExtraTokens copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? border,
    Color? input,
    Color? ring,
    Color? muted,
    Color? mutedForeground,
    Color? card,
    Color? cardForeground,
    Color? brand,
    Color? brand2,
    Color? brand3,
    double? radius,
  }) {
    return ExtraTokens(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      border: border ?? this.border,
      input: input ?? this.input,
      ring: ring ?? this.ring,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      card: card ?? this.card,
      cardForeground: cardForeground ?? this.cardForeground,
      brand: brand ?? this.brand,
      brand2: brand2 ?? this.brand2,
      brand3: brand3 ?? this.brand3,
      radius: radius ?? this.radius,
    );
  }

  @override
  ThemeExtension<ExtraTokens> lerp(ThemeExtension<ExtraTokens>? other, double t) {
    if (other is! ExtraTokens) return this;
    return ExtraTokens(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      border: Color.lerp(border, other.border, t)!,
      input: Color.lerp(input, other.input, t)!,
      ring: Color.lerp(ring, other.ring, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardForeground: Color.lerp(cardForeground, other.cardForeground, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brand2: Color.lerp(brand2, other.brand2, t)!,
      brand3: Color.lerp(brand3, other.brand3, t)!,
      radius: radius,
    );
  }
}

/// SysMaster-Pro 主题工厂：把 HSL 令牌映射为 Flutter [ColorScheme]。
class SysMasterTheme {
  const SysMasterTheme._();

  // HSL 分量 [h, s%, l%]，顺序与原型 :root 完全一致。
  static const Map<String, List<double>> _light = {
    'background': [210, 40, 98],
    'foreground': [222, 47, 11],
    'card': [0, 0, 100],
    'cardForeground': [222, 47, 11],
    'primary': [221, 83, 53],
    'primaryForeground': [210, 40, 98],
    'secondary': [210, 40, 96],
    'secondaryForeground': [222, 47, 11],
    'muted': [210, 40, 96],
    'mutedForeground': [215, 16, 47],
    'accent': [210, 40, 96],
    'accentForeground': [222, 47, 11],
    'destructive': [0, 72, 51],
    'destructiveForeground': [210, 40, 98],
    'success': [142, 71, 45],
    'warning': [38, 92, 50],
    'info': [217, 91, 60],
    'border': [214, 32, 91],
    'input': [214, 32, 91],
    'ring': [221, 83, 53],
  };

  static const Map<String, List<double>> _dark = {
    'background': [222, 47, 6],
    'foreground': [210, 40, 98],
    'card': [222, 47, 8],
    'cardForeground': [210, 40, 98],
    'primary': [217, 91, 60],
    'primaryForeground': [222, 47, 11],
    'secondary': [217, 32, 17],
    'secondaryForeground': [210, 40, 98],
    'muted': [217, 32, 17],
    'mutedForeground': [215, 20, 65],
    'accent': [217, 32, 17],
    'accentForeground': [210, 40, 98],
    'destructive': [0, 62, 45],
    'destructiveForeground': [210, 40, 98],
    'success': [142, 71, 45],
    'warning': [38, 92, 50],
    'info': [217, 91, 60],
    'border': [217, 32, 20],
    'input': [217, 32, 20],
    'ring': [224, 76, 48],
  };

  /// 从 HSL 分量构造 [Color]。
  static Color _hsl(List<double> c) =>
      HSLColor.fromAHSL(1.0, c[0], c[1] / 100, c[2] / 100).toColor();

  static Color _of(Map<String, List<double>> m, String key) => _hsl(m[key]!);

  static ColorScheme _scheme(bool dark, Map<String, List<double>> m) {
    return ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: _of(m, 'primary'),
      onPrimary: _of(m, 'primaryForeground'),
      primaryContainer: _of(m, 'primary').withValues(alpha: 0.12),
      onPrimaryContainer: _of(m, 'primary'),
      secondary: _of(m, 'secondary'),
      onSecondary: _of(m, 'secondaryForeground'),
      tertiary: _of(m, 'info'),
      onTertiary: _of(m, 'info'),
      surface: _of(m, 'card'),
      onSurface: _of(m, 'foreground'),
      surfaceContainerHighest: _of(m, 'muted'),
      onSurfaceVariant: _of(m, 'mutedForeground'),
      error: _of(m, 'destructive'),
      onError: _of(m, 'destructiveForeground'),
      outline: _of(m, 'border'),
      outlineVariant: _of(m, 'input'),
    );
  }

  // 品牌渐变端点（浅色基准，与原型 tokens.css 一致）。
  static const List<double> _brand = [221, 83, 53];
  static const List<double> _brand2 = [262, 83, 58];
  static const List<double> _brand3 = [188, 86, 53];

  static ExtraTokens _extra(Map<String, List<double>> m) => ExtraTokens(
        success: _of(m, 'success'),
        warning: _of(m, 'warning'),
        info: _of(m, 'info'),
        border: _of(m, 'border'),
        input: _of(m, 'input'),
        ring: _of(m, 'ring'),
        muted: _of(m, 'muted'),
        mutedForeground: _of(m, 'mutedForeground'),
        card: _of(m, 'card'),
        cardForeground: _of(m, 'cardForeground'),
        brand: _hsl(_brand),
        brand2: _hsl(_brand2),
        brand3: _hsl(_brand3),
      );

  /// 取品牌渐变端点色（如 'brand' / 'brand2' / 'brand3'）。
  static Color brand(String key) => _hsl(_brandMap[key]!);

  static const Map<String, List<double>> _brandMap = {
    'brand': _brand,
    'brand2': _brand2,
    'brand3': _brand3,
  };

  /// 取浅色令牌颜色（按原型的 CSS 变量名，如 'primary' / 'border' / 'success'）。
  static Color light(String key) => _hsl(_light[key]!);

  /// 取深色令牌颜色（同上）。
  static Color dark(String key) => _hsl(_dark[key]!);

  /// 浅色语义扩展（success/warning/info/border/ring/muted 等）。
  static ExtraTokens get lightExtra => _extra(_light);

  /// 深色语义扩展。
  static ExtraTokens get darkExtra => _extra(_dark);

  /// 浅色主题
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: SysMasterTokens.fontSans,
    colorScheme: _scheme(false, _light),
    scaffoldBackgroundColor: _of(_light, 'background'),
    cardTheme: CardThemeData(
      color: _of(_light, 'card'),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SysMasterTokens.radius),
        side: BorderSide(color: _of(_light, 'border')),
      ),
    ),
    dividerColor: _of(_light, 'border'),
    extensions: [_extra(_light)],
  );

  /// 深色主题
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: SysMasterTokens.fontSans,
    colorScheme: _scheme(true, _dark),
    scaffoldBackgroundColor: _of(_dark, 'background'),
    cardTheme: CardThemeData(
      color: _of(_dark, 'card'),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SysMasterTokens.radius),
        side: BorderSide(color: _of(_dark, 'border')),
      ),
    ),
    dividerColor: _of(_dark, 'border'),
    extensions: [_extra(_dark)],
  );
}
