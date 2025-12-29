// 文件名: settings_page.dart
// 版本: 1.0.12
// 更新日期: 2025-12-29
// 作者: Sut
// 描述: SysMaster-Pro 设置页面，包含左侧工具菜单定制和外观设置功能
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../models/settings.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late SettingsProvider _settingsProvider;
  late AppSettings _currentSettings;
  String _activeCategory = 'navigation';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _settingsProvider = Provider.of<SettingsProvider>(context);
    _currentSettings = _settingsProvider.settings;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        elevation: 0,
      ),
      body: Row(
        children: [
          // 左侧分类菜单
          SizedBox(
            width: 240,
            child: Container(
              color: Theme.of(context).colorScheme.surfaceVariant,
              child: ListView(
                children: [
                  _buildCategoryItem('navigation', '导航定制', Icons.menu),
                  _buildCategoryItem('appearance', '外观设置', Icons.color_lens),
                  _buildCategoryItem('behavior', '行为设置', Icons.settings_applications),
                  _buildCategoryItem('performance', '性能设置', Icons.speed),
                  _buildCategoryItem('notifications', '通知设置', Icons.notifications),
                  _buildCategoryItem('logging', '日志设置', Icons.list_alt),
                  _buildCategoryItem('advanced', '高级设置', Icons.tune),
                ],
              ),
            ),
          ),
          // 右侧设置内容
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              child: _buildSettingsContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String id, String title, IconData icon) {
    final isActive = _activeCategory == id;
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: isActive,
      selectedColor: Theme.of(context).colorScheme.primary,
      selectedTileColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
      onTap: () {
        setState(() {
          _activeCategory = id;
        });
      },
    );
  }

  Widget _buildSettingsContent() {
    switch (_activeCategory) {
      case 'navigation':
        return _buildNavigationSettings();
      case 'appearance':
        return _buildAppearanceSettings();
      case 'behavior':
        return _buildBehaviorSettings();
      case 'performance':
        return _buildPerformanceSettings();
      case 'notifications':
        return _buildNotificationSettings();
      case 'logging':
        return _buildLoggingSettings();
      case 'advanced':
        return _buildAdvancedSettings();
      default:
        return _buildNavigationSettings();
    }
  }

  // 导航定制设置
  Widget _buildNavigationSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '左侧工具菜单定制',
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
                  '导航项管理',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                const Text('勾选要显示的导航项，拖动调整顺序'),
                const SizedBox(height: 16),
                _buildNavigationItemsList(),
                const SizedBox(height: 24),
                _buildNavigationActions(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationItemsList() {
    final navigationItems = List<NavigationItem>.from(_currentSettings.navigationItems);
    navigationItems.sort((a, b) => a.order.compareTo(b.order));

    return Container(
      height: 400,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListView.builder(
        itemCount: navigationItems.length,
        itemBuilder: (context, index) {
          final item = navigationItems[index];
          return _buildNavigationItemTile(item, index);
        },
      ),
    );
  }

  Widget _buildNavigationItemTile(NavigationItem item, int index) {
    return ListTile(
      leading: Checkbox(
        value: item.visible,
        onChanged: (value) {
          _updateNavigationItem(item.copyWith(visible: value ?? true));
        },
      ),
      title: Text(item.title),
      trailing: const Icon(Icons.drag_handle),
      onTap: () {
        _updateNavigationItem(item.copyWith(visible: !item.visible));
      },
    );
  }

  Widget _buildNavigationActions() {
    return Row(
      children: [
        ElevatedButton(
          onPressed: () {
            _resetNavigation();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const Text('重置默认'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveNavigation();
          },
          child: const Text('保存设置'),
        ),
      ],
    );
  }

  // 外观设置
  Widget _buildAppearanceSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '外观设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        
        // 主题模式设置
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '主题模式',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildThemeModeOptions(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        
        // 语言设置
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '语言设置',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildLanguageOptions(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        // 操作按钮
        _buildAppearanceActions(),
      ],
    );
  }

  // 构建主题模式选项
  Widget _buildThemeModeOptions() {
    final themeOptions = [
      {'value': 'light', 'label': '浅色模式', 'icon': Icons.wb_sunny_outlined},
      {'value': 'dark', 'label': '深色模式', 'icon': Icons.nightlight_round_outlined},
      {'value': 'system', 'label': '跟随系统', 'icon': Icons.settings_system_daydream_outlined},
    ];

    return Column(
      children: themeOptions.map((option) {
        final isSelected = _currentSettings.themeMode == option['value'];
        return RadioListTile<String>(
          title: Row(
            children: [
              Icon(option['icon'] as IconData),
              const SizedBox(width: 12),
              Text(option['label'] as String),
            ],
          ),
          value: option['value'] as String,
          groupValue: _currentSettings.themeMode,
          onChanged: (value) {
            setState(() {
              _currentSettings = _currentSettings.copyWith(themeMode: value ?? 'system');
            });
          },
          selected: isSelected,
          activeColor: Theme.of(context).colorScheme.primary,
        );
      }).toList(),
    );
  }

  // 构建语言选项
  Widget _buildLanguageOptions() {
    final languageOptions = [
      {'value': 'zh', 'label': '中文', 'icon': Icons.language},
      {'value': 'en', 'label': 'English', 'icon': Icons.language},
    ];

    return Column(
      children: languageOptions.map((option) {
        final isSelected = _currentSettings.language == option['value'];
        return RadioListTile<String>(
          title: Row(
            children: [
              Icon(option['icon'] as IconData),
              const SizedBox(width: 12),
              Text(option['label'] as String),
            ],
          ),
          value: option['value'] as String,
          groupValue: _currentSettings.language,
          onChanged: (value) {
            setState(() {
              _currentSettings = _currentSettings.copyWith(language: value ?? 'zh');
            });
          },
          selected: isSelected,
          activeColor: Theme.of(context).colorScheme.primary,
        );
      }).toList(),
    );
  }

  // 构建外观设置操作按钮
  Widget _buildAppearanceActions() {
    return Row(
      children: [
        ElevatedButton(
          onPressed: () {
            _resetAppearance();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const Text('重置默认'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveAppearance();
          },
          child: const Text('保存设置'),
        ),
      ],
    );
  }

  // 重置外观设置
  void _resetAppearance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置外观设置'),
        content: const Text('确定要将外观设置恢复为默认值吗？'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSettings = _currentSettings.copyWith(
                  themeMode: 'system',
                  language: 'zh',
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // 保存外观设置
  void _saveAppearance() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('外观设置已保存')),
    );
  }

  // 行为设置
  Widget _buildBehaviorSettings() {
    return const Center(
      child: Text('行为设置（开发中）'),
    );
  }

  // 性能设置
  Widget _buildPerformanceSettings() {
    return const Center(
      child: Text('性能设置（开发中）'),
    );
  }

  // 通知设置
  Widget _buildNotificationSettings() {
    return const Center(
      child: Text('通知设置（开发中）'),
    );
  }

  // 日志设置
  Widget _buildLoggingSettings() {
    return const Center(
      child: Text('日志设置（开发中）'),
    );
  }

  // 高级设置
  Widget _buildAdvancedSettings() {
    return const Center(
      child: Text('高级设置（开发中）'),
    );
  }

  // 更新导航项
  void _updateNavigationItem(NavigationItem updatedItem) {
    final updatedItems = _currentSettings.navigationItems.map((item) {
      if (item.id == updatedItem.id) {
        return updatedItem;
      }
      return item;
    }).toList();

    setState(() {
      _currentSettings = _currentSettings.copyWith(navigationItems: updatedItems);
    });
  }

  // 重置导航
  void _resetNavigation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置导航菜单'),
        content: const Text('确定要将导航菜单恢复为默认设置吗？'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSettings = _currentSettings.copyWith(
                  navigationItems: AppSettings.createDefaultNavigationItems(),
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // 保存导航设置
  void _saveNavigation() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('导航设置已保存')),
    );
  }
}
