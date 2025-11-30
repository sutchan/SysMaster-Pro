// 文件名: settings_provider.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 设置提供者，用于管理应用设置

import 'package:flutter/foundation.dart';
import '../models/settings.dart';
import '../services/settings_service.dart';

/// 设置提供者
class SettingsProvider extends ChangeNotifier {
  final SettingsService _settingsService = SettingsService();
  
  /// 当前应用设置
  AppSettings _settings = AppSettings.defaultSettings();
  
  /// 获取当前设置
  AppSettings get settings => _settings;
  
  /// 构造函数
  SettingsProvider() {
    // 初始化时加载设置
    loadSettings();
  }
  
  /// 加载设置
  /// 
  /// 从本地存储加载应用设置
  Future<void> loadSettings() async {
    try {
      _settings = await _settingsService.loadSettings();
      notifyListeners();
    } catch (e) {
      // 如果加载失败，使用默认设置
      _settings = AppSettings.defaultSettings();
      notifyListeners();
    }
  }
  
  /// 保存设置
  /// 
  /// 将当前设置保存到本地存储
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
  
  /// 重置设置
  /// 
  /// 将设置重置为默认值并保存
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
  
  /// 更新开机自启设置
  void updateAutoStart(bool value) {
    _settings = _settings.copyWith(autoStart: value);
    saveSettings();
  }
  
  /// 更新实时监控设置
  void updateRealTimeMonitoring(bool value) {
    _settings = _settings.copyWith(realTimeMonitoring: value);
    saveSettings();
  }
  
  /// 更新通知设置
  void updateNotificationsEnabled(bool value) {
    _settings = _settings.copyWith(notificationsEnabled: value);
    saveSettings();
  }
  
  /// 更新主题模式
  void updateThemeMode(String value) {
    _settings = _settings.copyWith(themeMode: value);
    saveSettings();
  }
  
  /// 更新语言设置
  void updateLanguage(String value) {
    _settings = _settings.copyWith(language: value);
    saveSettings();
  }
  
  /// 更新日志启用状态
  void updateLoggingEnabled(bool value) {
    _settings = _settings.copyWith(loggingEnabled: value);
    saveSettings();
  }
  
  /// 更新日志级别
  void updateLogLevel(String value) {
    _settings = _settings.copyWith(logLevel: value);
    saveSettings();
  }
  
  /// 更新自动清理启用状态
  void updateAutoCleanupEnabled(bool value) {
    _settings = _settings.copyWith(autoCleanupEnabled: value);
    saveSettings();
  }
  
  /// 更新自动清理间隔
  void updateAutoCleanupInterval(int value) {
    _settings = _settings.copyWith(autoCleanupInterval: value);
    saveSettings();
  }
  
  /// 更新性能提示启用状态
  void updatePerformanceTipsEnabled(bool value) {
    _settings = _settings.copyWith(performanceTipsEnabled: value);
    saveSettings();
  }
}