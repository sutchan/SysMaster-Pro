// 文件名: custom_app_bar.dart
// 版本: 1.0.6
// 更新日期: 2024-01-15
// 作者: Sut
// 描述: 自定义应用栏组件，用于提供统一的应用栏样式和功能
import 'package:flutter/material.dart';

/// 自定义应用栏
///
/// 提供一个统一风格的应用栏组件，为应用提供统一的头部样式和导航功能
/// 实现了 [PreferredSizeWidget] 接口，可以直接作为 [Scaffold] 的 `appBar` 属性使用
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// 搴旂敤鏍囬鏂囨湰
  final String title;

  /// 构造函数
  ///
  /// [title] 是应用栏显示的标题文本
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

