// lib/widgets/badge.dart v1.8.9 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// 徽章语义色，与原型 .badge-default/-primary/-success/-warning/-destructive/-info 对齐
enum SysBadgeVariant {
  neutral,
  primary,
  success,
  warning,
  destructive,
  info,
  critical,
}

/// shadcn/ui 风格徽章：底色 12% 透明度、文字同色、25% 描边、胶囊圆角。
class SysBadge extends StatelessWidget {
  final String label;
  final SysBadgeVariant variant;
  final Widget? leading;

  const SysBadge({
    super.key,
    required this.label,
    this.variant = SysBadgeVariant.neutral,
    this.leading,
  });

  Color _color(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    switch (variant) {
      case SysBadgeVariant.primary:
        return cs.primary;
      case SysBadgeVariant.success:
        return extra.success;
      case SysBadgeVariant.warning:
        return extra.warning;
      case SysBadgeVariant.destructive:
        return cs.error;
      case SysBadgeVariant.info:
        return extra.info;
      case SysBadgeVariant.critical:
        return cs.error;
      case SysBadgeVariant.neutral:
        return cs.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    return Semantics(
      container: true,
      label: label,
      identifier: 'sys_badge',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          border: Border.all(color: color.withValues(alpha: 0.25)),
          borderRadius: BorderRadius.circular(SysMasterTokens.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 4)],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
