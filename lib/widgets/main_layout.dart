// lib/widgets/main_layout.dart v1.4.1
import 'package:flutter/material.dart';
import 'side_navigation.dart';
class MainLayout extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final Widget child;
  const MainLayout({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.child,
  });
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