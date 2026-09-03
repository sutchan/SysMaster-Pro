import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// 仪表盘分区标题：左侧品牌色竖条 + 标题文字，提升分区层级辨识度。
class DashboardSectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const DashboardSectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: cs.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        const Spacer(),
        if (trailing != null) trailing!,
      ],
    );
  }
}
