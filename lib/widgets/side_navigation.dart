// : side_navigation.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : 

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
      'title': '',
      'index': 0,
    },
    {
      'icon': Icons.show_chart,
      'title': '',
      'index': 1,
    },
    {
      'icon': Icons.manage_search,
      'title': '',
      'index': 2,
    },
    {
      'icon': Icons.memory,
      'title': '',
      'index': 3,
    },
    {
      'icon': Icons.storage,
      'title': '',
      'index': 4,
    },
    {
      'icon': Icons.network_check,
      'title': '',
      'index': 5,
    },
    {
      'icon': Icons.timer,
      'title': '',
      'index': 6,
    },
    {
      'icon': Icons.settings,
      'title': '',
      'index': 7,
    },
    {
      'icon': Icons.file_copy,
      'title': '',
      'index': 8,
    },
    {
      'icon': Icons.history,
      'title': '',
      'index': 9,
    },
    {
      'icon': Icons.settings_applications,
      'title': '',
      'index': 10,
    },
    {
      'icon': Icons.info,
      'title': '',
      'index': 11,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // 
          if (widget.showSideNavOnMobile) _buildSideNav(),
          // 
          Expanded(child: widget.child),
        ],
      ),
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
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2A2A3E).withOpacity(0.8) : Colors.transparent,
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
              color: isSelected ? const Color(0xFF6C63FF) : const Color(0xFFA0A0B0),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? const Color(0xFF6C63FF) : const Color(0xFFA0A0B0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}