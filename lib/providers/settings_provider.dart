// lib/providers/settings_provider.dart v1.8.47
import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/models/settings.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/services/system/settings_service.dart'; // SettingsService 具体实现，line 13 默认构造使用

// 设置提供器（代码审查改进 §1：SettingsServicePort 构造函数注入，默认取单例）。
// 保持零参构造（main.dart 用 SettingsProvider() 创建）与 `settings` getter，UI 无需改动。
class SettingsProvider extends ChangeNotifier {
  late AppSettings _settings;
  final SettingsServicePort _settingsService;

  SettingsProvider({SettingsServicePort? service})
      : _settingsService = service ?? SettingsService() {
    // 初始化设置
    _settings = AppSettings.defaultSettings();
    // 加载设置
    loadSettings();
  }

  // 获取当前设置
  AppSettings get settings => _settings;

  // 加载设置
  Future<void> loadSettings() async {
    try {
      _settings = await _settingsService.loadSettings();
      notifyListeners();
    } on Exception catch (_) {
      // 加载失败，使用默认设置
      _settings = AppSettings.defaultSettings();
      notifyListeners();
    }
  }

  // 保存设置
  Future<void> saveSettings() async {
    await _settingsService.saveSettings(_settings);
  }

  // 更新设置：先更新内存并通知，持久化失败时回滚内存，保证内存与磁盘一致。
  Future<void> updateSettings(AppSettings newSettings) async {
    final previous = _settings;
    _settings = newSettings;
    notifyListeners();
    try {
      await saveSettings();
    } on Exception catch (_) {
      // 保存失败，回滚内存设置并重新通知（SEC-009：不向调用方暴露原始异常）
      _settings = previous;
      notifyListeners();
      throw Exception('设置保存失败');
    }
  }

  // 重置设置：持久化失败时回滚到原设置。
  Future<void> resetSettings() async {
    final previous = _settings;
    _settings = AppSettings.defaultSettings();
    notifyListeners();
    try {
      await saveSettings();
    } on Exception catch (_) {
      _settings = previous;
      notifyListeners();
      throw Exception('设置重置失败');
    }
  }
}
