// 文件名: main_layout.dart
// 版本: 1.0.16
// 更新日期: 2026-01-10 10:30
// 作者: Sut
// 描述: SysMaster-Pro 主应用布局组件，包含侧边导航和主内容区域
import 'package:flutter/material.dart';
import 'side_navigation.dart';
class MainLayout extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final Widget child;
  const MainLayout({
    Key? key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.child,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SysMaster-Pro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              onItemSelected(11);
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              onItemSelected(12);
            },
          ),
        ],
      ),
      body: Row(
        children: [
          SideNavigation(
            selectedIndex: selectedIndex,
            onItemSelected: onItemSelected,
            showSideNavOnMobile: false,
          ),
          Expanded(
            child: child,
          ),
        ],
      ),
    );
  }
}