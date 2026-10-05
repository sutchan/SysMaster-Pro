// lib/ui/app_sidebar.dart v1.8.154
// 左侧导航栏（NavigationView 风格），按 UiMode 过滤专家项。

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/app_prefs.dart';
import 'nav_items.dart';

class AppSidebar extends StatelessWidget {
  final bool isDark;
  final List<NavItem> navItems;
  final int selectedIndex;
  final bool isExpert;
  final ValueChanged<int> onSelect;

  const AppSidebar({
    super.key,
    required this.isDark,
    required this.navItems,
    required this.selectedIndex,
    required this.isExpert,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210.0,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        border: Border(
          right: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
        ),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
        itemCount: navItems.length,
        itemBuilder: (context, index) {
          final item = navItems[index];
          if (!isExpert && item.mode == UiMode.expert) {
            return const SizedBox.shrink();
          }

          final isSelected = selectedIndex == index;

          return Container(
            margin: const EdgeInsets.only(bottom: 4.0),
            child: Material(
              color: isSelected ? AppTheme.primaryBlue.withValues(alpha: 0.15) : Colors.transparent,
              borderRadius: BorderRadius.circular(8.0),
              child: InkWell(
                onTap: () => onSelect(index),
                borderRadius: BorderRadius.circular(8.0),
                focusColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    border: isSelected ? Border.all(color: AppTheme.primaryLight.withValues(alpha: 0.4), width: 1.0) : null,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        size: 18.0,
                        color: isSelected ? AppTheme.primaryLight : (isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? (isDark ? Colors.white : AppTheme.primaryBlue) : null,
                          ),
                        ),
                      ),
                      if (item.mode == UiMode.expert)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 1.0),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                          child: const Text('PRO', style: TextStyle(fontSize: 9.0, fontWeight: FontWeight.bold, color: AppTheme.accentIndigo)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
