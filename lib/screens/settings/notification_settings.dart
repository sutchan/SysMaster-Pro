// lib/screens/settings/notification_settings.dart v1.5.1
import 'package:flutter/material.dart';

typedef UpdateBoolCallback = void Function(String key, bool value);
typedef SaveCallback = void Function();

class NotificationSettings extends StatelessWidget {
  final bool enableNotifications;
  final bool enableSound;
  final bool showToast;
  final bool enableEmailAlerts;
  final UpdateBoolCallback onUpdateBool;
  final SaveCallback onSave;
  final SaveCallback onReset;

  const NotificationSettings({
    super.key,
    required this.enableNotifications,
    required this.enableSound,
    required this.showToast,
    required this.enableEmailAlerts,
    required this.onUpdateBool,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notification Settings',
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
                  'Notification Types',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildSwitchListTile(
                  context,
                  'Enable Notifications',
                  'Receive system notifications',
                  enableNotifications,
                  (value) => onUpdateBool('enableNotifications', value),
                ),
                _buildSwitchListTile(
                  context,
                  'Play Sound',
                  'Play sound for notifications',
                  enableSound,
                  (value) => onUpdateBool('enableSound', value),
                ),
                _buildSwitchListTile(
                  context,
                  'Show Toast',
                  'Show toast notifications',
                  showToast,
                  (value) => onUpdateBool('showToast', value),
                ),
                _buildSwitchListTile(
                  context,
                  'Email Alerts',
                  'Send critical alerts via email',
                  enableEmailAlerts,
                  (value) => onUpdateBool('enableEmailAlerts', value),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildNotificationActions(context),
      ],
    );
  }

  Widget _buildSwitchListTile(
    BuildContext context,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeColor: Theme.of(context).colorScheme.primary,
    );
  }

  Widget _buildNotificationActions(BuildContext context) {
    return Row(
      children: [
        ElevatedButton(
          onPressed: onReset,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const Text('Reset to Default'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: onSave,
          child: const Text('Save Settings'),
        ),
      ],
    );
  }
}