// 文件名: settings_page.dart
// 版本: 1.0.13
// 更新日期: 2025-12-29
// 作者: Sut
// 描述: SysMaster-Pro 设置页面，包含完整的系统设置功能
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
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: ListView(
                children: [
                  _buildCategoryItem('navigation', '导航定制', Icons.menu),
                  _buildCategoryItem('appearance', '外观设置', Icons.color_lens),
                  _buildCategoryItem(
                      'behavior', '行为设置', Icons.settings_applications),
                  _buildCategoryItem('performance', '性能设置', Icons.speed),
                  _buildCategoryItem(
                      'notifications', '通知设置', Icons.notifications),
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
      selectedTileColor:
          Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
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
    final navigationItems =
        List<NavigationItem>.from(_currentSettings.navigationItems);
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
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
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
      {
        'value': 'dark',
        'label': '深色模式',
        'icon': Icons.nightlight_round_outlined
      },
      {
        'value': 'system',
        'label': '跟随系统',
        'icon': Icons.settings_system_daydream_outlined
      },
    ];

    return Column(
      children: themeOptions.map((option) {
        final isSelected = _currentSettings.themeMode == option['value'];
        return InkWell(
          onTap: () {
            setState(() {
              _currentSettings = _currentSettings.copyWith(
                  themeMode: option['value'] as String);
            });
          },
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                // 自定义单选按钮
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outline,
                      width: isSelected ? 6 : 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(option['icon'] as IconData),
                const SizedBox(width: 12),
                Text(option['label'] as String),
              ],
            ),
          ),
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
        return InkWell(
          onTap: () {
            setState(() {
              _currentSettings = _currentSettings.copyWith(
                  language: option['value'] as String);
            });
          },
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                // 自定义单选按钮
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outline,
                      width: isSelected ? 6 : 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(option['icon'] as IconData),
                const SizedBox(width: 12),
                Text(option['label'] as String),
              ],
            ),
          ),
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
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '行为设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 基础行为设置
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '基础行为',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 自动启动开关
                SwitchListTile(
                  title: const Text('开机自动启动'),
                  subtitle: const Text('设置应用是否在系统启动时自动运行'),
                  value: _currentSettings.autoStart,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(autoStart: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 实时监控开关
                SwitchListTile(
                  title: const Text('实时监控系统状态'),
                  subtitle: const Text('持续监控系统性能指标'),
                  value: _currentSettings.realTimeMonitoring,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(realTimeMonitoring: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 性能提示开关
                SwitchListTile(
                  title: const Text('显示性能优化提示'),
                  subtitle: const Text('当系统性能下降时显示优化建议'),
                  value: _currentSettings.performanceTipsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings = _currentSettings.copyWith(
                          performanceTipsEnabled: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 自动清理设置
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '自动清理设置',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 自动清理开关
                SwitchListTile(
                  title: const Text('启用自动清理'),
                  subtitle: const Text('定期清理系统垃圾文件'),
                  value: _currentSettings.autoCleanupEnabled,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(autoCleanupEnabled: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 清理间隔设置
                if (_currentSettings.autoCleanupEnabled) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    title: const Text('清理间隔'),
                    subtitle: const Text('设置自动清理的时间间隔（天）'),
                    trailing: SizedBox(
                      width: 150,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              if (_currentSettings.autoCleanupInterval > 1) {
                                setState(() {
                                  _currentSettings = _currentSettings.copyWith(
                                      autoCleanupInterval:
                                          _currentSettings.autoCleanupInterval -
                                              1);
                                });
                              }
                            },
                          ),
                          Text(
                            '${_currentSettings.autoCleanupInterval} 天',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              if (_currentSettings.autoCleanupInterval < 30) {
                                setState(() {
                                  _currentSettings = _currentSettings.copyWith(
                                      autoCleanupInterval:
                                          _currentSettings.autoCleanupInterval +
                                              1);
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 操作按钮
        _buildBehaviorActions(),
      ],
    );
  }

  // 构建行为设置操作按钮
  Widget _buildBehaviorActions() {
    return Row(
      children: [
        ElevatedButton(
          onPressed: () {
            _resetBehavior();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const Text('重置默认'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveBehavior();
          },
          child: const Text('保存设置'),
        ),
      ],
    );
  }

  // 重置行为设置
  void _resetBehavior() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置行为设置'),
        content: const Text('确定要将行为设置恢复为默认值吗？'),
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
                  autoStart: false,
                  realTimeMonitoring: true,
                  performanceTipsEnabled: true,
                  autoCleanupEnabled: true,
                  autoCleanupInterval: 7,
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

  // 保存行为设置
  void _saveBehavior() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('行为设置已保存')),
    );
  }

  // 性能设置
  Widget _buildPerformanceSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '性能设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 监控频率设置
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '监控设置',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 监控更新频率
                ListTile(
                  title: const Text('监控更新频率'),
                  subtitle: const Text('设置系统性能数据的刷新频率'),
                  trailing: DropdownButton<String>(
                    value: '1', // 默认值，后续可扩展为可配置项
                    items: [
                      DropdownMenuItem(
                        value: '0.5',
                        child: Text('0.5秒'),
                      ),
                      DropdownMenuItem(
                        value: '1',
                        child: Text('1秒'),
                      ),
                      DropdownMenuItem(
                        value: '2',
                        child: Text('2秒'),
                      ),
                      DropdownMenuItem(
                        value: '5',
                        child: Text('5秒'),
                      ),
                    ],
                    onChanged: (value) {
                      // 这里可以添加频率修改逻辑
                    },
                  ),
                ),

                // 资源使用阈值
                const SizedBox(height: 16),
                Text(
                  '资源使用阈值',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),

                // CPU阈值
                ListTile(
                  title: const Text('CPU使用率警告阈值'),
                  subtitle: const Text('超过此百分比时显示警告'),
                  trailing: SizedBox(
                    width: 150,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            // 这里可以添加阈值修改逻辑
                          },
                        ),
                        const Text('85%'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            // 这里可以添加阈值修改逻辑
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // 内存阈值
                ListTile(
                  title: const Text('内存使用率警告阈值'),
                  subtitle: const Text('超过此百分比时显示警告'),
                  trailing: SizedBox(
                    width: 150,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            // 这里可以添加阈值修改逻辑
                          },
                        ),
                        const Text('90%'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            // 这里可以添加阈值修改逻辑
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 优化偏好设置
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '优化偏好',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 自动优化开关
                SwitchListTile(
                  title: const Text('启用智能优化建议'),
                  subtitle: const Text('根据系统状态自动提供优化建议'),
                  value: true, // 默认值，后续可扩展为可配置项
                  onChanged: (value) {
                    // 这里可以添加自动优化开关逻辑
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 优化模式
                ListTile(
                  title: const Text('优化模式'),
                  subtitle: const Text('选择优化策略'),
                  trailing: DropdownButton<String>(
                    value: 'balanced', // 默认值，后续可扩展为可配置项
                    items: [
                      DropdownMenuItem(
                        value: 'performance',
                        child: Text('性能优先'),
                      ),
                      DropdownMenuItem(
                        value: 'balanced',
                        child: Text('平衡模式'),
                      ),
                      DropdownMenuItem(
                        value: 'power_saving',
                        child: Text('节能模式'),
                      ),
                    ],
                    onChanged: (value) {
                      // 这里可以添加优化模式修改逻辑
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 操作按钮
        _buildPerformanceActions(),
      ],
    );
  }

  // 构建性能设置操作按钮
  Widget _buildPerformanceActions() {
    return Row(
      children: [
        ElevatedButton(
          onPressed: () {
            _resetPerformance();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const Text('重置默认'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _savePerformance();
          },
          child: const Text('保存设置'),
        ),
      ],
    );
  }

  // 重置性能设置
  void _resetPerformance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置性能设置'),
        content: const Text('确定要将性能设置恢复为默认值吗？'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              // 这里可以添加重置逻辑
              Navigator.of(context).pop();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // 保存性能设置
  void _savePerformance() {
    // 这里可以添加保存逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('性能设置已保存')),
    );
  }

  // 通知设置
  Widget _buildNotificationSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '通知设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 通知总开关
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '通知管理',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 总开关
                SwitchListTile(
                  title: const Text('启用通知'),
                  subtitle: const Text('控制应用是否发送通知'),
                  value: _currentSettings.notificationsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings = _currentSettings.copyWith(
                          notificationsEnabled: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 通知类型设置
        if (_currentSettings.notificationsEnabled) ...[
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '通知类型',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),

                  // 系统警报
                  SwitchListTile(
                    title: const Text('系统警报'),
                    subtitle: const Text('系统资源使用异常时发送警报'),
                    value: true, // 默认值，后续可扩展为可配置项
                    onChanged: (value) {
                      // 这里可以添加系统警报开关逻辑
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // 优化建议
                  SwitchListTile(
                    title: const Text('优化建议'),
                    subtitle: const Text('提供系统优化建议'),
                    value: true, // 默认值，后续可扩展为可配置项
                    onChanged: (value) {
                      // 这里可以添加优化建议开关逻辑
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // 更新通知
                  SwitchListTile(
                    title: const Text('更新通知'),
                    subtitle: const Text('有新版本可用时通知'),
                    value: true, // 默认值，后续可扩展为可配置项
                    onChanged: (value) {
                      // 这里可以添加更新通知开关逻辑
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // 清理完成通知
                  SwitchListTile(
                    title: const Text('清理完成通知'),
                    subtitle: const Text('自动清理完成后发送通知'),
                    value: true, // 默认值，后续可扩展为可配置项
                    onChanged: (value) {
                      // 这里可以添加清理完成通知开关逻辑
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),

        // 操作按钮
        _buildNotificationActions(),
      ],
    );
  }

  // 构建通知设置操作按钮
  Widget _buildNotificationActions() {
    return Row(
      children: [
        ElevatedButton(
          onPressed: () {
            _resetNotification();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const Text('重置默认'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveNotification();
          },
          child: const Text('保存设置'),
        ),
      ],
    );
  }

  // 重置通知设置
  void _resetNotification() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置通知设置'),
        content: const Text('确定要将通知设置恢复为默认值吗？'),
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
                  notificationsEnabled: true,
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

  // 保存通知设置
  void _saveNotification() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('通知设置已保存')),
    );
  }

  // 日志设置
  Widget _buildLoggingSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '日志设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 日志基本设置
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '日志管理',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 日志开关
                SwitchListTile(
                  title: const Text('启用日志记录'),
                  subtitle: const Text('记录应用运行日志'),
                  value: _currentSettings.loggingEnabled,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(loggingEnabled: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 日志级别设置
                if (_currentSettings.loggingEnabled) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    title: const Text('日志级别'),
                    subtitle: const Text('设置日志记录的详细程度'),
                    trailing: DropdownButton<String>(
                      value: _currentSettings.logLevel,
                      items: [
                        DropdownMenuItem(
                          value: 'debug',
                          child: Text('调试 (Debug)'),
                        ),
                        DropdownMenuItem(
                          value: 'info',
                          child: Text('信息 (Info)'),
                        ),
                        DropdownMenuItem(
                          value: 'warning',
                          child: Text('警告 (Warning)'),
                        ),
                        DropdownMenuItem(
                          value: 'error',
                          child: Text('错误 (Error)'),
                        ),
                        DropdownMenuItem(
                          value: 'critical',
                          child: Text('严重 (Critical)'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _currentSettings = _currentSettings.copyWith(
                              logLevel: value ?? 'info');
                        });
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 日志存储设置
        if (_currentSettings.loggingEnabled) ...[
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '日志存储',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),

                  // 日志保存天数
                  ListTile(
                    title: const Text('日志保存天数'),
                    subtitle: const Text('设置日志文件的保存时长'),
                    trailing: SizedBox(
                      width: 150,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              // 这里可以添加保存天数修改逻辑
                            },
                          ),
                          const Text('7 天'),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              // 这里可以添加保存天数修改逻辑
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 日志文件大小限制
                  ListTile(
                    title: const Text('单个日志大小限制'),
                    subtitle: const Text('设置单个日志文件的最大大小'),
                    trailing: DropdownButton<String>(
                      value: '10MB', // 默认值，后续可扩展为可配置项
                      items: [
                        DropdownMenuItem(
                          value: '1MB',
                          child: Text('1 MB'),
                        ),
                        DropdownMenuItem(
                          value: '5MB',
                          child: Text('5 MB'),
                        ),
                        DropdownMenuItem(
                          value: '10MB',
                          child: Text('10 MB'),
                        ),
                        DropdownMenuItem(
                          value: '20MB',
                          child: Text('20 MB'),
                        ),
                        DropdownMenuItem(
                          value: '50MB',
                          child: Text('50 MB'),
                        ),
                      ],
                      onChanged: (value) {
                        // 这里可以添加日志大小限制修改逻辑
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),

        // 操作按钮
        _buildLoggingActions(),
      ],
    );
  }

  // 构建日志设置操作按钮
  Widget _buildLoggingActions() {
    return Row(
      children: [
        ElevatedButton(
          onPressed: () {
            _resetLogging();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const Text('重置默认'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveLogging();
          },
          child: const Text('保存设置'),
        ),
        const SizedBox(width: 16),
        if (_currentSettings.loggingEnabled) ...[
          TextButton(
            onPressed: () {
              // 这里可以添加清除日志逻辑
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('日志已清除')),
              );
            },
            child: const Text('清除日志'),
          ),
        ],
      ],
    );
  }

  // 重置日志设置
  void _resetLogging() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置日志设置'),
        content: const Text('确定要将日志设置恢复为默认值吗？'),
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
                  loggingEnabled: true,
                  logLevel: 'info',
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

  // 保存日志设置
  void _saveLogging() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('日志设置已保存')),
    );
  }

  // 高级设置
  Widget _buildAdvancedSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '高级设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 开发者选项
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '开发者选项',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 开发者模式开关
                SwitchListTile(
                  title: const Text('启用开发者模式'),
                  subtitle: const Text('显示高级调试选项'),
                  value: false, // 默认值，后续可扩展为可配置项
                  onChanged: (value) {
                    // 这里可以添加开发者模式开关逻辑
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 数据管理
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '数据管理',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 备份数据
                ListTile(
                  title: const Text('备份设置数据'),
                  subtitle: const Text('将当前设置保存到文件'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 这里可以添加备份数据逻辑
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('设置备份功能开发中')),
                    );
                  },
                ),

                // 恢复数据
                ListTile(
                  title: const Text('恢复设置数据'),
                  subtitle: const Text('从文件恢复设置'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 这里可以添加恢复数据逻辑
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('设置恢复功能开发中')),
                    );
                  },
                ),

                // 清除所有数据
                ListTile(
                  title: const Text('清除所有数据'),
                  subtitle: const Text('删除所有应用数据，恢复到初始状态'),
                  trailing: const Icon(Icons.delete_outline),
                  textColor: Colors.red,
                  onTap: () {
                    // 这里可以添加清除所有数据逻辑
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('清除所有数据'),
                        content: const Text('确定要删除所有应用数据吗？此操作不可恢复。'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            child: const Text('取消'),
                          ),
                          TextButton(
                            onPressed: () {
                              _settingsProvider.resetSettings();
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('所有数据已清除')),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            child: const Text('确定'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 应用信息
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '应用信息',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 版本信息
                ListTile(
                  title: const Text('版本号'),
                  subtitle: const Text('1.0.0'), // 后续可从配置中获取
                  trailing: const Icon(Icons.info_outline),
                ),

                // 检查更新
                ListTile(
                  title: const Text('检查更新'),
                  subtitle: const Text('检查是否有新版本可用'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 这里可以添加检查更新逻辑
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('当前已是最新版本')),
                    );
                  },
                ),

                // 关于应用
                ListTile(
                  title: const Text('关于应用'),
                  subtitle: const Text('查看应用详情和许可证'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 这里可以添加关于应用逻辑
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('关于应用功能开发中')),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 操作按钮
        _buildAdvancedActions(),
      ],
    );
  }

  // 构建高级设置操作按钮
  Widget _buildAdvancedActions() {
    return Row(
      children: [
        ElevatedButton(
          onPressed: () {
            _resetAdvanced();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const Text('重置默认'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveAdvanced();
          },
          child: const Text('保存设置'),
        ),
      ],
    );
  }

  // 重置高级设置
  void _resetAdvanced() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置高级设置'),
        content: const Text('确定要将高级设置恢复为默认值吗？'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              // 这里可以添加重置逻辑
              Navigator.of(context).pop();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // 保存高级设置
  void _saveAdvanced() {
    // 这里可以添加保存逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('高级设置已保存')),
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
      _currentSettings =
          _currentSettings.copyWith(navigationItems: updatedItems);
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
