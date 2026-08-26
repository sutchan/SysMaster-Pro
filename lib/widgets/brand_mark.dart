// lib/widgets/brand_mark.dart v1.8.16
// 品牌渐变方块 logo，对应原型 .brand-mark（135° 品牌渐变 + 阴影）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// 品牌渐变 Logo 方块，对应原型 `tokens.css` 的 `.brand-mark`：
/// 32px 圆角方块 + 135° 品牌渐变 + 品牌色阴影，用于侧栏 / 顶栏顶部。
class SysBrandMark extends StatelessWidget {
  final double size;
  final double borderRadius;
  final Widget? child;

  const SysBrandMark({
    super.key,
    this.size = 32,
    this.borderRadius = 8,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final icon = child ??
        Icon(
          Icons.auto_awesome,
          size: size * 0.55,
          color: Colors.white,
        );
    return Semantics(
      identifier: 'sys_brand_mark',
      label: 'SysMaster-Pro',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: extra.brandGradient,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: extra.brand.withValues(alpha: 0.45),
              blurRadius: size * 0.6,
              offset: Offset(0, size * 0.25),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: icon,
      ),
    );
  }
}
