// 锟侥硷拷锟斤拷: custom_app_bar.dart
// 锟芥本: 1.0.6
// 锟斤拷锟斤拷锟斤拷锟斤拷: 2024-01-15
// 锟斤拷锟斤拷: Sut
// 锟斤拷锟斤拷: 锟皆讹拷锟斤拷应锟斤拷锟斤拷锟斤拷锟斤拷锟斤拷峁┩骋伙拷锟接︼拷贸锟斤拷蚨ゲ锟斤拷锟斤拷锟斤拷锟?
import 'package:flutter/material.dart';

/// 锟皆讹拷锟斤拷应锟斤拷锟斤拷
///
/// 锟斤拷锟斤拷一锟斤拷锟斤拷锟斤拷锟斤拷应锟矫筹拷锟斤拷锟斤拷锟结供统一锟斤拷酆凸锟斤拷艿锟斤拷远锟斤拷锟接︼拷锟斤拷锟斤拷锟?/// 锟斤拷实锟斤拷锟斤拷 [PreferredSizeWidget] 锟接口ｏ拷锟皆憋拷锟斤拷锟街憋拷锟斤拷锟斤拷锟?[Scaffold] 锟斤拷 `appBar` 锟斤拷锟皆★拷
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// 应锟斤拷锟斤拷锟侥憋拷锟斤拷
  final String title;

  /// 锟斤拷锟届函锟斤拷
  ///
  /// [title] 锟斤拷应锟斤拷锟斤拷锟斤拷示锟斤拷锟侥憋拷锟斤拷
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
