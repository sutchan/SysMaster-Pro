// 文件: card_widget.dart
// 版本: 1.0.10
// 更新日期: 2025-12-18
// 作者: Sut
// 描述: SysMaster-Pro 卡片组件，用于显示各种信息和数据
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
      // 卡片背景色
      color: isDark
          ? AppTheme.darkCardBackgroundColor
          : AppTheme.lightCardBackgroundColor,
      // 圆角8px
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      // 阴影
      elevation: elevation,
      child: Container(
        // 内边距16px
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 卡片标题
            _buildCardHeader(context),
            // 卡片内容
            child,
            // 卡片操作
            if (actions != null && actions!.isNotEmpty) _buildCardActions(),
          ],
        ),
      ),
    );
  }

  // 构建卡片标题
  Widget _buildCardHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 标题和图标
          Row(
            children: [
              // 卡片图标
              if (icon != null) ...[
                icon!,
                const SizedBox(width: 8),
              ],
              // 卡片标题，字体大小20px，字重500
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
          // 卡片操作按钮
          if (actions != null && actions!.isNotEmpty) ...[
            Row(
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }

  // 构建卡片操作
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
