// lib/screens/component_showcase_screen.dart v1.8.50
// 组件库 screen：对齐原型「组件库」侧栏项，集中展示 SysMaster 现有 shadcn/ui 组件。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';

class ComponentShowcaseScreen extends StatelessWidget {
  const ComponentShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.componentShowcase),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        key: const Key('screen-component-showcase'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle('按钮'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SysButton(label: '主要', variant: SysButtonVariant.primary),
                SysButton(label: '次要', variant: SysButtonVariant.secondary),
                SysButton(label: '描边', variant: SysButtonVariant.outline),
                SysButton(label: '幽灵', variant: SysButtonVariant.ghost),
                SysButton(label: '危险', variant: SysButtonVariant.destructive),
                SysButton(
                  leadingIcon: const Icon(Icons.add),
                  label: '新建',
                  variant: SysButtonVariant.outline,
                ),
                SysButton(
                  size: SysButtonSize.icon,
                  leadingIcon: const Icon(Icons.delete),
                  variant: SysButtonVariant.destructive,
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 24),
            const _SectionTitle('徽章'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [
                SysBadge(label: '默认', variant: SysBadgeVariant.neutral),
                SysBadge(label: '主要', variant: SysBadgeVariant.primary),
                SysBadge(label: '成功', variant: SysBadgeVariant.success),
                SysBadge(label: '警告', variant: SysBadgeVariant.warning),
                SysBadge(label: '危险', variant: SysBadgeVariant.destructive),
                SysBadge(label: '信息', variant: SysBadgeVariant.info),
                SysBadge(label: '严重', variant: SysBadgeVariant.critical),
              ],
            ),
            const SizedBox(height: 24),
            const _SectionTitle('提示'),
            SysAlert(
              variant: SysAlertVariant.info,
              title: '信息提示',
              description: '这是一条普通信息提示。',
            ),
            const SizedBox(height: 12),
            SysAlert(
              variant: SysAlertVariant.success,
              title: '成功提示',
              description: '操作已成功完成。',
            ),
            const SizedBox(height: 12),
            SysAlert(
              variant: SysAlertVariant.warning,
              title: '警告提示',
              description: '磁盘空间即将不足。',
            ),
            const SizedBox(height: 12),
            SysAlert(
              variant: SysAlertVariant.destructive,
              title: '危险提示',
              description: '系统检测到异常进程。',
            ),
            const SizedBox(height: 24),
            const _SectionTitle('进度'),
            SysProgress(value: 0.72),
            const SizedBox(height: 12),
            SysProgress(value: 0.45, color: extra.warning),
            const SizedBox(height: 24),
            const _SectionTitle('卡片'),
            SysCard(
              title: '示例卡片',
              icon: const Icon(Icons.star),
              actions: [
                SysButton(
                  label: '操作',
                  size: SysButtonSize.sm,
                  variant: SysButtonVariant.outline,
                ),
              ],
              child: Text(
                'SysMaster 组件库基于 shadcn/ui 令牌构建，统一由 sysmaster_widgets.dart 导出。',
                style: TextStyle(color: extra.mutedForeground),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionTitle('折叠面板'),
            SysAccordionItem(
              title: '优化项明细',
              initiallyExpanded: true,
              content: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('折叠面板用于展示可展开/收起的明细内容，如优化项说明、日志详情、清理类别分组。'),
              ),
            ),
            SysAccordionItem(
              title: '日志详情',
              content: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('点击标题栏可展开或收起内容区，箭头随状态旋转。'),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionTitle('空状态'),
            SysEmptyState(
              icon: Icons.inbox,
              title: '暂无数据',
              description: '当前分类下还没有任何记录。',
              actionLabel: '刷新',
              onAction: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
      ),
    );
  }
}
