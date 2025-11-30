/// 文件名: settings_provider.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 设置状态管理，负责应用程序设置的状态管理和通知
/// 作者: Sut

import 'package:flutter/foundation.dart';
import '../models/settings.dart';
import '../services/settings_service.dart';

class SettingsProvider with ChangeNotifier {
  /// 设置数据
  AppSettings _settings = AppSettings.defaultSettings;
  
  /// 设置服务
  final SettingsService _settingsService = SettingsService();
  
  /// 是否已加载设置
  bool _isLoaded = false;
  
  /// 获取设置
  AppSettings get settings => _settings;
  
  /// 获取是否已加载设置
  bool get isLoaded => _isLoaded;
  
  /// 加载设置
  Future<void> loadSettings() async {
    if (!_isLoaded) {
      _settings = await _settingsService.loadSettings();
      _isLoaded = true;
      notifyListeners();
    }
  }
  
  /// 更新设置
  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    notifyListeners();
    await _settingsService.saveSettings(newSettings);
  }
  
  /// 更新自动启动设置
  Future<void> updateAutoStart(bool value) async {
    _settings = AppSettings(
      autoStart: value,
      realTimeMonitoring: _settings.realTimeMonitoring,
      notificationsEnabled: _settings.notificationsEnabled,
      themeMode: _settings.themeMode,
      language: _settings.language,
      loggingEnabled: _settings.loggingEnabled,
      logLevel: _settings.logLevel,
      autoCleanupEnabled: _settings.autoCleanupEnabled,
      autoCleanupInterval: _settings.autoCleanupInterval,
      performanceTipsEnabled: _settings.performanceTipsEnabled,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 更新实时监控设置
  Future<void> updateRealTimeMonitoring(bool value) async {
    _settings = AppSettings(
      autoStart: _settings.autoStart,
      realTimeMonitoring: value,
      notificationsEnabled: _settings.notificationsEnabled,
      themeMode: _settings.themeMode,
      language: _settings.language,
      loggingEnabled: _settings.loggingEnabled,
      logLevel: _settings.logLevel,
      autoCleanupEnabled: _settings.autoCleanupEnabled,
      autoCleanupInterval: _settings.autoCleanupInterval,
      performanceTipsEnabled: _settings.performanceTipsEnabled,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 更新通知设置
  Future<void> updateNotificationsEnabled(bool value) async {
    _settings = AppSettings(
      autoStart: _settings.autoStart,
      realTimeMonitoring: _settings.realTimeMonitoring,
      notificationsEnabled: value,
      themeMode: _settings.themeMode,
      language: _settings.language,
      loggingEnabled: _settings.loggingEnabled,
      logLevel: _settings.logLevel,
      autoCleanupEnabled: _settings.autoCleanupEnabled,
      autoCleanupInterval: _settings.autoCleanupInterval,
      performanceTipsEnabled: _settings.performanceTipsEnabled,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 更新主题模式
  Future<void> updateThemeMode(String value) async {
    _settings = AppSettings(
      autoStart: _settings.autoStart,
      realTimeMonitoring: _settings.realTimeMonitoring,
      notificationsEnabled: _settings.notificationsEnabled,
      themeMode: value,
      language: _settings.language,
      loggingEnabled: _settings.loggingEnabled,
      logLevel: _settings.logLevel,
      autoCleanupEnabled: _settings.autoCleanupEnabled,
      autoCleanupInterval: _settings.autoCleanupInterval,
      performanceTipsEnabled: _settings.performanceTipsEnabled,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 更新语言设置
  Future<void> updateLanguage(String value) async {
    _settings = AppSettings(
      autoStart: _settings.autoStart,
      realTimeMonitoring: _settings.realTimeMonitoring,
      notificationsEnabled: _settings.notificationsEnabled,
      themeMode: _settings.themeMode,
      language: value,
      loggingEnabled: _settings.loggingEnabled,
      logLevel: _settings.logLevel,
      autoCleanupEnabled: _settings.autoCleanupEnabled,
      autoCleanupInterval: _settings.autoCleanupInterval,
      performanceTipsEnabled: _settings.performanceTipsEnabled,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 更新日志记录设置
  Future<void> updateLoggingEnabled(bool value) async {
    _settings = AppSettings(
      autoStart: _settings.autoStart,
      realTimeMonitoring: _settings.realTimeMonitoring,
      notificationsEnabled: _settings.notificationsEnabled,
      themeMode: _settings.themeMode,
      language: _settings.language,
      loggingEnabled: value,
      logLevel: _settings.logLevel,
      autoCleanupEnabled: _settings.autoCleanupEnabled,
      autoCleanupInterval: _settings.autoCleanupInterval,
      performanceTipsEnabled: _settings.performanceTipsEnabled,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 更新日志级别
  Future<void> updateLogLevel(String value) async {
    _settings = AppSettings(
      autoStart: _settings.autoStart,
      realTimeMonitoring: _settings.realTimeMonitoring,
      notificationsEnabled: _settings.notificationsEnabled,
      themeMode: _settings.themeMode,
      language: _settings.language,
      loggingEnabled: _settings.loggingEnabled,
      logLevel: value,
      autoCleanupEnabled: _settings.autoCleanupEnabled,
      autoCleanupInterval: _settings.autoCleanupInterval,
      performanceTipsEnabled: _settings.performanceTipsEnabled,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 更新自动清理设置
  Future<void> updateAutoCleanupEnabled(bool value) async {
    _settings = AppSettings(
      autoStart: _settings.autoStart,
      realTimeMonitoring: _settings.realTimeMonitoring,
      notificationsEnabled: _settings.notificationsEnabled,
      themeMode: _settings.themeMode,
      language: _settings.language,
      loggingEnabled: _settings.loggingEnabled,
      logLevel: _settings.logLevel,
      autoCleanupEnabled: value,
      autoCleanupInterval: _settings.autoCleanupInterval,
      performanceTipsEnabled: _settings.performanceTipsEnabled,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 更新自动清理间隔
  Future<void> updateAutoCleanupInterval(int value) async {
    _settings = AppSettings(
      autoStart: _settings.autoStart,
      realTimeMonitoring: _settings.realTimeMonitoring,
      notificationsEnabled: _settings.notificationsEnabled,
      themeMode: _settings.themeMode,
      language: _settings.language,
      loggingEnabled: _settings.loggingEnabled,
      logLevel: _settings.logLevel,
      autoCleanupEnabled: _settings.autoCleanupEnabled,
      autoCleanupInterval: value,
      performanceTipsEnabled: _settings.performanceTipsEnabled,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 更新性能优化建议设置
  Future<void> updatePerformanceTipsEnabled(bool value) async {
    _settings = AppSettings(
      autoStart: _settings.autoStart,
      realTimeMonitoring: _settings.realTimeMonitoring,
      notificationsEnabled: _settings.notificationsEnabled,
      themeMode: _settings.themeMode,
      language: _settings.language,
      loggingEnabled: _settings.loggingEnabled,
      logLevel: _settings.logLevel,
      autoCleanupEnabled: _settings.autoCleanupEnabled,
      autoCleanupInterval: _settings.autoCleanupInterval,
      performanceTipsEnabled: value,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
  
  /// 重置设置
  Future<void> resetSettings() async {
    _settings = AppSettings.defaultSettings;
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }
}