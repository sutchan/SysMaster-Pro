// 鏂囦欢鍚?settings_service.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 18:37
// 浣滆€? Sut
// 鎻忚堪: 璁剧疆绠＄悊鏈嶅姟, 鐢ㄤ簬鍔犺浇銆佷繚瀛樺拰閲嶇疆搴旂敤璁剧疆
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/settings.dart';
import '../modules/log_manager.dart';

// 璁剧疆绠＄悊鏈嶅姟, 鐢ㄤ簬鍔犺浇銆佷繚瀛樺拰閲嶇疆搴旂敤璁剧疆
// 瀹炵幇娴滃棗宕熸笟瀣? 鎻愪緵搴旂敤璁剧疆閻ㄥ嫮閻炲棗濮?
class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  // 宸ュ巶鏋勯€犲嚱鏁? 杩斿洖鍗曚緥瀹炰緥
  factory SettingsService() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  SettingsService._internal();
  // 璁剧疆鏂囦欢
  static const String _settingsFileName = 'app_settings.json';
  final LogManager _logManager = LogManager();
  // 閼惧嘲褰囧簲鐢ㄩ弬鍥ㄩ惄?
  Future<Directory> _getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory;
  }

  // 閼惧嘲褰囪缃枃浠剁捄?
  Future<String> _getSettingsFilePath() async {
    final directory = await _getAppDirectory();
    return '${directory.path}/$_settingsFileName';
  }

  // 鍔犺浇搴旂敤璁剧疆
  // 娴犲孩鏋冩禒鏈佃厬鐠囪褰囪缃敍灞介弸婊勬瀮娴犳湹绗夌€涙ê婀崚娆掔箲閸ョ偤绮拋?
  Future<AppSettings> loadSettings() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      if (await file.exists()) {
        final content = await file.readAsString();
        final json = jsonDecode(content);
        final settings = AppSettings.fromJson(json);
        await _logManager.logInfo('鍔犺浇璁剧疆鎴愬姛', 'SettingsService');
        return settings;
      } else {
        await _logManager.logInfo('璁剧疆鏂囦欢涓嶅瓨鍦紝浣跨敤榛樿璁剧疆', 'SettingsService');
        return AppSettings.defaultSettings();
      }
    } catch (e) {
      await _logManager.logError('鍔犺浇璁剧疆閿欒: $e', 'SettingsService');
      return AppSettings.defaultSettings();
    }
  }

  // 淇濆瓨搴旂敤璁剧疆
  // 鐏忓棜缂冪箽鐎涙ê鍩屾枃浠舵稉
  // [settings] 鐟曚椒绻氱€涙娈戝簲鐢ㄨ?
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      final json = settings.toJson();
      final content = jsonEncode(json);
      await file.writeAsString(content);
      await _logManager.logInfo('淇濆瓨璁剧疆鎴愬姛', 'SettingsService');
      return true;
    } catch (e) {
      await _logManager.logError('淇濆瓨璁剧疆閿欒: $e', 'SettingsService');
      return false;
    }
  }

  // 闁插秶鐤嗗簲鐢ㄨ?
  // 鐏忓棜缂冨櫢缂冭礋姒涙?
  Future<bool> resetSettings() async {
    try {
      final defaultSettings = AppSettings.defaultSettings();
      return await saveSettings(defaultSettings);
    } catch (e) {
      await _logManager.logError('閲嶇疆璁剧疆閿欒: $e', 'SettingsService');
      return false;
    }
  }

  // 濡弻缂冩瀮娴犺埖妲搁崥鐡ㄩ崷
  Future<bool> settingsFileExists() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      await _logManager.logError('妫€鏌ヨ缃枃浠跺瓨鍦ㄩ敊璇? $e', 'SettingsService');
      return false;
    }
  }

  // 閼惧嘲褰囪缃枃浠跺ぇ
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
      await _logManager.logError('鑾峰彇璁剧疆鏂囦欢澶у皬閿欒: $e', 'SettingsService');
      return 0;
    }
  }
}

