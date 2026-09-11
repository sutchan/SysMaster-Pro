import 'package:flutter/material.dart';

part 'logging_settings_sections.dart';

typedef UpdateBoolCallback = void Function(String key, bool value);
typedef UpdateStringCallback = void Function(String key, String value);
typedef UpdateIntCallback = void Function(String key, int value);
typedef SaveCallback = void Function();

class LoggingSettings extends StatelessWidget {
  final bool enableLogging;
  final String logLevel;
  final int maxLogSize;
  final bool enableLogRotation;
  final int logRetentionDays;
  final UpdateBoolCallback onUpdateBool;
  final UpdateStringCallback onUpdateString;
  final UpdateIntCallback onUpdateInt;
  final SaveCallback onSave;
  final SaveCallback onReset;

  const LoggingSettings({
    super.key,
    required this.enableLogging,
    required this.logLevel,
    required this.maxLogSize,
    required this.enableLogRotation,
    required this.logRetentionDays,
    required this.onUpdateBool,
    required this.onUpdateString,
    required this.onUpdateInt,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('settings-logging'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Logging Settings',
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
                  'Basic Settings',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildSwitchListTile(
                  context,
                  'Enable Logging',
                  'Enable application logging',
                  enableLogging,
                  (value) => onUpdateBool('enableLogging', value),
                ),
                const SizedBox(height: 16),
                if (enableLogging) _buildLogLevelSection(context),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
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
                _buildSwitchListTile(
                  context,
                  'Enable Log Rotation',
                  'Automatically rotate log files',
                  enableLogRotation,
                  (value) => onUpdateBool('enableLogRotation', value),
                ),
                const SizedBox(height: 16),
                _buildMaxLogSizeSection(context),
                const SizedBox(height: 16),
                _buildRetentionDaysSection(context),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildLoggingActions(context),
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
      activeThumbColor: Theme.of(context).colorScheme.primary,
      activeTrackColor: Theme.of(context).colorScheme.primary,
    );
  }

}
