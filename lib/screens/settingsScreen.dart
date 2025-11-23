/// 文件名: settingsScreen.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 设置界面，提供应用程序配置选项、主题设置和系统参数调整功能

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/settings_provider.dart';
import '../modules/log_manager.dart' as log;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = false;
  bool _notificationsEnabled = true;
  bool _autoStartEnabled = false;
  bool _darkMode = true;
  String _language = 'zh_CN';
  int _refreshInterval = 5;
  bool _autoCleanup = true;
  int _cleanupInterval = 7;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // 从设置提供者加载设置
      final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
      await settingsProvider.loadSettings();

      if (mounted) {
        setState(() {
          _notificationsEnabled = settingsProvider.notificationsEnabled;
          _autoStartEnabled = settingsProvider.autoStartEnabled;
          _darkMode = settingsProvider.darkMode;
          _language = settingsProvider.language;
          _refreshInterval = settingsProvider.refreshInterval;
          _autoCleanup = settingsProvider.autoCleanup;
          _cleanupInterval = settingsProvider.cleanupInterval;
          _isLoading = false;
        });
      }
    } catch (e) {
      log.LogManager.logError('加载设置失败', source: 'SettingsScreen');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载设置失败: $e')),
        );
      }
    }
  }

  Future<void> _saveSettings() async {
    try {
      final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
      
      await settingsProvider.updateSettings(
        notificationsEnabled: _notificationsEnabled,
        autoStartEnabled: _autoStartEnabled,
        darkMode: _darkMode,
        language: _language,
        refreshInterval: _refreshInterval,
        autoCleanup: _autoCleanup,
        cleanupInterval: _cleanupInterval,
      );

      // 更新主题
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      themeProvider.setTheme(_darkMode ? ThemeMode.dark : ThemeMode.light);

      log.LogManager.logInfo('设置已保存', source: 'SettingsScreen');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('设置已保存')),
        );
      }
    } catch (e) {
      log.LogManager.logError('保存设置失败', source: 'SettingsScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存设置失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
            tooltip: '保存设置',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildGeneralSettings(),
          const SizedBox(height: 24),
          _buildAppearanceSettings(),
          const SizedBox(height: 24),
          _buildPerformanceSettings(),
          const SizedBox(height: 24),
          _buildAutomationSettings(),
          const SizedBox(height: 24),
          _buildAboutSection(),
        ],
      ),
    );
  }

  Widget _buildGeneralSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '常规设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('启用通知'),
              subtitle: const Text('接收系统通知和提醒'),
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
            ),
            SwitchListTile(
              title: const Text('开机自启动'),
              subtitle: const Text('系统启动时自动运行'),
              value: _autoStartEnabled,
              onChanged: (value) {
                setState(() {
                  _autoStartEnabled = value;
                });
              },
            ),
            ListTile(
              title: const Text('语言'),
              subtitle: Text(_language == 'zh_CN' ? '简体中文' : 'English'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _showLanguageDialog,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppearanceSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '外观设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('深色模式'),
              subtitle: const Text('使用深色主题'),
              value: _darkMode,
              onChanged: (value) {
                setState(() {
                  _darkMode = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '性能设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('刷新间隔'),
              subtitle: Text('每 $_refreshInterval 秒刷新一次'),
              trailing: DropdownButton<int>(
                value: _refreshInterval,
                items: [1, 3, 5, 10, 30].map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('$value 秒'),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _refreshInterval = value;
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutomationSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '自动化设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('自动清理'),
              subtitle: const Text('定期自动清理系统垃圾文件'),
              value: _autoCleanup,
              onChanged: (value) {
                setState(() {
                  _autoCleanup = value;
                });
              },
            ),
            if (_autoCleanup)
              ListTile(
                title: const Text('清理间隔'),
                subtitle: Text('每 $_cleanupInterval 天清理一次'),
                trailing: DropdownButton<int>(
                  value: _cleanupInterval,
                  items: [1, 3, 7, 14, 30].map((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text('$value 天'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _cleanupInterval = value;
                      });
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return Card(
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
            const ListTile(
              title: Text('版本'),
              subtitle: Text('1.0.4'),
            ),
            const ListTile(
              title: Text('开发者'),
              subtitle: Text('Sut'),
            ),
            ListTile(
              title: const Text('项目地址'),
              subtitle: const Text('https://github.com/sutchan/SysMaster-Pro'),
              onTap: () {
                // 在实际应用中，可以使用 url_launcher 打开链接
                log.LogManager.logInfo('访问项目地址', source: 'SettingsScreen');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('选择语言'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text('简体中文'),
                value: 'zh_CN',
                groupValue: _language,
                onChanged: (value) {
                  setState(() {
                    _language = value!;
                  });
                  Navigator.of(context).pop();
                },
              ),
              RadioListTile<String>(
                title: const Text('English'),
                value: 'en_US',
                groupValue: _language,
                onChanged: (value) {
                  setState(() {
                    _language = value!;
                  });
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}