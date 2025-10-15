// 冗余代码优化方案
// 作者: SutChan

import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import '../modules/log_manager.dart';
import '../models/app_config.dart';

// 优化方案1: 重构 WindowManager 以使用 FileUtil 的功能
class OptimizedWindowManager {
  static final OptimizedWindowManager _instance = OptimizedWindowManager._internal();
  factory OptimizedWindowManager() => _instance;
  
  OptimizedWindowManager._internal();
  
  /// 加载窗口配置
  Future<Map<String, dynamic>?> loadWindowConfig() async {
    try {
      final String configPath = await _getWindowConfigPath();
      
      // 使用 FileUtil 检查文件是否存在
      if (!await FileUtil.fileExists(configPath)) {
        return null;
      }
      
      // 使用 FileUtil 读取文件内容
      final String jsonContent = await FileUtil.readFile(configPath);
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
      await FileUtil.writeFile(configPath, json.encode(config));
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
    return path.join(appDocDir.path, 'window_config.json');
  }
}

// 优化方案2: 重构 ConfigManager 以使用 FileUtil 的功能
class OptimizedConfigManager {
  late String _configFilePath;
  late AppConfig _config;
  bool _isInitialized = false;
  
  // 配置文件名常量
  static const String _configFileName = 'app_config.json';
  
  /// 构造函数
  OptimizedConfigManager() {
    _initialize();
  }
  
  /// 初始化配置管理器
  Future<void> _initialize() async {
    try {
      // 获取应用数据目录
      final directory = await getApplicationSupportDirectory();
      final configDir = path.join(directory.path, 'config');
      
      // 确保配置目录存在，使用 FileUtil
      await FileUtil.createDirectory(configDir);
      
      // 设置配置文件路径
      _configFilePath = path.join(configDir, _configFileName);
      
      // 初始化配置对象
      _config = AppConfig.defaultConfig();
      
      _isInitialized = true;
      LogManager.logInfo('配置管理器初始化成功', 'ConfigManager');
    } catch (e) {
      LogManager.logError('配置管理器初始化失败: $e', 'ConfigManager');
      // 如果初始化失败，使用默认配置
      _config = AppConfig.defaultConfig();
      _isInitialized = false;
    }
  }
  
  /// 加载配置文件
  Future<void> loadConfig() async {
    LogManager.logInfo('开始加载配置', 'ConfigManager');
    
    try {
      if (!_isInitialized) {
        await _initialize();
      }
      
      // 检查配置文件是否存在，使用 FileUtil
      if (await FileUtil.fileExists(_configFilePath)) {
        // 读取配置文件内容，使用 FileUtil
        final jsonString = await FileUtil.readFile(_configFilePath);
        final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
        
        // 解析配置
        _config = AppConfig.fromJson(jsonMap);
        LogManager.logInfo('配置加载成功', 'ConfigManager');
      } else {
        // 如果配置文件不存在，创建默认配置文件
        LogManager.logInfo('配置文件不存在，创建默认配置', 'ConfigManager');
        await saveConfig();
      }
    } catch (e) {
      LogManager.logError('加载配置失败: $e', 'ConfigManager');
      // 加载失败时使用默认配置
      _config = AppConfig.defaultConfig();
    }
  }
  
  /// 保存配置文件
  Future<void> saveConfig() async {
    LogManager.logInfo('开始保存配置', 'ConfigManager');
    
    try {
      if (!_isInitialized) {
        await _initialize();
      }
      
      // 转换配置为JSON字符串
      final jsonString = json.encode(_config.toJson());
      
      // 写入配置文件，使用 FileUtil
      await FileUtil.writeFile(_configFilePath, jsonString);
      
      LogManager.logInfo('配置保存成功', 'ConfigManager');
    } catch (e) {
      LogManager.logError('保存配置失败: $e', 'ConfigManager');
      throw Exception('保存配置失败');
    }
  }
  
  /// 导出配置到指定路径
  Future<bool> exportConfig(String exportPath) async {
    LogManager.logInfo('导出配置到: $exportPath', 'ConfigManager');
    
    try {
      // 确保目录存在，使用 FileUtil
      final directory = path.dirname(exportPath);
      await FileUtil.createDirectory(directory);
      
      // 复制配置文件，使用 FileUtil
      await FileUtil.copyFile(_configFilePath, exportPath);
      
      LogManager.logInfo('配置导出成功', 'ConfigManager');
      return true;
    } catch (e) {
      LogManager.logError('导出配置失败: $e', 'ConfigManager');
      return false;
    }
  }
  
  /// 从指定路径导入配置
  Future<bool> importConfig(String importPath) async {
    LogManager.logInfo('从: $importPath 导入配置', 'ConfigManager');
    
    try {
      // 检查导入文件是否存在，使用 FileUtil
      if (!await FileUtil.fileExists(importPath)) {
        LogManager.logError('导入文件不存在: $importPath', 'ConfigManager');
        return false;
      }
      
      // 读取并验证导入的配置
      final jsonString = await FileUtil.readFile(importPath);
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      
      // 尝试解析配置以验证格式
      final importedConfig = AppConfig.fromJson(jsonMap);
      
      // 备份当前配置
      final backupPath = '${_configFilePath}.backup.${DateTime.now().millisecondsSinceEpoch}';
      await FileUtil.copyFile(_configFilePath, backupPath);
      LogManager.logInfo('已创建配置备份: $backupPath', 'ConfigManager');
      
      // 复制导入的配置文件
      await FileUtil.copyFile(importPath, _configFilePath);
      
      // 更新内存中的配置
      _config = importedConfig;
      
      LogManager.logInfo('配置导入成功', 'ConfigManager');
      return true;
    } catch (e) {
      LogManager.logError('导入配置失败: $e', 'ConfigManager');
      return false;
    }
  }
  
  /// 其他方法... (getConfig, updateConfig, resetToDefaultConfig 等保持不变)
  AppConfig getConfig() {
    if (!_isInitialized) {
      // 如果尚未初始化，返回默认配置
      LogManager.logWarning('配置管理器尚未初始化，返回默认配置', 'ConfigManager');
      return AppConfig.defaultConfig();
    }
    return _config;
  }
  
  // 其他方法保持不变...
}

// 优化方案3: 创建通用配置基类，供 ConfigManager 和 WindowManager 继承
abstract class BaseConfigManager {
  /// 获取配置文件路径
  Future<String> getConfigFilePath();
  
  /// 加载配置
  Future<Map<String, dynamic>?> loadConfig() async {
    try {
      final String configPath = await getConfigFilePath();
      
      if (!await FileUtil.fileExists(configPath)) {
        return null;
      }
      
      final String jsonContent = await FileUtil.readFile(configPath);
      return json.decode(jsonContent) as Map<String, dynamic>;
    } catch (e) {
      LogManager.logError('Failed to load config: $e', runtimeType.toString());
      return null;
    }
  }
  
  /// 保存配置
  Future<bool> saveConfig(Map<String, dynamic> config) async {
    try {
      final String configPath = await getConfigFilePath();
      
      // 确保目录存在
      final directory = path.dirname(configPath);
      await FileUtil.createDirectory(directory);
      
      await FileUtil.writeFile(configPath, json.encode(config));
      return true;
    } catch (e) {
      LogManager.logError('Failed to save config: $e', runtimeType.toString());
      return false;
    }
  }
  
  /// 检查配置文件是否存在
  Future<bool> isConfigFileExists() async {
    try {
      final String configPath = await getConfigFilePath();
      return await FileUtil.fileExists(configPath);
    } catch (e) {
      LogManager.logError('Failed to check config file existence: $e', runtimeType.toString());
      return false;
    }
  }
  
  /// 获取配置文件大小
  Future<int> getConfigFileSize() async {
    try {
      final String configPath = await getConfigFilePath();
      return await FileUtil.getFileSize(configPath);
    } catch (e) {
      LogManager.logError('Failed to get config file size: $e', runtimeType.toString());
      return 0;
    }
  }
}

// 优化方案4: 使用通用配置基类重构 WindowManager
class RefactoredWindowManager extends BaseConfigManager {
  static final RefactoredWindowManager _instance = RefactoredWindowManager._internal();
  factory RefactoredWindowManager() => _instance;
  
  RefactoredWindowManager._internal();
  
  @override
  Future<String> getConfigFilePath() async {
    final Directory appDocDir = await getApplicationSupportDirectory();
    return path.join(appDocDir.path, 'window_config.json');
  }
  
  /// 保存窗口配置的便捷方法
  Future<bool> saveWindowConfig(int x, int y, int width, int height, bool maximized) {
    final Map<String, dynamic> config = {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'maximized': maximized,
    };
    return saveConfig(config);
  }
  
  /// 检查窗口持久化支持
  bool isWindowPersistenceSupported() {
    return Platform.isWindows;
  }
}

// 假设的 FileUtil 类（在实际项目中已经存在）
class FileUtil {
  // 这里是 FileUtil 类的方法，在实际项目中已经实现
  static Future<bool> fileExists(String path) async => File(path).exists();
  static Future<String> readFile(String path) async => File(path).readAsString();
  static Future<void> writeFile(String path, String content) async => File(path).writeAsString(content);
  static Future<void> createDirectory(String path) async => Directory(path).create(recursive: true);
  static Future<void> copyFile(String source, String destination) async => File(source).copy(destination);
  static Future<int> getFileSize(String path) async => File(path).length();
  // 其他 FileUtil 方法...
}