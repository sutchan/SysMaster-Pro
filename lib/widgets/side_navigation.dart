import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/utils/theme_utils.dart';
import 'package:sysmaster_pro/models/settings.dart';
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
  Widget _buildBrand(bool isDark) {
    return Padding(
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
    );
  }

  /// 底部页脚：设置 / 关于（专家版）全局入口。
  Widget _buildFooter(bool isDark, bool isExpert) {
    final borderColor = isDark
        ? AppTheme.darkBorderColor
        : AppTheme.lightBorderColor;
    final iconColor = isDark
        ? AppTheme.darkSecondaryTextColor
        : AppTheme.lightSecondaryTextColor;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: borderColor)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(Icons.settings_outlined, size: 20, color: iconColor),
            tooltip: '应用设置',
            onPressed: () => _navigateByRoute('/settings'),
          ),
          if (isExpert)
            IconButton(
              icon: Icon(Icons.info_outline, size: 20, color: iconColor),
              tooltip: '关于',
              onPressed: () => _navigateByRoute('/about'),
            ),
        ],
      ),
    );
  }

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
    final primary = AppTheme.primaryColor;
    final textColor = isDark ? AppTheme.darkTextColor : AppTheme.primaryColor;
    final idleColor = isDark
        ? AppTheme.darkSecondaryTextColor
        : AppTheme.lightSecondaryTextColor;

    final highlightBg = isSelected
        ? (isDark
              ? AppTheme.primaryColor.withValues(alpha: 0.16)
              : AppTheme.primaryColor.withValues(alpha: 0.10))
        : Colors.transparent;

    return GestureDetector(
      onTap: () => widget.onItemSelected(index),
      child: Semantics(
        identifier: 'nav_item_$index',
        child: Container(
          height: 44,
          margin: EdgeInsets.symmetric(
            horizontal: _isCollapsed ? 8 : 10,
            vertical: 1,
          ),
          decoration: BoxDecoration(
            color: highlightBg,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: EdgeInsets.symmetric(horizontal: _isCollapsed ? 0 : 10),
          child: Row(
            children: [
              if (isSelected) ...[
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(width: _isCollapsed ? 2 : 8),
              ],
              Icon(icon, size: 20, color: isSelected ? primary : idleColor),
              if (!_isCollapsed) const SizedBox(width: 12),
              if (!_isCollapsed)
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isSelected ? textColor : idleColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
