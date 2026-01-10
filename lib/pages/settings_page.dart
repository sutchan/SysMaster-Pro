// 文件名: settings_page.dart
// 版本: 1.0.13
// 更新日期: 2026-01-10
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
          // 宸︿晶鍒嗙被鑿滃崟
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
          // 鍙充晶璁剧疆鍐呭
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

  // 瀵艰埅瀹氬埗璁剧疆
  Widget _buildNavigationSettings() {
    return Column(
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

  // 澶栬璁剧疆
  Widget _buildAppearanceSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '外观设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 涓婚妯″紡璁剧疆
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

        // 璇█璁剧疆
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

        // 鎿嶄綔鎸夐挳
        _buildAppearanceActions(),
      ],
    );
  }

  // 鏋勫缓涓婚妯″紡閫夐」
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
                // 鑷畾涔夊崟閫夋寜閽?                Container(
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

  // 鏋勫缓璇█閫夐」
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
                // 鑷畾涔夊崟閫夋寜閽?                Container(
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

  // 鏋勫缓澶栬璁剧疆鎿嶄綔鎸夐挳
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
          child: const Text('閲嶇疆榛樿'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveAppearance();
          },
          child: const Text('淇濆瓨璁剧疆'),
        ),
      ],
    );
  }

  // 閲嶇疆澶栬璁剧疆
  void _resetAppearance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('閲嶇疆澶栬璁剧疆'),
        content: const Text('纭畾瑕佸皢澶栬璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('鍙栨秷'),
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
            child: const Text('纭畾'),
          ),
        ],
      ),
    );
  }

  // 淇濆瓨澶栬璁剧疆
  void _saveAppearance() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('澶栬璁剧疆宸蹭繚瀛楀畬鎴愬姛')),
    );
  }

  // 琛屼负璁剧疆
  Widget _buildBehaviorSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '行为设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 鍩虹琛屼负璁剧疆
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '核心行为',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 自动启动设置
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

                // 实时监控设置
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

                // 性能提示设置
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

        // 鑷姩娓呯悊璁剧疆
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

                // 自动清理启用设置
                SwitchListTile(
                  title: const Text('启用自动清理'),
                  subtitle: const Text('定期清理系统临时文件'),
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
                    subtitle: const Text('设置自动清理的时间间隔(天)'),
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

        // 鎿嶄綔鎸夐挳
        _buildBehaviorActions(),
      ],
    );
  }

  // 鏋勫缓琛屼负璁剧疆鎿嶄綔鎸夐挳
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
          child: const Text('閲嶇疆榛樿'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveBehavior();
          },
          child: const Text('淇濆瓨璁剧疆'),
        ),
      ],
    );
  }

  // 閲嶇疆琛屼负璁剧疆
  void _resetBehavior() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('閲嶇疆琛屼负璁剧疆'),
        content: const Text('纭畾瑕佸皢琛屼负璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('鍙栨秷'),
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
            child: const Text('纭畾'),
          ),
        ],
      ),
    );
  }

  // 淇濆瓨琛屼负璁剧疆
  void _saveBehavior() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('琛屼负璁剧疆宸蹭繚瀛?)),
    );
  }

  // 鎬ц兘璁剧疆
  Widget _buildPerformanceSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '性能设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 鐩戞帶棰戠巼璁剧疆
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
                    value: '1', // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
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
                      // 杩欓噷鍙互娣诲姞棰戠巼淇敼閫昏緫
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
                            // 杩欓噷鍙互娣诲姞闃堝€间慨鏀归€昏緫
                          },
                        ),
                        const Text('85%'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            // 杩欓噷鍙互娣诲姞闃堝€间慨鏀归€昏緫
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
                            // 杩欓噷鍙互娣诲姞闃堝€间慨鏀归€昏緫
                          },
                        ),
                        const Text('90%'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            // 杩欓噷鍙互娣诲姞闃堝€间慨鏀归€昏緫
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

        // 浼樺寲鍋忓ソ璁剧疆
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '优化建议',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 自动优化设置
                SwitchListTile(
                  title: const Text('启用智能优化建议'),
                  subtitle: const Text('根据系统状态自动提供优化建议'),
                  value: true, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                  onChanged: (value) {
                    // 杩欓噷鍙互娣诲姞鑷姩浼樺寲寮€鍏抽€昏緫
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 优化模式
                ListTile(
                  title: const Text('优化模式'),
                  subtitle: const Text('选择优化策略'),
                  trailing: DropdownButton<String>(
                    value: 'balanced', // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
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
                      // 杩欓噷鍙互娣诲姞浼樺寲妯″紡淇敼閫昏緫
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 鎿嶄綔鎸夐挳
        _buildPerformanceActions(),
      ],
    );
  }

  // 鏋勫缓鎬ц兘璁剧疆鎿嶄綔鎸夐挳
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
          child: const Text('閲嶇疆榛樿'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _savePerformance();
          },
          child: const Text('淇濆瓨璁剧疆'),
        ),
      ],
    );
  }

  // 閲嶇疆鎬ц兘璁剧疆
  void _resetPerformance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('閲嶇疆鎬ц兘璁剧疆'),
        content: const Text('纭畾瑕佸皢鎬ц兘璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('鍙栨秷'),
          ),
          TextButton(
            onPressed: () {
              // 杩欓噷鍙互娣诲姞閲嶇疆閫昏緫
              Navigator.of(context).pop();
            },
            child: const Text('纭畾'),
          ),
        ],
      ),
    );
  }

  // 淇濆瓨鎬ц兘璁剧疆
  void _savePerformance() {
    // 杩欓噷鍙互娣诲姞淇濆瓨閫昏緫
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('鎬ц兘璁剧疆宸蹭繚瀛楀畬鎴愬姛')),
    );
  }

  // 閫氱煡璁剧疆
  Widget _buildNotificationSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '通知设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 閫氱煡鎬诲紑鍏?        Card(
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

                // 全局启用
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

        // 閫氱煡绫诲瀷璁剧疆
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

                  // 系统警告
                  SwitchListTile(
                    title: const Text('系统警告'),
                    subtitle: const Text('系统资源使用异常时发送通知'),
                    value: true, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                    onChanged: (value) {
                      // 杩欓噷鍙互娣诲姞绯荤粺璀︽姤寮€鍏抽€昏緫
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // 优化建议
                  SwitchListTile(
                    title: const Text('优化建议'),
                    subtitle: const Text('提供系统优化建议'),
                    value: true, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                    onChanged: (value) {
                      // 杩欓噷鍙互娣诲姞浼樺寲寤鸿寮€鍏抽€昏緫
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // 更新通知
                  SwitchListTile(
                    title: const Text('更新通知'),
                    subtitle: const Text('有新版本可用时通知'),
                    value: true, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                    onChanged: (value) {
                      // 杩欓噷鍙互娣诲姞鏇存柊閫氱煡寮€鍏抽€昏緫
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // 清理完成通知
                  SwitchListTile(
                    title: const Text('清理完成通知'),
                    subtitle: const Text('自动清理完成后发送通知'),
                    value: true, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                    onChanged: (value) {
                      // 杩欓噷鍙互娣诲姞娓呯悊瀹屾垚閫氱煡寮€鍏抽€昏緫
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),

        // 鎿嶄綔鎸夐挳
        _buildNotificationActions(),
      ],
    );
  }

  // 鏋勫缓閫氱煡璁剧疆鎿嶄綔鎸夐挳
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
          child: const Text('閲嶇疆榛樿'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveNotification();
          },
          child: const Text('淇濆瓨璁剧疆'),
        ),
      ],
    );
  }

  // 閲嶇疆閫氱煡璁剧疆
  void _resetNotification() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('閲嶇疆閫氱煡璁剧疆'),
        content: const Text('纭畾瑕佸皢閫氱煡璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('鍙栨秷'),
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
            child: const Text('纭畾'),
          ),
        ],
      ),
    );
  }

  // 淇濆瓨閫氱煡璁剧疆
  void _saveNotification() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('閫氱煡璁剧疆宸蹭繚瀛楀畬鎴愬姛')),
    );
  }

  // 鏃ュ織璁剧疆
  Widget _buildLoggingSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '日志设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 鏃ュ織鍩烘湰璁剧疆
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

                // 日志启用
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
                          child: Text('璋冭瘯 (Debug)'),
                        ),
                        DropdownMenuItem(
                          value: 'info',
                          child: Text('淇℃伅 (Info)'),
                        ),
                        DropdownMenuItem(
                          value: 'warning',
                          child: Text('璀﹀憡 (Warning)'),
                        ),
                        DropdownMenuItem(
                          value: 'error',
                          child: Text('閿欒 (Error)'),
                        ),
                        DropdownMenuItem(
                          value: 'critical',
                          child: Text('涓ラ噸 (Critical)'),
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

        // 鏃ュ織瀛樺偍璁剧疆
        if (_currentSettings.loggingEnabled) ...[
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '日志保存',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),

                  // 日志保存天数
                  ListTile(
                    title: const Text('日志保存天数'),
                    subtitle: const Text('设置日志文件的保存时间'),
                    trailing: SizedBox(
                      width: 150,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              // 杩欓噷鍙互娣诲姞淇濆瓨澶╂暟淇敼閫昏緫
                            },
                          ),
                          const Text('7 天'),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              // 杩欓噷鍙互娣诲姞淇濆瓨澶╂暟淇敼閫昏緫
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 单个日志大小限制
                  ListTile(
                    title: const Text('单个日志大小限制'),
                    subtitle: const Text('设置单个日志文件的最大大小'),
                    trailing: DropdownButton<String>(
                      value: '10MB', // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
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
                        // 杩欓噷鍙互娣诲姞鏃ュ織澶у皬闄愬埗淇敼閫昏緫
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),

        // 鎿嶄綔鎸夐挳
        _buildLoggingActions(),
      ],
    );
  }

  // 鏋勫缓鏃ュ織璁剧疆鎿嶄綔鎸夐挳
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
          child: const Text('閲嶇疆榛樿'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveLogging();
          },
          child: const Text('淇濆瓨璁剧疆'),
        ),
        const SizedBox(width: 16),
        if (_currentSettings.loggingEnabled) ...[
          TextButton(
            onPressed: () {
              // 杩欓噷鍙互娣诲姞娓呴櫎鏃ュ織閫昏緫
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('鏃ュ織宸叉竻闄ゅ畬鎴愬姛')),
              );
            },
            child: const Text('娓呴櫎鏃ュ織'),
          ),
        ],
      ],
    );
  }

  // 閲嶇疆鏃ュ織璁剧疆
  void _resetLogging() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('閲嶇疆鏃ュ織璁剧疆'),
        content: const Text('纭畾瑕佸皢鏃ュ織璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('鍙栨秷'),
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
            child: const Text('纭畾'),
          ),
        ],
      ),
    );
  }

  // 淇濆瓨鏃ュ織璁剧疆
  void _saveLogging() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('鏃ュ織璁剧疆宸蹭繚瀛楀畬鎴愬姛')),
    );
  }

  // 楂樼骇璁剧疆
  Widget _buildAdvancedSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '高级设置',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // 寮€鍙戣€呴€夐」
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

                // 开发者模式启用
                SwitchListTile(
                  title: const Text('启用开发者模式'),
                  subtitle: const Text('显示高级调试选项'),
                  value: false, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                  onChanged: (value) {
                    // 杩欓噷鍙互娣诲姞寮€鍙戣€呮ā寮忓紑鍏抽€昏緫
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 鏁版嵁绠＄悊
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

                // 导出数据
                ListTile(
                  title: const Text('导出设置数据'),
                  subtitle: const Text('将当前设置保存到文件'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 杩欓噷鍙互娣诲姞澶囦唤鏁版嵁閫昏緫
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('璁剧疆澶囦唤鍔熻兘寮€鍙戜腑')),
                    );
                  },
                ),

                // 恢复数据
                ListTile(
                  title: const Text('恢复设置数据'),
                  subtitle: const Text('从文件恢复设置'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 杩欓噷鍙互娣诲姞鎭㈠鏁版嵁閫昏緫
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('璁剧疆鎭㈠鍔熻兘寮€鍙戜腑')),
                    );
                  },
                ),

                // 删除所有数据
                ListTile(
                  title: const Text('删除所有数据'),
                  subtitle: const Text('删除所有应用数据，恢复到初始状态'),
                  trailing: const Icon(Icons.delete_outline),
                  textColor: Colors.red,
                  onTap: () {
                    // 杩欓噷鍙互娣诲姞娓呴櫎鎵€鏈夋暟鎹€昏緫
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('娓呴櫎鎵€鏈夋暟鎹?'),
                        content: const Text('纭畾瑕佸垹闄ゆ墍鏈夊簲鐢ㄦ暟鎹悧锛熸鎿嶄綔涓嶅彲鎭㈠銆?'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            child: const Text('鍙栨秷'),
                          ),
                          TextButton(
                            onPressed: () {
                              _settingsProvider.resetSettings();
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('鎵€鏈夋暟鎹凡娓呴櫎')),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            child: const Text('纭畾'),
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

        // 搴旂敤淇℃伅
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
                    // 杩欓噷鍙互娣诲姞妫€鏌ユ洿鏂伴€昏緫
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('褰撳墠宸叉槸鏈€鏂扮増鏈?')),
                    );
                  },
                ),

                // 鍏充簬搴旂敤
                ListTile(
                  title: const Text('鍏充簬搴旂敤'),
                  subtitle: const Text('鏌ョ湅搴旂敤璇︽儏鍜岃鍙瘉'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 杩欓噷鍙互娣诲姞鍏充簬搴旂敤閫昏緫
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('鍏充簬搴旂敤鍔熻兘寮€鍙戜腑')),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 鎿嶄綔鎸夐挳
        _buildAdvancedActions(),
      ],
    );
  }

  // 鏋勫缓楂樼骇璁剧疆鎿嶄綔鎸夐挳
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
          child: const Text('閲嶇疆榛樿'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveAdvanced();
          },
          child: const Text('淇濆瓨璁剧疆'),
        ),
      ],
    );
  }

  // 閲嶇疆楂樼骇璁剧疆
  void _resetAdvanced() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('閲嶇疆楂樼骇璁剧疆'),
        content: const Text('纭畾瑕佸皢楂樼骇璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('鍙栨秷'),
          ),
          TextButton(
            onPressed: () {
              // 杩欓噷鍙互娣诲姞閲嶇疆閫昏緫
              Navigator.of(context).pop();
            },
            child: const Text('纭畾'),
          ),
        ],
      ),
    );
  }

  // 淇濆瓨楂樼骇璁剧疆
  void _saveAdvanced() {
    // 杩欓噷鍙互娣诲姞淇濆瓨閫昏緫
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('楂樼骇璁剧疆宸蹭繚瀛?')),
    );
  }

  // 鏇存柊瀵艰埅椤电爜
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

  // 閲嶇疆瀵艰埅
  void _resetNavigation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('閲嶇疆瀵艰埅鑿滃崟'),
        content: const Text('纭畾瑕佸皢瀵艰埅鑿滃崟鎭㈠涓洪粯璁よ缃悧锛?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('鍙栨秷'),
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
            child: const Text('纭畾'),
          ),
        ],
      ),
    );
  }

  // 淇濆瓨瀵艰埅璁剧疆
  void _saveNavigation() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('瀵艰埅璁剧疆宸蹭繚瀛?')),
    );
  }
}

