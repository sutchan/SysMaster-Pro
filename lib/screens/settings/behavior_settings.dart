// lib/screens/settings/behavior_settings.dart v1.5.1
import 'package:flutter/material.dart';

typedef UpdateBoolCallback = void Function(String key, bool value);
typedef UpdateIntCallback = void Function(String key, int value);
typedef SaveCallback = void Function();

class BehaviorSettings extends StatelessWidget {
  final bool autoStart;
  final bool realtimeMonitoring;
  final bool showPerformanceTips;
  final bool autoCleanupEnabled;
  final int autoCleanupInterval;
  final UpdateBoolCallback onUpdateBool;
  final UpdateIntCallback onUpdateInt;
  final SaveCallback onSave;
  final SaveCallback onReset;

  const BehaviorSettings({
    super.key,
    required this.autoStart,
    required this.realtimeMonitoring,
    required this.showPerformanceTips,
    required this.autoCleanupEnabled,
    required this.autoCleanupInterval,
    required this.onUpdateBool,
    required this.onUpdateInt,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Behavior Settings',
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
                  'Core Behavior',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildSwitchListTile(
                  context,
                  'Auto Start',
                  'Launch application on system startup',
                  autoStart,
                  (value) => onUpdateBool('autoStart', value),
                ),
                _buildSwitchListTile(
                  context,
                  'Real-time Monitoring',
                  'Monitor system performance in real-time',
                  realtimeMonitoring,
                  (value) => onUpdateBool('realtimeMonitoring', value),
                ),
                _buildSwitchListTile(
                  context,
                  'Performance Tips',
                  'Show performance improvement suggestions',
                  showPerformanceTips,
                  (value) => onUpdateBool('showPerformanceTips', value),
                ),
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
                  'Auto Cleanup',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildSwitchListTile(
                  context,
                  'Enable Auto Cleanup',
                  'Automatically clean up memory when needed',
                  autoCleanupEnabled,
                  (value) => onUpdateBool('autoCleanupEnabled', value),
                ),
                const SizedBox(height: 16),
                if (autoCleanupEnabled)
                  _buildCleanupIntervalSection(context),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildBehaviorActions(context),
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

  Widget _buildCleanupIntervalSection(BuildContext context) {
    final intervals = [
      {'value': 5, 'label': '5 minutes'},
      {'value': 15, 'label': '15 minutes'},
      {'value': 30, 'label': '30 minutes'},
      {'value': 60, 'label': '1 hour'},
      {'value': 180, 'label': '3 hours'},
      {'value': 360, 'label': '6 hours'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cleanup Interval',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: intervals.map((interval) {
            final isSelected = autoCleanupInterval == interval['value'];
            return ElevatedButton(
              onPressed: () {
                onUpdateInt('autoCleanupInterval', interval['value'] as int);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                foregroundColor: isSelected
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              child: Text(interval['label'] as String),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBehaviorActions(BuildContext context) {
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