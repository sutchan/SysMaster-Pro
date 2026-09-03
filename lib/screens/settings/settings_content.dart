// 设置屏分类内容面板：按当前分类渲染对应设置小组件，更新直达
// SettingsEditorController，保存/重置动作上抛给 Screen 层处理。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/screens/settings/advanced_settings.dart';
import 'package:sysmaster_pro/screens/settings/appearance_settings.dart';
import 'package:sysmaster_pro/screens/settings/behavior_settings.dart';
import 'package:sysmaster_pro/screens/settings/logging_settings.dart';
import 'package:sysmaster_pro/screens/settings/navigation_settings.dart';
import 'package:sysmaster_pro/screens/settings/notification_settings.dart';
import 'package:sysmaster_pro/screens/settings/performance_settings.dart';
import 'package:sysmaster_pro/models/settings.dart';
import 'package:sysmaster_pro/screens/settings/settings_editor_controller.dart';

class SettingsContent extends StatelessWidget {
  const SettingsContent({
    super.key,
    required this.controller,
    required this.category,
    required this.onEdit,
    required this.onSave,
    required this.onReset,
  });

  final SettingsEditorController controller;
  final String category;

  /// 编辑后触发上层 setState 重建。
  final VoidCallback onEdit;

  /// 保存（参数为分组对应的提示文案）。
  final void Function(String message) onSave;

  /// 重置确认（参数为标题/正文/应用的默认值闭包）。
  final void Function(String title, String content, VoidCallback apply)
  onReset;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    return switch (category) {
      'navigation' => _navigation(settings),
      'appearance' => _appearance(settings),
      'behavior' => _behavior(settings),
      'performance' => _performance(settings),
      'notifications' => _notifications(settings),
      'logging' => _logging(settings),
      'advanced' => _advanced(settings),
      _ => _navigation(settings),
    };
  }

  Widget _navigation(AppSettings settings) => NavigationSettings(
    navigationItems: settings.navigationItems,
    onUpdateItem: (item) {
      controller.updateNavigationItem(item);
      onEdit();
    },
    onSave: () => onSave('Navigation settings saved'),
    onReset: _reset(
      'Reset Navigation',
      'Are you sure you want to reset navigation settings to default?',
      controller.resetNavigation,
    ),
  );

  Widget _appearance(AppSettings settings) => AppearanceSettings(
    themeMode: settings.themeMode,
    language: settings.language,
    uiMode: settings.uiMode,
    onUpdate: (k, v) {
      controller.updateAppearanceSetting(k, v);
      onEdit();
    },
    onSave: () => onSave('Appearance settings saved'),
    onReset: _reset(
      'Reset Appearance',
      'Are you sure you want to reset appearance settings to default?',
      controller.resetAppearance,
    ),
  );

  Widget _behavior(AppSettings settings) => BehaviorSettings(
    autoStart: settings.autoStart,
    realtimeMonitoring: settings.realtimeMonitoring,
    showPerformanceTips: settings.showPerformanceTips,
    autoCleanupEnabled: settings.autoCleanupEnabled,
    autoCleanupInterval: settings.autoCleanupInterval,
    onUpdateBool: (k, v) {
      controller.updateBehaviorBool(k, v);
      onEdit();
    },
    onUpdateInt: (k, v) {
      controller.updateBehaviorInt(k, v);
      onEdit();
    },
    onSave: () => onSave('Behavior settings saved'),
    onReset: _reset(
      'Reset Behavior',
      'Are you sure you want to reset behavior settings to default?',
      controller.resetBehavior,
    ),
  );

  Widget _performance(AppSettings settings) => PerformanceSettings(
    monitoringFrequency: settings.monitoringFrequency,
    enableAutoOptimization: settings.enableAutoOptimization,
    autoOptimizationThreshold: settings.autoOptimizationThreshold,
    onUpdateInt: (k, v) {
      controller.updatePerformanceInt(k, v);
      onEdit();
    },
    onUpdateBool: (k, v) {
      controller.updatePerformanceBool(k, v);
      onEdit();
    },
    onSave: () => onSave('Performance settings saved'),
    onReset: _reset(
      'Reset Performance',
      'Are you sure you want to reset performance settings to default?',
      controller.resetPerformance,
    ),
  );

  Widget _notifications(AppSettings settings) => NotificationSettings(
    enableNotifications: settings.enableNotifications,
    enableSound: settings.enableSound,
    showToast: settings.showToast,
    enableEmailAlerts: settings.enableEmailAlerts,
    onUpdateBool: (k, v) {
      controller.updateNotificationBool(k, v);
      onEdit();
    },
    onSave: () => onSave('Notification settings saved'),
    onReset: _reset(
      'Reset Notifications',
      'Are you sure you want to reset notification settings to default?',
      controller.resetNotifications,
    ),
  );

  Widget _logging(AppSettings settings) => LoggingSettings(
    enableLogging: settings.enableLogging,
    logLevel: settings.logLevel,
    maxLogSize: settings.maxLogSize,
    enableLogRotation: settings.enableLogRotation,
    logRetentionDays: settings.logRetentionDays,
    onUpdateBool: (k, v) {
      controller.updateLoggingBool(k, v);
      onEdit();
    },
    onUpdateString: (k, v) {
      controller.updateLoggingString(k, v);
      onEdit();
    },
    onUpdateInt: (k, v) {
      controller.updateLoggingInt(k, v);
      onEdit();
    },
    onSave: () => onSave('Logging settings saved'),
    onReset: _reset(
      'Reset Logging',
      'Are you sure you want to reset logging settings to default?',
      controller.resetLogging,
    ),
  );

  Widget _advanced(AppSettings settings) => AdvancedSettings(
    enableDeveloperMode: settings.enableDeveloperMode,
    enableTelemetry: settings.enableTelemetry,
    enableBetaFeatures: settings.enableBetaFeatures,
    useHardwareAcceleration: settings.useHardwareAcceleration,
    onUpdateBool: (k, v) {
      controller.updateAdvancedBool(k, v);
      onEdit();
    },
    onSave: () => onSave('Advanced settings saved'),
    onReset: _reset(
      'Reset Advanced',
      'Are you sure you want to reset advanced settings to default?',
      controller.resetAdvanced,
    ),
  );

  VoidCallback _reset(String title, String content, VoidCallback apply) {
    return () => onReset(title, content, apply);
  }
}
