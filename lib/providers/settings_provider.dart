// lib/providers/settings_provider.dart v1.7.1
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

  // 更新设置：先更新内存并通知，持久化失败时回滚内存，保证内存与磁盘一致。
  Future<void> updateSettings(AppSettings newSettings) async {
    final previous = _settings;
    _settings = newSettings;
    notifyListeners();
    try {
      await saveSettings();
    } catch (e) {
      // 保存失败，回滚内存设置并重新通知
      _settings = previous;
      notifyListeners();
      rethrow;
    }
  }

  // 重置设置：持久化失败时回滚到原设置。
  Future<void> resetSettings() async {
    final previous = _settings;
    _settings = AppSettings.defaultSettings();
    notifyListeners();
    try {
      await saveSettings();
    } catch (e) {
      _settings = previous;
      notifyListeners();
      rethrow;
    }
  }
}

