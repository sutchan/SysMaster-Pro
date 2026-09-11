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

part 'sysmaster_tokens.dart';
part 'sysmaster_extra_tokens.dart';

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
