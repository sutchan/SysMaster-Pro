// lib/widgets/card.dart v1.8.50 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// shadcn/ui 风格卡片：0 阴影 + 1px 描边 + token 圆角；可选 hover 抬升、可点击。
///
/// 取代旧 [CardWidget]，并向下兼容其构造参数。
class SysCard extends StatefulWidget {
  final String? title;
  final Widget? icon;
  final Widget child;
  final List<Widget>? actions;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final bool hoverable;
  final VoidCallback? onTap;

  const SysCard({
    super.key,
    this.title,
    this.icon,
    required this.child,
    this.actions,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.hoverable = false,
    this.onTap,
  });

  @override
  State<SysCard> createState() => _SysCardState();
}

class _SysCardState extends State<SysCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final radius = BorderRadius.circular(SysMasterTokens.radius);

    final inner = Semantics(
      identifier: 'sys_card_inner',
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: radius,
          border: Border.all(color: extra.border),
          boxShadow: widget.hoverable && _hover
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        padding: widget.padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.title != null) ...[
              _header(context),
              const SizedBox(height: 12),
            ],
            widget.child,
            if (widget.actions != null && widget.actions!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: widget.actions!,
              ),
            ],
          ],
        ),
      ),
    );

    Widget result = inner;
    if (widget.hoverable) {
      result = MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AnimatedContainer(
          duration: SysMasterTokens.hover,
          transform: _hover
              ? Matrix4.translationValues(0, -2, 0)
              : Matrix4.identity(),
          child: inner,
        ),
      );
    }
    if (widget.onTap != null) {
      result = InkWell(
        onTap: widget.onTap,
        borderRadius: radius,
        child: result,
      );
    }
    if (widget.margin != null) {
      result = Padding(padding: widget.margin!, child: result);
    }
    return result;
  }

  Widget _header(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        if (widget.icon != null) ...[widget.icon!, const SizedBox(width: 8)],
        Text(
          widget.title!,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
      ],
    );
  }
}
