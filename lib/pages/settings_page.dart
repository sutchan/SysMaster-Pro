/// 文件名: settings_page.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-03

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';

///

class SettingsPage extends StatelessWidget {

  const SettingsPage({Key? key}) : super(key: key);

  @override

  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(''),

      ),

      body: Consumer<SettingsProvider>(

        builder: (context, settingsProvider, child) {

          final settings = settingsProvider.settings;

          return ListView(

            padding: const EdgeInsets.all(16.0),

            children: [

              //

              _buildSectionTitle(''),

              _buildSwitchListTile(

                title: '开机自启',

                value: settings.autoStart,

                onChanged: (value) => settingsProvider.updateAutoStart(value),

                context: context,

              ),

              _buildSwitchListTile(

                title: '',

                value: settings.realTimeMonitoring,

                onChanged: (value) =>

                    settingsProvider.updateRealTimeMonitoring(value),

                context: context,

              ),

              const SizedBox(height: 20),

              //

              _buildSectionTitle(''),

              _buildSwitchListTile(

                title: '',

                value: settings.notificationsEnabled,

                onChanged: (value) =>

                    settingsProvider.updateNotificationsEnabled(value),

                context: context,

              ),

              const SizedBox(height: 20),

              //

              _buildSectionTitle(''),

              _buildDropdownListTile(

                title: '',

                value: settings.themeMode,

                items: const [

                  DropdownMenuItem(value: 'light', child: Text('')),

                  DropdownMenuItem(value: 'dark', child: Text('')),

                  DropdownMenuItem(value: 'system', child: Text('')),

                ],

                onChanged: (value) => settingsProvider.updateThemeMode(value),

                context: context,

              ),

              const SizedBox(height: 20),

              //

              _buildSectionTitle(''),

              _buildDropdownListTile(

                title: '',

                value: settings.language,

                items: const [

                  DropdownMenuItem(value: 'zh', child: Text('')),

                  DropdownMenuItem(value: 'en', child: Text('English')),

                ],

                onChanged: (value) => settingsProvider.updateLanguage(value),

                context: context,

              ),

              const SizedBox(height: 20),

              //

              _buildSectionTitle(''),

              _buildSwitchListTile(

                title: '',

                value: settings.loggingEnabled,

                onChanged: (value) =>

                    settingsProvider.updateLoggingEnabled(value),

                context: context,

              ),

              _buildDropdownListTile(

                title: '',

                value: settings.logLevel,

                items: const [

                  DropdownMenuItem(value: 'debug', child: Text('')),

                  DropdownMenuItem(value: 'info', child: Text('')),

                  DropdownMenuItem(value: 'warning', child: Text('')),

                  DropdownMenuItem(value: 'error', child: Text('')),

                  DropdownMenuItem(value: 'critical', child: Text('')),

                ],

                onChanged: (value) => settingsProvider.updateLogLevel(value),

                context: context,

              ),

              const SizedBox(height: 20),

              //

              _buildSectionTitle(''),

              _buildSwitchListTile(

                title: '',

                value: settings.autoCleanupEnabled,

                onChanged: (value) =>

                    settingsProvider.updateAutoCleanupEnabled(value),

                context: context,

              ),

              ListTile(

                title: const Text(''),

                subtitle: Text('自动清理间隔: ${settings.autoCleanupInterval} 天'),

                trailing: SizedBox(

                  width: 150,

                  child: Slider(

                    value: settings.autoCleanupInterval.toDouble(),

                    min: 1,

                    max: 30,

                    divisions: 29,

                    label: '${settings.autoCleanupInterval} 天',

                    onChanged: (value) => settingsProvider

                        .updateAutoCleanupInterval(value.toInt()),

                  ),

                ),

              ),

              const SizedBox(height: 20),

              //

              _buildSectionTitle(''),

              _buildSwitchListTile(

                title: '',

                value: settings.performanceTipsEnabled,

                onChanged: (value) =>

                    settingsProvider.updatePerformanceTipsEnabled(value),

                context: context,

              ),

              const SizedBox(height: 30),

              //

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

  ///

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

  ///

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

  void _showResetConfirmationDialog(

      BuildContext context, SettingsProvider settingsProvider) {

    showDialog(

      context: context,

      builder: (BuildContext context) {

        return AlertDialog(

          title: const Text(''),

          content: const Text('确定要恢复所有设置为默认值吗？'),

          actions: [

            TextButton(

              onPressed: () {

                Navigator.of(context).pop();

              },

              child: const Text(''),

            ),

            TextButton(

              onPressed: () {

                settingsProvider.resetSettings();

                Navigator.of(context).pop();

                //

                ScaffoldMessenger.of(context).showSnackBar(

                  const SnackBar(

                    content: Text('设置已恢复为默认值'),

                    duration: Duration(seconds: 2),

                  ),

                );

              },

              style: TextButton.styleFrom(

                foregroundColor: Colors.red,

              ),

              child: const Text(''),

            ),

          ],

        );

      },

    );

  }

}
