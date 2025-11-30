// :? custom_app_bar.dart
// : 1.0.6
// : 2024-01-15
// : Sut
// : ?import 'package:flutter/material.dart';

/// 
///
/// 
/// ?[PreferredSizeWidget] ?[Scaffold] ?`appBar` ?class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// ?  final String title;

  /// ?  ///
  /// [title] ?  const CustomAppBar({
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


