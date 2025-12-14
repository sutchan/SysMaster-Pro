/ 文件鍚? settings_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-01
// 作者? Sut
// 描述: 设置绠＄悊服务锛岀敤浜庡姞杞姐€佷繚瀛樺拰閲嶇疆搴旂敤设置
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/settings.dart';
import '../modules/log_manager.dart';
// 设置绠＄悊服务锛岀敤浜庡姞杞姐€佷繚瀛樺拰閲嶇疆搴旂敤设置
// 实现浜嗗崟渚嬫ā寮忥紝鎻愪緵搴旂敤设置鐨勭鐞嗗姛鑳?
class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  // 宸ュ巶鏋勯€犲嚱鏁帮紝返回鍗曚緥实例
  factory SettingsService() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  SettingsService._internal();
  // 设置文件鍚?
  static const String _settingsFileName = 'app_settings.json';
  final LogManager _logManager = LogManager();
  // 鑾峰彇搴旂敤鏂囨。鐩綍
  Future<Directory> _getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory;
  }
  // 鑾峰彇设置文件璺緞
  Future<String> _getSettingsFilePath() async {
    final directory = await _getAppDirectory();
    return '${directory.path}/$_settingsFileName';
  }
  // 加载搴旂敤设置
  // 浠庢枃浠朵腑璇诲彇设置锛屽鏋滄枃浠朵笉瀛樺湪鍒欒繑鍥為粯璁よ缃?
  Future<AppSettings> loadSettings() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      if (await file.exists()) {
        final content = await file.readAsString();
        final json = jsonDecode(content);
        final settings = AppSettings.fromJson(json);
        await _logManager.logInfo('加载设置鎴愬姛', 'SettingsService');
        return settings;
      } else {
        await _logManager.logInfo('设置文件涓嶅瓨鍦紝浣跨敤榛樿设置', 'SettingsService');
        return AppSettings.defaultSettings();
      }
    } catch (e) {
      await _logManager.logError('加载设置错误: $e', 'SettingsService');
      return AppSettings.defaultSettings();
    }
  }
  // 保存搴旂敤设置
  // 灏嗚缃繚瀛樺埌文件涓?
  // [settings] 瑕佷繚瀛樼殑搴旂敤设置
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      final json = settings.toJson();
      final content = jsonEncode(json);
      await file.writeAsString(content);
      await _logManager.logInfo('保存设置鎴愬姛', 'SettingsService');
      return true;
    } catch (e) {
      await _logManager.logError('保存设置错误: $e', 'SettingsService');
      return false;
    }
  }
  // 閲嶇疆搴旂敤设置
  // 灏嗚缃噸缃负榛樿鍊?
  Future<bool> resetSettings() async {
    try {
      final defaultSettings = AppSettings.defaultSettings();
      return await saveSettings(defaultSettings);
    } catch (e) {
      await _logManager.logError('閲嶇疆设置错误: $e', 'SettingsService');
      return false;
    }
  }
  // 妫€鏌ヨ缃枃浠舵槸鍚﹀瓨鍦?
  Future<bool> settingsFileExists() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      await _logManager.logError('妫€鏌ヨ缃枃浠跺瓨鍦ㄦ€уけ璐? $e', 'SettingsService');
      return false;
    }
  }
  // 鑾峰彇设置文件澶у皬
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
      await _logManager.logError('鑾峰彇设置文件澶у皬错误: $e', 'SettingsService');
      return 0;
    }
  }
}
