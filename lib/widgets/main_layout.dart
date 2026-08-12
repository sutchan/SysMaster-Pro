// lib/widgets/main_layout.dart v1.6.3
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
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

  void _navigateByRoute(BuildContext context, String route) {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final navItems = settingsProvider.settings.navigationItems
        .where((item) => item.visible)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    final index = navItems.indexWhere((item) => item.route == route);
    if (index != -1) {
      onItemSelected(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('layout-main'),
      appBar: AppBar(
        title: const Text('SysMaster-Pro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              _navigateByRoute(context, '/settings');
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: () {
              _navigateByRoute(context, '/about');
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
