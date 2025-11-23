/// 文件名: configManager.dart
///
/// 版本: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: 配置管理工具类，提供应用程序配置的加载、保存和更新功能
/// 支持深色主题、自动清理、通知等配置项的管理

import 'dart:async';
import 'dart:convert';
import 'package:path/path.dart' as path;
import '../modules/log_manager.dart' as log;
import '../config/appConfig.dart';
import './file_util.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart'
    if (dart.library.html) './web_path_provider.dart';

// Simulate ProcessResult class for Web platform
class ProcessResult {
  final int pid;
  final int exitCode;
  final String stdout;
  final String stderr;

  ProcessResult(this.pid, this.exitCode, this.stdout, this.stderr);
}

// Configuration file name
const String _configFileName = 'app_config.json';

/// 配置管理类，用于加载、保存和管理应用程序配置
///
/// 提供应用程序配置的加载、保存和更新功能，支持深色主题、自动清理、通知等配置项的管理
/// 使用单例模式确保全局配置的一致性
class ConfigManager {
  late io.File _configFile;
  late AppConfig _config;
  bool _isInitialized = false;

  // Singleton instance
  static final ConfigManager _instance = ConfigManager._internal();

  // Factory constructor for singleton access
  factory ConfigManager() {
    return _instance;
  }

  // Private constructor
  ConfigManager._internal();

  /// 初始化配置管理器
  ///
  /// [appName] 应用程序名称，用于创建配置文件路径
  /// [configDir] 可选参数，指定配置文件目录，默认为应用程序文档目录
  ///
  /// 初始化配置文件路径，如果配置文件不存在则创建默认配置
  Future<void> initialize(String appName, {String? configDir}) async {
    if (_isInitialized) return;

    try {
      io.Directory configDirectory;

      // Try to get app documents directory, but handle test environment
      try {
        configDirectory = await getApplicationDocumentsDirectory();
      } catch (e) {
        // Check if it's a plugin issue (common in test environments)
        if (e.toString().contains('MissingPluginException')) {
          // In a test environment, use system temporary directory
          configDirectory = io.Directory.systemTemp;
          log.LogManager.logInfo(
              'Test environment detected: Using system temporary '
                  'directory for config',
              'ConfigManager');
        } else {
          rethrow;
        }
      }

      // Create config file path
      _configFile = io.File(path.join(configDirectory.path, _configFileName));

      // Load or create configuration
      await _loadOrCreateConfig();

      _isInitialized = true;
      log.LogManager.logInfo(
          'ConfigManager initialized successfully', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError(
          'Failed to initialize ConfigManager: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// 加载或创建配置文件
  ///
  /// 初始化配置文件路径，如果文件不存在则创建默认配置
  Future<void> _loadOrCreateConfig() async {
    try {
      if (await _configFile.exists()) {
        // Load existing configuration
        final content = await _configFile.readAsString();
        final jsonConfig = jsonDecode(content) as Map<String, dynamic>;
        _config = AppConfig.fromJson(jsonConfig);
        log.LogManager.logInfo(
            'Configuration loaded from file', 'ConfigManager');
      } else {
        // Create default configuration
        _config = AppConfig.defaultConfig();
        await _saveConfig();
        log.LogManager.logInfo(
            'Default configuration created', 'ConfigManager');
      }
    } catch (e) {
      log.LogManager.logError(
        'Failed to load or create config: $e',
        'ConfigManager',
      );
      // Fallback to default config
      _config = AppConfig.defaultConfig();
    }
  }

  /// 保存配置到文件
  ///
  /// 将当前配置对象序列化为JSON并写入配置文件
  Future<void> _saveConfig() async {
    try {
      final jsonConfig = _config.toJson();
      final content = jsonEncode(jsonConfig);
      await _configFile.writeAsString(content, flush: true);
      log.LogManager.logInfo('Configuration saved to file', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('Failed to save config: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// 获取当前配置
  ///
  /// 返回当前配置对象，如果ConfigManager未初始化则抛出异常
  AppConfig get config {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }
    return _config;
  }

  /// 更新配置
  ///
  /// [newConfig] 新的配置对象
  ///
  /// 将新配置保存到文件，如果ConfigManager未初始化则抛出异常
  Future<void> updateConfig(AppConfig newConfig) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = newConfig;
      await _saveConfig();
      log.LogManager.logInfo('Configuration updated', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError(
          'Failed to load or create config: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// 更新深色主题设置
  ///
  /// [isDark] 是否启用深色主题
  ///
  /// 保存深色主题设置到配置文件
  Future<void> updateDarkTheme(bool isDark) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(darkTheme: isDark);
      await _saveConfig();
      log.LogManager.logInfo(
          'Dark theme setting updated: $isDark', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError(
        'Failed to update dark theme: $e',
        'ConfigManager',
      );
      rethrow;
    }
  }

  /// 更新自动维护设置
  ///
  /// [enable] 是否启用自动维护
  /// [frequency] 清理任务频率
  ///
  /// 保存自动维护设置到配置文件
  Future<void> updateAutoMaintenance(
      bool enable, CleanupTaskFrequency frequency) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(
        autoCleanupEnabled: enable,
        cleanupFrequency: frequency,
      );
      await _saveConfig();
      log.LogManager.logInfo(
          'Auto maintenance updated: enable=$enable, '
              'frequency=$frequency',
          'ConfigManager');
    } catch (e) {
      log.LogManager.logError(
        'Failed to update auto maintenance: $e',
        'ConfigManager',
      );
      rethrow;
    }
  }

  /// 更新性能监控设置
  ///
  /// [enabled] 是否启用性能监控
  /// [refreshInterval] 刷新间隔（秒）
  /// [alertsEnabled] 是否启用警报，默认为true
  ///
  /// 保存性能监控设置到配置文件
  Future<void> updatePerformanceMonitoring(bool enabled, int refreshInterval,
      {bool alertsEnabled = true}) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(
        performanceConfig: _config.performanceConfig.copyWith(
          performanceMonitoring: enabled,
          performanceRefreshInterval: refreshInterval,
          performanceAlerts: alertsEnabled,
        ),
      );
      await _saveConfig();
      log.LogManager.logInfo(
          'Performance monitoring updated: enable=$enabled, '
              'interval=$refreshInterval, alerts=$alertsEnabled',
          'ConfigManager');
    } catch (e) {
      log.LogManager.logError(
        'Failed to update performance monitoring: $e',
        'ConfigManager',
      );
      rethrow;
    }
  }

  /// 更新网络监控设置 - 已弃用
  ///
  /// [enable] 是否启用网络监控（已不再支持）
  /// [refreshInterval] 刷新间隔
  ///
  /// 注意：网络监控功能已不再支持，此方法保留仅为兼容性
  Future<void> updateNetworkMonitoring(bool enable, int refreshInterval) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      // Network monitoring is no longer supported
      await _saveConfig();
      log.LogManager.logInfo(
          'Network monitoring updated: enable=$enable, '
              'interval=$refreshInterval',
          'ConfigManager');
    } catch (e) {
      log.LogManager.logError(
        'Failed to update network monitoring: $e',
        'ConfigManager',
      );
      rethrow;
    }
  }

  /// 更新日志设置
  ///
  /// [logLevel] 日志级别
  ///
  /// 保存日志级别设置到配置文件
  Future<void> updateLogSettings(LogLevel logLevel) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(
        logLevel: logLevel,
      );
      await _saveConfig();
      log.LogManager.logInfo(
          'Log settings updated: level=$logLevel', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError(
        'Failed to update log settings: $e',
        'ConfigManager',
      );
      rethrow;
    }
  }

  /// 更新清理设置
  ///
  /// [logFiles] 是否清理日志文件，可选参数
  /// [maxLogAge] 日志文件最大保存天数，可选参数
  ///
  /// 保存清理设置到配置文件
  Future<void> updateCleanupSettings({
    bool? logFiles,
    int? maxLogAge,
  }) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(
        cleanupLogFiles: logFiles ?? _config.cleanupLogFiles,
        maxLogAgeDays: maxLogAge ?? _config.maxLogAgeDays,
      );
      await _saveConfig();
      log.LogManager.logInfo('Cleanup settings updated', 'ConfigManager');
    } catch (e, stackTrace) {
      log.LogManager.logError(
        'Failed to update cleanup settings: $e',
        'ConfigManager',
      );
      rethrow;
    }
  }

  /// 更新通知设置
  ///
  /// [showNotifications] 是否显示通知
  /// [showNetworkAlerts] 是否显示网络警报
  ///
  /// 保存通知设置到配置文件
  Future<void> updateNotificationSettings({
    bool? showNotifications,
    bool? showNetworkAlerts,
  }) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(
        showNotifications: showNotifications ?? _config.showNotifications,
        showNetworkAlerts: showNetworkAlerts ?? _config.showNetworkAlerts,
      );
      await _saveConfig();
      log.LogManager.logInfo('Notification settings updated', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError(
        'Failed to update notification settings: $e',
        'ConfigManager',
      );
      rethrow;
    }
  }

  /// 更新语言设置
  ///
  /// [languageCode] 语言代码，如 'zh_CN', 'en_US' 等
  ///
  /// 保存语言设置到配置文件
  Future<void> updateLanguage(String languageCode) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(language: languageCode);
      await _saveConfig();
      log.LogManager.logInfo(
          'Language setting updated: $languageCode', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError(
        'Failed to update language: $e',
        'ConfigManager',
      );
      rethrow;
    }
  }

  /// 验证命令是否安全可执行
  ///
  /// [executable] 可执行文件路径或命令名
  /// [arguments] 命令参数列表
  ///
  /// 检查命令是否在安全命令列表中，并验证参数是否包含危险字符
  /// 返回true表示命令安全，false表示命令不安全
  bool isSafeCommand(String executable, List<String> arguments) {
    // List of safe commands and their allowed arguments
    final Map<String, List<String>> safeCommands = {
      'ping': ['-n', '-t'],
      'ipconfig': ['/all', '/release', '/renew'],
      'netstat': ['-a', '-n', '-o'],
      'tasklist': ['/fi'],
      'dir': ['/b', '/s'],
      'echo': [],
      'powershell': [],
      'cmd': ['/c', 'echo']
    };

    // Get the command name without path
    final commandName = !kIsWeb
        ? executable.split(io.Platform.pathSeparator).last.toLowerCase()
        : executable.split('/').last.toLowerCase();

    // Check if the command is in the safe commands list
    if (!safeCommands.containsKey(commandName)) {
      return false;
    }

    // Special handling for cmd command - only allow /c echo
    if (commandName == 'cmd') {
      if (arguments.length != 2 ||
          arguments[0].toLowerCase() != '/c' ||
          arguments[1].toLowerCase() != 'echo') {
        return false;
      }
    }

    // Check if the arguments are allowed for this command
    if (safeCommands[commandName]!.isNotEmpty &&
        arguments.isNotEmpty &&
        commandName != 'cmd') {
      final firstArg = arguments[0].toLowerCase();
      if (!safeCommands[commandName]!.any((arg) => firstArg.startsWith(arg))) {
        return false;
      }
    }

    // Check for dangerous characters in arguments
    for (final arg in arguments) {
      if (arg.contains('&&') ||
          arg.contains('||') ||
          arg.contains('|') ||
          arg.contains('>') ||
          arg.contains('<') ||
          arg.contains('del ') ||
          arg.contains('rm ') ||
          arg.contains('system32') ||
          arg.contains('kernel32')) {
        log.LogManager.logWarning(
            'Dangerous character detected in argument: $arg', 'ConfigManager');
        return false;
      }
    }

    return true;
  }
}
