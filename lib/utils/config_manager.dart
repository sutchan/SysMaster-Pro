import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../modules/log_manager.dart';
import '../models/app_config.dart';

// 配置文件名常量
const String _configFileName = 'app_config.json';

/// 配置管理器类，负责加载和保存应用程序配置
class ConfigManager {
  late File _configFile;
  late AppConfig _config;
  bool _isInitialized = false;
  
  /// 构造函数
  ConfigManager() {
    _initialize();
  }
  
  /// 初始化配置管理器
  Future<void> _initialize() async {
    try {
      // 获取应用数据目录
      final directory = await getApplicationSupportDirectory();
      final configDir = Directory('${directory.path}/config');
      
      // 确保配置目录存在
      if (!await configDir.exists()) {
        await configDir.create(recursive: true);
      }
      
      // 设置配置文件路径，确保路径分隔符正确
      _configFile = File('${configDir.path}${Platform.pathSeparator}$_configFileName');
      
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
      
      // 检查配置文件是否存在
      if (await _configFile.exists()) {
        // 读取配置文件内容
        final jsonString = await _configFile.readAsString();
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
      
      // 写入配置文件
      await _configFile.writeAsString(jsonString, flush: true);
      
      LogManager.logInfo('配置保存成功', 'ConfigManager');
    } catch (e) {
      LogManager.logError('保存配置失败: $e', 'ConfigManager');
      throw Exception('保存配置失败');
    }
  }
  
  /// 获取当前配置
  AppConfig getConfig() {
    if (!_isInitialized) {
      // 如果尚未初始化，返回默认配置
      LogManager.logWarning('配置管理器尚未初始化，返回默认配置', 'ConfigManager');
      return AppConfig.defaultConfig();
    }
    return _config;
  }
  
  /// 更新配置
  void updateConfig(AppConfig newConfig) {
    _config = newConfig;
    LogManager.logInfo('配置已更新', 'ConfigManager');
  }
  
  /// 重置为默认配置
  Future<void> resetToDefaultConfig() async {
    LogManager.logInfo('重置为默认配置', 'ConfigManager');
    _config = AppConfig.defaultConfig();
    await saveConfig();
  }
  
  /// 导出配置到指定路径
  Future<bool> exportConfig(String exportPath) async {
    LogManager.logInfo('导出配置到: $exportPath', 'ConfigManager');
    
    try {
      final exportFile = File(exportPath);
      
      // 确保目录存在
      final directory = exportFile.parent;
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      
      // 复制配置文件
      await _configFile.copy(exportPath);
      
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
      final importFile = File(importPath);
      
      // 检查导入文件是否存在
      if (!await importFile.exists()) {
        LogManager.logError('导入文件不存在: $importPath', 'ConfigManager');
        return false;
      }
      
      // 读取并验证导入的配置
      final jsonString = await importFile.readAsString();
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      
      // 尝试解析配置以验证格式
      final importedConfig = AppConfig.fromJson(jsonMap);
      
      // 备份当前配置
      final backupPath = '${_configFile.path}.backup.${DateTime.now().millisecondsSinceEpoch}';
      await _configFile.copy(backupPath);
      LogManager.logInfo('已创建配置备份: $backupPath', 'ConfigManager');
      
      // 复制导入的配置文件
      await importFile.copy(_configFile.path);
      
      // 更新内存中的配置
      _config = importedConfig;
      
      LogManager.logInfo('配置导入成功', 'ConfigManager');
      return true;
    } catch (e) {
      LogManager.logError('导入配置失败: $e', 'ConfigManager');
      return false;
    }
  }
  
  /// 获取配置文件路径
  String getConfigFilePath() {
    if (_isInitialized) {
      return _configFile.path;
    }
    LogManager.logWarning('配置管理器尚未初始化，无法获取配置文件路径', 'ConfigManager');
    return '';
  }
  
  /// 检查配置文件是否存在
  Future<bool> isConfigFileExists() async {
    if (!_isInitialized) {
      await _initialize();
    }
    return await _configFile.exists();
  }
  
  /// 获取配置文件大小
  Future<int> getConfigFileSize() async {
    if (!_isInitialized) {
      await _initialize();
    }
    
    try {
      if (await _configFile.exists()) {
        return await _configFile.length();
      }
    } catch (e) {
      LogManager.logError('获取配置文件大小失败: $e', 'ConfigManager');
    }
    return 0;
  }
  
  /// 设置自动启动
  Future<bool> setStartupWithWindows(bool enable) async {
    LogManager.logInfo('设置随系统启动: $enable', 'ConfigManager');
    
    try {
      if (Platform.isWindows) {
        final startupKey = 'HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run';
        final appName = 'SysMasterPro';
        final appPath = Platform.resolvedExecutable;
        
        if (enable) {
          // 添加到启动项
          await run('reg', ['add', startupKey, '/v', appName, '/d', appPath, '/f']);
        } else {
          // 从启动项移除
          await run('reg', ['delete', startupKey, '/v', appName, '/f']);
        }
        
        // 更新配置
        _config.general = GeneralConfig(
          minimizeToTray: _config.general.minimizeToTray,
          startWithWindows: enable,
          checkUpdatesAutomatically: _config.general.checkUpdatesAutomatically,
          theme: _config.general.theme,
          colorScheme: _config.general.colorScheme,
          fontSize: _config.general.fontSize,
          advancedMode: _config.general.advancedMode,
          startupExceptions: _config.general.startupExceptions,
          serviceExceptions: _config.general.serviceExceptions,
          logLevel: _config.general.logLevel,
        );
        
        await saveConfig();
        return true;
      }
    } catch (e) {
      LogManager.logError('设置随系统启动失败: $e', 'ConfigManager');
    }
    return false;
  }
  
  // 辅助方法：运行命令行命令
  Future<ProcessResult> run(String executable, List<String> arguments) async {
    try {
      final process = await Process.start(executable, arguments);
      final stdout = await process.stdout.transform(utf8.decoder).join();
      final stderr = await process.stderr.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;
      
      return ProcessResult(process.pid, exitCode, stdout, stderr);
    } catch (e) {
      LogManager.logError('运行命令失败: $executable ${arguments.join(' ')}, 错误: $e', 'ConfigManager');
      return ProcessResult(-1, 1, '', e.toString());
    }
  }
}