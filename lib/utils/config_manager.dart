import 'dart:async';
import 'dart:convert';
import 'package:path/path.dart' as path;
import '../modules/log_manager.dart' as log;
import '../models/app_config.dart';
import './file_util.dart';

// 根据平台条件导入文件系统和路径提供者库
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
// 仅在非Web平台导入path_provider
import 'package:path_provider/path_provider.dart' if (dart.library.html) './web_path_provider.dart';

// 为Web平台定义ProcessResult类以确保兼容性
class ProcessResult {
  final int pid;
  final int exitCode;
  final String stdout;
  final String stderr;
  
  ProcessResult(this.pid, this.exitCode, this.stdout, this.stderr);
}

// 配置文件名常量
const String _configFileName = 'app_config.json';

/// 配置管理器类，负责加载和保存应用程序配置
class ConfigManager {
  late io.File _configFile;
  late AppConfig _config;
  bool _isInitialized = false;

  /// 主题变更回调函数，用于在主题更改时通知应用程序刷新
  static void Function(AppConfig)? onThemeChanged;

  /// 构造函数
  ConfigManager() {
    _initialize();
  }

  /// 获取当前配置对象
  AppConfig get config => _config;

  /// 初始化配置管理器
  Future<void> _initialize() async {
    try {
      if (kIsWeb) {
        log.LogManager.logInfo('Web平台: 配置管理器初始化', 'ConfigManager');
        
        // Web平台使用虚拟路径
        final virtualPath = '/web/config/app_config.json';
        
        // 初始化配置对象
        _config = AppConfig.defaultConfig();
        
        // 由于Web平台使用localStorage，我们不需要真实的File对象
        // 但需要一个路径用于FileUtil操作
        _configFile = io.File(virtualPath);
        
        _isInitialized = true;
        log.LogManager.logInfo('Web平台: 配置管理器初始化成功', 'ConfigManager');
      } else {
        // 获取应用数据目录
        final directory = await getApplicationSupportDirectory();
        final configDir = path.join(directory.path, 'config');

        // 确保配置目录存在，使用 FileUtil
        await FileUtil.createDirectory(configDir);

        // 设置配置文件路径
        _configFile = io.File(path.join(configDir, _configFileName));

        // 初始化配置对象
        _config = AppConfig.defaultConfig();

        _isInitialized = true;
        log.LogManager.logInfo('配置管理器初始化成功', 'ConfigManager');
      }
    } catch (e) {
      log.LogManager.logError('配置管理器初始化失败: $e', 'ConfigManager');
      // 如果初始化失败，使用默认配置
      _config = AppConfig.defaultConfig();
      _isInitialized = false;
    }
  }

  // 更新配置的方法已在后面定义

  /// 加载配置文件并返回配置对象
  static Future<AppConfig> loadConfig() async {
    final configManager = ConfigManager();
    log.LogManager.logInfo('开始加载配置', 'ConfigManager');

    try {
      if (!configManager._isInitialized) {
        await configManager._initialize();
      }

      // 检查配置文件是否存在，使用 FileUtil
      if (await FileUtil.fileExists(configManager._configFile.path)) {
        // 读取配置文件内容，使用 FileUtil
        final jsonString =
            await FileUtil.readFileContent(configManager._configFile.path);
        final jsonMap = json.decode(jsonString) as Map<String, dynamic>;

        // 解析配置
        configManager._config = AppConfig.fromJson(jsonMap);
        log.LogManager.logInfo('配置加载成功', 'ConfigManager');
      } else {
        // 如果配置文件不存在，创建默认配置文件
        log.LogManager.logInfo('配置文件不存在，创建默认配置', 'ConfigManager');
        await ConfigManager.saveConfig(configManager._config);
      }

      return configManager._config;
    } catch (e) {
      log.LogManager.logError('加载配置失败: $e', 'ConfigManager');
      // 加载失败时使用默认配置
      return AppConfig.defaultConfig();
    }
  }

  /// 保存配置文件
  static Future<void> saveConfig(AppConfig config) async {
    final configManager = ConfigManager();
    log.LogManager.logInfo('开始保存配置', 'ConfigManager');

    try {
      if (!configManager._isInitialized) {
        await configManager._initialize();
      }

      // 更新内存中的配置
      configManager._config = config;

      // 转换配置为JSON字符串
      final jsonString = json.encode(configManager._config.toJson());

      // 写入配置文件，使用 FileUtil
      await FileUtil.writeFileContent(
          configManager._configFile.path, jsonString);

      // 如果保存成功且主题已更改，触发主题变更回调
      if (onThemeChanged != null) {
        onThemeChanged!(config);
      }

      log.LogManager.logInfo('配置保存成功', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('保存配置失败: $e', 'ConfigManager');
      throw Exception('保存配置失败');
    }
  }

  // 静态方法已实现，不需要实例方法

  /// 获取当前配置
  AppConfig getConfig() {
    if (!_isInitialized) {
      // 如果尚未初始化，返回默认配置
      log.LogManager.logWarning('配置管理器尚未初始化，返回默认配置', 'ConfigManager');
      return AppConfig(performanceConfig: PerformanceConfig());
    }
    return _config;
  }

  /// 更新配置
  void updateConfig(AppConfig newConfig) {
    _config = newConfig;
    log.LogManager.logInfo('配置已更新', 'ConfigManager');
  }

  /// 重置为默认配置
  Future<void> resetToDefaultConfig() async {
    log.LogManager.logInfo('重置为默认配置', 'ConfigManager');
    _config = AppConfig.defaultConfig();
    await ConfigManager.saveConfig(_config);
  }

  /// 导出配置到指定路径
  Future<bool> exportConfig(String exportPath) async {
    log.LogManager.logInfo('导出配置到: $exportPath', 'ConfigManager');

    try {
      // 确保目录存在，使用 FileUtil
      final directory = path.dirname(exportPath);
      await FileUtil.createDirectory(directory);

      // 复制配置文件，使用 FileUtil
      await FileUtil.copyFile(_configFile.path, exportPath);

      log.LogManager.logInfo('配置导出成功', 'ConfigManager');
      return true;
    } catch (e) {
      log.LogManager.logError('导出配置失败: $e', 'ConfigManager');
      return false;
    }
  }

  /// 从指定路径导入配置
  Future<bool> importConfig(String importPath) async {
    log.LogManager.logInfo('从: $importPath 导入配置', 'ConfigManager');

    try {
      // 检查导入文件是否存在，使用 FileUtil
      if (!await FileUtil.fileExists(importPath)) {
        log.LogManager.logError('导入文件不存在: $importPath', 'ConfigManager');
        return false;
      }

      // 读取并验证导入的配置，使用 FileUtil
      final jsonString = await FileUtil.readFileContent(importPath);
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;

      // 尝试解析配置以验证格式
      final importedConfig = AppConfig.fromJson(jsonMap);

      // 备份当前配置
      final backupPath =
          '${_configFile.path}.backup.${DateTime.now().millisecondsSinceEpoch}';
      await FileUtil.copyFile(_configFile.path, backupPath);
      log.LogManager.logInfo('已创建配置备份: $backupPath', 'ConfigManager');

      // 复制导入的配置文件，使用 FileUtil
      await FileUtil.copyFile(importPath, _configFile.path);

      // 更新内存中的配置
      _config = importedConfig;

      log.LogManager.logInfo('配置导入成功', 'ConfigManager');
      return true;
    } catch (e) {
      log.LogManager.logError('导入配置失败: $e', 'ConfigManager');
      return false;
    }
  }

  /// 获取配置文件路径
  String getConfigFilePath() {
    if (_isInitialized) {
      return _configFile.path;
    }
    
    // Web平台处理虚拟路径
    if (kIsWeb) {
      log.LogManager.logInfo('Web平台: 使用默认虚拟配置文件路径', 'ConfigManager');
      return '/virtual/app_data/$_configFileName';
    }
    
    log.LogManager.logWarning('配置管理器尚未初始化，无法获取配置文件路径', 'ConfigManager');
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
      // 使用 FileUtil 获取文件大小
      return await FileUtil.getFileSize(_configFile.path);
    } catch (e) {
      log.LogManager.logError('获取配置文件大小失败: $e', 'ConfigManager');
      return 0;
    }
  }

  /// 设置自动启动
  Future<bool> setStartupWithWindows(bool enable) async {
    log.LogManager.logInfo('设置随系统启动: $enable', 'ConfigManager');

    try {
      if (kIsWeb) {
        // Web平台不支持设置系统启动项
        log.LogManager.logWarning('Web平台不支持设置系统启动项功能', 'ConfigManager');
        // 仍然更新配置，以便UI能够反映用户的选择
        final updatedConfig = AppConfig(
          themeMode: _config.themeMode,
          darkTheme: _config.darkTheme,
          autoStart: enable,
          showNotifications: _config.showNotifications,
          minimizeToTray: _config.minimizeToTray,
          showSystemTray: _config.showSystemTray,
          refreshRate: _config.refreshRate,
          language: _config.language,
          checkUpdates: _config.checkUpdates,
          memoryOptimizationEnabled: _config.memoryOptimizationEnabled,
          startupOptimizationEnabled: _config.startupOptimizationEnabled,
          servicesOptimizationEnabled: _config.servicesOptimizationEnabled,
          diskCleanupEnabled: _config.diskCleanupEnabled,
          networkOptimizationEnabled: _config.networkOptimizationEnabled,
          memoryCleanLevel: _config.memoryCleanLevel,
          memoryCleanupTypes: _config.memoryCleanupTypes,
          diskCleanupOptions: _config.diskCleanupOptions,
          optimizeTcpSettings: _config.optimizeTcpSettings,
          flushDnsOnOptimization: _config.flushDnsOnOptimization,
          startupExceptions: _config.startupExceptions,
          serviceExceptions: _config.serviceExceptions,
          logLevel: _config.logLevel,
          maxLogSizeMB: _config.maxLogSizeMB,
          developerMode: _config.developerMode,
          requiresConfirmationForDangerousActions: _config.requiresConfirmationForDangerousActions,
          autoCleanupEnabled: _config.autoCleanupEnabled,
          cleanupFrequency: _config.cleanupFrequency,
          cleanupHour: _config.cleanupHour,
          cleanupMinute: _config.cleanupMinute,
          browserCleanupTargets: _config.browserCleanupTargets,
          secureDeletionEnabled: _config.secureDeletionEnabled,
          secureDeletionPasses: _config.secureDeletionPasses,
          performanceConfig: _config.performanceConfig,
        );
        _config = updatedConfig;
        await ConfigManager.saveConfig(_config);
        return true; // 返回true表示配置已更新，即使功能不可用
      } else if (!kIsWeb && io.Platform.isWindows) {
        // 注意：修改注册表可能会影响系统稳定性
        log.LogManager.logWarning('修改系统启动项需要用户明确授权，可能影响系统性能和稳定性', 'ConfigManager');

        final startupKey =
            'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run';
        final appName = 'SysMasterPro';
        final appPath = io.Platform.resolvedExecutable;

        // 执行注册表修改操作
        try {
          if (enable) {
            // 添加到启动项
            final result = await run('reg', ['add', startupKey, '/v', appName, '/d', appPath, '/f']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('成功添加到系统启动项', 'ConfigManager');
            } else {
              log.LogManager.logError(
                  '添加系统启动项失败，错误码: ${result.exitCode}', 'ConfigManager');
              log.LogManager.logError('错误输出: ${result.stderr}', 'ConfigManager');
              return false;
            }
          } else {
            // 从启动项移除
            final result = await run('reg', ['delete', startupKey, '/v', appName, '/f']);
            // reg delete 命令在键不存在时也会返回错误码1，这是正常的
            if (result.exitCode == 0 || result.exitCode == 1) {
              log.LogManager.logInfo('成功从系统启动项移除', 'ConfigManager');
            } else {
              log.LogManager.logError(
                  '从系统启动项移除失败，错误码: ${result.exitCode}', 'ConfigManager');
              log.LogManager.logError('错误输出: ${result.stderr}', 'ConfigManager');
              return false;
            }
          }
        } catch (regError) {
          log.LogManager.logError('执行注册表操作失败: $regError', 'ConfigManager');
          // 即使注册表操作失败，我们仍然更新配置文件，因为用户希望设置为这个状态
        }

        // 更新配置
        final updatedConfig = AppConfig(
          themeMode: _config.themeMode,
          darkTheme: _config.darkTheme,
          autoStart: enable,
          showNotifications: _config.showNotifications,
          minimizeToTray: _config.minimizeToTray,
          showSystemTray: _config.showSystemTray,
          refreshRate: _config.refreshRate,
          language: _config.language,
          checkUpdates: _config.checkUpdates,
          memoryOptimizationEnabled: _config.memoryOptimizationEnabled,
          startupOptimizationEnabled: _config.startupOptimizationEnabled,
          servicesOptimizationEnabled: _config.servicesOptimizationEnabled,
          diskCleanupEnabled: _config.diskCleanupEnabled,
          networkOptimizationEnabled: _config.networkOptimizationEnabled,
          memoryCleanLevel: _config.memoryCleanLevel,
          memoryCleanupTypes: _config.memoryCleanupTypes,
          diskCleanupOptions: _config.diskCleanupOptions,
          optimizeTcpSettings: _config.optimizeTcpSettings,
          flushDnsOnOptimization: _config.flushDnsOnOptimization,
          startupExceptions: _config.startupExceptions,
          serviceExceptions: _config.serviceExceptions,
          logLevel: _config.logLevel,
          maxLogSizeMB: _config.maxLogSizeMB,
          developerMode: _config.developerMode,
          requiresConfirmationForDangerousActions: _config.requiresConfirmationForDangerousActions,
          autoCleanupEnabled: _config.autoCleanupEnabled,
          cleanupFrequency: _config.cleanupFrequency,
          cleanupHour: _config.cleanupHour,
          cleanupMinute: _config.cleanupMinute,
          browserCleanupTargets: _config.browserCleanupTargets,
          secureDeletionEnabled: _config.secureDeletionEnabled,
          secureDeletionPasses: _config.secureDeletionPasses,
          performanceConfig: _config.performanceConfig,
        );
        _config = updatedConfig;
        await ConfigManager.saveConfig(_config);
        log.LogManager.logInfo('启动项设置已更新', 'ConfigManager');
        return true;
      }
    } catch (e) {
      log.LogManager.logError('设置随系统启动失败: $e', 'ConfigManager');
    }
    return false;
  }

  /// 检查当前是否已设置为开机自启动
  Future<bool> isAutoStartEnabled() async {
    try {
      if (kIsWeb) {
        // Web平台不支持系统启动项检查
        log.LogManager.logInfo('Web平台: 返回配置中的自动启动设置', 'ConfigManager');
        return _config.autoStart; // 返回配置中的值
      } else if (!kIsWeb && io.Platform.isWindows) {
        final startupKey =
            'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run';
        final appName = 'SysMasterPro';

        final result = await run('reg', ['query', startupKey, '/v', appName]);
        // 查询不存在的键值时返回错误码1，这是正常的
        return result.exitCode == 0;
      }
    } catch (e) {
      log.LogManager.logError('检查开机自启动状态失败: $e', 'ConfigManager');
    }
    return false;
  }

  // 辅助方法：运行命令行命令
  // 注意：该方法限制只能运行经过安全验证的白名单命令
  Future<ProcessResult> run(String executable, List<String> arguments) async {
    // Web平台不支持执行命令行命令
    if (kIsWeb) {
      log.LogManager.logWarning('Web平台不支持执行命令行命令', 'ConfigManager');
      return ProcessResult(1, 1, '', 'Web平台不支持执行命令行命令');
    }

    try {
      // 安全检查：验证命令是否在白名单中
      if (!_isSafeCommand(executable, arguments)) {
        log.LogManager.logWarning(
            '尝试运行未授权的命令: $executable ${arguments.join(' ')}，操作被拒绝',
            'ConfigManager');
        return ProcessResult(
            -1, 1, '', 'Command not allowed for security reasons');
      }

      log.LogManager.logInfo(
          '运行命令: $executable ${arguments.join(' ')}', 'ConfigManager');
      final process = await io.Process.start(executable, arguments);
      final stdout = await process.stdout.transform(utf8.decoder).join();
      final stderr = await process.stderr.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;

      if (exitCode != 0) {
        log.LogManager.logWarning(
          '命令执行返回非零退出码: $exitCode, 命令: $executable ${arguments.join(' ')}',
          'ConfigManager');
      }

      return ProcessResult(process.pid, exitCode, stdout, stderr);
    } catch (e) {
      log.LogManager.logError('运行命令失败: $executable ${arguments.join(' ')}, 错误: $e', 'ConfigManager');
      return ProcessResult(-1, 1, '', e.toString());
    }
  }

  /// 检查命令是否安全（私有辅助方法）
  bool _isSafeCommand(String executable, List<String> arguments) {
    // 命令白名单，只允许运行经过验证的安全命令
    final safeCommands = {
      'reg': ['query', 'add', 'delete'],
      'ipconfig': ['/all', '/flushdns'],
      'tasklist': [],
      'wmic': [],
      'powershell': [],
      'cmd': ['/c', 'echo']
    };

    // 提取命令的基本名称（去除路径）
    final commandName = !kIsWeb ? 
        executable.split(io.Platform.pathSeparator).last.toLowerCase() : 
        executable.split('/').last.toLowerCase();

    // 检查命令是否在白名单中
    if (!safeCommands.containsKey(commandName)) {
      return false;
    }

    // 对于特定命令，检查第一个参数是否在允许列表中
    if (safeCommands[commandName]!.isNotEmpty && arguments.isNotEmpty) {
      final firstArg = arguments[0].toLowerCase();
      if (!safeCommands[commandName]!.any((arg) => firstArg.startsWith(arg))) {
        return false;
      }
    }

    // 防止命令注入攻击
    for (final arg in arguments) {
      if (arg.contains('&&') ||
          arg.contains('||') ||
          arg.contains('|') ||
          arg.contains('>') ||
          arg.contains('<')) {
        log.LogManager.logWarning('检测到可能的命令注入尝试: $arg', 'ConfigManager');
        return false;
      }
    }

    return true;
  }
}
