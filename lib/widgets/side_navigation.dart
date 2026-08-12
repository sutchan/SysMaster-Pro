// lib/widgets/side_navigation.dart v1.6.3
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/theme_utils.dart';
import '../models/settings.dart';
import '../providers/settings_provider.dart';

class SideNavigation extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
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
    final navigationItems = settingsProvider.settings.navigationItems
        .where((item) => item.visible)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    final navWidth = _isCollapsed ? 60.0 : 240.0;

    return Semantics(
      identifier: 'side_navigation',
      child: Container(
        width: navWidth,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardBackgroundColor : Colors.white,
        border: Border(
          right: BorderSide(
            color:
                isDark ? AppTheme.darkBorderColor : AppTheme.lightBorderColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon:
                  Icon(_isCollapsed ? Icons.chevron_right : Icons.chevron_left),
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
                  _buildNavItem(
                    context,
                    i,
                    navigationItems[i],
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
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    NavigationItem item,
  ) {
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
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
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
