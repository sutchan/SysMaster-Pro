// lib/screens/settings/logging_settings.dart v1.8.9
import 'package:flutter/material.dart';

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
                if (enableLogging)
                  _buildLogLevelSection(context),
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

  Widget _buildLogLevelSection(BuildContext context) {
    final logLevels = [
      {'value': 'debug', 'label': 'Debug'},
      {'value': 'info', 'label': 'Info'},
      {'value': 'warning', 'label': 'Warning'},
      {'value': 'error', 'label': 'Error'},
      {'value': 'critical', 'label': 'Critical'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Log Level',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: logLevels.map((level) {
            final isSelected = logLevel == level['value'];
            return ElevatedButton(
              onPressed: () {
                onUpdateString('logLevel', level['value'] as String);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                foregroundColor: isSelected
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              child: Text(level['label'] as String),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMaxLogSizeSection(BuildContext context) {
    final sizes = [
      {'value': 1, 'label': '1 MB'},
      {'value': 5, 'label': '5 MB'},
      {'value': 10, 'label': '10 MB'},
      {'value': 50, 'label': '50 MB'},
      {'value': 100, 'label': '100 MB'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Max Log File Size',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: sizes.map((size) {
            final isSelected = maxLogSize == size['value'];
            return ElevatedButton(
              onPressed: () {
                onUpdateInt('maxLogSize', size['value'] as int);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                foregroundColor: isSelected
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              child: Text(size['label'] as String),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRetentionDaysSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Log Retention Period',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Slider(
          value: logRetentionDays.toDouble(),
          min: 1,
          max: 30,
          divisions: 29,
          label: '$logRetentionDays days',
          onChanged: (value) {
            onUpdateInt('logRetentionDays', value.round());
          },
        ),
        Text('Keep logs for $logRetentionDays days'),
      ],
    );
  }

  Widget _buildLoggingActions(BuildContext context) {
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
