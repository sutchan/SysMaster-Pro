// 文件: side_navigation.dart
// 版本: 1.0.12
// 更新日期: 2026-01-10 12:00
// 作者: Sut
// 描述: 侧边导航组件，提供应用程序的主要导航功能
import 'package:flutter/material.dart';
import '../utils/theme_utils.dart';
import '../models/settings.dart';

// 侧边导航组件
class SideNavigation extends StatefulWidget {
  // 当前选中的导航项索引
  final int selectedIndex;
  // 导航项选中回调
  final Function(int) onItemSelected;
  // 是否在手机上显示侧边导航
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
  // 折叠状态
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // 默认导航项列表
    List<NavigationItem> navigationItems = [
      NavigationItem(id: 'dashboard', title: '仪表盘', icon: 'dashboard', route: '/dashboard', order: 1, visible: true),
      NavigationItem(id: 'system-info', title: '系统信息', icon: 'computer', route: '/system-info', order: 2, visible: true),
      NavigationItem(id: 'memory-optimizer', title: '内存优化', icon: 'memory', route: '/memory-optimizer', order: 3, visible: true),
      NavigationItem(id: 'disk-analyzer', title: '磁盘分析', icon: 'storage', route: '/disk-analyzer', order: 4, visible: true),
      NavigationItem(id: 'c-drive-cleaner', title: 'C盘清理', icon: 'cleaning_services', route: '/c-drive-cleaner', order: 5, visible: true),
      NavigationItem(id: 'process-manager', title: '进程管理', icon: 'process', route: '/process-manager', order: 6, visible: true),
      NavigationItem(id: 'system-cleanup', title: '系统清理', icon: 'cleaning_services', route: '/system-cleanup', order: 7, visible: true),
      NavigationItem(id: 'network-monitor', title: '网络监控', icon: 'network', route: '/network-monitor', order: 8, visible: true),
      NavigationItem(id: 'system-optimization', title: '系统优化', icon: 'tune', route: '/system-optimization', order: 9, visible: true),
    ];

    // 侧边导航栏宽度，折叠时60px，展开时240px
    final navWidth = _isCollapsed ? 60.0 : 240.0;

    return Container(
      // 侧边导航栏宽度
      width: navWidth,
      // 背景色和边框合并到decoration中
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
          // 折叠按钮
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
              tooltip: _isCollapsed ? '展开菜单' : '折叠菜单',
            ),
          ),
          // 导航菜单列表
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // 动态生成导航项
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

  // 根据路由获取图标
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

  // 构建导航项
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
        // 导航项高度48px
        height: 48,
        // 选中状态背景色
        color: isSelected
            ? (isDark
                ? AppTheme.primaryColor.withAlpha(51)
                : AppTheme.primaryColor.withAlpha(25))
            : Colors.transparent,
        // 内边距
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // 图标
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? (isDark ? AppTheme.darkTextColor : AppTheme.primaryColor)
                  : (isDark
                      ? AppTheme.darkSecondaryTextColor
                      : AppTheme.lightSecondaryTextColor),
            ),
            // 间距
            if (!_isCollapsed) const SizedBox(width: 12),
            // 标题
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
