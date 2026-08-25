// lib/screens/settings/advanced_settings.dart v1.8.9
import 'package:flutter/material.dart';

typedef UpdateBoolCallback = void Function(String key, bool value);
typedef SaveCallback = void Function();

class AdvancedSettings extends StatelessWidget {
  final bool enableDeveloperMode;
  final bool enableTelemetry;
  final bool enableBetaFeatures;
  final bool useHardwareAcceleration;
  final UpdateBoolCallback onUpdateBool;
  final SaveCallback onSave;
  final SaveCallback onReset;

  const AdvancedSettings({
    super.key,
    required this.enableDeveloperMode,
    required this.enableTelemetry,
    required this.enableBetaFeatures,
    required this.useHardwareAcceleration,
    required this.onUpdateBool,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('settings-advanced'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Advanced Settings',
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
                  'Developer Options',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildSwitchListTile(
                  context,
                  'Developer Mode',
                  'Enable developer tools and debug options',
                  enableDeveloperMode,
                  (value) => onUpdateBool('enableDeveloperMode', value),
                ),
                _buildSwitchListTile(
                  context,
                  'Beta Features',
                  'Enable experimental beta features',
                  enableBetaFeatures,
                  (value) => onUpdateBool('enableBetaFeatures', value),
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
                  'Performance',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildSwitchListTile(
                  context,
                  'Hardware Acceleration',
                  'Use GPU acceleration for rendering',
                  useHardwareAcceleration,
                  (value) => onUpdateBool('useHardwareAcceleration', value),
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
                  'Privacy',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildSwitchListTile(
                  context,
                  'Telemetry',
                  'Send anonymous usage data to improve the app',
                  enableTelemetry,
                  (value) => onUpdateBool('enableTelemetry', value),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildAdvancedActions(context),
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

  Widget _buildAdvancedActions(BuildContext context) {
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
