// lib/widgets/side_navigation.dart v1.4.0
import 'package:flutter/material.dart';
import '../utils/theme_utils.dart';
import '../models/settings.dart';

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
    List<NavigationItem> navigationItems = [
      NavigationItem(id: 'dashboard', title: 'Dashboard', icon: 'dashboard', route: '/dashboard', order: 1, visible: true),
      NavigationItem(id: 'system-info', title: 'System Info', icon: 'computer', route: '/system-info', order: 2, visible: true),
      NavigationItem(id: 'memory-optimizer', title: 'Memory Optimizer', icon: 'memory', route: '/memory-optimizer', order: 3, visible: true),
      NavigationItem(id: 'disk-analyzer', title: 'Disk Analyzer', icon: 'storage', route: '/disk-analyzer', order: 4, visible: true),
      NavigationItem(id: 'c-drive-cleaner', title: 'C Drive Cleaner', icon: 'cleaning_services', route: '/c-drive-cleaner', order: 5, visible: true),
      NavigationItem(id: 'process-manager', title: 'Process Manager', icon: 'process', route: '/process-manager', order: 6, visible: true),
      NavigationItem(id: 'system-cleanup', title: 'System Cleanup', icon: 'cleaning_services', route: '/system-cleanup', order: 7, visible: true),
      NavigationItem(id: 'network-monitor', title: 'Network Monitor', icon: 'network', route: '/network-monitor', order: 8, visible: true),
      NavigationItem(id: 'system-optimization', title: 'System Optimization', icon: 'tune', route: '/system-optimization', order: 9, visible: true),
    ];

    final navWidth = _isCollapsed ? 60.0 : 240.0;

    return Container(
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
                    navigationItems[i].title,
                    _getIconForRoute(navigationItems[i].route),
                    navigationItems[i].route,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForRoute(String route) {
    switch (route) {
      case '/dashboard':
        return Icons.dashboard;
      case '/performance-monitor':
        return Icons.bar_chart;
      case '/process-manager':
        return Icons.sync;
      case '/memory-optimizer':
        return Icons.memory;
      case '/disk-management':
        return Icons.storage;
      case '/network-monitor':
        return Icons.network_check;
      case '/startup-manager':
        return Icons.arrow_right_alt;
      case '/system-optimization':
        return Icons.auto_fix_high;
      case '/performance-optimizer':
        return Icons.build;
      case '/cleanup-history':
        return Icons.history;
      case '/c-drive-cleaner':
        return Icons.cleaning_services;
      case '/log-viewer':
        return Icons.description;
      case '/settings':
        return Icons.settings;
      case '/about':
        return Icons.info;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    String title,
    IconData icon,
    String route,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = widget.selectedIndex == index;
    return GestureDetector(
      onTap: () => widget.onItemSelected(index),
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
                title,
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
    );
  }
}
