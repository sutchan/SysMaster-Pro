import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../modules/log_manager.dart';

/// 窗口配置管理类
class WindowManager {
  static final WindowManager _instance = WindowManager._internal();
  factory WindowManager() => _instance;
  
  WindowManager._internal();
  
  /// 加载窗口配置
  Future<Map<String, dynamic>?> loadWindowConfig() async {
    try {
      final Directory appDocDir = await getApplicationSupportDirectory();
      final String configPath = '${appDocDir.path}/window_config.json';
      final File configFile = File(configPath);
      
      if (!await configFile.exists()) {
        return null;
      }
      
      final String jsonContent = await configFile.readAsString();
      return json.decode(jsonContent) as Map<String, dynamic>;
    } catch (e) {
      LogManager.logError('Failed to load window config: $e', 'WindowManager');
      return null;
    }
  }
  
  /// 保存窗口配置
  Future<void> saveWindowConfig(int x, int y, int width, int height, bool maximized) async {
    try {
      final Directory appDocDir = await getApplicationSupportDirectory();
      final String configPath = '${appDocDir.path}/window_config.json';
      final File configFile = File(configPath);
      
      // 确保目录存在
      await appDocDir.create(recursive: true);
      
      final Map<String, dynamic> config = {
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'maximized': maximized,
      };
      
      await configFile.writeAsString(json.encode(config));
    } catch (e) {
      LogManager.logError('Failed to save window config: $e', 'WindowManager');
    }
  }
  
  /// 检查窗口持久化支持
  bool isWindowPersistenceSupported() {
    return Platform.isWindows; // 仅在Windows平台上支持窗口持久化
  }
}