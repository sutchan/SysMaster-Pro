// 设置屏左侧分类侧栏（纯展示组件，状态由上层持有）。
import 'package:flutter/material.dart';

class SettingsSidebar extends StatelessWidget {
  const SettingsSidebar({
    super.key,
    required this.activeCategory,
    required this.onSelect,
  });

  final String activeCategory;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: ListView(
        children: [
          _item(context, 'navigation', 'Navigation', Icons.menu),
          _item(context, 'appearance', 'Appearance', Icons.color_lens),
          _item(
            context,
            'behavior',
            'Behavior',
            Icons.settings_applications,
          ),
          _item(context, 'performance', 'Performance', Icons.speed),
          _item(
            context,
            'notifications',
            'Notifications',
            Icons.notifications,
          ),
          _item(context, 'logging', 'Logging', Icons.list_alt),
          _item(context, 'advanced', 'Advanced', Icons.tune),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, String id, String title, IconData icon) {
    final isActive = activeCategory == id;
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: isActive,
      selectedColor: scheme.primary,
      selectedTileColor: scheme.primary.withValues(alpha: 0.1),
      onTap: () => onSelect(id),
    );
  }
}