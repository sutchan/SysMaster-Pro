// lib/widgets/side_navigation.dart v1.8.50
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/utils/theme_utils.dart';
import 'package:sysmaster_pro/models/settings.dart';
import 'package:sysmaster_pro/models/app_settings.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/widgets/brand_mark.dart';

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

    final navWidth = _isCollapsed ? 60.0 : 240.0;

    return Semantics(
      identifier: 'side_navigation',
      child: Container(
        width: navWidth,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCardBackgroundColor : Colors.white,
          border: Border(
            right: BorderSide(
              color: isDark
                  ? AppTheme.darkBorderColor
                  : AppTheme.lightBorderColor,
              width: 1,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 品牌渐变 logo（对应原型 .brand-mark），折叠时仅显示方块
            Padding(
              padding: EdgeInsets.only(
                left: _isCollapsed ? 14 : 12,
                top: 8,
                bottom: 4,
                right: 8,
              ),
              child: Row(
                children: [
                  const SysBrandMark(),
                  if (!_isCollapsed) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'SysMaster-Pro',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppTheme.darkTextColor
                                  : AppTheme.primaryColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '系统优化与性能管理',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isDark
                                  ? AppTheme.darkSecondaryTextColor
                                  : AppTheme.lightSecondaryTextColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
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
                  for (int i = 0; i < navigationItems.length; i++)
                    ..._buildNavEntry(
                      context,
                      i,
                      navigationItems[i],
                      navigationItems,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
      default:
        return Icons.help_outline;
    }
  }

  /// 构建导航项；当分组变化（或首项）时在其前方插入分组标题，对齐原型侧栏分组。
  List<Widget> _buildNavEntry(
    BuildContext context,
    int index,
    NavigationItem item,
    List<NavigationItem> navigationItems,
  ) {
    final widgets = <Widget>[];
    final isFirst = index == 0;
    final prevGroup = isFirst ? null : navigationItems[index - 1].group;
    if (item.group != null && item.group != prevGroup) {
      widgets.add(_buildGroupHeader(context, item.group!, isFirst));
    }
    widgets.add(_buildNavItem(context, index, item));
    return widgets;
  }

  /// 分组标题（大写、弱化色），对应原型侧栏分组文案。
  Widget _buildGroupHeader(BuildContext context, String group, bool isFirst) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = AppSettings.navigationGroupLabels[group] ?? group;
    return Semantics(
      identifier: 'nav_group_$group',
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, isFirst ? 8 : 14, 16, 6),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.06,
            color: isDark
                ? AppTheme.darkSecondaryTextColor
                : AppTheme.lightSecondaryTextColor,
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, NavigationItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = widget.selectedIndex == index;
    final icon = _getIconForRoute(item.icon);
    return GestureDetector(
      onTap: () => widget.onItemSelected(index),
      child: Semantics(
        identifier: 'nav_item_$index',
        child: Container(
          height: 48,
          color: isSelected
              ? (isDark
                    ? AppTheme.primaryColor.withAlpha(51)
                    : AppTheme.primaryColor.withAlpha(25))
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? (isDark ? AppTheme.darkTextColor : AppTheme.primaryColor)
                    : (isDark
                          ? AppTheme.darkSecondaryTextColor
                          : AppTheme.lightSecondaryTextColor),
              ),
              if (!_isCollapsed) const SizedBox(width: 12),
              if (!_isCollapsed)
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: isSelected
                        ? (isDark
                              ? AppTheme.darkTextColor
                              : AppTheme.primaryColor)
                        : (isDark
                              ? AppTheme.darkSecondaryTextColor
                              : AppTheme.lightSecondaryTextColor),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
