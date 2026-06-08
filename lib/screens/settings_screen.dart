// lib/screens/settings_screen.dart v1.4.1
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../models/settings.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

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
        title: const Text('Settings'),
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
                  _buildCategoryItem('navigation', 'Navigation', Icons.menu),
                  _buildCategoryItem('appearance', 'Appearance', Icons.color_lens),
                  _buildCategoryItem('behavior', 'Behavior', Icons.settings_applications),
                  _buildCategoryItem('performance', 'Performance', Icons.speed),
                  _buildCategoryItem('notifications', 'Notifications', Icons.notifications),
                  _buildCategoryItem('logging', 'Logging', Icons.list_alt),
                  _buildCategoryItem('advanced', 'Advanced', Icons.tune),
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
          child: const Text('Reset to Default'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveNavigation();
          },
          child: const Text('Save Settings'),
        ),
      ],
    );
  }

  // Appearance settings
  Widget _buildAppearanceSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Appearance Settings',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // Theme mode settings
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme Mode',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildThemeModeOptions(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Language settings
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Language Settings',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildLanguageOptions(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Action buttons
        _buildAppearanceActions(),
      ],
    );
  }

  // Build theme mode options
  Widget _buildThemeModeOptions() {
    final themeOptions = [
      {'value': 'light', 'label': 'Light Mode', 'icon': Icons.wb_sunny_outlined},
      {
        'value': 'dark',
        'label': 'Dark Mode',
        'icon': Icons.nightlight_round_outlined
      },
      {
        'value': 'system',
        'label': 'Follow System',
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

  // Build language options
  Widget _buildLanguageOptions() {
    final languageOptions = [
      {'value': 'zh', 'label': 'Chinese', 'icon': Icons.language},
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

  // Build appearance action buttons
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
          child: const Text('Reset to Default'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveAppearance();
          },
          child: const Text('Save Settings'),
        ),
      ],
    );
  }

  // Reset appearance settings
  void _resetAppearance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Appearance'),
        content: const Text('Are you sure you want to reset appearance settings to default?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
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
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  // Save appearance settings
  void _saveAppearance() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appearance settings saved')),
    );
  }

  // Behavior settings
  Widget _buildBehaviorSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Behavior Settings',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // Core behavior settings
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Core Behavior',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // Auto start settings
                SwitchListTile(
                  title: const Text('Auto Start'),
                  subtitle: const Text('Set whether the app runs automatically on system startup'),
                  value: _currentSettings.autoStart,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(autoStart: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // Real-time monitoring settings
                SwitchListTile(
                  title: const Text('Real-time Monitoring'),
                  subtitle: const Text('Continuously monitor system performance metrics'),
                  value: _currentSettings.realTimeMonitoring,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(realTimeMonitoring: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // Performance tips settings
                SwitchListTile(
                  title: const Text('Show Optimization Tips'),
                  subtitle: const Text('Show optimization suggestions when system performance declines'),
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

        // Auto cleanup settings
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Auto Cleanup Settings',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // Auto cleanup enabled settings
                SwitchListTile(
                  title: const Text('Enable Auto Cleanup'),
                  subtitle: const Text('Regularly clean up system temporary files'),
                  value: _currentSettings.autoCleanupEnabled,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(autoCleanupEnabled: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // Cleanup interval settings
                if (_currentSettings.autoCleanupEnabled) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    title: const Text('Cleanup Interval'),
                    subtitle: const Text('Set the time interval for auto cleanup (days)'),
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
                              '${_currentSettings.autoCleanupInterval} days',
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

        // Action buttons
        _buildBehaviorActions(),
      ],
    );
  }

  // Build behavior settings action buttons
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
          child: const Text('Reset to Default'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveBehavior();
          },
          child: const Text('Save Settings'),
        ),
      ],
    );
  }

  // Reset behavior settings
  void _resetBehavior() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Behavior Settings'),
        content: const Text('Are you sure you want to reset behavior settings to default?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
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
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  // Save behavior settings
  void _saveBehavior() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Behavior settings saved')),
    );
  }

  // Performance settings
  Widget _buildPerformanceSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance Settings',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // Monitoring frequency settings
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monitoring Settings',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // Monitoring update frequency
                ListTile(
                  title: const Text('Monitoring Update Frequency'),
                  subtitle: const Text('Set the refresh rate for system performance data'),
                  trailing: DropdownButton<String>(
                    value: '1', // Default value
                    items: [
                      DropdownMenuItem(
                        value: '0.5',
                        child: Text('0.5s'),
                      ),
                      DropdownMenuItem(
                        value: '1',
                        child: Text('1s'),
                      ),
                      DropdownMenuItem(
                        value: '2',
                        child: Text('2s'),
                      ),
                      DropdownMenuItem(
                        value: '5',
                        child: Text('5s'),
                      ),
                    ],
                    onChanged: (value) {
                      // Frequency modification logic can be added here
                    },
                  ),
                ),

                // Resource usage threshold
                const SizedBox(height: 16),
                Text(
                  'Resource Usage Threshold',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),

                // CPU threshold
                ListTile(
                  title: const Text('CPU Usage Warning Threshold'),
                  subtitle: const Text('Show warning when exceeding this percentage'),
                  trailing: SizedBox(
                    width: 150,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            // Threshold modification logic can be added here
                          },
                        ),
                        const Text('85%'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            // Threshold modification logic can be added here
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // Memory threshold
                ListTile(
                  title: const Text('Memory Usage Warning Threshold'),
                  subtitle: const Text('Show warning when exceeding this percentage'),
                  trailing: SizedBox(
                    width: 150,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            // Threshold modification logic can be added here
                          },
                        ),
                        const Text('90%'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            // Threshold modification logic can be added here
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

        // Optimization suggestions settings
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Optimization Suggestions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // Auto optimization settings
                SwitchListTile(
                  title: const Text('Enable Smart Optimization Suggestions'),
                  subtitle: const Text('Automatically provide optimization suggestions based on system status'),
                  value: true, // Default value
                  onChanged: (value) {
                    // Auto optimization logic can be added here
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // Optimization mode
                ListTile(
                  title: const Text('Optimization Mode'),
                  subtitle: const Text('Select optimization strategy'),
                  trailing: DropdownButton<String>(
                    value: 'balanced',
                    items: [
                      DropdownMenuItem(
                        value: 'performance',
                        child: Text('Performance First'),
                      ),
                      DropdownMenuItem(
                        value: 'balanced',
                        child: Text('Balanced'),
                      ),
                      DropdownMenuItem(
                        value: 'power_saving',
                        child: Text('Power Saving'),
                      ),
                    ],
                    onChanged: (value) {
                      // Optimization mode logic can be added here
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Action buttons
        _buildPerformanceActions(),
      ],
    );
  }

  // Build performance settings action buttons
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
          child: const Text('Reset to Default'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _savePerformance();
          },
          child: const Text('Save Settings'),
        ),
      ],
    );
  }

  // Reset performance settings
  void _resetPerformance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Performance Settings'),
        content: const Text('Are you sure you want to reset performance settings to default?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  // Save performance settings
  void _savePerformance() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Performance settings saved')),
    );
  }

  // Notification settings
  Widget _buildNotificationSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notification Settings',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // Notification main switch
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notification Management',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // Global enable
                SwitchListTile(
                  title: const Text('Enable Notifications'),
                  subtitle: const Text('Control whether the app sends notifications'),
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

        // Notification type settings
        if (_currentSettings.notificationsEnabled) ...[
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notification Types',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),

                  // System warning
                  SwitchListTile(
                    title: const Text('System Warning'),
                    subtitle: const Text('Send notifications when system resource usage is abnormal'),
                    value: true,
                    onChanged: (value) {
                      // System warning logic can be added here
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // Optimization suggestion
                  SwitchListTile(
                    title: const Text('Optimization Suggestions'),
                    subtitle: const Text('Provide system optimization suggestions'),
                    value: true,
                    onChanged: (value) {
                      // Optimization suggestion logic can be added here
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // Update notification
                  SwitchListTile(
                    title: const Text('Update Notification'),
                    subtitle: const Text('Notify when a new version is available'),
                    value: true,
                    onChanged: (value) {
                      // Update notification logic can be added here
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // Cleanup completion notification
                  SwitchListTile(
                    title: const Text('Cleanup Completion Notification'),
                    subtitle: const Text('Send notification after auto cleanup completes'),
                    value: true,
                    onChanged: (value) {
                      // Cleanup completion notification logic can be added here
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),

        // Action buttons
        _buildNotificationActions(),
      ],
    );
  }

  // Build notification settings action buttons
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
          child: const Text('Reset to Default'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveNotification();
          },
          child: const Text('Save Settings'),
        ),
      ],
    );
  }

  // Reset notification settings
  void _resetNotification() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Notification Settings'),
        content: const Text('Are you sure you want to reset notification settings to default?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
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
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  // Save notification settings
  void _saveNotification() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification settings saved')),
    );
  }

  // Logging settings
  Widget _buildLoggingSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Logging Settings',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        // Logging basic settings
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Log Management',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // Logging enable
                SwitchListTile(
                  title: const Text('Enable Logging'),
                  subtitle: const Text('Record application operation logs'),
                  value: _currentSettings.loggingEnabled,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(loggingEnabled: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // Log level settings
                if (_currentSettings.loggingEnabled) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    title: const Text('Log Level'),
                    subtitle: const Text('Set the detail level of log recording'),
                    trailing: DropdownButton<String>(
                      value: _currentSettings.logLevel,
                      items: [
                        DropdownMenuItem(
                          value: 'debug',
                          child: Text('Debug'),
                        ),
                        DropdownMenuItem(
                          value: 'info',
                          child: Text('Info'),
                        ),
                        DropdownMenuItem(
                          value: 'warning',
                          child: Text('Warning'),
                        ),
                        DropdownMenuItem(
                          value: 'error',
                          child: Text('Error'),
                        ),
                        DropdownMenuItem(
                          value: 'critical',
                          child: Text('Critical'),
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

        // Log storage settings
        if (_currentSettings.loggingEnabled) ...[
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Log Storage',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),

                  // Log retention days
                  ListTile(
                    title: const Text('Log Retention Days'),
                    subtitle: const Text('Set how long to keep log files'),
                    trailing: SizedBox(
                      width: 150,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              // Retention days modification logic can be added here
                            },
                          ),
                          const Text('7 days'),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              // Retention days modification logic can be added here
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Individual log size limit
                  ListTile(
                    title: const Text('Individual Log Size Limit'),
                    subtitle: const Text('Set maximum size for a single log file'),
                    trailing: DropdownButton<String>(
                      value: '10MB',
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
                        // Log size limit modification logic can be added here
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),

        // Action buttons
        _buildLoggingActions(),
      ],
    );
  }

  // Build logging settings action buttons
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
          child: const Text('Reset to Default'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveLogging();
          },
          child: const Text('Save Settings'),
        ),
      ],
    );
  }

  // Reset logging settings
  void _resetLogging() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Logging Settings'),
        content: const Text('Are you sure you want to reset logging settings to default?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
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
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  // 保存日志设置
  void _saveLogging() {
    _settingsProvider.updateSettings(_currentSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('日志设置已保存完成')),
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

        // 高级选项
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '高级选项',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 开发者模式
                SwitchListTile(
                  title: const Text('开发者模式'),
                  subtitle: const Text('启用高级开发功能'),
                  value: false, // 默认值，后续可扩展为可选项
                  onChanged: (value) {
                    // 这里可以添加开发者模式开启逻辑
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 数据导出
                ListTile(
                  title: const Text('导出设置'),
                  subtitle: const Text('导出当前设置为配置文件'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    // 这里可以添加导出设置逻辑
                  },
                ),

                // 数据导入
                ListTile(
                  title: const Text('导入设置'),
                  subtitle: const Text('从配置文件导入设置'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    // 这里可以添加导入设置逻辑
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
      const SnackBar(content: Text('高级设置已保存完成')),
    );
  }

  // 更新导航项
  void _updateNavigationItem(NavigationItem item) {
    final updatedItems = _currentSettings.navigationItems.map((existingItem) {
      if (existingItem.id == item.id) {
        return item;
      }
      return existingItem;
    }).toList();

    setState(() {
      _currentSettings = _currentSettings.copyWith(
          navigationItems: updatedItems);
    });
  }

  // 重置导航设置
  void _resetNavigation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置导航设置'),
        content: const Text('确定要将导航设置恢复为默认值吗？'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              // 这里可以添加重置导航逻辑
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
      const SnackBar(content: Text('导航设置已保存完成')),
    );
  }
}
