import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../modules/log_manager.dart';
import '../utils/file_util.dart';

/// 窗口配置管理类
class WindowManager {
  static final WindowManager _instance = WindowManager._internal();
  factory WindowManager() => _instance;
  
  WindowManager._internal();
  
  /// 加载窗口配置
  Future<Map<String, dynamic>?> loadWindowConfig() async {
    try {
      final String configPath = await _getWindowConfigPath();
      
      // 使用 FileUtil 检查文件是否存在
      if (!await FileUtil.fileExists(configPath)) {
        return null;
      }
      
      // 使用 FileUtil 读取文件内容
      final String jsonContent = await FileUtil.readFileContent(configPath);
      return json.decode(jsonContent) as Map<String, dynamic>;
    } catch (e) {
      LogManager.logError('Failed to load window config: $e', 'WindowManager');
      return null;
    }
  }
  
  /// 保存窗口配置
  Future<void> saveWindowConfig(int x, int y, int width, int height, bool maximized) async {
    try {
      final String configPath = await _getWindowConfigPath();
      
      final Map<String, dynamic> config = {
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'maximized': maximized,
      };
      
      // 使用 FileUtil 写入文件
      await FileUtil.writeFileContent(configPath, json.encode(config));
    } catch (e) {
      LogManager.logError('Failed to save window config: $e', 'WindowManager');
    }
  }
  
  /// 检查窗口持久化支持
  bool isWindowPersistenceSupported() {
    return Platform.isWindows; // 仅在Windows平台上支持窗口持久化
  }
  
  /// 获取窗口配置文件路径
  Future<String> _getWindowConfigPath() async {
    final Directory appDocDir = await getApplicationSupportDirectory();
    return '${appDocDir.path}/window_config.json';
  }
}