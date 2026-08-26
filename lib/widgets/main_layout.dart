// lib/widgets/main_layout.dart v1.8.47
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/widgets/brand_mark.dart';
import 'package:sysmaster_pro/widgets/side_navigation.dart';

class MainLayout extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onItemSelected;
  final Widget child;

  const MainLayout({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.child,
  });

  void _navigateByRoute(BuildContext context, String route) {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    // 按界面模式过滤，与侧边导航/主内容一致
    final navItems = settingsProvider.settings.filteredNavigationItems();

    final index = navItems.indexWhere((item) => item.route == route);
    if (index != -1) {
      onItemSelected(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isExpert = settingsProvider.settings.uiMode == 'expert';
    return Scaffold(
      key: const Key('layout-main'),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SysBrandMark(size: 28, borderRadius: 7),
            const SizedBox(width: 10),
            Text(
              'SysMaster-Pro',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              _navigateByRoute(context, '/settings');
            },
          ),
          // 关于页为专家版专属，简单版下隐藏
          if (isExpert)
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
