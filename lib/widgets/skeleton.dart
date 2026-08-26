// lib/widgets/skeleton.dart v1.8.50 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// shadcn/ui 风格骨架屏：取代 loading spinner，避免布局跳动。
///
/// 骨架布局应与真实内容严格一致（卡片级粒度）。装饰性骨架默认 `aria-hidden`。
class SysSkeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry margin;

  const SysSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = 8,
    this.margin = EdgeInsets.zero,
  });

  @override
  State<SysSkeleton> createState() => _SysSkeletonState();
}

class _SysSkeletonState extends State<SysSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _alpha;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _alpha = Tween<double>(begin: 0.4, end: 1).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return AnimatedBuilder(
      animation: _alpha,
      builder: (_, __) => Semantics(
        identifier: 'sys_skeleton',
        child: Container(
          width: widget.width,
          height: widget.height,
          margin: widget.margin,
          decoration: BoxDecoration(
            color: extra.muted.withValues(alpha: _alpha.value),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        ),
      ),
    );
  }
}
