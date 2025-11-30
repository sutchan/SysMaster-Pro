/// 文件名: settings_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 设置服务，负责应用设置的存储、加载和管理
/// 作者: Sut

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/settings.dart';
import '../modules/log_manager.dart';

class SettingsService {
  /// 设置文件路径
  static const String _settingsFileName = 'app_settings.json';
  
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  
  /// 获取应用文档目录
  Future<Directory> _getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory;
  }
  
  /// 获取设置文件路径
  Future<String> _getSettingsFilePath() async {
    final directory = await _getAppDirectory();
    return '${directory.path}/$_settingsFileName';
  }
  
  /// 加载设置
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
        await _logManager.logInfo('设置加载成功', 'SettingsService');
        return settings;
      } else {
        await _logManager.logInfo('设置文件不存在，使用默认设置', 'SettingsService');
        return AppSettings.defaultSettings();
      }
    } catch (e) {
      await _logManager.logError('加载设置失败: $e', 'SettingsService');
      return AppSettings.defaultSettings();
    }
  }
  
  /// 保存设置
  /// 
  /// 灏嗗簲鐢ㄧ▼搴忚缃繚瀛樺埌鏈湴瀛樺偍
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      
      final json = settings.toJson();
      final content = jsonEncode(json);
      
      await file.writeAsString(content);
      await _logManager.logInfo('设置保存成功', 'SettingsService');
      return true;
    } catch (e) {
      await _logManager.logError('保存设置失败: $e', 'SettingsService');
      return false;
    }
  }
  
  /// 重置设置
  /// 
  /// 灏嗗簲鐢ㄧ▼搴忚缃噸缃负榛樿鍊煎苟淇濆瓨
  Future<bool> resetSettings() async {
    try {
      final defaultSettings = AppSettings.defaultSettings();
      return await saveSettings(defaultSettings);
    } catch (e) {
      await _logManager.logError('重置设置失败: $e', 'SettingsService');
      return false;
    }
  }
  
  /// 检查设置文件是否存在
  Future<bool> settingsFileExists() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      await _logManager.logError('检查设置文件失败: $e', 'SettingsService');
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
      await _logManager.logError('获取设置文件大小失败: $e', 'SettingsService');
      return 0;
    }
  }
}
