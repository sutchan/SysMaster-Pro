// lib/screens/settings/navigation_settings.dart v1.6.3
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/models/settings.dart';

typedef UpdateNavigationItemCallback = void Function(NavigationItem item);
typedef SaveCallback = void Function();

class NavigationSettings extends StatelessWidget {
  final List<NavigationItem> navigationItems;
  final UpdateNavigationItemCallback onUpdateItem;
  final SaveCallback onSave;
  final SaveCallback onReset;

  const NavigationSettings({
    super.key,
    required this.navigationItems,
    required this.onUpdateItem,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('settings-navigation'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '左侧工具栏定制',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '导航菜单配置',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                const Text('选择要显示的菜单项，拖拽调整排序'),
                const SizedBox(height: 16),
                _buildNavigationItemsList(context),
                const SizedBox(height: 24),
                _buildNavigationActions(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationItemsList(BuildContext context) {
    final items = List<NavigationItem>.from(navigationItems);
    items.sort((a, b) => a.order.compareTo(b.order));

    return Semantics(
      identifier: 'navigation_items_list',
      child: Container(
        height: 400,
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _buildNavigationItemTile(context, item);
        },
      ),
      ),
    );
  }

  Widget _buildNavigationItemTile(BuildContext context, NavigationItem item) {
    return ListTile(
      leading: Checkbox(
        value: item.visible,
        onChanged: (value) {
          onUpdateItem(item.copyWith(visible: value ?? true));
        },
      ),
      title: Text(item.title),
      trailing: const Icon(Icons.drag_handle),
      onTap: () {
        onUpdateItem(item.copyWith(visible: !item.visible));
      },
    );
  }

  Widget _buildNavigationActions(BuildContext context) {
    return Row(
      children: [
        SysButton(
          onPressed: onReset,
          label: 'Reset to Default',
          variant: SysButtonVariant.ghost,
        ),
        const SizedBox(width: 16),
        SysButton(
          onPressed: onSave,
          label: 'Save Settings',
        ),
      ],
    );
  }
}
