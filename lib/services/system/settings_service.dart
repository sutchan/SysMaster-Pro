import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sysmaster_pro/models/settings.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/services/service_ports.dart';

// 设置管理服务，用于加载、保存和重置应用设置
// 实现了单例模式，提供应用设置的管理功能
class SettingsService implements SettingsServicePort {
  static final SettingsService _instance = SettingsService._internal();
  // 工厂构造函数，返回单例实例
  factory SettingsService() {
    return _instance;
  }
  // 私有构造函数
  SettingsService._internal();
  // 设置文件
  static const String _settingsFileName = 'app_settings.json';
  final LogManager _logManager = LogManager();
  // 获取应用目录
  Future<Directory> _getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory;
  }

  // 获取设置文件路径
  Future<String> _getSettingsFilePath() async {
    final directory = await _getAppDirectory();
    return '${directory.path}/$_settingsFileName';
  }

  // 加载应用设置
  // 如果设置文件存在则加载，不存在则使用默认设置
  @override
  Future<AppSettings> loadSettings() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      if (await file.exists()) {
        final content = await file.readAsString();
        final decoded = jsonDecode(content);
        if (decoded is! Map<String, dynamic>) {
          await _logManager.logError(
            '设置文件格式错误，使用默认设置',
            'SettingsService',
          );
          return AppSettings.defaultSettings();
        }
        final settings = AppSettings.fromJson(decoded);
        await _logManager.logInfo('加载设置成功', 'SettingsService');
        return settings;
      } else {
        await _logManager.logInfo('设置文件不存在，使用默认设置', 'SettingsService');
        return AppSettings.defaultSettings();
      }
    } on Object catch (e) {
      await _logManager.logError('加载设置错误: $e', 'SettingsService');
      return AppSettings.defaultSettings();
    }
  }

  // 保存应用设置
  // 将应用设置保存到文件中
  // [settings] 要保存的应用设置
  @override
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      final json = settings.toJson();
      final content = jsonEncode(json);
      await file.writeAsString(content);
      await _logManager.logInfo('保存设置成功', 'SettingsService');
      return true;
    } on Exception catch (e) {
      await _logManager.logError('保存设置错误: $e', 'SettingsService');
      return false;
    }
  }

  // 重置应用设置
  // 将应用设置重置为默认值
  @override
  Future<bool> resetSettings() async {
    try {
      final defaultSettings = AppSettings.defaultSettings();
      return await saveSettings(defaultSettings);
    } on Exception catch (e) {
      await _logManager.logError('重置设置错误: $e', 'SettingsService');
      return false;
    }
  }

  // 检查设置文件是否存在
  Future<bool> settingsFileExists() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      return await file.exists();
    } on Exception catch (e) {
      await _logManager.logError('检查设置文件存在错误: $e', 'SettingsService');
      return false;
    }
  }

  // 获取设置文件大小
  Future<int> getSettingsFileSize() async {
    try {
      final filePath = await _getSettingsFilePath();
      final file = File(filePath);
      if (await file.exists()) {
        final size = await file.length();
        return size;
      }
      return 0;
    } on Exception catch (e) {
      await _logManager.logError('获取设置文件大小错误: $e', 'SettingsService');
      return 0;
    }
  }
}
