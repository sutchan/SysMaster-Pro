/// 文件名: configManager.dart
import 'dart:async';
import 'dart:convert';
import 'package:path/path.dart' as path;
import '../modules/log_manager.dart' as log;
import '../config/appConfig.dart';
import './file_util.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart' if (dart.library.html) './web_path_provider.dart';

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

/// Configuration management class for loading, saving, and managing application configurations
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

  /// Initialize the configuration manager
  Future<void> initialize() async {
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
          log.LogManager.logInfo('Test environment detected: Using system temporary directory for config', 'ConfigManager');
        } else {
          rethrow;
        }
      }
      
      // Create config file path
      _configFile = io.File(path.join(configDirectory.path, _configFileName));

      // Load or create configuration
      await _loadOrCreateConfig();
      
      _isInitialized = true;
      log.LogManager.logInfo('ConfigManager initialized successfully', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('Failed to initialize ConfigManager: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Load configuration from file or create default config if file doesn't exist
  Future<void> _loadOrCreateConfig() async {
    try {
      if (await _configFile.exists()) {
        // Load existing configuration
        final content = await _configFile.readAsString();
        final jsonConfig = jsonDecode(content) as Map<String, dynamic>;
        _config = AppConfig.fromJson(jsonConfig);
        log.LogManager.logInfo('Configuration loaded from file', 'ConfigManager');
      } else {
        // Create default configuration
        _config = AppConfig.defaultConfig();
        await _saveConfig();
        log.LogManager.logInfo('Default configuration created', 'ConfigManager');
      }
    } catch (e) {
      log.LogManager.logError('Failed to load or create config: $e', 'ConfigManager');
      // Fallback to default config
      _config = AppConfig.defaultConfig();
    }
  }

  /// Save configuration to file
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

  /// Get current configuration
  AppConfig get config {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }
    return _config;
  }

  /// Update configuration
  Future<void> updateConfig(AppConfig newConfig) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = newConfig;
      await _saveConfig();
      log.LogManager.logInfo('Configuration updated', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('Failed to load or create config: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Update dark theme setting
  Future<void> updateDarkTheme(bool enable) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(darkTheme: enable);
      await _saveConfig();
      log.LogManager.logInfo('Dark theme setting updated: $enable', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('Failed to update dark theme: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Update auto-maintenance setting
  Future<void> updateAutoMaintenance(bool enable, CleanupTaskFrequency frequency) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(
        autoCleanupEnabled: enable,
        cleanupFrequency: frequency,
      );
      await _saveConfig();
      log.LogManager.logInfo('Auto maintenance setting updated: enable=$enable, frequency=$frequency', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('Failed to update auto maintenance: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Update performance monitoring settings
  Future<void> updatePerformanceMonitoring(bool enabled, int refreshInterval, {bool alertsEnabled = true}) async {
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
      log.LogManager.logInfo('Performance monitoring setting updated: enable=$enabled, interval=$refreshInterval, alerts=$alertsEnabled', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('Failed to update performance monitoring: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Update network monitoring setting - deprecated
  Future<void> updateNetworkMonitoring(bool enable, int refreshInterval) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      // Network monitoring is no longer supported
      await _saveConfig();
      log.LogManager.logInfo('Network monitoring setting updated: enable=$enable, interval=$refreshInterval', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('Failed to update network monitoring: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Update log settings
  Future<void> updateLogSettings(LogLevel logLevel) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(
        logLevel: logLevel,
      );
      await _saveConfig();
      log.LogManager.logInfo('Log settings updated: level=$logLevel', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('Failed to update log settings: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Update cleanup settings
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
      log.LogManager.logError('Failed to update cleanup settings: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Update notification settings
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
      log.LogManager.logError('Failed to update notification settings: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Update language setting
  Future<void> updateLanguage(String languageCode) async {
    if (!_isInitialized) {
      throw StateError('ConfigManager not initialized');
    }

    try {
      _config = _config.copyWith(language: languageCode);
      await _saveConfig();
      log.LogManager.logInfo('Language setting updated: $languageCode', 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('Failed to update language: $e', 'ConfigManager');
      rethrow;
    }
  }

  /// Validate if a command is safe to execute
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
    final commandName = !kIsWeb ?
        executable.split(io.Platform.pathSeparator).last.toLowerCase() :
        executable.split('/').last.toLowerCase();

    // Check if the command is in the safe commands list
    if (!safeCommands.containsKey(commandName)) {
      return false;
    }

    // Special handling for cmd command - only allow /c echo
    if (commandName == 'cmd') {
      if (arguments.length != 2 || arguments[0].toLowerCase() != '/c' || arguments[1].toLowerCase() != 'echo') {
        return false;
      }
    }

    // Check if the arguments are allowed for this command
    if (safeCommands[commandName]!.isNotEmpty && arguments.isNotEmpty && commandName != 'cmd') {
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
        log.LogManager.logWarning('Dangerous character detected in argument: $arg', 'ConfigManager');
        return false;
      }
    }

    return true;
  }
}