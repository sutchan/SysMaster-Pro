// 日志设置·分区构建组：级别/上限/保留期/操作区。
part of 'logging_settings.dart';

extension LoggingSettingsSections on LoggingSettings {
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
        Text('Log Level', style: Theme.of(context).textTheme.bodyLarge),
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
        Text('Max Log File Size', style: Theme.of(context).textTheme.bodyLarge),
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
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const Text('Reset to Default'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(onPressed: onSave, child: const Text('Save Settings')),
      ],
    );
  }
}
