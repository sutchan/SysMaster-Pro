/ 文件鍚? card_widget.dart
// 版本: 1.0.0
// 更新日期: 2025-12-05
// 作者? Sut
// 描述: SysMaster-Pro 卡片组件锛岀敤浜庡睍绀哄悇绉嶄俊鎭拰数据
import 'package:flutter/material.dart';
import '../utils/theme_utils.dart';
// 卡片组件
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
      // 卡片鑳屾櫙鑹?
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
            // 卡片鏍囬鍖?
            _buildCardHeader(context),
            // 卡片鍐呭鍖?
            child,
            // 卡片鎿嶄綔鍖?
            if (actions != null && actions!.isNotEmpty) _buildCardActions(),
          ],
        ),
      ),
    );
  }
  // 构建卡片鏍囬鍖?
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
              // 卡片鍥炬爣
              if (icon != null) ...[
                icon!,
                const SizedBox(width: 8),
              ],
              // 卡片鏍囬锛屽瓧浣撳ぇ灏?0px锛屽瓧閲?00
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
          // 卡片鎿嶄綔鎸夐挳
          if (actions != null && actions!.isNotEmpty) ...[
            Row(
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }
  // 构建卡片鎿嶄綔鍖?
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
