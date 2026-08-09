// lib/widgets/card_widget.dart v4.0 (delegates to SysCard)
import 'package:flutter/material.dart';
import 'card.dart';

/// 卡片组件（向后兼容 v1.5.0 构造参数）。
///
/// v4.0 起内部委托给 [SysCard]，自动获得 shadcn/ui 令牌样式
/// （0 阴影 + 1px 描边 + token 圆角），无需调用方改动。
class CardWidget extends StatelessWidget {
  final String title;
  final Widget? icon;
  final Widget child;
  final List<Widget>? actions;
  final EdgeInsets padding;
  final double borderRadius; // 保留以兼容旧 API（SysCard 使用 token 圆角）
  final double elevation; // 保留以兼容旧 API（shadcn 以描边替代阴影）

  const CardWidget({
    super.key,
    required this.title,
    this.icon,
    required this.child,
    this.actions,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 8,
    this.elevation = 2,
  });

  @override
  Widget build(BuildContext context) => SysCard(
        title: title,
        icon: icon,
        actions: actions,
        padding: padding,
        child: child,
      );
}
