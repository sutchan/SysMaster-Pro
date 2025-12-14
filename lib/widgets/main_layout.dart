// 文件�? main_layout.dart
// 版本: 1.0.10
// 更新日期: 2025-12-14
// 作�? Sut
// 描述: SysMaster-Pro 主应用布局组件，包含顶部导航栏、侧边导航栏和主内容�?import 'package:flutter/material.dart';
import 'side_navigation.dart';
import '../utils/theme_utils.dart';

// 主应用布局组件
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      // 禁用默认的AppBar，使用自定义的顶部导航栏
      appBar: null,
      body: Column(
        children: [
          // 顶部导航�? 高度60px
          _buildTopNav(context),
          // 主体内容�? 包含侧边导航和主内容
          Expanded(
            child: Row(
              children: [
                // 侧边导航�? 宽度240px
                SideNavigation(
                  selectedIndex: selectedIndex,
                  onItemSelected: onItemSelected,
                  showSideNavOnMobile: true,
                  child: Container(),
                ),
                // 主内容区, 自适应宽度
                Expanded(
                  child: Container(
                    // 主内容区背景�?                    color: isDark
                        ? AppTheme.darkBackgroundColor
                        : AppTheme.lightBackgroundColor,
                    // 添加内边�?6px
                    padding: const EdgeInsets.all(16),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
          // 底部状态栏, 高度40px
          _buildBottomStatusBar(context),
        ],
      ),
    );
  }

  // 构建顶部导航�?  Widget _buildTopNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      // 顶部导航栏高�?0px
      height: 60,
      // 背景�?      color: isDark ? AppTheme.darkBackgroundColor : Colors.white,
      // 添加底部边框
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color:
                isDark ? AppTheme.darkBorderColor : AppTheme.lightBorderColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 左侧：应用名�?          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'SysMaster-Pro',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color:
                    isDark ? AppTheme.darkTextColor : AppTheme.lightTextColor,
              ),
            ),
          ),
          // 右侧：用户按�?          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // 杩欓噷鍙互娣诲姞鍏朵粬椤堕儴瀵艰埅鎸夐挳
                IconButton(
                  icon: Icon(
                    Icons.settings,
                    color: isDark
                        ? AppTheme.darkSecondaryTextColor
                        : AppTheme.lightSecondaryTextColor,
                  ),
                  onPressed: () {
                    // 鍒囨崲鍒拌缃板闈
                    onItemSelected(10);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // 构建搴曢儴鐘舵佹�?  Widget _buildBottomStatusBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      // 搴曢儴鐘舵佹爮楂樺害30px
      height: 30,
      // 背景�?      color: isDark ? AppTheme.darkBackgroundColor : Colors.white,
      // 添加顶部边框
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color:
                isDark ? AppTheme.darkBorderColor : AppTheme.lightBorderColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 宸晶锛氱増鏈俊鎭
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '版本: 1.0.0',
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppTheme.darkSecondaryTextColor
                    : AppTheme.lightSecondaryTextColor,
              ),
            ),
          ),
          // 鍙充晶锛氱状态佹寚绀哄櫒
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // 鐘舵佹寚绀哄櫒
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '杩愯涓嶈繍琛�?, // 运行�?                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppTheme.darkSecondaryTextColor
                        : AppTheme.lightSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
