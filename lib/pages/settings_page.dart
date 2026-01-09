// 鏂囦欢鍚? settings_page.dart
// 鐗堟湰: 1.0.13
// 鏇存柊鏃ユ湡: 2025-12-29
// 浣滆€? Sut
// 鎻忚堪: SysMaster-Pro 璁剧疆椤甸潰锛屽寘鍚畬鏁寸殑绯荤粺璁剧疆鍔熻兘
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
        title: const Text('璁剧疆'),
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
                  _buildCategoryItem('navigation', '瀵艰埅瀹氬埗', Icons.menu),
                  _buildCategoryItem('appearance', '澶栬璁剧疆', Icons.color_lens),
                  _buildCategoryItem(
                      'behavior', '琛屼负璁剧疆', Icons.settings_applications),
                  _buildCategoryItem('performance', '鎬ц兘璁剧疆', Icons.speed),
                  _buildCategoryItem(
                      'notifications', '閫氱煡璁剧疆', Icons.notifications),
                  _buildCategoryItem('logging', '鏃ュ織璁剧疆', Icons.list_alt),
                  _buildCategoryItem('advanced', '楂樼骇璁剧疆', Icons.tune),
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
          '宸︿晶宸ュ叿鑿滃崟瀹氬埗',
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
                  '瀵艰埅椤圭鐞?,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                const Text('鍕鹃€夎鏄剧ず鐨勫鑸」锛屾嫋鍔ㄨ皟鏁撮『搴?),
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
          child: const Text('閲嶇疆榛樿'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () {
            _saveNavigation();
          },
          child: const Text('淇濆瓨璁剧疆'),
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
          '澶栬璁剧疆',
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
                  '涓婚妯″紡',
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
                  '璇█璁剧疆',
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
      {'value': 'light', 'label': '娴呰壊妯″紡', 'icon': Icons.wb_sunny_outlined},
      {
        'value': 'dark',
        'label': '娣辫壊妯″紡',
        'icon': Icons.nightlight_round_outlined
      },
      {
        'value': 'system',
        'label': '璺熼殢绯荤粺',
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
      {'value': 'zh', 'label': '涓枃', 'icon': Icons.language},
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
        content: const Text('纭畾瑕佸皢澶栬璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?),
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
      const SnackBar(content: Text('澶栬璁剧疆宸蹭繚瀛?)),
    );
  }

  // 琛屼负璁剧疆
  Widget _buildBehaviorSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '琛屼负璁剧疆',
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
                  '鍩虹琛屼负',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 鑷姩鍚姩寮€鍏?                SwitchListTile(
                  title: const Text('寮€鏈鸿嚜鍔ㄥ惎鍔?),
                  subtitle: const Text('璁剧疆搴旂敤鏄惁鍦ㄧ郴缁熷惎鍔ㄦ椂鑷姩杩愯'),
                  value: _currentSettings.autoStart,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(autoStart: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 瀹炴椂鐩戞帶寮€鍏?                SwitchListTile(
                  title: const Text('瀹炴椂鐩戞帶绯荤粺鐘舵€?),
                  subtitle: const Text('鎸佺画鐩戞帶绯荤粺鎬ц兘鎸囨爣'),
                  value: _currentSettings.realTimeMonitoring,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(realTimeMonitoring: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 鎬ц兘鎻愮ず寮€鍏?                SwitchListTile(
                  title: const Text('鏄剧ず鎬ц兘浼樺寲鎻愮ず'),
                  subtitle: const Text('褰撶郴缁熸€ц兘涓嬮檷鏃舵樉绀轰紭鍖栧缓璁?),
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
                  '鑷姩娓呯悊璁剧疆',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 鑷姩娓呯悊寮€鍏?                SwitchListTile(
                  title: const Text('鍚敤鑷姩娓呯悊'),
                  subtitle: const Text('瀹氭湡娓呯悊绯荤粺鍨冨溇鏂囦欢'),
                  value: _currentSettings.autoCleanupEnabled,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(autoCleanupEnabled: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 娓呯悊闂撮殧璁剧疆
                if (_currentSettings.autoCleanupEnabled) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    title: const Text('娓呯悊闂撮殧'),
                    subtitle: const Text('璁剧疆鑷姩娓呯悊鐨勬椂闂撮棿闅旓紙澶╋級'),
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
                            '${_currentSettings.autoCleanupInterval} 澶?,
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
        content: const Text('纭畾瑕佸皢琛屼负璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?),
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
          '鎬ц兘璁剧疆',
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
                  '鐩戞帶璁剧疆',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 鐩戞帶鏇存柊棰戠巼
                ListTile(
                  title: const Text('鐩戞帶鏇存柊棰戠巼'),
                  subtitle: const Text('璁剧疆绯荤粺鎬ц兘鏁版嵁鐨勫埛鏂伴鐜?),
                  trailing: DropdownButton<String>(
                    value: '1', // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                    items: [
                      DropdownMenuItem(
                        value: '0.5',
                        child: Text('0.5绉?),
                      ),
                      DropdownMenuItem(
                        value: '1',
                        child: Text('1绉?),
                      ),
                      DropdownMenuItem(
                        value: '2',
                        child: Text('2绉?),
                      ),
                      DropdownMenuItem(
                        value: '5',
                        child: Text('5绉?),
                      ),
                    ],
                    onChanged: (value) {
                      // 杩欓噷鍙互娣诲姞棰戠巼淇敼閫昏緫
                    },
                  ),
                ),

                // 璧勬簮浣跨敤闃堝€?                const SizedBox(height: 16),
                Text(
                  '璧勬簮浣跨敤闃堝€?,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),

                // CPU闃堝€?                ListTile(
                  title: const Text('CPU浣跨敤鐜囪鍛婇槇鍊?),
                  subtitle: const Text('瓒呰繃姝ょ櫨鍒嗘瘮鏃舵樉绀鸿鍛?),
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

                // 鍐呭瓨闃堝€?                ListTile(
                  title: const Text('鍐呭瓨浣跨敤鐜囪鍛婇槇鍊?),
                  subtitle: const Text('瓒呰繃姝ょ櫨鍒嗘瘮鏃舵樉绀鸿鍛?),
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
                  '浼樺寲鍋忓ソ',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 鑷姩浼樺寲寮€鍏?                SwitchListTile(
                  title: const Text('鍚敤鏅鸿兘浼樺寲寤鸿'),
                  subtitle: const Text('鏍规嵁绯荤粺鐘舵€佽嚜鍔ㄦ彁渚涗紭鍖栧缓璁?),
                  value: true, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                  onChanged: (value) {
                    // 杩欓噷鍙互娣诲姞鑷姩浼樺寲寮€鍏抽€昏緫
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 浼樺寲妯″紡
                ListTile(
                  title: const Text('浼樺寲妯″紡'),
                  subtitle: const Text('閫夋嫨浼樺寲绛栫暐'),
                  trailing: DropdownButton<String>(
                    value: 'balanced', // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                    items: [
                      DropdownMenuItem(
                        value: 'performance',
                        child: Text('鎬ц兘浼樺厛'),
                      ),
                      DropdownMenuItem(
                        value: 'balanced',
                        child: Text('骞宠　妯″紡'),
                      ),
                      DropdownMenuItem(
                        value: 'power_saving',
                        child: Text('鑺傝兘妯″紡'),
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
        content: const Text('纭畾瑕佸皢鎬ц兘璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?),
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
      const SnackBar(content: Text('鎬ц兘璁剧疆宸蹭繚瀛?)),
    );
  }

  // 閫氱煡璁剧疆
  Widget _buildNotificationSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '閫氱煡璁剧疆',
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
                  '閫氱煡绠＄悊',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 鎬诲紑鍏?                SwitchListTile(
                  title: const Text('鍚敤閫氱煡'),
                  subtitle: const Text('鎺у埗搴旂敤鏄惁鍙戦€侀€氱煡'),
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
                    '閫氱煡绫诲瀷',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),

                  // 绯荤粺璀︽姤
                  SwitchListTile(
                    title: const Text('绯荤粺璀︽姤'),
                    subtitle: const Text('绯荤粺璧勬簮浣跨敤寮傚父鏃跺彂閫佽鎶?),
                    value: true, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                    onChanged: (value) {
                      // 杩欓噷鍙互娣诲姞绯荤粺璀︽姤寮€鍏抽€昏緫
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // 浼樺寲寤鸿
                  SwitchListTile(
                    title: const Text('浼樺寲寤鸿'),
                    subtitle: const Text('鎻愪緵绯荤粺浼樺寲寤鸿'),
                    value: true, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                    onChanged: (value) {
                      // 杩欓噷鍙互娣诲姞浼樺寲寤鸿寮€鍏抽€昏緫
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // 鏇存柊閫氱煡
                  SwitchListTile(
                    title: const Text('鏇存柊閫氱煡'),
                    subtitle: const Text('鏈夋柊鐗堟湰鍙敤鏃堕€氱煡'),
                    value: true, // 榛樿鍊硷紝鍚庣画鍙墿灞曚负鍙厤缃」
                    onChanged: (value) {
                      // 杩欓噷鍙互娣诲姞鏇存柊閫氱煡寮€鍏抽€昏緫
                    },
                    activeThumbColor: Theme.of(context).colorScheme.primary,
                  ),

                  // 娓呯悊瀹屾垚閫氱煡
                  SwitchListTile(
                    title: const Text('娓呯悊瀹屾垚閫氱煡'),
                    subtitle: const Text('鑷姩娓呯悊瀹屾垚鍚庡彂閫侀€氱煡'),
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
        content: const Text('纭畾瑕佸皢閫氱煡璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?),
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
      const SnackBar(content: Text('閫氱煡璁剧疆宸蹭繚瀛?)),
    );
  }

  // 鏃ュ織璁剧疆
  Widget _buildLoggingSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '鏃ュ織璁剧疆',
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
                  '鏃ュ織绠＄悊',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 鏃ュ織寮€鍏?                SwitchListTile(
                  title: const Text('鍚敤鏃ュ織璁板綍'),
                  subtitle: const Text('璁板綍搴旂敤杩愯鏃ュ織'),
                  value: _currentSettings.loggingEnabled,
                  onChanged: (value) {
                    setState(() {
                      _currentSettings =
                          _currentSettings.copyWith(loggingEnabled: value);
                    });
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                ),

                // 鏃ュ織绾у埆璁剧疆
                if (_currentSettings.loggingEnabled) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    title: const Text('鏃ュ織绾у埆'),
                    subtitle: const Text('璁剧疆鏃ュ織璁板綍鐨勮缁嗙▼搴?),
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
                    '鏃ュ織瀛樺偍',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),

                  // 鏃ュ織淇濆瓨澶╂暟
                  ListTile(
                    title: const Text('鏃ュ織淇濆瓨澶╂暟'),
                    subtitle: const Text('璁剧疆鏃ュ織鏂囦欢鐨勪繚瀛樻椂闀?),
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
                          const Text('7 澶?),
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

                  // 鏃ュ織鏂囦欢澶у皬闄愬埗
                  ListTile(
                    title: const Text('鍗曚釜鏃ュ織澶у皬闄愬埗'),
                    subtitle: const Text('璁剧疆鍗曚釜鏃ュ織鏂囦欢鐨勬渶澶уぇ灏?),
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
                const SnackBar(content: Text('鏃ュ織宸叉竻闄?)),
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
        content: const Text('纭畾瑕佸皢鏃ュ織璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?),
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
      const SnackBar(content: Text('鏃ュ織璁剧疆宸蹭繚瀛?)),
    );
  }

  // 楂樼骇璁剧疆
  Widget _buildAdvancedSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '楂樼骇璁剧疆',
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
                  '寮€鍙戣€呴€夐」',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 寮€鍙戣€呮ā寮忓紑鍏?                SwitchListTile(
                  title: const Text('鍚敤寮€鍙戣€呮ā寮?),
                  subtitle: const Text('鏄剧ず楂樼骇璋冭瘯閫夐」'),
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
                  '鏁版嵁绠＄悊',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 澶囦唤鏁版嵁
                ListTile(
                  title: const Text('澶囦唤璁剧疆鏁版嵁'),
                  subtitle: const Text('灏嗗綋鍓嶈缃繚瀛樺埌鏂囦欢'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 杩欓噷鍙互娣诲姞澶囦唤鏁版嵁閫昏緫
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('璁剧疆澶囦唤鍔熻兘寮€鍙戜腑')),
                    );
                  },
                ),

                // 鎭㈠鏁版嵁
                ListTile(
                  title: const Text('鎭㈠璁剧疆鏁版嵁'),
                  subtitle: const Text('浠庢枃浠舵仮澶嶈缃?),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 杩欓噷鍙互娣诲姞鎭㈠鏁版嵁閫昏緫
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('璁剧疆鎭㈠鍔熻兘寮€鍙戜腑')),
                    );
                  },
                ),

                // 娓呴櫎鎵€鏈夋暟鎹?                ListTile(
                  title: const Text('娓呴櫎鎵€鏈夋暟鎹?),
                  subtitle: const Text('鍒犻櫎鎵€鏈夊簲鐢ㄦ暟鎹紝鎭㈠鍒板垵濮嬬姸鎬?),
                  trailing: const Icon(Icons.delete_outline),
                  textColor: Colors.red,
                  onTap: () {
                    // 杩欓噷鍙互娣诲姞娓呴櫎鎵€鏈夋暟鎹€昏緫
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('娓呴櫎鎵€鏈夋暟鎹?),
                        content: const Text('纭畾瑕佸垹闄ゆ墍鏈夊簲鐢ㄦ暟鎹悧锛熸鎿嶄綔涓嶅彲鎭㈠銆?),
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
                  '搴旂敤淇℃伅',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // 鐗堟湰淇℃伅
                ListTile(
                  title: const Text('鐗堟湰鍙?),
                  subtitle: const Text('1.0.0'), // 鍚庣画鍙粠閰嶇疆涓幏鍙?                  trailing: const Icon(Icons.info_outline),
                ),

                // 妫€鏌ユ洿鏂?                ListTile(
                  title: const Text('妫€鏌ユ洿鏂?),
                  subtitle: const Text('妫€鏌ユ槸鍚︽湁鏂扮増鏈彲鐢?),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // 杩欓噷鍙互娣诲姞妫€鏌ユ洿鏂伴€昏緫
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('褰撳墠宸叉槸鏈€鏂扮増鏈?)),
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
        content: const Text('纭畾瑕佸皢楂樼骇璁剧疆鎭㈠涓洪粯璁ゅ€煎悧锛?),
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
      const SnackBar(content: Text('楂樼骇璁剧疆宸蹭繚瀛?)),
    );
  }

  // 鏇存柊瀵艰埅椤?  void _updateNavigationItem(NavigationItem updatedItem) {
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
        content: const Text('纭畾瑕佸皢瀵艰埅鑿滃崟鎭㈠涓洪粯璁よ缃悧锛?),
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
      const SnackBar(content: Text('瀵艰埅璁剧疆宸蹭繚瀛?)),
    );
  }
}

