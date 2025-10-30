import 'package:flutter/material.dart';
import '../modules/log_manager.dart';
import '../utils/config_manager.dart';
import '../models/app_config.dart';

/// 设置页面，允许用户配置应用程序的各项参数
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  // 应用配置
  AppConfig _config = AppConfig();
  bool _isLoading = true;
  bool _hasChanges = false;

  // 初始化配置
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// 从存储中加载设置
  Future<void> _loadSettings() async {
    try {
      // 初始化LogManager
      LogManager.init();

      final config = await ConfigManager.loadConfig();
      setState(() {
        _config = config;
        _isLoading = false;
      });
      LogManager.logInfo('设置加载成功', 'SettingsScreen');
    } catch (e) {
      LogManager.logError('初始化设置失败: $e', 'SettingsScreen');
      setState(() {
        _isLoading = false;
        // 使用默认配置
        _config = AppConfig.defaultConfig();
      });
      _showSnackBar('加载设置失败，使用默认配置');
    }
  }

  /// 保存设置到存储中
  Future<void> _saveSettings() async {
    try {
      LogManager.logInfo('开始保存设置', 'SettingsScreen');
      // 输出保存的配置信息到日志
      LogManager.logInfo('保存的配置: 主题=${_config.themeMode.toString()}, 自动启动=${_config.autoStart}, 通知=${_config.showNotifications}', 'SettingsScreen');
      LogManager.logInfo('系统优化配置: 内存=${_config.memoryOptimizationEnabled}, 启动项=${_config.startupOptimizationEnabled}, 服务=${_config.servicesOptimizationEnabled}', 'SettingsScreen');

      // 保存配置
      await ConfigManager.saveConfig(_config);

      setState(() {
        _hasChanges = false;
      });
      LogManager.logInfo('设置已保存', 'SettingsScreen');
      _showSnackBar('设置已成功保存');
    } catch (e) {
      LogManager.logError('保存设置失败: $e', 'SettingsScreen');
      _showSnackBar('保存设置失败: $e');
    }
  }

  /// 显示 SnackBar 消息
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// 处理设置变更
  void _handleSettingChange(String key, dynamic value) {
    setState(() {
      switch (key) {
        case 'themeMode':
          _config.themeMode = value as ThemeMode;
          break;
        case 'autoStart':
          _config.autoStart = value;
          // 对于autoStart设置，立即调用ConfigManager的方法进行处理
          _updateAutoStartSetting(value);
          break;
        case 'showNotifications':
          _config.showNotifications = value;
          break;
        case 'minimizeToTray':
          _config.minimizeToTray = value;
          break;
        case 'refreshRate':
          _config.refreshRate = value;
          break;
        case 'language':
          _config.language = value;
          break;
        case 'checkUpdates':
          _config.checkUpdates = value;
          break;
        case 'darkTheme':
          _config.darkTheme = value;
          break;
        case 'showSystemTray':
          _config.showSystemTray = value as bool;
          break;
        case 'memoryOptimizationEnabled':
          _config.memoryOptimizationEnabled = value as bool;
          break;
        case 'startupOptimizationEnabled':
          _config.startupOptimizationEnabled = value as bool;
          break;
        case 'servicesOptimizationEnabled':
          _config.servicesOptimizationEnabled = value as bool;
          break;
        case 'diskCleanupEnabled':
          _config.diskCleanupEnabled = value as bool;
          break;
        case 'networkOptimizationEnabled':
          _config.networkOptimizationEnabled = value as bool;
          break;
      }
      _hasChanges = true;
    });
  }

  /// 更新开机自启动设置
  Future<void> _updateAutoStartSetting(bool enable) async {
    try {
      LogManager.logInfo('正在更新开机自启动设置: $enable', 'SettingsScreen');
      // 调用ConfigManager的方法来设置开机自启动
      final success = await ConfigManager().setStartupWithWindows(enable);
      if (success) {
        LogManager.logInfo('开机自启动设置更新成功', 'SettingsScreen');
      } else {
        LogManager.logWarning('开机自启动设置更新失败', 'SettingsScreen');
      }
    } catch (e) {
      LogManager.logError('更新开机自启动设置时出错: $e', 'SettingsScreen');
      _showSnackBar('更新开机自启动设置失败');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('设置')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _saveSettings,
              child: const Text('保存'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildGeneralSection(),
            const SizedBox(height: 24),
            _buildAppearanceSection(),
            const SizedBox(height: 24),
            _buildBehaviorSection(),
            const SizedBox(height: 24),
            _buildSystemOptimizationSection(),
            const SizedBox(height: 24),
            _buildSystemSection(),
            const SizedBox(height: 24),
            _buildAboutSection(),
          ],
        ),
      ),
    );
  }

  /// 构建通用设置部分
  Widget _buildGeneralSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '通用',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildLanguageSelector(),
            _buildCheckUpdatesToggle(),
          ],
        ),
      ),
    );
  }

  /// 构建外观设置部分
  Widget _buildAppearanceSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '外观',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildThemeSelector(),
            _buildRefreshRateSelector(),
          ],
        ),
      ),
    );
  }

  /// 构建行为设置部分
  Widget _buildBehaviorSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '行为',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildAutoStartToggle(),
            _buildShowNotificationsToggle(),
            _buildMinimizeToTrayToggle(),
            _buildShowSystemTrayToggle(),
          ],
        ),
      ),
    );
  }

  /// 构建系统优化设置部分
  Widget _buildSystemOptimizationSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '系统优化',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildMemoryOptimizationToggle(),
            _buildStartupOptimizationToggle(),
            _buildServicesOptimizationToggle(),
            _buildDiskCleanupToggle(),
            _buildNetworkOptimizationToggle(),
          ],
        ),
      ),
    );
  }

  /// 构建内存优化开关
  Widget _buildMemoryOptimizationToggle() {
    return SwitchListTile(
      title: const Text('启用内存优化'),
      subtitle: const Text('定期清理系统内存'),
      value: _config.memoryOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('memoryOptimizationEnabled', value);
      },
    );
  }

  /// 构建启动项优化开关
  Widget _buildStartupOptimizationToggle() {
    return SwitchListTile(
      title: const Text('启用启动项优化'),
      subtitle: const Text('管理Windows启动项'),
      value: _config.startupOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('startupOptimizationEnabled', value);
      },
    );
  }

  /// 构建系统服务优化开关
  Widget _buildServicesOptimizationToggle() {
    return SwitchListTile(
      title: const Text('启用系统服务优化'),
      subtitle: const Text('优化Windows系统服务'),
      value: _config.servicesOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('servicesOptimizationEnabled', value);
      },
    );
  }

  /// 构建磁盘清理开关
  Widget _buildDiskCleanupToggle() {
    return SwitchListTile(
      title: const Text('启用磁盘清理'),
      subtitle: const Text('清理临时文件和缓存'),
      value: _config.diskCleanupEnabled,
      onChanged: (value) {
        _handleSettingChange('diskCleanupEnabled', value);
      },
    );
  }

  /// 构建网络优化开关
  Widget _buildNetworkOptimizationToggle() {
    return SwitchListTile(
      title: const Text('启用网络优化'),
      subtitle: const Text('优化网络设置'),
      value: _config.networkOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('networkOptimizationEnabled', value);
      },
    );
  }

  /// 构建系统设置部分
  Widget _buildSystemSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '系统',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSystemInfoCard(),
          ],
        ),
      ),
    );
  }

  /// 构建关于部分
  Widget _buildAboutSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '关于',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('SysMaster Pro'),
            const Text('版本: 1.0.0'),
            const SizedBox(height: 8),
            const Text('专为Windows系统优化设计的系统管理工具'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                _showAboutDialog();
              },
              child: const Text('查看详情'),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建语言选择器
  Widget _buildLanguageSelector() {
    return DropdownButtonFormField<String>(
      value: _config.language,
      decoration: const InputDecoration(
        labelText: '语言',
        helperText: '应用界面语言',
      ),
      items: _availableLanguages.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('language', value);
          _showSnackBar('语言设置已更改，应用将在重启后生效');
        }
      },
    );
  }

  /// 可用语言列表
  final Map<String, String> _availableLanguages = {
    'zh_CN': '简体中文',
    'en_US': 'English (US)',
    // 可以添加更多语言
  };

  /// 构建主题选择器
  Widget _buildThemeSelector() {
    return ListTile(
      title: const Text('主题'),
      subtitle: Text(_getThemeDisplayName(_config.themeMode)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        _showThemeSelectionDialog();
      },
    );
  }

  /// 获取主题显示名称
  String _getThemeDisplayName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色';
      case ThemeMode.dark:
        return '深色';
    }
    // 理论上不会执行到这里，因为已经涵盖了所有可能的ThemeMode值
  }

  /// 显示主题选择对话框
  void _showThemeSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择主题'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('跟随系统'),
              trailing: _config.themeMode == ThemeMode.system ? const Icon(Icons.check) : null,
              onTap: () {
                _handleSettingChange('themeMode', ThemeMode.system);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('浅色'),
              trailing: _config.themeMode == ThemeMode.light ? const Icon(Icons.check) : null,
              onTap: () {
                _handleSettingChange('themeMode', ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('深色'),
              trailing: _config.themeMode == ThemeMode.dark ? const Icon(Icons.check) : null,
              onTap: () {
                _handleSettingChange('themeMode', ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 构建刷新频率选择器
  Widget _buildRefreshRateSelector() {
    return DropdownButtonFormField<int>(
      value: _config.refreshRate,
      decoration: const InputDecoration(
        labelText: '数据刷新频率',
        helperText: '实时性能数据的刷新速度',
      ),
      items: _refreshRateOptions.map((option) {
        return DropdownMenuItem<int>(
          value: option,
          child: Text('$option秒'),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('refreshRate', value);
          _showSnackBar('刷新频率已更改');
        }
      },
    );
  }

  /// 可用的刷新频率选项（秒）
  final List<int> _refreshRateOptions = [1, 2, 3, 5, 10, 15];

  /// 构建开机自启动开关
  Widget _buildAutoStartToggle() {
    return SwitchListTile(
      title: const Text('开机自启动'),
      subtitle: const Text('Windows启动时自动运行程序'),
      value: _config.autoStart,
      onChanged: (value) {
        _handleSettingChange('autoStart', value);
      },
    );
  }

  /// 构建显示通知开关
  Widget _buildShowNotificationsToggle() {
    return SwitchListTile(
      title: const Text('显示通知'),
      subtitle: const Text('允许程序显示系统通知'),
      value: _config.showNotifications,
      onChanged: (value) {
        _handleSettingChange('showNotifications', value);
      },
    );
  }

  /// 构建最小化到托盘开关
  Widget _buildMinimizeToTrayToggle() {
    return SwitchListTile(
      title: const Text('最小化到托盘'),
      subtitle: const Text('关闭窗口时最小化到系统托盘'),
      value: _config.minimizeToTray,
      onChanged: (value) {
        _handleSettingChange('minimizeToTray', value);
      },
    );
  }

  /// 构建显示系统托盘开关
  Widget _buildShowSystemTrayToggle() {
    return SwitchListTile(
      title: const Text('显示系统托盘'),
      subtitle: const Text('在任务栏显示程序图标'),
      value: _config.showSystemTray,
      onChanged: (value) {
        _handleSettingChange('showSystemTray', value);
      },
    );
  }

  /// 构建检查更新开关
  Widget _buildCheckUpdatesToggle() {
    return SwitchListTile(
      title: const Text('自动检查更新'),
      subtitle: const Text('定期检查程序更新'),
      value: _config.checkUpdates,
      onChanged: (value) {
        _handleSettingChange('checkUpdates', value);
      },
    );
  }

  /// 构建系统信息卡片
  Widget _buildSystemInfoCard() {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Windows系统信息', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('无法在应用内获取详细系统信息'),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                _openSystemInfo();
              },
              child: const Text('打开系统信息'),
            ),
          ],
        ),
      ),
    );
  }

  /// 打开系统信息
  void _openSystemInfo() {
    // 这里可以添加打开Windows系统信息的代码
    _showSnackBar('此功能将在未来版本中实现');
  }

  /// 显示关于对话框
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AboutDialog(
        applicationName: 'SysMaster Pro',
        applicationVersion: '1.0.0',
        applicationIcon: const Icon(Icons.supervised_user_circle, size: 48),
        applicationLegalese: '© 2025 SutChan. All rights reserved.',
        children: const [
          SizedBox(height: 12),
          Text('专为Windows系统优化设计的系统管理工具'),
          Text('使用Flutter框架开发'),
        ],
      ),
    );
  }
}