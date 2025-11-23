/// 文件名: custom_app_bar.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 自定义应用栏组件，提供统一的应用程序顶部导航栏

import 'package:flutter/material.dart';

/// 自定义应用栏
///
/// 这是一个用于在应用程序中提供统一外观和功能的自定义应用栏。
/// 它实现了 [PreferredSizeWidget] 接口，以便可以直接用作 [Scaffold] 的 `appBar` 属性。
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// 应用栏的标题
  final String title;

  /// 构造函数
  ///
  /// [title] 是应用栏显示的文本。
  const CustomAppBar({
    Key? key,
    required this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      centerTitle: true,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
