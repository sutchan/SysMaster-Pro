/// 文件名: settings_provider.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-01

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

import 'package:flutter/foundation.dart';

import '../models/settings.dart';

import '../services/settings_service.dart';

///

class SettingsProvider extends ChangeNotifier {

  final SettingsService _settingsService = SettingsService();

  ///

  AppSettings _settings = AppSettings.defaultSettings();

  ///

  AppSettings get settings => _settings;

  ///

  SettingsProvider() {

    //

    loadSettings();

  }

  ///

  ///

  ///

  Future<void> loadSettings() async {

    try {

      _settings = await _settingsService.loadSettings();

      notifyListeners();

    } catch (e) {

      //

      _settings = AppSettings.defaultSettings();

      notifyListeners();

    }

  }

  ///

  ///

  ///

  Future<bool> saveSettings() async {

    try {

      final result = await _settingsService.saveSettings(_settings);

      if (result) {

        notifyListeners();

      }

      return result;

    } catch (e) {

      return false;

    }

  }

  ///

  ///

  ///

  Future<bool> resetSettings() async {

    try {

      _settings = AppSettings.defaultSettings();

      final result = await _settingsService.saveSettings(_settings);

      if (result) {

        notifyListeners();

      }

      return result;

    } catch (e) {

      return false;

    }

  }

  ///

  void updateAutoStart(bool value) {

    _settings = _settings.copyWith(autoStart: value);

    saveSettings();

  }

  ///

  void updateRealTimeMonitoring(bool value) {

    _settings = _settings.copyWith(realTimeMonitoring: value);

    saveSettings();

  }

  ///

  void updateNotificationsEnabled(bool value) {

    _settings = _settings.copyWith(notificationsEnabled: value);

    saveSettings();

  }

  ///

  void updateThemeMode(String value) {

    _settings = _settings.copyWith(themeMode: value);

    saveSettings();

  }

  ///

  void updateLanguage(String value) {

    _settings = _settings.copyWith(language: value);

    saveSettings();

  }

  ///

  void updateLoggingEnabled(bool value) {

    _settings = _settings.copyWith(loggingEnabled: value);

    saveSettings();

  }

  ///

  void updateLogLevel(String value) {

    _settings = _settings.copyWith(logLevel: value);

    saveSettings();

  }

  ///

  void updateAutoCleanupEnabled(bool value) {

    _settings = _settings.copyWith(autoCleanupEnabled: value);

    saveSettings();

  }

  ///

  void updateAutoCleanupInterval(int value) {

    _settings = _settings.copyWith(autoCleanupInterval: value);

    saveSettings();

  }

  ///

  void updatePerformanceTipsEnabled(bool value) {

    _settings = _settings.copyWith(performanceTipsEnabled: value);

    saveSettings();

  }

}
