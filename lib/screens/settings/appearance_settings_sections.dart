// 外观设置·分区构建组：界面模式/主题/语言/操作区。
part of 'appearance_settings.dart';

extension AppearanceSettingsSections on AppearanceSettings {
  Widget _buildUiModeOptions(BuildContext context) {
    final options = [
      {'value': 'simple', 'label': 'Simple Mode', 'icon': Icons.spa_outlined},
      {'value': 'expert', 'label': 'Expert Mode', 'icon': Icons.tune},
    ];

    return Column(
      children: options.map((option) {
        final isSelected = uiMode == option['value'];
        return InkWell(
          onTap: () {
            onUpdate('uiMode', option['value'] as String);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              children: [
                Semantics(
                  identifier: 'appearance_ui_mode_radio',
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

  Widget _buildThemeModeOptions(BuildContext context) {
    final themeOptions = [
      {
        'value': 'light',
        'label': 'Light Mode',
        'icon': Icons.wb_sunny_outlined,
      },
      {
        'value': 'dark',
        'label': 'Dark Mode',
        'icon': Icons.nightlight_round_outlined,
      },
      {
        'value': 'system',
        'label': 'Follow System',
        'icon': Icons.settings_system_daydream_outlined,
      },
    ];

    return Column(
      children: themeOptions.map((option) {
        final isSelected = themeMode == option['value'];
        return InkWell(
          onTap: () {
            onUpdate('themeMode', option['value'] as String);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              children: [
                Semantics(
                  identifier: 'appearance_theme_radio',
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
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              children: [
                Semantics(
                  identifier: 'appearance_language_radio',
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
        SysButton(
          onPressed: onReset,
          label: 'Reset to Default',
          variant: SysButtonVariant.ghost,
        ),
        const SizedBox(width: 16),
        SysButton(onPressed: onSave, label: 'Save Settings'),
      ],
    );
  }
}
