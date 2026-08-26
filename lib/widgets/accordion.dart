// lib/widgets/accordion.dart v1.8.50 (shadcn/ui)
import 'package:flutter/material.dart';

/// shadcn/ui 风格折叠面板：箭头旋转、内容区可访问（ExpansionTile 自带 aria-expanded）。
///
/// 用于优化项明细、日志详情、清理类别分组。
class SysAccordionItem extends StatelessWidget {
  final String title;
  final Widget content;
  final bool initiallyExpanded;
  final Widget? leading;

  const SysAccordionItem({
    super.key,
    required this.title,
    required this.content,
    this.initiallyExpanded = false,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      identifier: 'sys_accordion_item',
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: cs.outlineVariant),
          borderRadius: BorderRadius.circular(10.4),
        ),
        margin: const EdgeInsets.only(bottom: 8),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: initiallyExpanded,
            leading: leading,
            title: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            tilePadding: const EdgeInsets.symmetric(horizontal: 12),
            childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            shape: const Border(),
            collapsedShape: const Border(),
            children: [content],
          ),
        ),
      ),
    );
  }
}
