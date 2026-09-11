import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/utils/theme_utils.dart';
import 'package:sysmaster_pro/models/settings.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/widgets/brand_mark.dart';

part 'side_navigation_chrome.dart';
part 'side_navigation_items.dart';


class SideNavigation extends StatefulWidget {
  final int selectedIndex;
  final void Function(int) onItemSelected;
  final bool showSideNavOnMobile;
  const SideNavigation({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.showSideNavOnMobile,
  });

  @override
  State<SideNavigation> createState() => _SideNavigationState();
}

class _SideNavigationState extends State<SideNavigation> {
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settingsProvider = Provider.of<SettingsProvider>(context);
    // 按界面模式过滤导航项：简单版仅显示核心功能，专家版显示全部
    final navigationItems = settingsProvider.settings.filteredNavigationItems();
    final isExpert = settingsProvider.settings.uiMode == 'expert';

    final navWidth = _isCollapsed ? 60.0 : 240.0;
    final borderColor = isDark
        ? AppTheme.darkBorderColor
        : AppTheme.lightBorderColor;

    return Semantics(
      identifier: 'side_navigation',
      child: Container(
        width: navWidth,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCardBackgroundColor : Colors.white,
          border: Border(right: BorderSide(color: borderColor, width: 1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBrand(isDark),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: Icon(
                  _isCollapsed ? Icons.chevron_right : Icons.chevron_left,
                ),
                onPressed: () {
                  setState(() {
                    _isCollapsed = !_isCollapsed;
                  });
                },
                tooltip: _isCollapsed ? 'Expand Menu' : 'Collapse Menu',
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // 分组标题去重：同一分组仅在首次出现时渲染标题，
                  // 避免简单模式下过滤后分组不连续导致标题重复。
                  for (final (i, item) in navigationItems.indexed)
                    ..._buildNavEntry(context, i, item, navigationItems),
                ],
              ),
            ),
            _buildFooter(isDark, isExpert),
          ],
        ),
      ),
    );
  }

  /// 品牌区：logo + 名称 + 副标题；折叠时仅显示 logo。

  void _navigateByRoute(String route) {
    final navItems = Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).settings.filteredNavigationItems();
    final index = navItems.indexWhere((item) => item.route == route);
    if (index != -1) widget.onItemSelected(index);
  }

  IconData _getIconForRoute(String iconName) {
    switch (iconName) {
      case 'dashboard':
        return Icons.dashboard;
      case 'monitoring':
        return Icons.bar_chart;
      case 'process':
        return Icons.sync;
      case 'memory':
        return Icons.memory;
      case 'disk':
        return Icons.storage;
      case 'network':
        return Icons.network_check;
      case 'startup':
        return Icons.arrow_right_alt;
      case 'system':
        return Icons.auto_fix_high;
      case 'performance':
        return Icons.build;
      case 'history':
        return Icons.history;
      case 'cleaning_services':
        return Icons.cleaning_services;
      case 'log':
        return Icons.description;
      case 'settings':
        return Icons.settings;
      case 'about':
        return Icons.info;
      case 'widgets':
        return Icons.widgets;
      case 'calendar':
        return Icons.calendar_month;
      case 'wrench':
        return Icons.build;
      case 'info':
        return Icons.info_outline;
      default:
        return Icons.help_outline;
    }
  }

  /// 构建导航项；分组变化（或首项）时在其前方插入分组标题。
  /// 同一分组去重，仅首次出现时渲染标题。
  List<Widget> _buildNavEntry(
    BuildContext context,
    int index,
    NavigationItem item,
    List<NavigationItem> navigationItems,
  ) {
    final widgets = <Widget>[];
    final prevGroup = index == 0 ? null : navigationItems[index - 1].group;
    if (item.group != null && item.group != prevGroup) {
      // 仅当该分组尚未出现过时才渲染标题（修复简单模式分组重复）
      final alreadyRendered = navigationItems
          .take(index)
          .any((e) => e.group == item.group);
      if (!alreadyRendered) {
        widgets.add(_buildGroupHeader(context, item.group!, index == 0));
      }
    }
    widgets.add(_buildNavItem(context, index, item));
    return widgets;
  }

}
