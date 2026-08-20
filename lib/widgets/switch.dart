// lib/widgets/switch.dart v1.8.9 (shadcn/ui)
import 'package:flutter/material.dart';

/// shadcn/ui 风格开关：令牌驱动（active 取 primary），并补 `role="switch"` 语义。
///
/// 启动项 / 设置项的二元启停优先使用此组件。
class SysSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final bool enabled;

  const SysSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: semanticLabel,
      toggled: value,
      child: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeThumbColor: cs.primary,
        activeTrackColor: cs.primary,
        inactiveThumbColor: cs.onSurfaceVariant,
        inactiveTrackColor: cs.surfaceContainerHighest,
      ),
    );
  }
}
