// 统一表格组件，对应原型 components.css 的 .table（表头大写/斑马/悬停高亮/行操作）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// 列定义：表头 + 单元格构建函数 + 可选项。
class SysTableColumn<T> {
  final String label;
  final Widget Function(BuildContext, T) cellBuilder;
  final double flex;
  final bool numeric;

  const SysTableColumn(
    this.label, {
    required this.cellBuilder,
    this.flex = 1,
    this.numeric = false,
  });
}

/// shadcn/ui 风格表格：表头大写 + muted 底色、行下边框、悬停高亮、可选行操作按钮。
///
/// 对应原型 `components.css` 的 `.table` / `.table-row-actions`。
///
/// 布局：固定表头 + [Expanded] 内的 [ListView.builder] 懒加载行。
/// 调用方必须将本组件置于有界高度的父级（如 [Expanded]、[SizedBox]）中，
/// 行通过 [rowKey] 提供稳定标识以支持列表复用与状态保留。
class SysTable<T> extends StatelessWidget {
  final List<SysTableColumn<T>> columns;
  final List<T> rows;
  final Widget? Function(BuildContext, T)? rowActions;

  /// 为每行生成稳定 Key（如进程 PID）。
  /// 提供后行元素在排序/刷新时可被框架正确复用，避免状态错乱。
  final Object? Function(T row)? rowKey;
  final EdgeInsetsGeometry padding;
  final double minRowHeight;

  const SysTable({
    super.key,
    required this.columns,
    required this.rows,
    this.rowActions,
    this.rowKey,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.minRowHeight = 48,
  });

  @override
  Widget build(BuildContext context) {
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return Semantics(
      identifier: 'sys_table',
      container: true,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: extra.border),
          borderRadius: BorderRadius.circular(SysMasterTokens.radius),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context),
            Expanded(
              child: rows.isEmpty
                  ? _empty(context)
                  // 懒加载：仅构建可视区域内的行，数百条进程数据不再一次性 build。
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: rows.length,
                      itemBuilder: (context, index) =>
                          _row(context, index, rows[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return Container(
      color: extra.muted.withValues(alpha: 0.5),
      padding: padding,
      child: Row(
        children: [
          for (final col in columns)
            Expanded(
              flex: col.flex.toInt(),
              child: Text(
                col.label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.04,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, int index, T row) {
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final actions = rowActions?.call(context, row);
    final stableKey = rowKey?.call(row);
    return Container(
      key: stableKey != null ? ValueKey(stableKey) : null,
      constraints: BoxConstraints(minHeight: minRowHeight),
      padding: padding,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: extra.border)),
        color: index.isOdd ? extra.muted.withValues(alpha: 0.3) : null,
      ),
      child: Row(
        children: [
          for (final col in columns)
            Expanded(
              flex: col.flex.toInt(),
              child: col.numeric
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: col.cellBuilder(context, row),
                    )
                  : col.cellBuilder(context, row),
            ),
          if (actions != null) ...[const SizedBox(width: 8), actions],
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Text(
          '暂无数据',
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
      ),
    );
  }
}
