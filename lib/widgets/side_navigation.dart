// 鏂囦欢: side_navigation.dart
// 鐗堟湰: 1.0.12
// 鏇存柊鏃ユ湡: 2025-12-27
// 浣滆€? Sut
// 鎻忚堪: 渚ц竟瀵艰埅缁勪欢锛屾彁渚涘簲鐢ㄧ▼搴忕殑涓昏瀵艰埅鍔熻兘
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../utils/theme_utils.dart';
import '../models/settings.dart';

// 渚ц竟瀵艰埅缁勪欢
class SideNavigation extends StatefulWidget {
  // 褰撳墠閫変腑鐨勫鑸」绱㈠紩
  final int selectedIndex;
  // 瀵艰埅椤归€変腑鍥炶皟
  final Function(int) onItemSelected;
  // 鏄惁鍦ㄦ墜鏈轰笂鏄剧ず渚ц竟瀵艰埅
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
  // 鎶樺彔鐘舵€?  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final appSettings = settingsProvider.settings;
    // 杩囨护鍙鐨勫鑸」骞舵寜椤哄簭鎺掑簭
    List<NavigationItem> navigationItems = appSettings.navigationItems
        .where((item) => item.visible)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    // 渚ц竟瀵艰埅鏍忓搴︼紝鎶樺彔鏃?0px锛屽睍寮€鏃?40px
    final navWidth = _isCollapsed ? 60.0 : 240.0;

    return Container(
      // 渚ц竟瀵艰埅鏍忓搴?      width: navWidth,
      // 鑳屾櫙鑹插拰杈规鍚堝苟鍒癲ecoration涓?      decoration: BoxDecoration(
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
          // 鎶樺彔鎸夐挳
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
              tooltip: _isCollapsed ? '灞曞紑鑿滃崟' : '鎶樺彔鑿滃崟',
            ),
          ),
          // 瀵艰埅鑿滃崟鍒楄〃
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // 鍔ㄦ€佺敓鎴愬鑸」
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

  // 鏍规嵁璺敱鑾峰彇鍥炬爣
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

  // 鏋勫缓瀵艰埅椤?  Widget _buildNavItem(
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
        // 瀵艰埅椤归珮搴?8px
        height: 48,
        // 閫変腑鐘舵€佽儗鏅壊
        color: isSelected
            ? (isDark
                ? AppTheme.primaryColor.withAlpha(51)
                : AppTheme.primaryColor.withAlpha(25))
            : Colors.transparent,
        // 鍐呰竟璺?        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // 鍥炬爣
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? (isDark ? AppTheme.darkTextColor : AppTheme.primaryColor)
                  : (isDark
                      ? AppTheme.darkSecondaryTextColor
                      : AppTheme.lightSecondaryTextColor),
            ),
            // 闂撮殭
            if (!_isCollapsed) const SizedBox(width: 12),
            // 鏍囬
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

