/// 文件名: side_navigation.dart

/// 版本: 1.0.9

/// 更新日期: 2025-12-05

/// 作者: Sut

/// 描述: SysMaster-Pro 侧边导航组件，负责应用程序的导航菜单

import 'package:flutter/material.dart';

import '../utils/theme_utils.dart';

///

class SideNavigation extends StatefulWidget {
  final int selectedIndex;

  final Function(int) onItemSelected;

  final bool showSideNavOnMobile;

  final Widget child;

  const SideNavigation({
    Key? key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.showSideNavOnMobile,
    required this.child,
  }) : super(key: key);

  @override
  State<SideNavigation> createState() => _SideNavigationState();
}

class _SideNavigationState extends State<SideNavigation> {
  //

  final List<Map<String, dynamic>> _navItems = [
    {
      'icon': Icons.dashboard,
      'title': '仪表盘',
      'index': 0,
    },
    {
      'icon': Icons.show_chart,
      'title': '性能监控',
      'index': 1,
    },
    {
      'icon': Icons.manage_search,
      'title': '进程管理',
      'index': 2,
    },
    {
      'icon': Icons.memory,
      'title': '内存优化',
      'index': 3,
    },
    {
      'icon': Icons.storage,
      'title': '磁盘管理',
      'index': 4,
    },
    {
      'icon': Icons.network_check,
      'title': '网络监控',
      'index': 5,
    },
    {
      'icon': Icons.timer,
      'title': '启动管理',
      'index': 6,
    },
    {
      'icon': Icons.settings,
      'title': '系统优化',
      'index': 7,
    },
    {
      'icon': Icons.file_copy,
      'title': '日志查看',
      'index': 8,
    },
    {
      'icon': Icons.history,
      'title': '清理历史',
      'index': 9,
    },
    {
      'icon': Icons.settings_applications,
      'title': '设置',
      'index': 10,
    },
    {
      'icon': Icons.info,
      'title': '关于',
      'index': 11,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        //

        if (widget.showSideNavOnMobile) _buildSideNav(),

        //

        Expanded(child: widget.child),
      ],
    );
  }

  ///

  Widget _buildSideNav() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 240,

      // 根据主题设置背景色

      color: isDark ? AppTheme.darkBackgroundColor : Colors.white,

      // 添加右侧边框

      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color:
                isDark ? AppTheme.darkBorderColor : AppTheme.lightBorderColor,
            width: 1,
          ),
        ),
      ),

      child: ListView.builder(
        itemCount: _navItems.length,
        itemBuilder: (context, index) {
          final item = _navItems[index];

          final isSelected = widget.selectedIndex == item['index'];

          return _buildNavItem(
            icon: item['icon'] as IconData,
            title: item['title'] as String,
            isSelected: isSelected,
            onTap: () => widget.onItemSelected(item['index'] as int),
          );
        },
      ),
    );
  }

  ///

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required bool isSelected,
    required Function() onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,

        // 悬停效果

        onHover: (isHovering) {
          if (!isSelected) {
            // 这里可以添加悬停动画效果
          }
        },

        child: Container(
          // 菜单项高度48px

          height: 48,

          padding: const EdgeInsets.symmetric(horizontal: 20),

          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryColorVariant2 // 选中状态使用主色变体

                : Colors.transparent,
          ),

          child: Row(
            children: [
              Icon(
                icon,

                size: 20, // 图标尺寸20px

                color: isSelected
                    ? Colors.white // 选中状态图标为白色

                    : isDark
                        ? AppTheme.darkSecondaryTextColor
                        : AppTheme.lightSecondaryTextColor,
              ),

              const SizedBox(width: 12), // 文本与图标间距12px

              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected
                      ? Colors.white // 选中状态文本为白色

                      : isDark
                          ? AppTheme.darkTextColor
                          : AppTheme.lightTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
