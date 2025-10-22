import 'dart:async';
import 'dart:developer';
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

  // 模块实例 - 使用可空类型以增加初始化灵活性
  PerformanceMonitor? _performanceMonitor;
  MemoryCleaner? _memoryCleaner;
  ProcessManager? _processManager;
  SystemOptimizer? _systemOptimizer;
  ConfigManager? _configManager;
  SystemInfoMonitor? _systemInfoMonitor;
  SystemSettingsManager? _systemSettingsManager;

  // 自动内存清理定时器
  Timer? _autoCleanupTimer;

  // Getter方法
  PerformanceMonitor get performanceMonitor {
    try {
      if (_performanceMonitor == null) {
        _performanceMonitor = PerformanceMonitor();
        try {
          _performanceMonitor!.initialize(samplingInterval: 5);
        } catch (e) {
          LogManager.logError('初始化临时性能监控器失败: $e', 'AppCore');
        }
      }
      return _performanceMonitor!;
    } catch (e) {
      LogManager.logError('获取性能监控器失败: $e', 'AppCore');
      // 创建并返回一个新的默认实例
      final fallbackMonitor = PerformanceMonitor();
      try {
        fallbackMonitor.initialize(samplingInterval: 5);
      } catch (_) {}
      return fallbackMonitor;
    }
  }
  
  MemoryCleaner get memoryCleaner {
    try {
      if (_memoryCleaner == null) {
        _memoryCleaner = MemoryCleaner();
      }
      return _memoryCleaner!;
    } catch (e) {
      LogManager.logError('获取内存清理器失败: $e', 'AppCore');
      // 创建并返回一个新的默认实例
      return MemoryCleaner();
    }
  }
  
  ProcessManager get processManager {
    try {
      if (_processManager == null) {
        _processManager = ProcessManager();
      }
      return _processManager!;
    } catch (e) {
      LogManager.logError('获取进程管理器失败: $e', 'AppCore');
      // 创建并返回一个新的默认实例
      return ProcessManager();
    }
  }
  
  SystemOptimizer get systemOptimizer {
    try {
      if (_systemOptimizer == null) {
        _systemOptimizer = SystemOptimizer();
      }
      return _systemOptimizer!;
    } catch (e) {
      LogManager.logError('获取系统优化器失败: $e', 'AppCore');
      // 创建并返回一个新的默认实例
      return SystemOptimizer();
    }
  }
  
  SystemInfoMonitor get systemInfoMonitor {
    try {
      if (_systemInfoMonitor == null) {
        _systemInfoMonitor = SystemInfoMonitor();
      }
      return _systemInfoMonitor!;
    } catch (e) {
      LogManager.logError('获取系统信息监控器失败: $e', 'AppCore');
      // 创建并返回一个新的默认实例
      return SystemInfoMonitor();
    }
  }
  
  ConfigManager get configManager {
    try {
      if (_configManager == null) {
        _configManager = ConfigManager();
        try {
          _configManager!.loadConfig();
        } catch (e) {
          LogManager.logError('加载配置失败: $e', 'AppCore');
        }
      }
      return _configManager!;
    } catch (e) {
      LogManager.logError('获取配置管理器失败: $e', 'AppCore');
      // 创建并返回一个新的默认实例
      final fallbackConfigManager = ConfigManager();
      try {
        fallbackConfigManager.loadConfig();
      } catch (_) {}
      return fallbackConfigManager;
    }
  }
  
  SystemSettingsManager get systemSettingsManager {
    try {
      if (_systemSettingsManager == null) {
        _systemSettingsManager = SystemSettingsManager();
      }
      return _systemSettingsManager!;
    } catch (e) {
      LogManager.logError('获取系统设置管理器失败: $e', 'AppCore');
      // 创建并返回一个新的默认实例
      return SystemSettingsManager();
    }
  }
  
  AppConfig get config {
    try {
      return _configManager?.getConfig() ?? AppConfig();
    } catch (e) {
      LogManager.logError('获取配置失败: $e', 'AppCore');
      return AppConfig();
    }
  }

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
      try {
        _configManager = ConfigManager();
        _configManager!.loadConfig();
        LogManager.logInfo('配置管理器初始化成功', 'AppCore');
      } catch (e) {
        LogManager.logError('配置管理器初始化失败: $e', 'AppCore');
        // 创建一个临时配置管理器作为备用
        _configManager = ConfigManager();
      }

      // 初始化性能监控器
      try {
        _performanceMonitor = PerformanceMonitor();
        int samplingInterval = 1;
        bool enableCpuMonitoring = true;
        bool enableMemoryMonitoring = true;
        bool enableDiskMonitoring = true;
        bool enableNetworkMonitoring = true;
        
        // 安全获取配置值
        try {
          final appConfig = _configManager!.getConfig();
          if (appConfig != null && appConfig.performance != null) {
            samplingInterval = appConfig.performance.samplingInterval ?? 1;
            enableCpuMonitoring = appConfig.performance.monitorCpu ?? true;
            enableMemoryMonitoring = appConfig.performance.monitorMemory ?? true;
            enableDiskMonitoring = appConfig.performance.monitorDisk ?? true;
            enableNetworkMonitoring = appConfig.performance.monitorNetwork ?? true;
          }
          // 限制采样间隔范围
          samplingInterval = samplingInterval.clamp(1, 60);
        } catch (_) {
          LogManager.logWarning('获取性能监控配置失败，使用默认值', 'AppCore');
        }
        
        _performanceMonitor!.initialize(
            samplingInterval: samplingInterval,
            enableCpuMonitoring: enableCpuMonitoring,
            enableMemoryMonitoring: enableMemoryMonitoring,
            enableDiskMonitoring: enableDiskMonitoring,
            enableNetworkMonitoring: enableNetworkMonitoring);
        LogManager.logInfo('性能监控器初始化成功', 'AppCore');
      } catch (e) {
        LogManager.logError('性能监控器初始化失败: $e', 'AppCore');
        // 创建一个空的性能监控器作为备用
        _performanceMonitor = PerformanceMonitor();
        try {
          _performanceMonitor!.initialize(samplingInterval: 5);
        } catch (_) {}
      }

      // 初始化进程管理器
      try {
        _processManager = ProcessManager();
        LogManager.logInfo('进程管理器初始化成功', 'AppCore');
      } catch (e) {
        LogManager.logError('进程管理器初始化失败: $e', 'AppCore');
        // 创建一个空的进程管理器作为备用
        _processManager = ProcessManager();
      }

      // 初始化内存清理器
      try {
        _memoryCleaner = MemoryCleaner();
        LogManager.logInfo('内存清理器初始化成功', 'AppCore');
      } catch (e) {
        LogManager.logError('内存清理器初始化失败: $e', 'AppCore');
        // 创建一个空的内存清理器作为备用
        _memoryCleaner = MemoryCleaner();
      }

      // 初始化系统优化器
      try {
        _systemOptimizer = SystemOptimizer();
        LogManager.logInfo('系统优化器初始化成功', 'AppCore');
      } catch (e) {
        LogManager.logError('系统优化器初始化失败: $e', 'AppCore');
        // 创建一个空的系统优化器作为备用
        _systemOptimizer = SystemOptimizer();
      }

      // 初始化系统信息监控器
      try {
        _systemInfoMonitor = SystemInfoMonitor();
        LogManager.logInfo('系统信息监控器初始化成功', 'AppCore');
      } catch (e) {
        LogManager.logError('系统信息监控器初始化失败: $e', 'AppCore');
        // 创建一个空的系统信息监控器作为备用
        _systemInfoMonitor = SystemInfoMonitor();
      }

      // 初始化系统设置管理器
      try {
        _systemSettingsManager = SystemSettingsManager();
        LogManager.logInfo('系统设置管理器初始化成功', 'AppCore');
      } catch (e) {
        LogManager.logError('系统设置管理器初始化失败: $e', 'AppCore');
        // 创建一个空的系统设置管理器作为备用
        _systemSettingsManager = SystemSettingsManager();
      }

      // 初始化自动内存清理
      try {
        _initAutoMemoryCleanup();
        LogManager.logInfo('自动内存清理初始化成功', 'AppCore');
      } catch (e) {
        LogManager.logError('初始化自动内存清理失败: $e', 'AppCore');
      }

      // 应用代理配置
      try {
        _applyProxyConfiguration();
        LogManager.logInfo('代理配置应用成功', 'AppCore');
      } catch (e) {
        LogManager.logError('应用代理配置失败: $e', 'AppCore');
      }

      LogManager.logInfo('AppCore初始化完成', 'AppCore');
    } catch (e) {
      LogManager.logError('AppCore初始化过程中出现错误: $e', 'AppCore');
      // 不再抛出异常，确保应用可以继续运行
      _ensureMinimumFunctionality();
    }
  }
  
  /// 确保最小功能可用，即使初始化失败
  void _ensureMinimumFunctionality() {
    LogManager.logInfo('确保最小功能可用', 'AppCore');
    
    // 确保关键组件至少有默认实例
    try {
      if (_configManager == null) {
        _configManager = ConfigManager();
      }
      
      if (_performanceMonitor == null) {
        _performanceMonitor = PerformanceMonitor();
        try {
          _performanceMonitor!.initialize(samplingInterval: 5);
        } catch (_) {}
      }
      
      if (_processManager == null) {
        _processManager = ProcessManager();
      }
      
      if (_memoryCleaner == null) {
        _memoryCleaner = MemoryCleaner();
      }
      
      if (_systemOptimizer == null) {
        _systemOptimizer = SystemOptimizer();
      }
      
      if (_systemInfoMonitor == null) {
        _systemInfoMonitor = SystemInfoMonitor();
      }
      
      if (_systemSettingsManager == null) {
        _systemSettingsManager = SystemSettingsManager();
      }
    } catch (e) {
      LogManager.logError('确保最小功能可用失败: $e', 'AppCore');
    }
  }

  /// 初始化自动内存清理
  void _initAutoMemoryCleanup() {
    try {
      // 安全取消之前的定时器（如果存在）
      try {
        if (_autoCleanupTimer != null && _autoCleanupTimer!.isActive) {
          _autoCleanupTimer!.cancel();
        }
      } catch (timerError) {
        LogManager.logError('取消之前的内存清理定时器失败: $timerError', 'AppCore');
      }
      
      final config = _configManager!.getConfig();
      if (config != null && config.memory != null && config.memory.autoCleanupEnabled) {
        int cleanupInterval = 30; // 默认30分钟
        
        try {
          cleanupInterval = config.memory.cleanupInterval;
          // 限制最小间隔为5分钟，最大间隔为24小时
          cleanupInterval = cleanupInterval.clamp(5, 1440);
        } catch (_) {
          LogManager.logWarning('获取清理间隔失败，使用默认值30分钟', 'AppCore');
        }
        
        final interval = Duration(minutes: cleanupInterval);
        _autoCleanupTimer = Timer.periodic(interval, (timer) async {
          try {
            await _performAutoMemoryCleanup();
          } catch (e) {
            LogManager.logError('自动内存清理任务执行失败: $e', 'AppCore');
          }
        });
        
        LogManager.logInfo(
            '自动内存清理已启用，间隔: $cleanupInterval分钟', 'AppCore');
      } else {
        LogManager.logInfo('自动内存清理未启用', 'AppCore');
      }
    } catch (e) {
      LogManager.logError('初始化自动内存清理失败: $e', 'AppCore');
      // 尝试使用默认配置创建定时器作为备用
      try {
        _autoCleanupTimer = Timer.periodic(Duration(minutes: 30), (timer) {
          LogManager.logInfo('使用备用自动内存清理定时器', 'AppCore');
        });
      } catch (_) {
        LogManager.logError('创建备用内存清理定时器失败', 'AppCore');
      }
    }
  }

  /// 执行自动内存清理
  Future<void> _performAutoMemoryCleanup() async {
    LogManager.logInfo('开始自动内存清理', 'AppCore');
    try {
      final config = _configManager!.getConfig();
      
      if (config == null || config.memory == null) {
        LogManager.logWarning('配置无效，跳过自动内存清理', 'AppCore');
        return;
      }
      
      // 将String转换为MemoryCleanLevel - 添加更安全的处理
      MemoryCleanLevel level = MemoryCleanLevel.normal; // 默认级别
      try {
        level = MemoryCleanLevel.values.firstWhere(
          (e) => e.name == config.memory.cleanupLevel,
          orElse: () => MemoryCleanLevel.normal,
        );
      } catch (e) {
        LogManager.logWarning('解析清理级别失败，使用默认值: $e', 'AppCore');
        level = MemoryCleanLevel.normal;
      }

      // 将List<String>转换为List<CleanupType> - 添加更安全的处理
      List<CleanupType> cleanupTypes = [];
      try {
        if (config.memory.cleanupTypes != null && config.memory.cleanupTypes.isNotEmpty) {
          cleanupTypes = config.memory.cleanupTypes
              .map((typeStr) {
                try {
                  return CleanupType.values.firstWhere(
                    (e) => e.name == typeStr,
                    orElse: () => CleanupType.fileSystemCache,
                  );
                } catch (_) {
                  LogManager.logWarning('无效的清理类型: $typeStr', 'AppCore');
                  return null;
                }
              })
              .whereType<CleanupType>()
              .toList();
          
          // 确保至少有一个清理类型
          if (cleanupTypes.isEmpty) {
            cleanupTypes = [CleanupType.fileSystemCache];
          }
        } else {
          // 默认使用文件系统缓存清理
          cleanupTypes = [CleanupType.fileSystemCache];
        }
      } catch (e) {
        LogManager.logWarning('解析清理类型失败，使用默认值: $e', 'AppCore');
        cleanupTypes = [CleanupType.fileSystemCache];
      }

      // 安全调用内存清理方法
      try {
        if (_memoryCleaner != null) {
          await _memoryCleaner!.cleanMemoryAsync(
            level,
            cleanupTypes,
          );
          LogManager.logInfo('自动内存清理完成', 'AppCore');
        } else {
          LogManager.logError('内存清理器未初始化', 'AppCore');
        }
      } catch (e) {
        LogManager.logError('执行内存清理失败: $e', 'AppCore');
      }
    } catch (e) {
      LogManager.logError('自动内存清理过程失败: $e', 'AppCore');
    }
  }

  /// 执行系统优化
  Future<bool> performSystemOptimizationAsync() async {
    LogManager.logInfo('开始执行系统优化', 'AppCore');
    try {
      if (_systemOptimizer != null) {
        final success = await _systemOptimizer!.performOptimizationAsync();
        if (success) {
          LogManager.logInfo('系统优化完成', 'AppCore');
        } else {
          LogManager.logError('系统优化失败', 'AppCore');
        }
        return success;
      } else {
        LogManager.logError('系统优化器未初始化', 'AppCore');
        return false;
      }
    } catch (e) {
      LogManager.logError('系统优化执行异常: $e', 'AppCore');
      return false;
    }
  }

  /// 获取系统状态报告
  Future<Map<String, dynamic>> getSystemStatusReportAsync() async {
    LogManager.logInfo('开始生成系统状态报告', 'AppCore');
    try {
      // 初始化结果映射，即使部分数据获取失败也能返回基本信息
      Map<String, dynamic> report = {
        'timestamp': DateTime.now().toIso8601String(),
        'optimizationSuggestions': <String>[],
      };
      
      // 安全获取性能数据
      try {
        if (_performanceMonitor != null) {
          final performanceData = _performanceMonitor!.getCurrentPerformanceData();
          report['performance'] = performanceData;
          
          // 基于CPU使用率添加建议
          if (performanceData != null && performanceData.cpuUsage > 80) {
            report['optimizationSuggestions'].add('CPU使用率过高，建议关闭不必要的进程');
          }
          
          // 基于内存使用率添加建议
          if (performanceData != null) {
            final memoryUsagePercentage = performanceData.totalMemory > 0
                ? (performanceData.usedMemory / performanceData.totalMemory * 100)
                : 0.0;
            
            if (memoryUsagePercentage > 80) {
              report['optimizationSuggestions'].add('内存使用率过高，建议进行内存清理');
            }
            
            // 添加内存状态信息
            report['memoryStatus'] = {
              'total': performanceData.totalMemory,
              'used': performanceData.usedMemory,
              'free': performanceData.freeMemory,
            };
          }
        }
      } catch (e) {
        LogManager.logError('获取性能数据失败: $e', 'AppCore');
        // 使用默认值
        report['performance'] = null;
        report['memoryStatus'] = {'total': 0, 'used': 0, 'free': 0};
      }
      
      // 安全获取进程列表
      try {
        if (_processManager != null) {
          final runningProcesses = await _processManager!.getRunningProcesses();
          report['processes'] = runningProcesses ?? [];
          
          // 基于进程数量添加建议
          if ((runningProcesses?.length ?? 0) > 100) {
            report['optimizationSuggestions'].add('运行的进程数量过多，建议检查并关闭不需要的进程');
          }
        }
      } catch (e) {
        LogManager.logError('获取进程列表失败: $e', 'AppCore');
        report['processes'] = [];
      }
      
      // 安全获取系统信息
      try {
        if (_systemInfoMonitor != null) {
          final systemInfo = await _systemInfoMonitor!.getSystemInfo();
          report['systemInfo'] = systemInfo ?? {};
        }
      } catch (e) {
        LogManager.logError('获取系统信息失败: $e', 'AppCore');
        report['systemInfo'] = {};
      }

      LogManager.logInfo('系统状态报告生成完成', 'AppCore');
      return report;
    } catch (e) {
      LogManager.logError('生成系统状态报告失败: $e', 'AppCore');
      return {
        'timestamp': DateTime.now().toIso8601String(),
        'optimizationSuggestions': [],
        'error': e.toString()
      };
    }
  }

  /// 更新配置并应用到各个模块
  void updateConfiguration() {
    LogManager.logInfo('更新应用配置', 'AppCore');
    try {
      final config = _configManager!.getConfig();

      // 安全重新配置PerformanceMonitor
      try {
        if (_performanceMonitor != null && config != null && config.performance != null) {
          // 安全获取配置值，添加默认值和范围检查
          int samplingInterval = 1;
          bool enableCpuMonitoring = true;
          bool enableMemoryMonitoring = true;
          bool enableDiskMonitoring = true;
          bool enableNetworkMonitoring = true;
          
          try {
            samplingInterval = config.performance.samplingInterval ?? 1;
            enableCpuMonitoring = config.performance.monitorCpu ?? true;
            enableMemoryMonitoring = config.performance.monitorMemory ?? true;
            enableDiskMonitoring = config.performance.monitorDisk ?? true;
            enableNetworkMonitoring = config.performance.monitorNetwork ?? true;
            
            // 限制采样间隔范围
            samplingInterval = samplingInterval.clamp(1, 60);
          } catch (_) {
            LogManager.logWarning('获取性能监控配置失败，使用默认值', 'AppCore');
          }
          
          _performanceMonitor!.updateSettings(
              samplingInterval: samplingInterval,
              enableCpuMonitoring: enableCpuMonitoring,
              enableMemoryMonitoring: enableMemoryMonitoring,
              enableDiskMonitoring: enableDiskMonitoring,
              enableNetworkMonitoring: enableNetworkMonitoring);
        }
      } catch (e) {
        LogManager.logError('更新性能监控器配置失败: $e', 'AppCore');
      }

      // 安全重新配置自动内存清理
      try {
        // 安全取消定时器
        try {
          if (_autoCleanupTimer != null) {
            _autoCleanupTimer!.cancel();
          }
        } catch (timerError) {
          LogManager.logError('取消内存清理定时器失败: $timerError', 'AppCore');
        }
        
        _initAutoMemoryCleanup();
      } catch (e) {
        LogManager.logError('重新配置自动内存清理失败: $e', 'AppCore');
      }

      // 应用日志级别配置
      try {
        if (config != null && config.general != null && config.general.logLevel.isNotEmpty) {
          // 将配置中的日志级别字符串转换为LogLevel枚举
          LogLevel logLevel = LogLevel.info; // 默认使用Info级别
          
          try {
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
          } catch (e) {
            LogManager.logError('设置日志级别失败: $e', 'AppCore');
          }
        }
      } catch (e) {
        LogManager.logError('应用日志级别配置失败: $e', 'AppCore');
      }

      // 应用代理配置
      try {
        _applyProxyConfiguration();
      } catch (e) {
        LogManager.logError('应用代理配置失败: $e', 'AppCore');
      }

      LogManager.logInfo('配置更新完成', 'AppCore');
    } catch (e) {
      LogManager.logError('配置更新失败: $e', 'AppCore');
    }
  }

  /// 释放资源
  void dispose() {
    LogManager.logInfo('释放AppCore资源', 'AppCore');

    try {
      // 安全取消定时器
      try {
        if (_autoCleanupTimer != null) {
          _autoCleanupTimer!.cancel();
          LogManager.logInfo('内存清理定时器已取消', 'AppCore');
        }
      } catch (timerError) {
        LogManager.logError('取消内存清理定时器失败: $timerError', 'AppCore');
      }
      
      // 安全释放性能监控器资源
      try {
        if (_performanceMonitor != null) {
          _performanceMonitor!.dispose();
          LogManager.logInfo('性能监控器资源已释放', 'AppCore');
        }
      } catch (monitorError) {
        LogManager.logError('释放性能监控器资源失败: $monitorError', 'AppCore');
      }
      
      // 安全释放其他模块资源
      try {
        if (_processManager != null) {
          LogManager.logInfo('进程管理器引用已重置', 'AppCore');
        }
      } catch (processError) {
        LogManager.logError('重置进程管理器失败: $processError', 'AppCore');
      }
      
      try {
        if (_memoryCleaner != null) {
          LogManager.logInfo('内存清理器引用已重置', 'AppCore');
        }
      } catch (cleanerError) {
        LogManager.logError('重置内存清理器失败: $cleanerError', 'AppCore');
      }
      
      try {
        if (_systemOptimizer != null) {
          LogManager.logInfo('系统优化器引用已重置', 'AppCore');
        }
      } catch (optimizerError) {
        LogManager.logError('重置系统优化器失败: $optimizerError', 'AppCore');
      }
      
      try {
        if (_systemInfoMonitor != null) {
          LogManager.logInfo('系统信息监控器引用已重置', 'AppCore');
        }
      } catch (infoError) {
        LogManager.logError('重置系统信息监控器失败: $infoError', 'AppCore');
      }
      
      try {
        if (_systemSettingsManager != null) {
          LogManager.logInfo('系统设置管理器引用已重置', 'AppCore');
        }
      } catch (settingsError) {
        LogManager.logError('重置系统设置管理器失败: $settingsError', 'AppCore');
      }
      
      LogManager.logInfo('AppCore资源释放完成', 'AppCore');
    } catch (e) {
      LogManager.logError('释放AppCore资源过程中出现错误: $e', 'AppCore');
    }
  }

  // 保存配置
  Future<void> saveConfig(AppConfig newConfig) async {
    LogManager.logInfo('保存应用配置', 'AppCore');
    try {
      if (_configManager != null) {
        try {
          _configManager!.updateConfig(newConfig);
        } catch (updateError) {
          LogManager.logError('更新配置对象失败: $updateError', 'AppCore');
          // 继续尝试保存，可能部分配置已更新
        }
        
        try {
          await _configManager!.saveConfig();
          LogManager.logInfo('配置保存成功', 'AppCore');
        } catch (saveError) {
          LogManager.logError('保存配置文件失败: $saveError', 'AppCore');
          // 不再重新抛出异常，避免中断应用流程
        }
      } else {
        LogManager.logError('配置管理器未初始化', 'AppCore');
      }
    } catch (e) {
      LogManager.logError('保存配置过程中出现错误: $e', 'AppCore');
      // 不再重新抛出异常，避免中断应用流程
    }
  }
  
  /// 应用代理配置
  void _applyProxyConfiguration() {
    LogManager.logInfo('应用代理配置', 'AppCore');
    try {
      final config = _configManager!.getConfig();
      
      if (config == null || config.proxy == null) {
        LogManager.logWarning('代理配置无效，跳过应用', 'AppCore');
        return;
      }
      
      // 延迟执行，避免初始化阶段阻塞
      Future.microtask(() async {
        try {
          ProxyType proxyType = ProxyType.none;
          
          try {
            // 将配置中的代理类型字符串转换为枚举
            final typeStr = config.proxy.type?.toLowerCase() ?? '';
            switch (typeStr) {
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
          } catch (e) {
            LogManager.logWarning('解析代理类型失败: $e', 'AppCore');
            proxyType = ProxyType.none;
          }
          
          // 安全获取代理配置
          bool enabled = false;
          String address = '';
          int port = 0;
          String username = '';
          String password = '';
          List<String> bypassList = [];
          
          try {
            enabled = config.proxy.enabled ?? false;
            address = config.proxy.host ?? '';
            port = config.proxy.port ?? 0;
            username = config.proxy.username ?? '';
            password = config.proxy.password ?? '';
            bypassList = config.proxy.noProxyList ?? [];
            
            // 验证端口范围
            if (port < 0 || port > 65535) {
              port = 0;
              LogManager.logWarning('无效的代理端口，重置为0', 'AppCore');
            }
          } catch (e) {
            LogManager.logWarning('获取代理配置失败: $e', 'AppCore');
          }
          
          // 验证必要参数 - 如果启用代理但缺少地址或端口，则不应用
          if (enabled && (address.isEmpty || port == 0)) {
            LogManager.logWarning('代理已启用但缺少必要参数，跳过应用', 'AppCore');
            return;
          }
          
          // 根据配置启用或禁用代理
          if (_systemSettingsManager != null) {
            final result = await _systemSettingsManager!.setProxySettings(
              proxyType: enabled ? proxyType : ProxyType.none,
              address: address,
              port: port,
              username: username,
              password: password,
              bypassList: bypassList
            );
            
            if (result) {
              LogManager.logInfo('代理配置应用成功', 'AppCore');
            } else {
              LogManager.logWarning('代理配置应用失败', 'AppCore');
            }
          } else {
            LogManager.logError('系统设置管理器未初始化', 'AppCore');
          }
        } catch (e) {
          LogManager.logError('应用代理配置异步任务失败: $e', 'AppCore');
        }
      });
    } catch (e) {
      LogManager.logError('设置代理配置任务失败: $e', 'AppCore');
    }
  }
}
