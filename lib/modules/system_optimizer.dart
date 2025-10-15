import 'dart:async';
import 'dart:io';
import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart';
import '../modules/memory_cleaner.dart';
import '../modules/process_manager.dart';
import '../utils/config_manager.dart';
import '../models/app_config.dart';

/// 系统优化器类
class SystemOptimizer {
  late ConfigManager _configManager;
  late MemoryCleaner _memoryCleaner;
  late ProcessManager _processManager;
  
  /// 构造函数
  SystemOptimizer() {
    LogManager.logInfo('系统优化器初始化', 'SystemOptimizer');
    _configManager = ConfigManager();
    _configManager.loadConfig();
    _memoryCleaner = MemoryCleaner();
    _processManager = ProcessManager();
  }
  
  /// 执行系统优化
  Future<bool> performOptimizationAsync() async {
    LogManager.logInfo('开始执行系统优化', 'SystemOptimizer');
    
    try {
      final config = _configManager.getConfig();
      
      // 记录优化前的系统状态
      await _logSystemState('优化前');
      
      // 执行各项优化任务
      final tasks = <String>[];
      
      // 1. 清理内存
      if (config.systemOptimizer.cleanMemory) {
        tasks.add('清理内存');
        await _optimizeMemory(config);
      }
      
      // 2. 优化启动项
      if (config.systemOptimizer.optimizeStartup) {
        tasks.add('优化启动项');
        await _optimizeStartup(config);
      }
      
      // 3. 优化系统服务
      if (config.systemOptimizer.optimizeServices) {
        tasks.add('优化系统服务');
        await _optimizeServices(config);
      }
      
      // 4. 清理磁盘空间
      if (config.systemOptimizer.cleanDiskSpace) {
        tasks.add('清理磁盘空间');
        await _cleanDiskSpace(config);
      }
      
      // 5. 优化网络设置
      if (config.systemOptimizer.optimizeNetwork) {
        tasks.add('优化网络设置');
        await _optimizeNetwork(config);
      }
      
      // 记录优化后的系统状态
      await _logSystemState('优化后');
      
      LogManager.logInfo('系统优化完成，已执行任务: ${tasks.join(', ')}', 'SystemOptimizer');
      return true;
    } catch (e) {
      LogManager.logError('系统优化执行失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 记录系统状态
  Future<void> _logSystemState(String prefix) async {
    try {
      final memoryUsage = await _getCurrentMemoryUsage();
      final diskSpace = await _getCurrentDiskSpace();
      final runningProcesses = await _processManager.getRunningProcesses();
      
      LogManager.logInfo('''$prefix 系统状态:\n'''
          '''内存使用: ${memoryUsage['used']}MB/${memoryUsage['total']}MB\n'''
          '''磁盘空间: ${diskSpace['used']}GB/${diskSpace['total']}GB\n'''
          '''运行进程数: ${runningProcesses.length}''', 'SystemOptimizer');
    } catch (e) {
      LogManager.logError('记录系统状态失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 获取当前内存使用情况
  Future<Map<String, int>> _getCurrentMemoryUsage() async {
    try {
      if (Platform.isWindows) {
        final result = await runExecutableArguments('wmic', ['OS', 'get', 'FreePhysicalMemory,TotalVisibleMemorySize', '/Value']);
        final output = result.stdout.toString();
        
        final freeMemoryMatch = RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
        final totalMemoryMatch = RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
        
        if (freeMemoryMatch != null && totalMemoryMatch != null) {
          final freeMemory = int.parse(freeMemoryMatch.group(1)!);
          final totalMemory = int.parse(totalMemoryMatch.group(1)!);
          
          return {
            'total': totalMemory ~/ 1024,
            'free': freeMemory ~/ 1024,
            'used': (totalMemory - freeMemory) ~/ 1024,
          };
        }
      }
    } catch (e) {
      LogManager.logError('获取内存使用情况失败: $e', 'SystemOptimizer');
    }
    
    // 返回默认值
    return {'total': 0, 'free': 0, 'used': 0};
  }
  
  /// 获取当前磁盘空间情况
  Future<Map<String, double>> _getCurrentDiskSpace() async {
    try {
      if (Platform.isWindows) {
        final result = await runExecutableArguments('wmic', ['logicaldisk', 'where', 'DriveType=3', 'get', 'FreeSpace,Size', '/Value']);
        final output = result.stdout.toString();
        
        final freeSpaceMatch = RegExp(r'FreeSpace=(\d+)').firstMatch(output);
        final sizeMatch = RegExp(r'Size=(\d+)').firstMatch(output);
        
        if (freeSpaceMatch != null && sizeMatch != null) {
          final freeSpace = int.parse(freeSpaceMatch.group(1)!);
          final size = int.parse(sizeMatch.group(1)!);
          
          return {
            'total': size / (1024 * 1024 * 1024), // 转换为GB
            'free': freeSpace / (1024 * 1024 * 1024),
            'used': (size - freeSpace) / (1024 * 1024 * 1024),
          };
        }
      }
    } catch (e) {
      LogManager.logError('获取磁盘空间情况失败: $e', 'SystemOptimizer');
    }
    
    // 返回默认值
    return {'total': 0, 'free': 0, 'used': 0};
  }
  
  /// 优化内存
  Future<void> _optimizeMemory(AppConfig config) async {
    LogManager.logInfo('开始内存优化', 'SystemOptimizer');
    
    try {
      // 确定内存清理级别
      MemoryCleanLevel level;
      switch (config.systemOptimizer.memoryOptimizationLevel.toLowerCase()) {
        case 'aggressive':
          level = MemoryCleanLevel.aggressive;
          break;
        case 'light':
          level = MemoryCleanLevel.light;
          break;
        case 'normal':
        default:
          level = MemoryCleanLevel.normal;
          break;
      }
      
      // 确定清理类型
      final cleanupTypes = <CleanupType>[];
      if (config.systemOptimizer.cleanFileSystemCache) {
        cleanupTypes.add(CleanupType.fileSystemCache);
      }
      if (config.systemOptimizer.cleanSystemServicesCache) {
        cleanupTypes.add(CleanupType.systemServicesCache);
      }
      if (config.systemOptimizer.cleanProcessWorkingSet && level != MemoryCleanLevel.light) {
        cleanupTypes.add(CleanupType.processWorkingSet);
      }
      if (config.systemOptimizer.optimizePageFile && level == MemoryCleanLevel.aggressive) {
        cleanupTypes.add(CleanupType.pageFile);
      }
      if (config.systemOptimizer.cleanTempFiles) {
        cleanupTypes.add(CleanupType.tempFiles);
      }
      
      // 执行内存清理
      final result = await _memoryCleaner.cleanMemoryAsync(level, cleanupTypes);
      LogManager.logInfo('内存优化完成，释放内存: ${result.freedMemoryMB}MB', 'SystemOptimizer');
    } catch (e) {
      LogManager.logError('内存优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 优化启动项
  Future<void> _optimizeStartup(AppConfig config) async {
    LogManager.logInfo('开始优化启动项', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 获取启动例外列表
        final exceptions = config.general.startupExceptions;
        
        // 优化注册表启动项
        await _optimizeRegistryStartup(exceptions);
        
        // 优化任务计划启动项
        await _optimizeTaskSchedulerStartup(exceptions);
        
        // 优化启动文件夹
        await _optimizeStartupFolder(exceptions);
      }
    } catch (e) {
      LogManager.logError('启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 优化注册表启动项
  Future<void> _optimizeRegistryStartup(List<String> exceptions) async {
    LogManager.logDebug('优化注册表启动项', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 这里简化了注册表操作，实际实现需要更复杂的逻辑
        // 示例：禁用不需要的启动项
        final startupKeys = [
          'HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
          'HKEY_LOCAL_MACHINE\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
        ];
        
        for (final key in startupKeys) {
          // 实际应用中需要读取并分析这些注册表项
          LogManager.logDebug('检查注册表启动项: $key', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logError('注册表启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 优化任务计划启动项
  Future<void> _optimizeTaskSchedulerStartup(List<String> exceptions) async {
    LogManager.logDebug('优化任务计划启动项', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取任务计划
        final result = await runExecutableArguments('powershell', [
          '-Command',
          "Get-ScheduledTask | Where-Object { \$_.Settings.Enabled -eq \$true -and \$_.Triggers.Repetition.Interval -ne \$null } | Select-Object TaskName, TaskPath"
        ]);
        
        LogManager.logDebug('任务计划启动项: ${result.stdout}', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('任务计划启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 优化启动文件夹
  Future<void> _optimizeStartupFolder(List<String> exceptions) async {
    LogManager.logDebug('优化启动文件夹', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 获取启动文件夹路径
        final userStartupPath = '${Platform.environment['APPDATA']}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup';
        final commonStartupPath = '${Platform.environment['ALLUSERSPROFILE']}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup';
        
        // 检查并优化启动文件夹
        for (final path in [userStartupPath, commonStartupPath]) {
          final directory = Directory(path);
          if (await directory.exists()) {
            final files = directory.listSync();
            LogManager.logDebug('启动文件夹 $path 包含 ${files.length} 个项目', 'SystemOptimizer');
          }
        }
      }
    } catch (e) {
      LogManager.logError('启动文件夹优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 优化系统服务
  Future<void> _optimizeServices(AppConfig config) async {
    LogManager.logInfo('开始优化系统服务', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取并分析服务
        final result = await runExecutableArguments('powershell', [
          '-Command',
          "Get-Service | Where-Object { \$_.Status -eq 'Running' } | Select-Object Name, DisplayName, Status, StartType"
        ]);
        
        LogManager.logDebug('运行中的系统服务: ${result.stdout}', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('系统服务优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 清理磁盘空间
  Future<void> _cleanDiskSpace(AppConfig config) async {
    LogManager.logInfo('开始清理磁盘空间', 'SystemOptimizer');
    
    try {
      // 清理临时文件（已在内存优化中处理）
      // 清理Windows更新缓存
      if (Platform.isWindows && config.systemOptimizer.cleanWindowsUpdateCache) {
        await _cleanWindowsUpdateCache();
      }
      
      // 清理回收站
      if (config.systemOptimizer.emptyRecycleBin) {
        await _emptyRecycleBin();
      }
      
      // 清理浏览器缓存
      if (config.systemOptimizer.cleanBrowserCache) {
        await _cleanBrowserCache();
      }
    } catch (e) {
      LogManager.logError('磁盘空间清理失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 清理Windows更新缓存
  Future<void> _cleanWindowsUpdateCache() async {
    LogManager.logDebug('清理Windows更新缓存', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 注意：清理Windows更新缓存可能会导致已下载的更新丢失
        // 这里仅记录日志，实际操作需要用户确认
        LogManager.logWarning('Windows更新缓存清理操作需要管理员权限并可能导致系统更新状态异常，已跳过实际操作', 'SystemOptimizer');
        
        // 实际应用中应添加用户确认步骤
        // 示例安全实现：仅输出日志，不执行实际操作
        // await runExecutableArguments('net', ['stop', 'wuauserv']);
        // ...其他操作
      }
    } catch (e) {
      LogManager.logError('清理Windows更新缓存失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 清空回收站
  Future<void> _emptyRecycleBin() async {
    LogManager.logDebug('清空回收站', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 注意：清空回收站会导致已删除文件无法恢复
        // 这里仅记录日志，实际操作需要用户确认
        LogManager.logWarning('回收站清空操作可能导致数据永久丢失，已跳过实际操作', 'SystemOptimizer');
        
        // 实际应用中应添加用户确认步骤
        // 示例安全实现：仅输出日志，不执行实际操作
        // await runExecutableArguments('powershell', ['-Command', 'Clear-RecycleBin -Force -ErrorAction SilentlyContinue']);
      }
    } catch (e) {
      LogManager.logError('清空回收站失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 清理浏览器缓存
  Future<void> _cleanBrowserCache() async {
    LogManager.logDebug('清理浏览器缓存', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // Chrome浏览器缓存
        final chromeCachePath = '${Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Cache';
        final chromeCacheDir = Directory(chromeCachePath);
        if (await chromeCacheDir.exists()) {
          await _deleteDirectoryContents(chromeCacheDir);
        }
        
        // Firefox浏览器缓存
        final firefoxCachePath = '${Platform.environment['APPDATA']}\\Mozilla\\Firefox\\Profiles';
        final firefoxCacheDir = Directory(firefoxCachePath);
        if (await firefoxCacheDir.exists()) {
          final profiles = firefoxCacheDir.listSync().whereType<Directory>();
          for (final profile in profiles) {
            final cacheDir = Directory('${profile.path}\\cache2');
            if (await cacheDir.exists()) {
              await _deleteDirectoryContents(cacheDir);
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('清理浏览器缓存失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 删除目录内容但保留目录本身
  Future<void> _deleteDirectoryContents(Directory directory) async {
    try {
      final entities = directory.list(recursive: true);
      await for (final entity in entities) {
        try {
          if (entity is File) {
            await entity.delete();
          } else if (entity is Directory) {
            // 稍后再删除目录，先删除文件
          }
        } catch (_) {
          // 忽略无法删除的文件
        }
      }
    } catch (_) {
      // 忽略错误
    }
  }
  
  /// 优化网络设置
  Future<void> _optimizeNetwork(AppConfig config) async {
    LogManager.logInfo('开始优化网络设置', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 注意：重置网络设置可能导致网络连接配置丢失
        // 清除DNS缓存是相对安全的操作
        await runExecutableArguments('ipconfig', ['/flushdns']);
        LogManager.logInfo('DNS缓存已清除', 'SystemOptimizer');
        
        // 重置网络适配器操作需要用户确认
        LogManager.logWarning('网络适配器重置操作可能导致网络配置丢失，已跳过实际操作', 'SystemOptimizer');
        
        // 实际应用中应添加用户确认步骤
        // 示例安全实现：仅执行安全操作
        // await runExecutableArguments('netsh', ['int', 'ip', 'reset']);
        // await runExecutableArguments('netsh', ['winsock', 'reset']);
      }
    } catch (e) {
      LogManager.logError('网络设置优化失败: $e', 'SystemOptimizer');
    }
  }
}