// 文件名:settings_service.dart
// 版本: 1.1.0
// 更新日期: 2026-01-07 18:37
// 作者: Sut
// 描述: 设置管理服务, 用于加载、保存和重置应用设置
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/settings.dart';
import '../modules/log_manager.dart';

// 设置管理服务, 用于加载、保存和重置应用设置
// 实现浜嗗崟渚嬫寮? 提供应用设置鐨勭鐞嗗姛?
class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  // 工厂构造函数, 返回单例实例
  factory SettingsService() {
    return _instance;
  }
  // 私有构造函数
  SettingsService._internal();
  // 设置文件
  static const String _settingsFileName = 'app_settings.json';
  final LogManager _logManager = LogManager();
  // 鑾峰彇应用鏂囨鐩?
  Future<Directory> _getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory;
  }

  // 鑾峰彇设置文件璺?
  Future<String> _getSettingsFilePath() async {
    final directory = await _getAppDirectory();
    return '${directory.path}/$_settingsFileName';
  }

  // 加载应用设置
  // 浠庢枃浠朵腑璇诲彇设置锛屽鏋滄枃浠朵笉瀛樺湪鍒欒繑鍥為粯璁?
  Future<AppSettings> loadSettings() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      if (await file.exists()) {
        final content = await file.readAsString();
        final json = jsonDecode(content);
        final settings = AppSettings.fromJson(json);
        await _logManager.logInfo('加载设置成功', 'SettingsService');
        return settings;
      } else {
        await _logManager.logInfo('设置文件不存在，使用默认设置', 'SettingsService');
        return AppSettings.defaultSettings();
      }
    } catch (e) {
      await _logManager.logError('加载设置错误: $e', 'SettingsService');
      return AppSettings.defaultSettings();
    }
  }

  // 保存应用设置
  // 灏嗚缃繚瀛樺埌文件涓
  // [settings] 瑕佷繚瀛樼殑应用设?
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      final json = settings.toJson();
      final content = jsonEncode(json);
      await file.writeAsString(content);
      await _logManager.logInfo('保存设置成功', 'SettingsService');
      return true;
    } catch (e) {
      await _logManager.logError('保存设置错误: $e', 'SettingsService');
      return false;
    }
  }

  // 閲嶇疆应用设?
  // 灏嗚缃噸缃负榛樿?
  Future<bool> resetSettings() async {
    try {
      final defaultSettings = AppSettings.defaultSettings();
      return await saveSettings(defaultSettings);
    } catch (e) {
      await _logManager.logError('重置设置错误: $e', 'SettingsService');
      return false;
    }
  }

  // 妫鏌缃枃浠舵槸鍚瓨鍦
  Future<bool> settingsFileExists() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      await _logManager.logError('检查设置文件存在错误: $e', 'SettingsService');
      return false;
    }
  }

  // 鑾峰彇设置文件大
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
      await _logManager.logError('获取设置文件大小错误: $e', 'SettingsService');
      return 0;
    }
  }
}
