// 鏂囦欢鍚? main_layout.dart
// 鐗堟湰: 1.0.16
// 鏇存柊鏃ユ湡: 2025-12-29
// 浣滆€? Sut
// 鎻忚堪: SysMaster-Pro 涓诲簲鐢ㄥ竷灞€缁勪欢锛屽寘鍚晶杈瑰鑸拰涓诲唴瀹瑰尯鍩?
import 'package:flutter/material.dart';
import 'side_navigation.dart';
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

