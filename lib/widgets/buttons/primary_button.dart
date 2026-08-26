// lib/widgets/buttons/primary_button.dart v1.8.3 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// 按钮变体，与原型 .btn-primary / -secondary / -outline / -ghost / -destructive 对齐
enum SysButtonVariant { primary, secondary, outline, ghost, destructive }

/// 按钮尺寸，与原型 .btn-sm / 默认 / .btn-lg / .btn-icon 对齐
enum SysButtonSize { sm, md, lg, icon }

/// shadcn/ui 风格按钮：令牌驱动、无阴影、12% 透明度 hover、按下 scale(.98)。
///
/// 用法：
/// ```dart
/// SysButton(label: '优化', variant: SysButtonVariant.primary, onPressed: () {});
/// SysButton(leadingIcon: Icon(Icons.add), label: '新建', variant: SysButtonVariant.outline);
/// SysButton(variant: SysButtonVariant.destructive, size: SysButtonSize.icon, leadingIcon: Icon(Icons.delete), onPressed: () {});
/// ```
class SysButton extends StatelessWidget {
  final String? label;
  final Widget? child;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final VoidCallback? onPressed;
  final SysButtonVariant variant;
  final SysButtonSize size;
  final bool fullWidth;
  final bool enabled;

  const SysButton({
    super.key,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.onPressed,
    this.variant = SysButtonVariant.primary,
    this.size = SysButtonSize.md,
    this.fullWidth = false,
    this.enabled = true,
  });

  double get _height {
    switch (size) {
      case SysButtonSize.sm:
        return 30;
      case SysButtonSize.md:
        return 36;
      case SysButtonSize.lg:
        return 44;
      case SysButtonSize.icon:
        return 36;
    }
  }

  EdgeInsetsGeometry get _padding {
    if (size == SysButtonSize.icon) return EdgeInsets.zero;
    final h = size == SysButtonSize.sm
        ? 10.0
        : size == SysButtonSize.lg
            ? 16.0
            : 14.0;
    return EdgeInsets.symmetric(horizontal: h);
  }

  Size get _minSize => Size(size == SysButtonSize.icon ? 36 : 0, _height);

  Widget _content() {
    if (child != null) return child!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[leadingIcon!, const SizedBox(width: 8)],
        if (label != null) Text(label!),
        if (trailingIcon != null) ...[const SizedBox(width: 8), trailingIcon!],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final eff = enabled ? onPressed : null;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SysMasterTokens.radiusSm),
    );

    Widget btn;
    switch (variant) {
      case SysButtonVariant.outline:
        btn = OutlinedButton(
          onPressed: eff,
          style: OutlinedButton.styleFrom(
            foregroundColor: cs.onSurface,
            side: BorderSide(color: extra.border),
            minimumSize: _minSize,
            padding: _padding,
            shape: shape,
          ),
          child: _content(),
        );
        break;
      case SysButtonVariant.ghost:
        btn = TextButton(
          onPressed: eff,
          style: TextButton.styleFrom(
            foregroundColor: cs.onSurface,
            minimumSize: _minSize,
            padding: _padding,
            shape: shape,
          ),
          child: _content(),
        );
        break;
      case SysButtonVariant.destructive:
        btn = ElevatedButton(
          onPressed: eff,
          style: ElevatedButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
            elevation: 0,
            minimumSize: _minSize,
            padding: _padding,
            shape: shape,
          ),
          child: _content(),
        );
        break;
      case SysButtonVariant.secondary:
        btn = ElevatedButton(
          onPressed: eff,
          style: ElevatedButton.styleFrom(
            backgroundColor: cs.secondary,
            foregroundColor: cs.onSecondary,
            elevation: 0,
            minimumSize: _minSize,
            padding: _padding,
            shape: shape,
          ),
          child: _content(),
        );
        break;
      case SysButtonVariant.primary:
        btn = ElevatedButton(
          onPressed: eff,
          style: ElevatedButton.styleFrom(
            backgroundColor: cs.primary,
            foregroundColor: cs.onPrimary,
            elevation: 0,
            minimumSize: _minSize,
            padding: _padding,
            shape: shape,
          ),
          child: _content(),
        );
        break;
    }

    if (fullWidth) {
      btn = SizedBox(width: double.infinity, child: btn);
    }
    return btn;
  }
}
