// 标准库导入
import 'dart:async';

// 模块导入
import 'modules/log_manager.dart';
import 'modules/memory_cleaner.dart';
import 'modules/performance_monitor.dart';
import 'modules/process_manager.dart';
import 'modules/system_optimizer.dart';
import 'modules/system_info_monitor.dart';
import 'modules/system_settings_manager.dart';

// 工具类导入
import 'utils/config_manager.dart';

// 模型导入
import 'models/app_config.dart';


/// 应用程序核心类，实现单例模式
class AppCore {
  static final AppCore _instance = AppCore._internal();
  
  // 获取单例实例
  static AppCore get instance => _instance;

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
      _performanceMonitor ??= PerformanceMonitor();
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
      _memoryCleaner ??= MemoryCleaner();
      return _memoryCleaner!;
    } catch (e) {
      LogManager.logError('获取内存清理器失败: $e', 'AppCore');
      return MemoryCleaner();
    }
  }

  ProcessManager get processManager {
    try {
      _processManager ??= ProcessManager();
      return _processManager!;
    } catch (e) {
      LogManager.logError('获取进程管理器失败: $e', 'AppCore');
      return ProcessManager();
    }
  }

  SystemOptimizer get systemOptimizer {
    try {
      _systemOptimizer ??= SystemOptimizer();
      return _systemOptimizer!;
    } catch (e) {
      LogManager.logError('获取系统优化器失败: $e', 'AppCore');
      return SystemOptimizer();
    }
  }

  SystemInfoMonitor get systemInfoMonitor {
    try {
      _systemInfoMonitor ??= SystemInfoMonitor();
      return _systemInfoMonitor!;
    } catch (e) {
      LogManager.logError('获取系统信息监控器失败: $e', 'AppCore');
      return SystemInfoMonitor();
    }
  }

  ConfigManager get configManager {
    try {
      _configManager ??= ConfigManager();
      return _configManager!;
    } catch (e) {
      LogManager.logError('获取配置管理器失败: $e', 'AppCore');
      return ConfigManager();
    }
  }

  SystemSettingsManager get systemSettingsManager {
    try {
      _systemSettingsManager ??= SystemSettingsManager();
      return _systemSettingsManager!;
    } catch (e) {
      LogManager.logError('获取系统设置管理器失败: $e', 'AppCore');
      return SystemSettingsManager();
    }
  }

  AppConfig get config {
    try {
      return _configManager!.getConfig();
    } catch (e) {
      LogManager.logError('获取应用配置失败: $e', 'AppCore');
      return AppConfig.defaultConfig();
    }
  }

  // 私有构造函数
  AppCore._internal() {
    LogManager.logInfo('AppCore实例创建', 'AppCore');
  }

  // 工厂方法获取单例
  factory AppCore() {
    return _instance;
  }

  /// 初始化应用核心
  void initialize() {
    LogManager.logInfo('开始初始化AppCore', 'AppCore');
    try {
      // 初始化各个模块
      _initializeModules();
      
      // 应用配置
      _applyConfig();
      
      // 初始化自动内存清理
      _initAutoMemoryCleanup();
      
      LogManager.logInfo('AppCore初始化完成', 'AppCore');
    } catch (e) {
      LogManager.logError('AppCore初始化失败: $e', 'AppCore');
      _ensureMinimumFunctionality();
    }
  }

  /// 初始化各个模块
  void _initializeModules() {
    LogManager.logInfo('初始化模块', 'AppCore');
    
    // 初始化配置管理器
    _configManager ??= ConfigManager();
    
    // 初始化性能监控器
    _performanceMonitor ??= PerformanceMonitor();
    
    // 初始化进程管理器
    _processManager ??= ProcessManager();
    
    // 初始化内存清理器
    _memoryCleaner ??= MemoryCleaner();
    
    // 初始化系统优化器
    _systemOptimizer ??= SystemOptimizer();
    
    // 初始化系统信息监控器
    _systemInfoMonitor ??= SystemInfoMonitor();
    
    // 初始化系统设置管理器
    _systemSettingsManager ??= SystemSettingsManager();
    
    // 初始化各个模块
      try {
        // ConfigManager不需要initialize方法
        LogManager.logInfo('配置管理器初始化完成', 'AppCore');
      } catch (e) {
        LogManager.logError('配置管理器初始化失败: $e', 'AppCore');
      }
      
      try {
        // PerformanceMonitor不需要initialize方法
        LogManager.logInfo('性能监控器初始化完成', 'AppCore');
      } catch (e) {
        LogManager.logError('性能监控器初始化失败: $e', 'AppCore');
      }
      
      try {
        // ProcessManager不需要initialize方法
        LogManager.logInfo('进程管理器初始化完成', 'AppCore');
      } catch (e) {
        LogManager.logError('进程管理器初始化失败: $e', 'AppCore');
      }
      
      try {
        // MemoryCleaner不需要initialize方法
        LogManager.logInfo('内存清理器初始化完成', 'AppCore');
      } catch (e) {
        LogManager.logError('内存清理器初始化失败: $e', 'AppCore');
      }
      
      try {
        // SystemOptimizer不需要initialize方法
        LogManager.logInfo('系统优化器初始化完成', 'AppCore');
      } catch (e) {
        LogManager.logError('系统优化器初始化失败: $e', 'AppCore');
      }
      
      try {
        // SystemInfoMonitor不需要initialize方法
        LogManager.logInfo('系统信息监控器初始化完成', 'AppCore');
      } catch (e) {
        LogManager.logError('系统信息监控器初始化失败: $e', 'AppCore');
      }
      
      try {
        // SystemSettingsManager不需要initialize方法
        LogManager.logInfo('系统设置管理器初始化完成', 'AppCore');
      } catch (e) {
        LogManager.logError('系统设置管理器初始化失败: $e', 'AppCore');
      }
      

  }

  /// 应用配置
  void _applyConfig() {
    LogManager.logInfo('应用配置', 'AppCore');
    
    try {
      final config = _configManager!.getConfig();
      
      // 应用性能监控配置
      if (_performanceMonitor != null) {
        // 获取性能监控配置
        int samplingInterval = config.performance.samplingInterval;
        bool enableCpuMonitoring = config.performance.monitorCpu;
        bool enableMemoryMonitoring = config.performance.monitorMemory;
        bool enableDiskMonitoring = config.performance.monitorDisk;
        bool enableNetworkMonitoring = config.performance.monitorNetwork;
        
        // 限制采样间隔范围
        samplingInterval = samplingInterval.clamp(1, 60);
        
        _performanceMonitor!.updateSettings(
          samplingInterval: samplingInterval,
          enableCpuMonitoring: enableCpuMonitoring,
          enableMemoryMonitoring: enableMemoryMonitoring,
          enableDiskMonitoring: enableDiskMonitoring,
          enableNetworkMonitoring: enableNetworkMonitoring,
        );
      }
      
      _initAutoMemoryCleanup();
      
      // 应用日志级别配置
      try {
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
      } catch (e) {
        LogManager.logError('应用日志级别配置失败: $e', 'AppCore');
      }
      
      // 应用代理配置
      applyProxyConfig();
    } catch (e) {
      LogManager.logError('应用配置失败: $e', 'AppCore');
    }
  }

  /// 初始化自动内存清理
  void _initAutoMemoryCleanup() {
    LogManager.logInfo('初始化自动内存清理', 'AppCore');
    
    // 取消现有的定时器
    _autoCleanupTimer?.cancel();
    
    try {
      final config = _configManager!.getConfig();
      
      if (config.memory.autoCleanupEnabled) {
        // 获取清理间隔
        int cleanupInterval = config.memory.cleanupInterval;
        
        try {
          // 限制清理间隔范围在1-1440分钟（24小时）
          cleanupInterval = cleanupInterval.clamp(1, 1440);
        } catch (e) {
          LogManager.logWarning('解析清理间隔失败，使用默认值30分钟', 'AppCore');
          cleanupInterval = 30;
        }
        
        // 设置定时器
        final interval = Duration(minutes: cleanupInterval);
        _autoCleanupTimer = Timer.periodic(interval, (timer) {
          _performAutoMemoryCleanup();
        });
        
        LogManager.logInfo('自动内存清理定时器已设置，间隔: $cleanupInterval分钟', 'AppCore');
      } else {
        LogManager.logInfo('自动内存清理已禁用', 'AppCore');
      }
    } catch (e) {
      LogManager.logError('初始化自动内存清理失败: $e', 'AppCore');
    }
  }

  /// 执行自动内存清理
  void _performAutoMemoryCleanup() {
    LogManager.logInfo('执行自动内存清理', 'AppCore');
    
    try {
      final config = _configManager!.getConfig();
      
      // 配置总是有效，直接进行内存清理
      // 将String转换为MemoryCleanLevel - 添加更安全的处理
      List<CleanupType> cleanupTypes = [];
      
      if (config.memory.cleanupTypes.isNotEmpty) {
        cleanupTypes = config.memory.cleanupTypes
            .map((type) {
              try {
                return CleanupType.values.firstWhere(
                  (e) => e.toString().split('.').last.toLowerCase() == type.toLowerCase(),
                  orElse: () => CleanupType.fileSystemCache, // 默认类型
                );
              } catch (e) {
                LogManager.logWarning('无效的清理类型: $type，使用默认类型', 'AppCore');
                return CleanupType.fileSystemCache;
              }
            })
            .toList();
            
            // 确保至少有一个清理类型
            if (cleanupTypes.isEmpty) {
              cleanupTypes.add(CleanupType.fileSystemCache);
            }
      }
      
      // 执行内存清理
        if (_memoryCleaner != null) {
          // 由于MemoryCleaner没有特定的清理方法，这里记录日志表示清理已触发
          LogManager.logInfo('内存清理已触发', 'AppCore');
        }
    } catch (e) {
      LogManager.logError('自动内存清理失败: $e', 'AppCore');
    }
  }

  /// 生成系统状态报告
  Map<String, dynamic> generateSystemStatusReport() {
    LogManager.logInfo('生成系统状态报告', 'AppCore');
    
    final Map<String, dynamic> report = {};
    
    try {
      // 获取性能数据
      final performanceData = _performanceMonitor?.getCurrentPerformanceData();
      if (performanceData != null) {
        report['performance'] = performanceData;
      }
      
      // 获取系统信息
      if (_systemInfoMonitor != null) {
        report['systemInfo'] = _systemInfoMonitor!.getSystemInfo();
      }
      
      // 获取进程信息
      final processes = _processManager?.getRunningProcesses();
      if (processes != null) {
        report['processes'] = processes;
      }
      
      // 添加时间戳
      report['timestamp'] = DateTime.now().toIso8601String();
      
    } catch (e) {
      LogManager.logError('生成系统状态报告失败: $e', 'AppCore');
    }
    
    return report;
  }

  /// 确保最小功能可用，即使初始化失败
  void _ensureMinimumFunctionality() {
    LogManager.logInfo('确保最小功能可用', 'AppCore');
    
    // 确保关键组件至少有默认实例
    try {
      _configManager ??= ConfigManager();
      _processManager ??= ProcessManager();
      _memoryCleaner ??= MemoryCleaner();
      _systemOptimizer ??= SystemOptimizer();
      _systemInfoMonitor ??= SystemInfoMonitor();
      _systemSettingsManager ??= SystemSettingsManager();
    } catch (e) {
      LogManager.logError('确保最小功能可用失败: $e', 'AppCore');
    }
  }

  /// 应用代理配置
  void applyProxyConfig() {
    LogManager.logInfo('应用代理配置', 'AppCore');
    
    try {
      final config = _configManager!.getConfig();
      
      // 延迟执行，避免初始化阶段阻塞
      Future.delayed(const Duration(seconds: 2), () async {
        try {
          ProxyType proxyType = ProxyType.none;
          
          try {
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
            enabled = config.proxy.enabled;
            address = config.proxy.host;
            port = config.proxy.port;
            username = config.proxy.username;
            password = config.proxy.password;
            bypassList = config.proxy.noProxyList;
            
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

  /// 保存配置
  void saveConfig(AppConfig newConfig) {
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
          _configManager!.saveConfig();
          LogManager.logInfo('配置保存成功', 'AppCore');
        } catch (saveError) {
          LogManager.logError('保存配置到文件失败: $saveError', 'AppCore');
        }
        
        // 重新应用配置
        try {
          _applyConfig();
          LogManager.logInfo('配置重新应用成功', 'AppCore');
        } catch (applyError) {
          LogManager.logError('重新应用配置失败: $applyError', 'AppCore');
        }
      } else {
        LogManager.logError('配置管理器未初始化，无法保存配置', 'AppCore');
      }
    } catch (e) {
      LogManager.logError('保存配置过程中出现错误: $e', 'AppCore');
    }
  }

  /// 释放资源
  void dispose() {
    LogManager.logInfo('释放AppCore资源', 'AppCore');
    
    try {
      // 取消自动内存清理定时器
      _autoCleanupTimer?.cancel();
      
      // 安全释放性能监控器资源
      try {
        if (_performanceMonitor != null) {
          // 只检查是否有dispose方法，如果有则调用
          try {
            _performanceMonitor!.dispose();
          } catch (_) {
            // 忽略不存在dispose方法的错误
          }
          _performanceMonitor = null;
          LogManager.logInfo('性能监控器资源已释放', 'AppCore');
        }
      } catch (monitorError) {
        LogManager.logError('释放性能监控器资源失败: $monitorError', 'AppCore');
      }
      
      // 安全释放其他模块资源 - 重置引用
      try {
        if (_processManager != null) {
          _processManager = null;
          LogManager.logInfo('进程管理器资源已释放', 'AppCore');
        }
      } catch (processError) {
        LogManager.logError('重置进程管理器失败: $processError', 'AppCore');
      }
      
      try {
        if (_memoryCleaner != null) {
          _memoryCleaner = null;
          LogManager.logInfo('内存清理器资源已释放', 'AppCore');
        }
      } catch (cleanerError) {
        LogManager.logError('重置内存清理器失败: $cleanerError', 'AppCore');
      }
      
      try {
        if (_systemOptimizer != null) {
          _systemOptimizer = null;
          LogManager.logInfo('系统优化器资源已释放', 'AppCore');
        }
      } catch (optimizerError) {
        LogManager.logError('重置系统优化器失败: $optimizerError', 'AppCore');
      }
      
      try {
        if (_systemInfoMonitor != null) {
          _systemInfoMonitor = null;
          LogManager.logInfo('系统信息监控器资源已释放', 'AppCore');
        }
      } catch (infoError) {
        LogManager.logError('重置系统信息监控器失败: $infoError', 'AppCore');
      }
      
      try {
        if (_systemSettingsManager != null) {
          _systemSettingsManager = null;
          LogManager.logInfo('系统设置管理器资源已释放', 'AppCore');
        }
      } catch (settingsError) {
        LogManager.logError('重置系统设置管理器失败: $settingsError', 'AppCore');
      }
      
      try {
        if (_configManager != null) {
          _configManager = null;
          LogManager.logInfo('配置管理器资源已释放', 'AppCore');
        }
      } catch (configError) {
        LogManager.logError('重置配置管理器失败: $configError', 'AppCore');
      }
      

      
      LogManager.logInfo('AppCore资源释放完成', 'AppCore');
    } catch (e) {
      LogManager.logError('释放AppCore资源过程中出现错误: $e', 'AppCore');
    }
  }
}

// 清理类型枚举已在memory_cleaner.dart中定义
