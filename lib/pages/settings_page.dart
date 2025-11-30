// 文件名: settings_page.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 设置页面，用于配置应用的各项设置

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

/// 设置页面
class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          final settings = settingsProvider.settings;
          
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // 系统设置
              _buildSectionTitle('系统设置'),
              _buildSwitchListTile(
                title: '开机自启',
                value: settings.autoStart,
                onChanged: (value) => settingsProvider.updateAutoStart(value),
                context: context,
              ),
              _buildSwitchListTile(
                title: '实时监控',
                value: settings.realTimeMonitoring,
                onChanged: (value) => settingsProvider.updateRealTimeMonitoring(value),
                context: context,
              ),
              
              const SizedBox(height: 20),
              
              // 通知设置
              _buildSectionTitle('通知设置'),
              _buildSwitchListTile(
                title: '启用通知',
                value: settings.notificationsEnabled,
                onChanged: (value) => settingsProvider.updateNotificationsEnabled(value),
                context: context,
              ),
              
              const SizedBox(height: 20),
              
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
                onChanged: (value) => settingsProvider.updateThemeMode(value),
                context: context,
              ),
              
              const SizedBox(height: 20),
              
              // 语言设置
              _buildSectionTitle('语言设置'),
              _buildDropdownListTile(
                title: '语言',
                value: settings.language,
                items: const [
                  DropdownMenuItem(value: 'zh', child: Text('中文')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (value) => settingsProvider.updateLanguage(value),
                context: context,
              ),
              
              const SizedBox(height: 20),
              
              // 日志设置
              _buildSectionTitle('日志设置'),
              _buildSwitchListTile(
                title: '启用日志',
                value: settings.loggingEnabled,
                onChanged: (value) => settingsProvider.updateLoggingEnabled(value),
                context: context,
              ),
              _buildDropdownListTile(
                title: '日志级别',
                value: settings.logLevel,
                items: const [
                  DropdownMenuItem(value: 'debug', child: Text('调试')),
                  DropdownMenuItem(value: 'info', child: Text('信息')),
                  DropdownMenuItem(value: 'warning', child: Text('警告')),
                  DropdownMenuItem(value: 'error', child: Text('错误')),
                  DropdownMenuItem(value: 'critical', child: Text('严重')),
                ],
                onChanged: (value) => settingsProvider.updateLogLevel(value),
                context: context,
              ),
              
              const SizedBox(height: 20),
              
              // 自动清理设置
              _buildSectionTitle('自动清理设置'),
              _buildSwitchListTile(
                title: '启用自动清理',
                value: settings.autoCleanupEnabled,
                onChanged: (value) => settingsProvider.updateAutoCleanupEnabled(value),
                context: context,
              ),
              ListTile(
                title: const Text('清理间隔'),
                subtitle: Text('每 ${settings.autoCleanupInterval} 天'),
                trailing: SizedBox(
                  width: 150,
                  child: Slider(
                    value: settings.autoCleanupInterval.toDouble(),
                    min: 1,
                    max: 30,
                    divisions: 29,
                    label: '${settings.autoCleanupInterval} 天',
                    onChanged: (value) => settingsProvider.updateAutoCleanupInterval(value.toInt()),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // 性能优化设置
              _buildSectionTitle('性能优化设置'),
              _buildSwitchListTile(
                title: '启用性能提示',
                value: settings.performanceTipsEnabled,
                onChanged: (value) => settingsProvider.updatePerformanceTipsEnabled(value),
                context: context,
              ),
              
              const SizedBox(height: 30),
              
              // 重置设置按钮
              ElevatedButton.icon(
                onPressed: () {
                  _showResetConfirmationDialog(context, settingsProvider);
                },
                icon: const Icon(Icons.restore),
                label: const Text('重置所有设置'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }
  
  /// 构建开关列表项
  Widget _buildSwitchListTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required BuildContext context,
  }) {
    return SwitchListTile(
      title: Text(title),
      value: value,
      onChanged: onChanged,
      activeColor: Theme.of(context).primaryColor,
    );
  }
  
  /// 构建下拉列表项
  Widget _buildDropdownListTile({
    required String title,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String> onChanged,
    required BuildContext context,
  }) {
    return ListTile(
      title: Text(title),
      trailing: DropdownButton<String>(
        value: value,
        items: items,
        onChanged: (String? newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
        underline: Container(),
      ),
    );
  }
  
  /// 显示重置确认对话框
  void _showResetConfirmationDialog(BuildContext context, SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认重置'),
          content: const Text('确定要将所有设置重置为默认值吗？此操作不可撤销。'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                settingsProvider.resetSettings();
                Navigator.of(context).pop();
                // 显示重置成功提示
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('设置已重置为默认值'),
                    duration: Duration(seconds: 2),
                  ),
                );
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