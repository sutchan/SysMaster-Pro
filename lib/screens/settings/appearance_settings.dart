import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

part 'appearance_settings_sections.dart';

typedef UpdateCallback = void Function(String key, String value);
typedef SaveCallback = void Function();

class AppearanceSettings extends StatelessWidget {
  final String themeMode;
  final String language;
  final String uiMode;
  final UpdateCallback onUpdate;
  final SaveCallback onSave;
  final SaveCallback onReset;

  const AppearanceSettings({
    super.key,
    required this.themeMode,
    required this.language,
    required this.uiMode,
    required this.onUpdate,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('settings-appearance'),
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
                Text('UI Mode', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                const Text(
                  'Simple shows only core functions; Expert shows all advanced features.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                _buildUiModeOptions(context),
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

}
