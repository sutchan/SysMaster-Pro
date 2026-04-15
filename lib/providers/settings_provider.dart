// 文件名: settings_provider.dart
// 版本: 1.0.11
// 更新日期: 2026-01-10
// 作者: Sut
// 描述: 设置提供器，管理应用设置的状态
import 'package:flutter/foundation.dart';
import '../models/settings.dart';
import '../services/system/settings_service.dart';

// 设置提供器，管理应用设置的状态
class SettingsProvider extends ChangeNotifier {
  // 使用AppSettings类型
  late AppSettings _settings;
  // 设置服务
  final SettingsService _settingsService = SettingsService();
  
  // 获取当前设置
  AppSettings get settings => _settings;
  
  // 构造函数
  SettingsProvider() {
    // 初始化设置
    _settings = AppSettings.defaultSettings();
    // 加载设置
    loadSettings();
  }
  
  // 加载设置
  Future<void> loadSettings() async {
    try {
      _settings = await _settingsService.loadSettings();
      notifyListeners();
    } catch (e) {
      // 加载失败，使用默认设置
      _settings = AppSettings.defaultSettings();
      notifyListeners();
    }
  }

  // 保存设置
  Future<void> saveSettings() async {
    await _settingsService.saveSettings(_settings);
  }
  
  // 更新设置
  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    notifyListeners();
    await saveSettings();
  }
  
  // 重置设置
  Future<void> resetSettings() async {
    _settings = AppSettings.defaultSettings();
    notifyListeners();
    await saveSettings();
  }
}

