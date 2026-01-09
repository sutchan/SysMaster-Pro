// 鏂囦欢鍚? settings_provider.dart
// 鐗堟湰: 1.0.11
// 鏇存柊鏃ユ湡: 2025-12-27
// 浣滆€? Sut
// 鎻忚堪: 璁剧疆鎻愪緵鑰咃紝绠＄悊搴旂敤璁剧疆鐨勭姸鎬?import 'package:flutter/foundation.dart';
import '../models/settings.dart';
import '../services/settings_service.dart';

// 璁剧疆鎻愪緵鑰咃紝绠＄悊搴旂敤璁剧疆鐨勭姸鎬?class SettingsProvider extends ChangeNotifier {
  // 浣跨敤AppSettings妯″瀷
  late AppSettings _settings;
  // 璁剧疆鏈嶅姟
  final SettingsService _settingsService = SettingsService();
  
  // 鑾峰彇褰撳墠璁剧疆
  AppSettings get settings => _settings;
  
  // 鏋勯€犲嚱鏁?  SettingsProvider() {
    // 鍒濆鍖栬缃?    _settings = AppSettings.defaultSettings();
    // 鍔犺浇璁剧疆
    loadSettings();
  }
  
  // 鍔犺浇璁剧疆
  Future<void> loadSettings() async {
    try {
      _settings = await _settingsService.loadSettings();
      notifyListeners();
    } catch (e) {
      // 鍔犺浇澶辫触锛屼娇鐢ㄩ粯璁よ缃?      _settings = AppSettings.defaultSettings();
      notifyListeners();
    }
  }

  // 淇濆瓨璁剧疆
  Future<void> saveSettings() async {
    await _settingsService.saveSettings(_settings);
  }
  
  // 鏇存柊璁剧疆
  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    notifyListeners();
    await saveSettings();
  }
  
  // 閲嶇疆璁剧疆
  Future<void> resetSettings() async {
    _settings = AppSettings.defaultSettings();
    notifyListeners();
    await saveSettings();
  }
}

