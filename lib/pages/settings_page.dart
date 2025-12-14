// 文件�?settings_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-14
// 作�? Sut
// 描述: 设置页面，用于配置系统优化应用的各种设置
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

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
                title: '开机自�?,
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
                title: '启用日志记录',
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
                title: const Text('自动清理间隔'),
                subtitle: Text('自动清理间隔: ${settings.autoCleanupInterval} �?),
                trailing: SizedBox(
                  width: 150,
                  child: Slider(
                    value: settings.autoCleanupInterval.toDouble(),
                    min: 1,
                    max: 30,
                    divisions: 29,
                    label: '${settings.autoCleanupInterval} �?,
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
              
              const SizedBox(height: 20),
              
              // 问题与诊断设�?
              _buildSectionTitle('问题与诊�?),
              _buildSwitchListTile(
                title: '启用问题报告',
                value: settings.problemReportingEnabled,
                onChanged: (value) => settingsProvider.updateProblemReportingEnabled(value),
                context: context,
              ),
              _buildSwitchListTile(
                title: '启用诊断日志',
                value: settings.diagnosticsLoggingEnabled,
                onChanged: (value) => settingsProvider.updateDiagnosticsLoggingEnabled(value),
                context: context,
              ),
              _buildButtonListTile(
                title: '生成诊断报告',
                onPressed: () => _generateDiagnosticReport(context),
                icon: Icons.file_download,
                context: context,
              ),
              _buildButtonListTile(
                title: '检查更�?,
                onPressed: () => _checkForUpdates(context),
                icon: Icons.system_update,
                context: context,
              ),
              
              const SizedBox(height: 30),
              
              // 恢复默认设置按钮
              ElevatedButton.icon(
                onPressed: () {
                  _showResetConfirmationDialog(context, settingsProvider);
                },
                icon: const Icon(Icons.restore),
                label: const Text('恢复默认设置'),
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
  
  // 构建分组标题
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
  
  // 构建开关列表项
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
      activeThumbColor: Theme.of(context).primaryColor,
    );
  }
  
  // 构建下拉选择列表�?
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
  
  // 构建按钮列表�?
  Widget _buildButtonListTile({
    required String title,
    required VoidCallback onPressed,
    required IconData icon,
    required BuildContext context,
  }) {
    return ListTile(
      title: Text(title),
      trailing: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: const Text('执行'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        ),
      ),
    );
  }
  
  // 生成诊断报告
  void _generateDiagnosticReport(BuildContext context) {
    // 这里可以添加生成诊断报告的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('正在生成诊断报告...'),
        duration: Duration(seconds: 2),
      ),
    );
    // 模拟生成报告
    Future.delayed(const Duration(seconds: 1), () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('诊断报告已生成，可在应用目录下查�?),
          duration: Duration(seconds: 3),
        ),
      );
    });
  }
  
  // 检查更�?
  void _checkForUpdates(BuildContext context) {
    // 这里可以添加检查更新的逻辑
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('正在检查更�?..'),
        duration: Duration(seconds: 2),
      ),
    );
    // 模拟检查更�?
    Future.delayed(const Duration(seconds: 1), () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('当前已是最新版�?),
          duration: Duration(seconds: 2),
        ),
      );
    });
  }
  
  // 显示恢复默认设置确认对话�?
  void _showResetConfirmationDialog(BuildContext context, SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认恢复默认设置'),
          content: const Text('确定要恢复所有设置为默认值吗？此操作不可撤销�?),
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
                // 显示恢复成功提示
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('设置已恢复为默认�?),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }
}
