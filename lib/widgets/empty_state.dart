// lib/widgets/empty_state.dart v1.8.16
// 统一空状态组件，对应原型 .empty-state（图标 + 标题 + 描述 + 可选重置操作）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/buttons/primary_button.dart';

/// shadcn/ui 风格空状态，对应原型组件库中的 `empty-state`：
/// 居中图标 + 标题 + 描述 + 可选操作按钮。
///
/// 取代各 screen 中散落的 `Center(Text('暂无…'))`，保证视觉与语义统一。
class SysEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double iconSize;
  final EdgeInsetsGeometry padding;

  const SysEmptyState({
    super.key,
    this.icon = Icons.search_off,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.iconSize = 42,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return Semantics(
      identifier: 'sys_empty_state',
      container: true,
      child: Center(
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: iconSize * 2,
                height: iconSize * 2,
                decoration: BoxDecoration(
                  color: extra.muted,
                  borderRadius:
                      BorderRadius.circular(SysMasterTokens.radiusLg),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: iconSize, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    description!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                SysButton(
                  label: actionLabel,
                  variant: SysButtonVariant.outline,
                  size: SysButtonSize.sm,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
