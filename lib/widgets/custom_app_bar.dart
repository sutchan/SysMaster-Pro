// File: custom_app_bar.dart
// Version: 1.0.6
// Date: 2024-01-15
// Author: Sut
// Description: Custom app bar widget that implements PreferredSizeWidget for use in Scaffold appBar property
import 'package:flutter/material.dart';

/// Custom app bar widget that implements PreferredSizeWidget for use in Scaffold appBar property
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// The title to display in the app bar
  final String title;

  /// Creates a custom app bar widget
  /// [title]: The title to display in the app bar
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


