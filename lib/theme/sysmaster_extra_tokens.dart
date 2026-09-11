// 设计令牌·业务语义组：ExtraTokens（success/warning/info/border/ring 等）。
part of 'sysmaster_theme.dart';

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
  ThemeExtension<ExtraTokens> lerp(
    ThemeExtension<ExtraTokens>? other,
    double t,
  ) {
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
