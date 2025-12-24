// 文件: side_navigation.dart

// 版本: 1.0.11

// 更新日期: 2025-12-22

// 作者: Sut

// 描述: 侧边导航组件，提供应用程序的主要导航功能



import 'package:flutter/material.dart';

import '../utils/theme_utils.dart';



// 侧边导航组件

class SideNavigation extends StatelessWidget {

  // 当前选中的导航项索引

  final int selectedIndex;

  // 导航项选中回调

  final Function(int) onItemSelected;

  // 是否在手机上显示侧边导航

  final bool showSideNavOnMobile;



  const SideNavigation({

    super.key,

    required this.selectedIndex,

    required this.onItemSelected,

    required this.showSideNavOnMobile,

  });



  @override

  Widget build(BuildContext context) {

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(

      // 侧边导航栏宽度240px

      width: 240,

      // 背景色和边框合并到decoration中

      decoration: BoxDecoration(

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

          // 导航菜单列表

          Expanded(

            child: ListView(

              padding: EdgeInsets.zero,

              children: [

                // 仪表盘

                _buildNavItem(

                  context,

                  0,

                  '仪表盘',

                  Icons.dashboard,

                  'dashboard',

                ),

                // 性能监控

                _buildNavItem(

                  context,

                  1,

                  '性能监控',

                  Icons.bar_chart,

                  'performance',

                ),

                // 内存优化

                _buildNavItem(

                  context,

                  2,

                  '内存优化',

                  Icons.memory,

                  'memory',

                ),

                // 磁盘管理

                _buildNavItem(

                  context,

                  3,

                  '磁盘管理',

                  Icons.storage,

                  'disk',

                ),

                // 网络监控

                _buildNavItem(

                  context,

                  4,

                  '网络监控',

                  Icons.network_check,

                  'network',

                ),

                // 进程管理

                _buildNavItem(

                  context,

                  5,

                  '进程管理',

                  Icons.sync,

                  'process',

                ),

                // 启动管理

                _buildNavItem(

                  context,

                  6,

                  '启动管理',

                  Icons.arrow_right_alt,

                  'startup',

                ),

                // 系统优化

                _buildNavItem(

                  context,

                  7,

                  '系统优化',

                  Icons.auto_fix_high,

                  'optimization',

                ),

                // 性能优化

                _buildNavItem(

                  context,

                  8,

                  '性能优化',

                  Icons.build,

                  'performance_optimizer',

                ),

                // 清理历史

                _buildNavItem(

                  context,

                  9,

                  '清理历史',

                  Icons.history,

                  'history',

                ),

                // 日志查看

                _buildNavItem(

                  context,

                  10,

                  '日志查看',

                  Icons.description,

                  'logs',

                ),

                // 设置

                _buildNavItem(

                  context,

                  11,

                  '设置',

                  Icons.settings,

                  'settings',

                ),

                // 关于

                _buildNavItem(

                  context,

                  12,

                  '关于',

                  Icons.info,

                  'about',

                ),

              ],

            ),

          ),

        ],

      ),

    );

  }



  // 构建导航项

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

        // 导航项高度48px

        height: 48,

        // 选中状态背景色

        color: isSelected

            ? (isDark

                ? AppTheme.primaryColor.withAlpha(51)

                : AppTheme.primaryColor.withAlpha(25))

            : Colors.transparent,

        // 内边距

        padding: const EdgeInsets.symmetric(horizontal: 16),

        child: Row(

          children: [

            // 图标

            Icon(

              icon,

              size: 20,

              color: isSelected

                  ? (isDark ? AppTheme.darkTextColor : AppTheme.primaryColor)

                  : (isDark

                      ? AppTheme.darkSecondaryTextColor

                      : AppTheme.lightSecondaryTextColor),

            ),

            // 间隙

            const SizedBox(width: 12),

            // 标题

            Text(

              title,

              style: TextStyle(

                fontSize: 14,

                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,

                color: isSelected

                    ? (isDark ? AppTheme.darkTextColor : AppTheme.primaryColor)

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

