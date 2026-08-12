// lib/widgets/custom_app_bar.dart v1.6.3
import 'package:flutter/material.dart';

// Custom app bar widget that implements PreferredSizeWidget for use in Scaffold appBar property
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  // The title to display in the app bar
  final String title;
  // Creates a custom app bar widget
  // [title]: The title to display in the app bar
  const CustomAppBar({
    super.key,
    required this.title,
  });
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
