// 设置编辑器·分区更新组：性能/通知/日志/高级分区更新。
part of 'settings_editor_controller.dart';

extension SettingsEditorSections on SettingsEditorController {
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
