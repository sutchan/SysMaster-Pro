/// 鏂囦欢鍚? settings_service.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-11-30
/// 鎻忚堪: 璁剧疆鏈嶅姟锛岃礋璐ｅ簲鐢ㄧ▼搴忚缃殑淇濆瓨銆佸姞杞藉拰绠＄悊
/// 浣滆€? Sut

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/settings.dart';
import '../modules/log_manager.dart' as log;

class SettingsService {
  /// 璁剧疆鏂囦欢璺緞
  static const String _settingsFileName = 'app_settings.json';
  
  /// 鑾峰彇搴旂敤鏂囨。鐩綍
  Future<Directory> _getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory;
  }
  
  /// 鑾峰彇璁剧疆鏂囦欢璺緞
  Future<String> _getSettingsFilePath() async {
    final directory = await _getAppDirectory();
    return '${directory.path}/$_settingsFileName';
  }
  
  /// 鍔犺浇璁剧疆
  /// 
  /// 浠庢湰鍦板瓨鍌ㄥ姞杞藉簲鐢ㄧ▼搴忚缃紝濡傛灉鏂囦欢涓嶅瓨鍦ㄥ垯杩斿洖榛樿璁剧疆
  Future<AppSettings> loadSettings() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      
      if (await file.exists()) {
        final content = await file.readAsString();
        final json = jsonDecode(content);
        final settings = AppSettings.fromJson(json);
        log.LogManager.logInfo('璁剧疆鍔犺浇鎴愬姛', 'SettingsService');
        return settings;
      } else {
        log.LogManager.logInfo('璁剧疆鏂囦欢涓嶅瓨鍦紝浣跨敤榛樿璁剧疆', 'SettingsService');
        return AppSettings.defaultSettings;
      }
    } catch (e) {
      log.LogManager.logError('鍔犺浇璁剧疆澶辫触: $e', 'SettingsService');
      return AppSettings.defaultSettings;
    }
  }
  
  /// 淇濆瓨璁剧疆
  /// 
  /// 灏嗗簲鐢ㄧ▼搴忚缃繚瀛樺埌鏈湴瀛樺偍
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      
      final json = settings.toJson();
      final content = jsonEncode(json);
      
      await file.writeAsString(content);
      log.LogManager.logInfo('璁剧疆淇濆瓨鎴愬姛', 'SettingsService');
      return true;
    } catch (e) {
      log.LogManager.logError('淇濆瓨璁剧疆澶辫触: $e', 'SettingsService');
      return false;
    }
  }
  
  /// 閲嶇疆璁剧疆
  /// 
  /// 灏嗗簲鐢ㄧ▼搴忚缃噸缃负榛樿鍊煎苟淇濆瓨
  Future<bool> resetSettings() async {
    try {
      final defaultSettings = AppSettings.defaultSettings;
      return await saveSettings(defaultSettings);
    } catch (e) {
      log.LogManager.logError('閲嶇疆璁剧疆澶辫触: $e', 'SettingsService');
      return false;
    }
  }
  
  /// 妫€鏌ヨ缃枃浠舵槸鍚﹀瓨鍦?  Future<bool> settingsFileExists() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      log.LogManager.logError('妫€鏌ヨ缃枃浠跺け璐? $e', 'SettingsService');
      return false;
    }
  }
  
  /// 鑾峰彇璁剧疆鏂囦欢澶у皬
  Future<int> getSettingsFileSize() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      if (await file.exists()) {
        final size = await file.length();
        return size;
      }
      return 0;
    } catch (e) {
      log.LogManager.logError('鑾峰彇璁剧疆鏂囦欢澶у皬澶辫触: $e', 'SettingsService');
      return 0;
    }
  }
}
