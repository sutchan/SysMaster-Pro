// lib/screens/settings/appearance_settings.dart v1.5.0
import 'package:flutter/material.dart';

typedef UpdateCallback = void Function(String key, String value);
typedef SaveCallback = void Function();

class AppearanceSettings extends StatelessWidget {
  final String themeMode;
  final String language;
  final UpdateCallback onUpdate;
  final SaveCallback onSave;
  final SaveCallback onReset;

  const AppearanceSettings({
    super.key,
    required this.themeMode,
    required this.language,
    required this.onUpdate,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Appearance Settings',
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
                  'Theme Mode',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildThemeModeOptions(context),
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
                  'Language Settings',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                _buildLanguageOptions(context),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildAppearanceActions(context),
      ],
    );
  }

  Widget _buildThemeModeOptions(BuildContext context) {
    final themeOptions = [
      {'value': 'light', 'label': 'Light Mode', 'icon': Icons.wb_sunny_outlined},
      {'value': 'dark', 'label': 'Dark Mode', 'icon': Icons.nightlight_round_outlined},
      {'value': 'system', 'label': 'Follow System', 'icon': Icons.settings_system_daydream_outlined},
    ];

    return Column(
      children: themeOptions.map((option) {
        final isSelected = themeMode == option['value'];
        return InkWell(
          onTap: () {
            onUpdate('themeMode', option['value'] as String);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                Container(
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
                const SizedBox(width: 12),
                Icon(option['icon'] as IconData),
                const SizedBox(width: 12),
                Text(option['label'] as String),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLanguageOptions(BuildContext context) {
    final languageOptions = [
      {'value': 'zh', 'label': 'Chinese', 'icon': Icons.language},
      {'value': 'en', 'label': 'English', 'icon': Icons.language},
    ];

    return Column(
      children: languageOptions.map((option) {
        final isSelected = language == option['value'];
        return InkWell(
          onTap: () {
            onUpdate('language', option['value'] as String);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                Container(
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
                const SizedBox(width: 12),
                Icon(option['icon'] as IconData),
                const SizedBox(width: 12),
                Text(option['label'] as String),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAppearanceActions(BuildContext context) {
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