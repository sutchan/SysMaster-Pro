// lib/screens/settings_screen.dart v1.8.50
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/models/settings.dart';
import 'package:sysmaster_pro/screens/settings/navigation_settings.dart';
import 'package:sysmaster_pro/screens/settings/appearance_settings.dart';
import 'package:sysmaster_pro/screens/settings/behavior_settings.dart';
import 'package:sysmaster_pro/screens/settings/performance_settings.dart';
import 'package:sysmaster_pro/screens/settings/notification_settings.dart';
import 'package:sysmaster_pro/screens/settings/logging_settings.dart';
import 'package:sysmaster_pro/screens/settings/advanced_settings.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late SettingsProvider _settingsProvider;
  late AppSettings _currentSettings;
  String _activeCategory = 'navigation';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _settingsProvider = Provider.of<SettingsProvider>(context);
    _currentSettings = _settingsProvider.settings;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('screen-settings'),
      appBar: AppBar(title: const Text('Settings'), elevation: 0),
      body: Row(
        children: [
          SizedBox(
            width: 240,
            child: Semantics(
              identifier: 'settings_sidebar',
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: ListView(
                  children: [
                    _buildCategoryItem('navigation', 'Navigation', Icons.menu),
                    _buildCategoryItem(
                      'appearance',
                      'Appearance',
                      Icons.color_lens,
                    ),
                    _buildCategoryItem(
                      'behavior',
                      'Behavior',
                      Icons.settings_applications,
                    ),
                    _buildCategoryItem(
                      'performance',
                      'Performance',
                      Icons.speed,
                    ),
                    _buildCategoryItem(
                      'notifications',
                      'Notifications',
                      Icons.notifications,
                    ),
                    _buildCategoryItem('logging', 'Logging', Icons.list_alt),
                    _buildCategoryItem('advanced', 'Advanced', Icons.tune),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              identifier: 'settings_content',
              child: Container(
                padding: const EdgeInsets.all(24),
                child: _buildSettingsContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String id, String title, IconData icon) {
    final isActive = _activeCategory == id;
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: isActive,
      selectedColor: Theme.of(context).colorScheme.primary,
      selectedTileColor: Theme.of(
        context,
      ).colorScheme.primary.withValues(alpha: 0.1),
      onTap: () {
        setState(() {
          _activeCategory = id;
        });
      },
    );
  }

  Widget _buildSettingsContent() {
    switch (_activeCategory) {
      case 'navigation':
        return NavigationSettings(
          navigationItems: _currentSettings.navigationItems,
          onUpdateItem: _updateNavigationItem,
          onSave: _saveNavigation,
          onReset: _resetNavigation,
        );
      case 'appearance':
        return AppearanceSettings(
          themeMode: _currentSettings.themeMode,
          language: _currentSettings.language,
          uiMode: _currentSettings.uiMode,
          onUpdate: _updateAppearanceSetting,
          onSave: _saveAppearance,
          onReset: _resetAppearance,
        );
      case 'behavior':
        return BehaviorSettings(
          autoStart: _currentSettings.autoStart,
          realtimeMonitoring: _currentSettings.realtimeMonitoring,
          showPerformanceTips: _currentSettings.showPerformanceTips,
          autoCleanupEnabled: _currentSettings.autoCleanupEnabled,
          autoCleanupInterval: _currentSettings.autoCleanupInterval,
          onUpdateBool: _updateBehaviorBool,
          onUpdateInt: _updateBehaviorInt,
          onSave: _saveBehavior,
          onReset: _resetBehavior,
        );
      case 'performance':
        return PerformanceSettings(
          monitoringFrequency: _currentSettings.monitoringFrequency,
          enableAutoOptimization: _currentSettings.enableAutoOptimization,
          autoOptimizationThreshold: _currentSettings.autoOptimizationThreshold,
          onUpdateInt: _updatePerformanceInt,
          onUpdateBool: _updatePerformanceBool,
          onSave: _savePerformance,
          onReset: _resetPerformance,
        );
      case 'notifications':
        return NotificationSettings(
          enableNotifications: _currentSettings.enableNotifications,
          enableSound: _currentSettings.enableSound,
          showToast: _currentSettings.showToast,
          enableEmailAlerts: _currentSettings.enableEmailAlerts,
          onUpdateBool: _updateNotificationBool,
          onSave: _saveNotifications,
          onReset: _resetNotifications,
        );
      case 'logging':
        return LoggingSettings(
          enableLogging: _currentSettings.enableLogging,
          logLevel: _currentSettings.logLevel,
          maxLogSize: _currentSettings.maxLogSize,
          enableLogRotation: _currentSettings.enableLogRotation,
          logRetentionDays: _currentSettings.logRetentionDays,
          onUpdateBool: _updateLoggingBool,
          onUpdateString: _updateLoggingString,
          onUpdateInt: _updateLoggingInt,
          onSave: _saveLogging,
          onReset: _resetLogging,
        );
      case 'advanced':
        return AdvancedSettings(
          enableDeveloperMode: _currentSettings.enableDeveloperMode,
          enableTelemetry: _currentSettings.enableTelemetry,
          enableBetaFeatures: _currentSettings.enableBetaFeatures,
          useHardwareAcceleration: _currentSettings.useHardwareAcceleration,
          onUpdateBool: _updateAdvancedBool,
          onSave: _saveAdvanced,
          onReset: _resetAdvanced,
        );
      default:
        return NavigationSettings(
          navigationItems: _currentSettings.navigationItems,
          onUpdateItem: _updateNavigationItem,
          onSave: _saveNavigation,
          onReset: _resetNavigation,
        );
    }
  }

  void _updateNavigationItem(NavigationItem item) {
    setState(() {
      final items = List<NavigationItem>.from(_currentSettings.navigationItems);
      final index = items.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        items[index] = item;
        _currentSettings = _currentSettings.copyWith(navigationItems: items);
      }
    });
  }

  void _updateAppearanceSetting(String key, String value) {
    setState(() {
      if (key == 'themeMode') {
        _currentSettings = _currentSettings.copyWith(themeMode: value);
      } else if (key == 'language') {
        _currentSettings = _currentSettings.copyWith(language: value);
      } else if (key == 'uiMode') {
        _currentSettings = _currentSettings.copyWith(
          uiMode: value == 'expert' ? 'expert' : 'simple',
        );
      }
    });
  }

  void _updateBehaviorBool(String key, bool value) {
    setState(() {
      switch (key) {
        case 'autoStart':
          _currentSettings = _currentSettings.copyWith(autoStart: value);
          break;
        case 'realtimeMonitoring':
          _currentSettings = _currentSettings.copyWith(
            realtimeMonitoring: value,
          );
          break;
        case 'showPerformanceTips':
          _currentSettings = _currentSettings.copyWith(
            showPerformanceTips: value,
          );
          break;
        case 'autoCleanupEnabled':
          _currentSettings = _currentSettings.copyWith(
            autoCleanupEnabled: value,
          );
          break;
      }
    });
  }

  void _updateBehaviorInt(String key, int value) {
    setState(() {
      if (key == 'autoCleanupInterval') {
        _currentSettings = _currentSettings.copyWith(
          autoCleanupInterval: value,
        );
      }
    });
  }

  void _updatePerformanceInt(String key, int value) {
    setState(() {
      switch (key) {
        case 'monitoringFrequency':
          _currentSettings = _currentSettings.copyWith(
            monitoringFrequency: value,
          );
          break;
        case 'autoOptimizationThreshold':
          _currentSettings = _currentSettings.copyWith(
            autoOptimizationThreshold: value,
          );
          break;
      }
    });
  }

  void _updatePerformanceBool(String key, bool value) {
    setState(() {
      if (key == 'enableAutoOptimization') {
        _currentSettings = _currentSettings.copyWith(
          enableAutoOptimization: value,
        );
      }
    });
  }

  void _updateNotificationBool(String key, bool value) {
    setState(() {
      switch (key) {
        case 'enableNotifications':
          _currentSettings = _currentSettings.copyWith(
            enableNotifications: value,
          );
          break;
        case 'enableSound':
          _currentSettings = _currentSettings.copyWith(enableSound: value);
          break;
        case 'showToast':
          _currentSettings = _currentSettings.copyWith(showToast: value);
          break;
        case 'enableEmailAlerts':
          _currentSettings = _currentSettings.copyWith(
            enableEmailAlerts: value,
          );
          break;
      }
    });
  }

  void _updateLoggingBool(String key, bool value) {
    setState(() {
      switch (key) {
        case 'enableLogging':
          _currentSettings = _currentSettings.copyWith(enableLogging: value);
          break;
        case 'enableLogRotation':
          _currentSettings = _currentSettings.copyWith(
            enableLogRotation: value,
          );
          break;
      }
    });
  }

  void _updateLoggingString(String key, String value) {
    setState(() {
      if (key == 'logLevel') {
        _currentSettings = _currentSettings.copyWith(logLevel: value);
      }
    });
  }

  void _updateLoggingInt(String key, int value) {
    setState(() {
      switch (key) {
        case 'maxLogSize':
          _currentSettings = _currentSettings.copyWith(maxLogSize: value);
          break;
        case 'logRetentionDays':
          _currentSettings = _currentSettings.copyWith(logRetentionDays: value);
          break;
      }
    });
  }

  void _updateAdvancedBool(String key, bool value) {
    setState(() {
      switch (key) {
        case 'enableDeveloperMode':
          _currentSettings = _currentSettings.copyWith(
            enableDeveloperMode: value,
          );
          break;
        case 'enableTelemetry':
          _currentSettings = _currentSettings.copyWith(enableTelemetry: value);
          break;
        case 'enableBetaFeatures':
          _currentSettings = _currentSettings.copyWith(
            enableBetaFeatures: value,
          );
          break;
        case 'useHardwareAcceleration':
          _currentSettings = _currentSettings.copyWith(
            useHardwareAcceleration: value,
          );
          break;
      }
    });
  }

  void _saveNavigation() {
    _settingsProvider.updateSettings(_currentSettings);
    SysToast.show(
      context,
      'Navigation settings saved',
      type: SysToastType.success,
    );
  }

  void _resetNavigation() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Navigation'),
        content: const Text(
          'Are you sure you want to reset navigation settings to default?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSettings = _currentSettings.copyWith(
                  navigationItems: AppSettings.defaultNavigationItems(),
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _saveAppearance() {
    _settingsProvider.updateSettings(_currentSettings);
    SysToast.show(
      context,
      'Appearance settings saved',
      type: SysToastType.success,
    );
  }

  void _resetAppearance() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Appearance'),
        content: const Text(
          'Are you sure you want to reset appearance settings to default?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSettings = _currentSettings.copyWith(
                  uiMode: 'simple',
                  themeMode: 'system',
                  language: 'zh',
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _saveBehavior() {
    _settingsProvider.updateSettings(_currentSettings);
    SysToast.show(
      context,
      'Behavior settings saved',
      type: SysToastType.success,
    );
  }

  void _resetBehavior() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Behavior'),
        content: const Text(
          'Are you sure you want to reset behavior settings to default?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSettings = _currentSettings.copyWith(
                  autoStart: false,
                  realtimeMonitoring: true,
                  showPerformanceTips: true,
                  autoCleanupEnabled: false,
                  autoCleanupInterval: 30,
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _savePerformance() {
    _settingsProvider.updateSettings(_currentSettings);
    SysToast.show(
      context,
      'Performance settings saved',
      type: SysToastType.success,
    );
  }

  void _resetPerformance() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Performance'),
        content: const Text(
          'Are you sure you want to reset performance settings to default?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSettings = _currentSettings.copyWith(
                  monitoringFrequency: 1000,
                  enableAutoOptimization: false,
                  autoOptimizationThreshold: 80,
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _saveNotifications() {
    _settingsProvider.updateSettings(_currentSettings);
    SysToast.show(
      context,
      'Notification settings saved',
      type: SysToastType.success,
    );
  }

  void _resetNotifications() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Notifications'),
        content: const Text(
          'Are you sure you want to reset notification settings to default?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSettings = _currentSettings.copyWith(
                  enableNotifications: true,
                  enableSound: true,
                  showToast: true,
                  enableEmailAlerts: false,
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _saveLogging() {
    _settingsProvider.updateSettings(_currentSettings);
    SysToast.show(
      context,
      'Logging settings saved',
      type: SysToastType.success,
    );
  }

  void _resetLogging() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Logging'),
        content: const Text(
          'Are you sure you want to reset logging settings to default?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSettings = _currentSettings.copyWith(
                  enableLogging: true,
                  logLevel: 'info',
                  maxLogSize: 10,
                  enableLogRotation: true,
                  logRetentionDays: 7,
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _saveAdvanced() {
    _settingsProvider.updateSettings(_currentSettings);
    SysToast.show(
      context,
      'Advanced settings saved',
      type: SysToastType.success,
    );
  }

  void _resetAdvanced() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Advanced'),
        content: const Text(
          'Are you sure you want to reset advanced settings to default?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentSettings = _currentSettings.copyWith(
                  enableDeveloperMode: false,
                  enableTelemetry: true,
                  enableBetaFeatures: false,
                  useHardwareAcceleration: true,
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
