// lib/screens/settings/performance_settings.dart v1.8.9
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

typedef UpdateBoolCallback = void Function(String key, bool value);
typedef UpdateIntCallback = void Function(String key, int value);
typedef SaveCallback = void Function();

class PerformanceSettings extends StatelessWidget {
  final int monitoringFrequency;
  final bool enableAutoOptimization;
  final int autoOptimizationThreshold;
  final UpdateIntCallback onUpdateInt;
  final UpdateBoolCallback onUpdateBool;
  final SaveCallback onSave;
  final SaveCallback onReset;

  const PerformanceSettings({
    super.key,
    required this.monitoringFrequency,
    required this.enableAutoOptimization,
    required this.autoOptimizationThreshold,
    required this.onUpdateInt,
    required this.onUpdateBool,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('settings-performance'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance Settings',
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
                  'Monitoring Frequency',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildMonitoringFrequencyOptions(context),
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
                  'Optimization Suggestions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildSwitchListTile(
                  context,
                  'Auto Optimization',
                  'Automatically apply optimization suggestions',
                  enableAutoOptimization,
                  (value) => onUpdateBool('enableAutoOptimization', value),
                ),
                const SizedBox(height: 16),
                if (enableAutoOptimization)
                  _buildThresholdSection(context),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildPerformanceActions(context),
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

  Widget _buildMonitoringFrequencyOptions(BuildContext context) {
    final frequencies = [
      {'value': 500, 'label': '500ms (High)'},
      {'value': 1000, 'label': '1s (Normal)'},
      {'value': 2000, 'label': '2s (Low)'},
      {'value': 5000, 'label': '5s (Very Low)'},
    ];

    return Column(
      children: frequencies.map((freq) {
        final isSelected = monitoringFrequency == freq['value'];
        return InkWell(
          onTap: () {
            onUpdateInt('monitoringFrequency', freq['value'] as int);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                Semantics(
                  identifier: 'performance_option_radio',
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline,
                        width: isSelected ? 6 : 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(freq['label'] as String),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildThresholdSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Auto Optimization Threshold',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Slider(
          value: autoOptimizationThreshold.toDouble(),
          min: 50,
          max: 95,
          divisions: 9,
          label: '$autoOptimizationThreshold%',
          onChanged: (value) {
            onUpdateInt('autoOptimizationThreshold', value.round());
          },
        ),
        Text('Optimize when memory usage exceeds $autoOptimizationThreshold%'),
      ],
    );
  }

  Widget _buildPerformanceActions(BuildContext context) {
    return Row(
      children: [
        SysButton(
          onPressed: onReset,
          label: 'Reset to Default',
          variant: SysButtonVariant.ghost,
        ),
        const SizedBox(width: 16),
        SysButton(
          onPressed: onSave,
          label: 'Save Settings',
        ),
      ],
    );
  }
}
