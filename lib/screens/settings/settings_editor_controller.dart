// 设置编辑控制器：把 settings_screen.dart 的 update/reset 样板从 State 抽离
// 到独立类，Screen 仅保留 UI 组装与保存动作（配合 P1 大文件拆分）。
import 'package:sysmaster_pro/models/settings.dart';

/// 承载各设置分组的临时编辑状态，提供纯数据变更方法。
/// 不含持久化与 Toast：保存由 Screen 层调用 [settings] 交由 SettingsProvider 完成。
class SettingsEditorController {
  SettingsEditorController(this._settings);

  AppSettings _settings;

  // 当前编辑中的设置快照
  AppSettings get settings => _settings;

  // —— 导航 ——
  void updateNavigationItem(NavigationItem item) {
    final items = List<NavigationItem>.from(_settings.navigationItems);
    final index = items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      items[index] = item;
      _settings = _settings.copyWith(navigationItems: items);
    }
  }

  void resetNavigation() {
    _settings = _settings.copyWith(
      navigationItems: AppSettings.defaultNavigationItems(),
    );
  }

  // —— 外观 ——
  void updateAppearanceSetting(String key, String value) {
    if (key == 'themeMode') {
      _settings = _settings.copyWith(themeMode: value);
    } else if (key == 'language') {
      _settings = _settings.copyWith(language: value);
    } else if (key == 'uiMode') {
      _settings = _settings.copyWith(
        uiMode: value == 'expert' ? 'expert' : 'simple',
      );
    }
  }

  void resetAppearance() {
    _settings = _settings.copyWith(
      uiMode: 'simple',
      themeMode: 'system',
      language: 'zh',
    );
  }

  // —— 行为 ——
  void updateBehaviorBool(String key, bool value) {
    switch (key) {
      case 'autoStart':
        _settings = _settings.copyWith(autoStart: value);
        break;
      case 'realtimeMonitoring':
        _settings = _settings.copyWith(realtimeMonitoring: value);
        break;
      case 'showPerformanceTips':
        _settings = _settings.copyWith(showPerformanceTips: value);
        break;
      case 'autoCleanupEnabled':
        _settings = _settings.copyWith(autoCleanupEnabled: value);
        break;
    }
  }

  void updateBehaviorInt(String key, int value) {
    if (key == 'autoCleanupInterval') {
      _settings = _settings.copyWith(autoCleanupInterval: value);
    }
  }

  void resetBehavior() {
    _settings = _settings.copyWith(
      autoStart: false,
      realtimeMonitoring: true,
      showPerformanceTips: true,
      autoCleanupEnabled: false,
      autoCleanupInterval: 30,
    );
  }

  // —— 性能 ——
  void updatePerformanceInt(String key, int value) {
    switch (key) {
      case 'monitoringFrequency':
        _settings = _settings.copyWith(monitoringFrequency: value);
        break;
      case 'autoOptimizationThreshold':
        _settings = _settings.copyWith(autoOptimizationThreshold: value);
        break;
    }
  }

  void updatePerformanceBool(String key, bool value) {
    if (key == 'enableAutoOptimization') {
      _settings = _settings.copyWith(enableAutoOptimization: value);
    }
  }

  void resetPerformance() {
    _settings = _settings.copyWith(
      monitoringFrequency: 1000,
      enableAutoOptimization: false,
      autoOptimizationThreshold: 80,
    );
  }

  // —— 通知 ——
  void updateNotificationBool(String key, bool value) {
    switch (key) {
      case 'enableNotifications':
        _settings = _settings.copyWith(enableNotifications: value);
        break;
      case 'enableSound':
        _settings = _settings.copyWith(enableSound: value);
        break;
      case 'showToast':
        _settings = _settings.copyWith(showToast: value);
        break;
      case 'enableEmailAlerts':
        _settings = _settings.copyWith(enableEmailAlerts: value);
        break;
    }
  }

  void resetNotifications() {
    _settings = _settings.copyWith(
      enableNotifications: true,
      enableSound: true,
      showToast: true,
      enableEmailAlerts: false,
    );
  }

  // —— 日志 ——
  void updateLoggingBool(String key, bool value) {
    switch (key) {
      case 'enableLogging':
        _settings = _settings.copyWith(enableLogging: value);
        break;
      case 'enableLogRotation':
        _settings = _settings.copyWith(enableLogRotation: value);
        break;
    }
  }

  void updateLoggingString(String key, String value) {
    if (key == 'logLevel') {
      _settings = _settings.copyWith(logLevel: value);
    }
  }

  void updateLoggingInt(String key, int value) {
    switch (key) {
      case 'maxLogSize':
        _settings = _settings.copyWith(maxLogSize: value);
        break;
      case 'logRetentionDays':
        _settings = _settings.copyWith(logRetentionDays: value);
        break;
    }
  }

  void resetLogging() {
    _settings = _settings.copyWith(
      enableLogging: true,
      logLevel: 'info',
      maxLogSize: 10,
      enableLogRotation: true,
      logRetentionDays: 7,
    );
  }

  // —— 高级 ——
  void updateAdvancedBool(String key, bool value) {
    switch (key) {
      case 'enableDeveloperMode':
        _settings = _settings.copyWith(enableDeveloperMode: value);
        break;
      case 'enableTelemetry':
        _settings = _settings.copyWith(enableTelemetry: value);
        break;
      case 'enableBetaFeatures':
        _settings = _settings.copyWith(enableBetaFeatures: value);
        break;
      case 'useHardwareAcceleration':
        _settings = _settings.copyWith(useHardwareAcceleration: value);
        break;
    }
  }

  void resetAdvanced() {
    _settings = _settings.copyWith(
      enableDeveloperMode: false,
      enableTelemetry: true,
      enableBetaFeatures: false,
      useHardwareAcceleration: true,
    );
  }
}