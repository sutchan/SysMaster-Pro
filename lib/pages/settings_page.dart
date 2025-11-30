/// 文件名: settings_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 设置页面，提供应用程序设置功能
/// 作者: Sut

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  /// 是否正在加载
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// 加载设置
  Future<void> _loadSettings() async {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    await settingsProvider.loadSettings();
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Consumer<SettingsProvider>(
              builder: (context, settingsProvider, child) {
                final settings = settingsProvider.settings;

                return ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    // 系统设置
                    _buildSectionTitle('系统设置'),
                    _buildSwitchListTile(
                      title: '自动启动',
                      subtitle: '系统启动时自动运行应用',
                      value: settings.autoStart,
                      onChanged: (value) =>
                          settingsProvider.updateAutoStart(value),
                    ),
                    _buildSwitchListTile(
                      title: '实时监控',
                      subtitle: '实时监控系统性能',
                      value: settings.realTimeMonitoring,
                      onChanged: (value) =>
                          settingsProvider.updateRealTimeMonitoring(value),
                    ),
                    
                    const SizedBox(height: 24.0),
                    
                    // 通知设置
                    _buildSectionTitle('通知设置'),
                    _buildSwitchListTile(
                      title: '启用通知',
                      subtitle: '接收应用通知',
                      value: settings.notificationsEnabled,
                      onChanged: (value) =>
                          settingsProvider.updateNotificationsEnabled(value),
                    ),
                    
                    const SizedBox(height: 24.0),
                    
                    // 外观设置
                    _buildSectionTitle('外观设置'),
                    _buildDropdownListTile(
                      title: '主题模式',
                      value: settings.themeMode,
                      items: const [
                        DropdownMenuItem(value: 'light', child: Text('浅色')),
                        DropdownMenuItem(value: 'dark', child: Text('深色')),
                        DropdownMenuItem(value: 'system', child: Text('跟随系统')),
                      ],
                      onChanged: (value) =>
                          settingsProvider.updateThemeMode(value!),
                    ),
                    
                    const SizedBox(height: 24.0),
                    
                    // 语言设置
                    _buildSectionTitle('语言设置'),
                    _buildDropdownListTile(
                      title: '应用语言',
                      value: settings.language,
                      items: const [
                        DropdownMenuItem(value: 'zh_CN', child: Text('中文')),
                        DropdownMenuItem(value: 'en_US', child: Text('English')),
                      ],
                      onChanged: (value) =>
                          settingsProvider.updateLanguage(value!),
                    ),
                    
                    const SizedBox(height: 24.0),
                    
                    // 日志设置
                    _buildSectionTitle('日志设置'),
                    _buildSwitchListTile(
                      title: '启用日志记录',
                      subtitle: '记录应用操作日志',
                      value: settings.loggingEnabled,
                      onChanged: (value) =>
                          settingsProvider.updateLoggingEnabled(value),
                    ),
                    if (settings.loggingEnabled)
                      _buildDropdownListTile(
                        title: '日志级别',
                        value: settings.logLevel,
                        items: const [
                          DropdownMenuItem(value: 'debug', child: Text('调试')),
                          DropdownMenuItem(value: 'info', child: Text('信息')),
                          DropdownMenuItem(value: 'warning', child: Text('警告')),
                          DropdownMenuItem(value: 'error', child: Text('错误')),
                        ],
                        onChanged: (value) =>
                            settingsProvider.updateLogLevel(value!),
                      ),
                    
                    const SizedBox(height: 24.0),
                    
                    // 自动清理设置
                    _buildSectionTitle('自动清理设置'),
                    _buildSwitchListTile(
                      title: '启用自动清理',
                      subtitle: '定期自动清理系统垃圾',
                      value: settings.autoCleanupEnabled,
                      onChanged: (value) =>
                          settingsProvider.updateAutoCleanupEnabled(value),
                    ),
                    if (settings.autoCleanupEnabled)
                      _buildSliderListTile(
                        title: '自动清理间隔',
                        subtitle: '每 ${settings.autoCleanupInterval} 天',
                        value: settings.autoCleanupInterval.toDouble(),
                        min: 1,
                        max: 30,
                        divisions: 29,
                        onChanged: (value) =>
                            settingsProvider.updateAutoCleanupInterval(value.toInt()),
                      ),
                    
                    const SizedBox(height: 24.0),
                    
                    // 性能优化建议
                    _buildSectionTitle('性能优化'),
                    _buildSwitchListTile(
                      title: '启用性能优化建议',
                      subtitle: '接收系统性能优化建议',
                      value: settings.performanceTipsEnabled,
                      onChanged: (value) =>
                          settingsProvider.updatePerformanceTipsEnabled(value),
                    ),
                    
                    const SizedBox(height: 32.0),
                    
                    // 重置设置按钮
                    ElevatedButton.icon(
                      onPressed: () => _showResetDialog(context, settingsProvider),
                      icon: const Icon(Icons.restore),
                      label: const Text('重置所有设置'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  /// 构建分组标题
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.bold,
        color: Colors.blue,
      ),
    );
  }

  /// 构建开关列表项
  Widget _buildSwitchListTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.blue,
    );
  }

  /// 构建下拉列表项
  Widget _buildDropdownListTile({
    required String title,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String> onChanged,
  }) {
    return ListTile(
      title: Text(title),
      trailing: DropdownButton<String>(
        value: value,
        items: items,
        onChanged: (newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
        underline: Container(),
      ),
    );
  }

  /// 构建滑块列表项
  Widget _buildSliderListTile({
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: SizedBox(
        width: 150,
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: value.round().toString(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  /// 显示重置设置对话框
  void _showResetDialog(
      BuildContext context, SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('重置设置'),
          content: const Text('确定要将所有设置重置为默认值吗？此操作不可撤销。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                settingsProvider.resetSettings();
                Navigator.pop(context);
              },
              child: const Text('确定'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
          ],
        );
      },
    );
  }
}
