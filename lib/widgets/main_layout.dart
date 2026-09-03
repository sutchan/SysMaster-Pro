import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/side_navigation.dart';

/// 主布局：左侧导航 + 右侧内容区。
///
/// 说明：各功能页自带 Scaffold/AppBar（含页面级标题与操作按钮），
/// 因此本布局不再叠加全局 AppBar，避免出现「双标题栏」重复堆叠的问题。
/// 设置 / 关于等全局入口已移至侧边栏底部页脚（见 [SideNavigation]）。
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('layout-main'),
      body: Row(
        children: [
          SideNavigation(
            selectedIndex: selectedIndex,
            onItemSelected: onItemSelected,
            showSideNavOnMobile: false,
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
