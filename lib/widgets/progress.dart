// lib/widgets/progress.dart v4.0 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// shadcn/ui 风格进度条：高度 8px、pill 圆角、轨道取 muted、填充取 primary。
///
/// [value] 为 null 时呈现 indeterminate（左右循环）。
class SysProgress extends StatelessWidget {
  final double? value; // 0..1；null = 不确定
  final Color? color;

  const SysProgress({super.key, this.value, this.color});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return SizedBox(
      height: 8,
      child: LinearProgressIndicator(
        value: value,
        backgroundColor: extra.muted,
        valueColor: AlwaysStoppedAnimation<Color>(color ?? cs.primary),
        borderRadius: BorderRadius.circular(SysMasterTokens.radiusFull),
      ),
    );
  }
}
