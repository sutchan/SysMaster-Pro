// lib/widgets/alert.dart v1.8.16
// 四色提示横幅组件，对应原型 .alert（info / warning / destructive / success）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// 提示横幅语义色，与原型 alert 的 info / warning / destructive / success 对齐。
enum SysAlertVariant { info, warning, destructive, success }

/// shadcn/ui 风格提示横幅：10% 底色 + 语义描边 + 图标 + 文本，可带可选操作。
///
/// 对应原型组件库 `提示 · Alerts` 的四色样式。
class SysAlert extends StatelessWidget {
  final SysAlertVariant variant;
  final String title;
  final String? description;
  final Widget? icon;
  final Widget? action;

  const SysAlert({
    super.key,
    this.variant = SysAlertVariant.info,
    required this.title,
    this.description,
    this.icon,
    this.action,
  });

  IconData get _defaultIcon => switch (variant) {
        SysAlertVariant.info => Icons.info_outline,
        SysAlertVariant.warning => Icons.warning_amber_rounded,
        SysAlertVariant.destructive => Icons.error_outline,
        SysAlertVariant.success => Icons.check_circle_outline,
      };

  Color _color(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return switch (variant) {
      SysAlertVariant.info => extra.info,
      SysAlertVariant.warning => extra.warning,
      SysAlertVariant.destructive => cs.error,
      SysAlertVariant.success => extra.success,
    };
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final color = _color(context);
    return Semantics(
      identifier: 'sys_alert',
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          border: Border.all(color: extra.border),
          borderRadius: BorderRadius.circular(SysMasterTokens.radius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              identifier: 'sys_alert_icon',
              child: icon != null
                  ? SizedBox(width: 16, height: 16, child: icon)
                  : Icon(_defaultIcon, size: 16, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: cs.onSurface,
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      description!,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: 8),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
