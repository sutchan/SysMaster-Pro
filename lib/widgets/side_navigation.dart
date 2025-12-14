/ 文件鍚? side_navigation.dart
// 版本: 1.0.8
// 更新日期: 2025-12-12
// 作者? Sut
// 描述: 渚ц竟瀵艰埅组件锛屾彁渚涘簲鐢ㄧ▼搴忕殑涓昏瀵艰埅鍔熻兘

import 'package:flutter/material.dart';
import '../utils/theme_utils.dart';

// 渚ц竟瀵艰埅组件
class SideNavigation extends StatelessWidget {
  // 褰撳墠閫変腑鐨勫鑸」绱㈠紩
  final int selectedIndex;
  // 瀵艰埅椤归€変腑鍥炶皟
  final Function(int) onItemSelected;
  // 鏄惁鍦ㄧЩ鍔ㄨ澶囦笂鏄剧ず渚ц竟瀵艰埅
  final bool showSideNavOnMobile;
  // 瀛愮粍浠?
  final Widget child;

  const SideNavigation({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.showSideNavOnMobile,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      // 渚ц竟瀵艰埅鏍忓搴?40px
      width: 240,
      // 鑳屾櫙鑹?
      color: isDark ? AppTheme.darkCardBackgroundColor : Colors.white,
      // 娣诲姞鍙充晶杈规
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: isDark ? AppTheme.darkBorderColor : AppTheme.lightBorderColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 瀵艰埅椤瑰垪琛?
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // 浠〃鐩?
                _buildNavItem(
                  context, 0, '浠〃鐩?, Icons.dashboard, 'dashboard',
                ),
                // 性能监控
                _buildNavItem(
                  context, 1, '性能监控', Icons.bar_chart, 'performance',
                ),
                // 内存优化
                _buildNavItem(
                  context, 2, '内存优化', Icons.memory, 'memory',
                ),
                // 磁盘绠＄悊
                _buildNavItem(
                  context, 3, '磁盘绠＄悊', Icons.storage, 'disk',
                ),
                // 网络监控
                _buildNavItem(
                  context, 4, '网络监控', Icons.network_check, 'network',
                ),
                // 进程绠＄悊
                _buildNavItem(
                  context, 5, '进程绠＄悊', Icons.sync, 'process',
                ),
                // 启动椤圭鐞?
                _buildNavItem(
                  context, 6, '启动椤圭鐞?, Icons.arrow_right_alt, 'startup',
                ),
                // 系统优化
                _buildNavItem(
                  context, 7, '系统优化', Icons.auto_fix_high, 'optimization',
                ),
                // 清理历史
                _buildNavItem(
                  context, 8, '清理历史', Icons.history, 'history',
                ),
                // 鏃ュ織鏌ョ湅器
                _buildNavItem(
                  context, 9, '鏃ュ織鏌ョ湅器, Icons.description, 'logs',
                ),
                // 设置
                _buildNavItem(
                  context, 10, '设置', Icons.settings, 'settings',
                ),
                // 鍏充簬
                _buildNavItem(
                  context, 11, '鍏充簬', Icons.info, 'about',
                ),
              ],
            ),
          ),
          // 瀛愮粍浠?
          child,
        ],
      ),
    );
  }

  // 构建瀵艰埅椤?
  Widget _buildNavItem(
    BuildContext context,
    int index,
    String title,
    IconData icon,
    String route,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onItemSelected(index),
      child: Container(
        // 瀵艰埅椤归珮搴?8px
        height: 48,
        // 閫変腑鐘舵€佽儗鏅壊
        color: isSelected
            ? isDark
                ? AppTheme.primaryColor.withAlpha(51)
                : AppTheme.primaryColor.withAlpha(25)
            : Colors.transparent,
        // 鍐呰竟璺?
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // 鍥炬爣
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? isDark
                      ? AppTheme.darkTextColor
                      : AppTheme.primaryColor
                  : isDark
                      ? AppTheme.darkSecondaryTextColor
                      : AppTheme.lightSecondaryTextColor,
            ),
            // 闂磋窛
            const SizedBox(width: 12),
            // 鏍囬
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? isDark
                        ? AppTheme.darkTextColor
                        : AppTheme.primaryColor
                    : isDark
                        ? AppTheme.darkSecondaryTextColor
                        : AppTheme.lightSecondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
