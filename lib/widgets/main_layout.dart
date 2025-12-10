/// 文件名: main_layout.dart

/// 版本: 1.0.0

/// 更新日期: 2025-12-05

/// 作者: Sut

/// 描述: SysMaster-Pro 主应用布局组件，包含顶部导航栏、侧边导航栏和主内容区

import 'package:flutter/material.dart';

import 'side_navigation.dart';

import '../utils/theme_utils.dart';

/// 主应用布局组件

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
          // 顶部导航栏，高度60px

          _buildTopNav(context),

          // 主体内容区，包含侧边导航和主内容

          Expanded(
            child: Row(
              children: [
                // 侧边导航栏，宽度240px

                SideNavigation(
                  selectedIndex: selectedIndex,
                  onItemSelected: onItemSelected,
                  showSideNavOnMobile: true,
                  child: Container(),
                ),

                // 主内容区，自适应宽度

                Expanded(
                  child: Container(
                    // 主内容区背景色

                    color: isDark
                        ? AppTheme.darkBackgroundColor
                        : AppTheme.lightBackgroundColor,

                    // 添加内边距16px

                    padding: const EdgeInsets.all(16),

                    child: child,
                  ),
                ),
              ],
            ),
          ),

          // 底部状态栏，高度30px

          _buildBottomStatusBar(context),
        ],
      ),
    );
  }

  /// 构建顶部导航栏

  Widget _buildTopNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      // 顶部导航栏高度60px

      height: 60,

      // 背景色

      color: isDark ? AppTheme.darkBackgroundColor : Colors.white,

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
          // 左侧：应用名称

          Padding(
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

          // 右侧：设置按钮

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // 这里可以添加其他顶部导航按钮

                IconButton(
                  icon: Icon(
                    Icons.settings,
                    color: isDark
                        ? AppTheme.darkSecondaryTextColor
                        : AppTheme.lightSecondaryTextColor,
                  ),
                  onPressed: () {
                    // 切换到设置页面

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

  /// 构建底部状态栏

  Widget _buildBottomStatusBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      // 底部状态栏高度30px

      height: 30,

      // 背景色

      color: isDark ? AppTheme.darkBackgroundColor : Colors.white,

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
          // 左侧：版本信息

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '版本 1.0.0',
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppTheme.darkSecondaryTextColor
                    : AppTheme.lightSecondaryTextColor,
              ),
            ),
          ),

          // 右侧：状态指示器

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // 状态指示器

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
                  '运行中',
                  style: TextStyle(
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
