/// :? settings_service.dart
/// : 1.0.7
/// : 2025-11-30
/// : 
/// : Sut

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/settings.dart';
import '../modules/log_manager.dart';

class SettingsService {
  /// :
  static const String _settingsFileName = 'app_settings.json';
  
  final LogManager _logManager = LogManager();
  
  /// 
  Future<Directory> _getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory;
  }
  
  /// :
  Future<String> _getSettingsFilePath() async {
    final directory = await _getAppDirectory();
    return '${directory.path}/$_settingsFileName';
  }
  
  /// 
  /// 
  /// :
  Future<AppSettings> loadSettings() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      
      if (await file.exists()) {
        final content = await file.readAsString();
        final json = jsonDecode(content);
        final settings = AppSettings.fromJson(json);
        await _logManager.logInfo('', 'SettingsService');
        return settings;
      } else {
        await _logManager.logInfo(':', 'SettingsService');
        return AppSettings.defaultSettings();
      }
    } catch (e) {
      await _logManager.logError(': $e', 'SettingsService');
      return AppSettings.defaultSettings();
    }
  }
  
  /// 
  /// 
  /// 
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      
      final json = settings.toJson();
      final content = jsonEncode(json);
      
      await file.writeAsString(content);
      await _logManager.logInfo('', 'SettingsService');
      return true;
    } catch (e) {
      await _logManager.logError(': $e', 'SettingsService');
      return false;
    }
  }
  
  /// 
  /// 
  /// 
  Future<bool> resetSettings() async {
    try {
      final defaultSettings = AppSettings.defaultSettings();
      return await saveSettings(defaultSettings);
    } catch (e) {
      await _logManager.logError(': $e', 'SettingsService');
      return false;
    }
  }
  
  /// 
  /// 
  /// 
  Future<bool> settingsFileExists() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      await _logManager.logError('检查设置文件存在性失败: $e', 'SettingsService');
      return false;
    }
  }
  
  /// :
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
      await _logManager.logError(':: $e', 'SettingsService');
      return 0;
    }
  }
}

