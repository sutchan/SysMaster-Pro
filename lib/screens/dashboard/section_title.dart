import 'package:flutter/material.dart';

class DashboardSectionTitle extends StatelessWidget {
  final String text;

  const DashboardSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Text(
      text,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: cs.onSurface,
      ),
    );
  }
}
