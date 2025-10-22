import 'dart:async';
import 'package:flutter/foundation.dart';
import 'modules/log_manager.dart';
import 'modules/performance_monitor.dart';
import 'modules/memory_cleaner.dart';
import 'modules/process_manager.dart';
import 'modules/system_optimizer.dart';
import 'modules/system_info_monitor.dart';
import 'modules/system_settings_manager.dart';
import 'utils/config_manager.dart';
import 'models/app_config.dart';

/// 应用程序核心类，实现单例模式
class AppCore {
  static final AppCore _instance = AppCore._internal();

  // 模块实例
  late PerformanceMonitor _performanceMonitor;
  late MemoryCleaner _memoryCleaner;
  late ProcessManager _processManager;
  late SystemOptimizer _systemOptimizer;
  late ConfigManager _configManager;
  late SystemInfoMonitor _systemInfoMonitor;
  late SystemSettingsManager _systemSettingsManager;

  // Getter方法
  PerformanceMonitor get performanceMonitor => _performanceMonitor;
  MemoryCleaner get memoryCleaner => _memoryCleaner;
  ProcessManager get processManager => _processManager;
  SystemOptimizer get systemOptimizer => _systemOptimizer;
  SystemInfoMonitor get systemInfoMonitor => _systemInfoMonitor;
  ConfigManager get configManager => _configManager;
  SystemSettingsManager get systemSettingsManager => _systemSettingsManager;
  AppConfig get config => _configManager.getConfig();

  // 自动内存清理定时器
  Timer? _autoCleanupTimer;

  // 私有构造函数
  AppCore._internal();

  // 获取单例实例
  static AppCore get instance => _instance;

  /// 初始化应用核心
  void initialize() {
    // 首先初始化LogManager，确保日志系统可用
    try {
      LogManager.init();
    } catch (e) {
      // 如果初始化失败，使用debugPrint替代print，在生产环境中会被禁用
      // ignore: avoid_print
      debugPrint('LogManager初始化失败: $e');
    }

    LogManager.logInfo('初始化AppCore', 'AppCore');

    try {
      // 初始化配置管理器
      _configManager = ConfigManager();
      _configManager.loadConfig();

      // 初始化各个模块
      _performanceMonitor = PerformanceMonitor();
      _performanceMonitor.initialize(
          samplingInterval: config.performance.samplingInterval,
          enableCpuMonitoring: config.performance.monitorCpu,
          enableMemoryMonitoring: config.performance.monitorMemory,
          enableDiskMonitoring: config.performance.monitorDisk,
          enableNetworkMonitoring: config.performance.monitorNetwork);

      _processManager = ProcessManager();

      _memoryCleaner = MemoryCleaner();

      _systemOptimizer = SystemOptimizer();

      _systemInfoMonitor = SystemInfoMonitor();

      _systemSettingsManager = SystemSettingsManager();

      // 初始化自动内存清理
      _initAutoMemoryCleanup();

      // 应用代理配置
      _applyProxyConfiguration();

      LogManager.logInfo('AppCore初始化完成', 'AppCore');
    } catch (e) {
      LogManager.logError('AppCore初始化失败: $e', 'AppCore');
      rethrow;
    }
  }

  /// 初始化自动内存清理
  void _initAutoMemoryCleanup() {
    try {
      final config = _configManager.getConfig();
      if (config.memory.autoCleanupEnabled) {
        final interval = Duration(minutes: config.memory.cleanupInterval);
        _autoCleanupTimer = Timer.periodic(interval, (timer) async {
          await _performAutoMemoryCleanup();
        });
        LogManager.logInfo(
            '自动内存清理已启用，间隔: ${config.memory.cleanupInterval}分钟', 'AppCore');
      }
    } catch (e) {
      LogManager.logError('初始化自动内存清理失败: $e', 'AppCore');
    }
  }

  /// 执行自动内存清理
  Future<void> _performAutoMemoryCleanup() async {
    LogManager.logInfo('开始自动内存清理', 'AppCore');
    try {
      final config = _configManager.getConfig();
      // 将String转换为MemoryCleanLevel
      MemoryCleanLevel level = MemoryCleanLevel.values.firstWhere(
        (e) => e.name == config.memory.cleanupLevel,
        orElse: () => MemoryCleanLevel.normal,
      );

      // 将List<String>转换为List<CleanupType>
      List<CleanupType> cleanupTypes = config.memory.cleanupTypes
          .map((typeStr) => CleanupType.values.firstWhere(
                (e) => e.name == typeStr,
                orElse: () => CleanupType.fileSystemCache,
              ))
          .toList();

      await _memoryCleaner.cleanMemoryAsync(
        level,
        cleanupTypes,
      );
    } catch (e) {
      LogManager.logError('自动内存清理失败: $e', 'AppCore');
    }
  }

  /// 执行系统优化
  Future<bool> performSystemOptimizationAsync() async {
    LogManager.logInfo('开始执行系统优化', 'AppCore');
    try {
      final success = await _systemOptimizer.performOptimizationAsync();
      if (success) {
        LogManager.logInfo('系统优化完成', 'AppCore');
      } else {
        LogManager.logError('系统优化失败', 'AppCore');
      }
      return success;
    } catch (e) {
      LogManager.logError('系统优化执行异常: $e', 'AppCore');
      return false;
    }
  }

  /// 获取系统状态报告
  Future<Map<String, dynamic>> getSystemStatusReportAsync() async {
    LogManager.logInfo('开始生成系统状态报告', 'AppCore');
    try {
      final performanceData = _performanceMonitor.getCurrentPerformanceData();
      final runningProcesses = await _processManager.getRunningProcesses();
      final systemInfo = await _systemInfoMonitor.getSystemInfo();

      // 添加优化建议
      List<String> optimizationSuggestions = [];

      // 基于CPU使用率添加建议
      if (performanceData.cpuUsage > 80) {
        optimizationSuggestions.add('CPU使用率过高，建议关闭不必要的进程');
      }

      // 基于内存使用率添加建议 - 通过计算usedMemory/totalMemory*100获取内存使用率
      final memoryUsagePercentage = performanceData.totalMemory > 0
          ? (performanceData.usedMemory / performanceData.totalMemory * 100)
          : 0.0;

      if (memoryUsagePercentage > 80) {
        optimizationSuggestions.add('内存使用率过高，建议进行内存清理');
      }

      // 基于进程数量添加建议
      if (runningProcesses.length > 100) {
        optimizationSuggestions.add('运行的进程数量过多，建议检查并关闭不需要的进程');
      }

      return {
        'performance': performanceData,
        'processes': runningProcesses,
        'memoryStatus': {
          'total': performanceData.totalMemory,
          'used': performanceData.usedMemory,
          'free': performanceData.freeMemory,
        },
        'systemInfo': systemInfo,
        'optimizationSuggestions': optimizationSuggestions,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      LogManager.logError('生成系统状态报告失败: $e', 'AppCore');
      return {};
    }
  }

  /// 更新配置并应用到各个模块
  void updateConfiguration() {
    LogManager.logInfo('更新应用配置', 'AppCore');
    try {
      final config = _configManager.getConfig();

      // 重新配置PerformanceMonitor
      _performanceMonitor.updateSettings(
          samplingInterval: config.performance.samplingInterval,
          enableCpuMonitoring: config.performance.monitorCpu,
          enableMemoryMonitoring: config.performance.monitorMemory,
          enableDiskMonitoring: config.performance.monitorDisk,
          enableNetworkMonitoring: config.performance.monitorNetwork);

      // 重新配置自动内存清理
      _autoCleanupTimer?.cancel();
      _initAutoMemoryCleanup();

      // 应用日志级别配置
      if (config.general.logLevel.isNotEmpty) {
        // 将配置中的日志级别字符串转换为LogLevel枚举
        LogLevel logLevel;
        switch (config.general.logLevel.toLowerCase()) {
          case 'error':
            logLevel = LogLevel.error;
            break;
          case 'warning':
            logLevel = LogLevel.warning;
            break;
          case 'info':
            logLevel = LogLevel.info;
            break;
          case 'debug':
            logLevel = LogLevel.debug;
            break;
          case 'fatal':
            logLevel = LogLevel.fatal;
            break;
          case 'verbose':
            // 由于LogLevel枚举中没有verbose，可以设置为最低的debug级别
            logLevel = LogLevel.debug;
            break;
          default:
            logLevel = LogLevel.info; // 默认使用Info级别
        }
        LogManager.setLogLevel(logLevel);
      }

      // 应用代理配置
      _applyProxyConfiguration();

      LogManager.logInfo('配置更新完成', 'AppCore');
    } catch (e) {
      LogManager.logError('配置更新失败: $e', 'AppCore');
    }
  }

  /// 释放资源
  void dispose() {
    LogManager.logInfo('释放AppCore资源', 'AppCore');

    _autoCleanupTimer?.cancel();
    _performanceMonitor.dispose();
    // 释放其他模块资源
  }

  // 保存配置
  Future<void> saveConfig(AppConfig newConfig) async {
    LogManager.logInfo('保存应用配置', 'AppCore');
    try {
      _configManager.updateConfig(newConfig);
      await _configManager.saveConfig();
      LogManager.logInfo('配置保存成功', 'AppCore');
    } catch (e) {
      LogManager.logError('保存配置失败: $e', 'AppCore');
      rethrow;
    }
  }
  
  /// 应用代理配置
  void _applyProxyConfiguration() {
    LogManager.logInfo('应用代理配置', 'AppCore');
    try {
      final config = _configManager.getConfig();
      
      // 延迟执行，避免初始化阶段阻塞
      Future.microtask(() async {
        ProxyType proxyType;
        
        // 将配置中的代理类型字符串转换为枚举
        switch (config.proxy.type.toLowerCase()) {
          case 'http':
            proxyType = ProxyType.http;
            break;
          case 'https':
            proxyType = ProxyType.https;
            break;
          case 'socks5':
            proxyType = ProxyType.socks5;
            break;
          default:
            proxyType = ProxyType.none;
        }
        
        // 根据配置启用或禁用代理
        final result = await _systemSettingsManager.setProxySettings(
          proxyType: config.proxy.enabled ? proxyType : ProxyType.none,
          address: config.proxy.host,
          port: config.proxy.port,
          username: config.proxy.username,
          password: config.proxy.password,
          bypassList: config.proxy.noProxyList
        );
        
        if (result) {
          LogManager.logInfo('代理配置应用成功', 'AppCore');
        } else {
          LogManager.logWarning('代理配置应用失败', 'AppCore');
        }
      });
    } catch (e) {
      LogManager.logError('应用代理配置时出错: $e', 'AppCore');
    }
  }
}
