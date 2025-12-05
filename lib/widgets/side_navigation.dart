/// 文件名: side_navigation.dart
/// 版本: 1.0.8
/// 更新日期: 2025-12-01
/// 作者: Sut
/// 描述: SysMaster-Pro 模块

import 'package:flutter/material.dart';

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
    return Container(
      width: 240,
      color: const Color(0xFF1E1E2E),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF2A2A3E).withAlpha(204)
                : Colors.transparent, // 使用withAlpha代替withOpacity
            border: Border(
              left: BorderSide(
                color: isSelected ? const Color(0xFF6C63FF) : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? const Color(0xFF6C63FF)
                    : const Color(0xFFA0A0B0),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected
                      ? const Color(0xFF6C63FF)
                      : const Color(0xFFA0A0B0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
