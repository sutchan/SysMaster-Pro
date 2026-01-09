// 鏂囦欢: card_widget.dart
// 鐗堟湰: 1.0.10
// 鏇存柊鏃ユ湡: 2025-12-18
// 浣滆€? Sut
// 鎻忚堪: SysMaster-Pro 鍗＄墖缁勪欢锛岀敤浜庢樉绀哄悇绉嶄俊鎭拰鏁版嵁
import 'package:flutter/material.dart';
import '../utils/theme_utils.dart';

// 鍗＄墖缁勪欢
class CardWidget extends StatelessWidget {
  final String title;
  final Widget? icon;
  final Widget child;
  final List<Widget>? actions;
  final EdgeInsets padding;
  final double borderRadius;
  final double elevation;

  const CardWidget({
    Key? key,
    required this.title,
    this.icon,
    required this.child,
    this.actions,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 8,
    this.elevation = 2,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      // 鍗＄墖鑳屾櫙鑹?
      color: isDark
          ? AppTheme.darkCardBackgroundColor
          : AppTheme.lightCardBackgroundColor,
      // 鍦嗚8px
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      // 闃村奖
      elevation: elevation,
      child: Container(
        // 鍐呰竟璺?6px
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 鍗＄墖鏍囬
            _buildCardHeader(context),
            // 鍗＄墖鍐呭
            child,
            // 鍗＄墖鎿嶄綔
            if (actions != null && actions!.isNotEmpty) _buildCardActions(),
          ],
        ),
      ),
    );
  }

  // 鏋勫缓鍗＄墖鏍囬
  Widget _buildCardHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 鏍囬鍜屽浘鏍?
          Row(
            children: [
              // 鍗＄墖鍥炬爣
              if (icon != null) ...[
                icon!,
                const SizedBox(width: 8),
              ],
              // 鍗＄墖鏍囬锛屽瓧浣撳ぇ灏?0px锛屽瓧閲?00
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color:
                      isDark ? AppTheme.darkTextColor : AppTheme.lightTextColor,
                ),
              ),
            ],
          ),
          // 鍗＄墖鎿嶄綔鎸夐挳
          if (actions != null && actions!.isNotEmpty) ...[
            Row(
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }

  // 鏋勫缓鍗＄墖鎿嶄綔
  Widget _buildCardActions() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: actions!,
      ),
    );
  }
}

