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
  late MemoryCleaner _memoryCleaner;
  late ProcessManager _processManager;
  
  /// 构造函数
  SystemOptimizer() {
    LogManager.logInfo('系统优化器初始化', 'SystemOptimizer');
    // 配置将在performOptimizationAsync中异步加载
    _memoryCleaner = MemoryCleaner();
    _processManager = ProcessManager();
  }
  
  /// 执行系统优化
  Future<bool> performOptimizationAsync() async {
    LogManager.logInfo('开始执行系统优化', 'SystemOptimizer');
    
    try {
      // 使用静态方法加载配置
      final config = await ConfigManager.loadConfig();
      
      // 记录优化前的系统状态
      await _logSystemState('优化前');
      
      // 执行各项优化任务
      final tasks = <String>[];
      
      // 1. 清理内存
      if (config.memoryOptimizationEnabled) {
        tasks.add('清理内存');
        await _optimizeMemory(config);
      }
      
      // 2. 优化启动项
      if (config.startupOptimizationEnabled) {
        tasks.add('优化启动项');
        await _optimizeStartup(config);
      }
      
      // 3. 优化系统服务
      if (config.servicesOptimizationEnabled) {
        tasks.add('优化系统服务');
        await _optimizeServices(config);
      }
      
      // 4. 清理磁盘空间
      if (config.diskCleanupEnabled) {
        tasks.add('清理磁盘空间');
        await _cleanDiskSpace(config);
      }
      
      // 5. 优化网络设置
      if (config.networkOptimizationEnabled) {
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
      // 注意：这里使用默认normal级别，可考虑在AppConfig中添加memoryCleanLevel属性
      final level = MemoryCleanLevel.normal;
      
      // 确定清理类型
      final cleanupTypes = <CleanupType>[];
      // 根据配置添加清理类型，这里使用默认配置
      cleanupTypes.add(CleanupType.fileSystemCache);
      cleanupTypes.add(CleanupType.systemServicesCache);
      if (level != MemoryCleanLevel.light) {
        cleanupTypes.add(CleanupType.processWorkingSet);
      }
      if (level == MemoryCleanLevel.aggressive) {
        cleanupTypes.add(CleanupType.pageFile);
      }
      cleanupTypes.add(CleanupType.tempFiles);
      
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
        // 获取启动例外列表（使用空列表作为默认值）
        final exceptions = <String>[];
        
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
  
  /// 启动项信息类
  class StartupItem {
    final String name;
    final String path;
    final String type; // registry, task, folder
    final bool canDisable; // 是否可以禁用
    
    StartupItem({
      required this.name,
      required this.path,
      required this.type,
      this.canDisable = true,
    });
  }

  /// 获取所有启动项列表
  Future<List<StartupItem>> getAllStartupItems() async {
    LogManager.logInfo('获取所有启动项列表', 'SystemOptimizer');
    final startupItems = <StartupItem>[];
    
    try {
      if (Platform.isWindows) {
        // 获取注册表启动项
        startupItems.addAll(await _getRegistryStartupItems());
        // 获取任务计划启动项
        startupItems.addAll(await _getTaskSchedulerStartupItems());
        // 获取启动文件夹项目
        startupItems.addAll(await _getStartupFolderItems());
      }
    } catch (e) {
      LogManager.logError('获取启动项列表失败: $e', 'SystemOptimizer');
    }
    
    return startupItems;
  }

  /// 获取注册表启动项
  Future<List<StartupItem>> _getRegistryStartupItems() async {
    final items = <StartupItem>[];
    
    try {
      if (Platform.isWindows) {
        // 获取用户级启动项
        final result1 = await runExecutableArguments('powershell', [
          '-Command',
          "Get-ItemProperty 'HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run' | Select-Object -ExpandProperty PSObject.Properties | Where-Object { $_.Name -ne 'PSPath' -and $_.Name -ne 'PSParentPath' -and $_.Name -ne 'PSChildName' -and $_.Name -ne 'PSDrive' -and $_.Name -ne 'PSProvider' } | ForEach-Object { \"$($_.Name)|$($_.Value)|registry\" }"
        ]);
        
        if (result1.exitCode == 0) {
          final lines = result1.stdout.toString().split('\n');
          for (var line in lines) {
            line = line.trim();
            if (line.isNotEmpty) {
              final parts = line.split('|');
              if (parts.length >= 3) {
                items.add(StartupItem(
                  name: parts[0],
                  path: parts[1],
                  type: 'registry',
                ));
              }
            }
          }
        }
        
        // 获取系统级启动项（需要管理员权限）
        final result2 = await runExecutableArguments('powershell', [
          '-Command',
          "Get-ItemProperty 'HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run' | Select-Object -ExpandProperty PSObject.Properties | Where-Object { $_.Name -ne 'PSPath' -and $_.Name -ne 'PSParentPath' -and $_.Name -ne 'PSChildName' -and $_.Name -ne 'PSDrive' -and $_.Name -ne 'PSProvider' } | ForEach-Object { \"$($_.Name)|$($_.Value)|registry\" }"
        ]);
        
        if (result2.exitCode == 0) {
          final lines = result2.stdout.toString().split('\n');
          for (var line in lines) {
            line = line.trim();
            if (line.isNotEmpty) {
              final parts = line.split('|');
              if (parts.length >= 3) {
                items.add(StartupItem(
                  name: parts[0],
                  path: parts[1],
                  type: 'registry',
                ));
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取注册表启动项失败: $e', 'SystemOptimizer');
    }
    
    return items;
  }

  /// 优化注册表启动项
  Future<void> _optimizeRegistryStartup(List<String> exceptions) async {
    LogManager.logDebug('优化注册表启动项', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 获取注册表启动项
        final registryItems = await _getRegistryStartupItems();
        
        // 过滤需要优化的启动项（这里只是记录，实际应用中可以根据规则进行优化）
        for (final item in registryItems) {
          if (!exceptions.contains(item.name)) {
            LogManager.logDebug('潜在可优化的注册表启动项: ${item.name} - ${item.path}', 'SystemOptimizer');
          }
        }
      }
    } catch (e) {
      LogManager.logError('注册表启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 获取任务计划启动项
  Future<List<StartupItem>> _getTaskSchedulerStartupItems() async {
    final items = <StartupItem>[];
    
    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取启动任务
        final result = await runExecutableArguments('powershell', [
          '-Command',
          "Get-ScheduledTask | Where-Object { \$_.Settings.Enabled -eq \$true -and (\$_.TaskPath -like '*\\Microsoft\\Windows\\Start Menu\\Programs\\Startup*' -or \$_.Triggers.StartBoundary) } | Select-Object TaskName, TaskPath, @{Name='Execute';Expression={(Get-ScheduledTaskInfo \$_.TaskPath\$_.TaskName).TaskName}} | ForEach-Object { \"$($_.TaskName)|$($_.TaskPath)|task\" }"
        ]);
        
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          for (var line in lines) {
            line = line.trim();
            if (line.isNotEmpty) {
              final parts = line.split('|');
              if (parts.length >= 3) {
                items.add(StartupItem(
                  name: parts[0],
                  path: parts[1],
                  type: 'task',
                ));
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取任务计划启动项失败: $e', 'SystemOptimizer');
    }
    
    return items;
  }

  /// 优化任务计划启动项
  Future<void> _optimizeTaskSchedulerStartup(List<String> exceptions) async {
    LogManager.logDebug('优化任务计划启动项', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 获取任务计划启动项
        final taskItems = await _getTaskSchedulerStartupItems();
        
        // 过滤需要优化的任务
        for (final item in taskItems) {
          if (!exceptions.contains(item.name)) {
            LogManager.logDebug('潜在可优化的任务计划启动项: ${item.name} - ${item.path}', 'SystemOptimizer');
          }
        }
      }
    } catch (e) {
      LogManager.logError('任务计划启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 获取启动文件夹项目
  Future<List<StartupItem>> _getStartupFolderItems() async {
    final items = <StartupItem>[];
    
    try {
      if (Platform.isWindows) {
        // 获取启动文件夹路径
        final userStartupPath = '${Platform.environment['APPDATA']}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup';
        final commonStartupPath = '${Platform.environment['ALLUSERSPROFILE']}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup';
        
        // 检查用户启动文件夹
        final userDir = Directory(userStartupPath);
        if (await userDir.exists()) {
          final files = userDir.listSync();
          for (final file in files) {
            if (file is File) {
              items.add(StartupItem(
                name: file.path.split('\\').last,
                path: file.path,
                type: 'folder',
              ));
            }
          }
        }
        
        // 检查公共启动文件夹（需要管理员权限）
        final commonDir = Directory(commonStartupPath);
        if (await commonDir.exists()) {
          try {
            final files = commonDir.listSync();
            for (final file in files) {
              if (file is File) {
                items.add(StartupItem(
                  name: file.path.split('\\').last,
                  path: file.path,
                  type: 'folder',
                ));
              }
            }
          } catch (e) {
            LogManager.logWarning('无法访问公共启动文件夹（需要管理员权限）: $e', 'SystemOptimizer');
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取启动文件夹项目失败: $e', 'SystemOptimizer');
    }
    
    return items;
  }

  /// 优化启动文件夹
  Future<void> _optimizeStartupFolder(List<String> exceptions) async {
    LogManager.logDebug('优化启动文件夹', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 获取启动文件夹项目
        final folderItems = await _getStartupFolderItems();
        
        // 过滤需要优化的项目
        for (final item in folderItems) {
          if (!exceptions.contains(item.name)) {
            LogManager.logDebug('潜在可优化的启动文件夹项目: ${item.name} - ${item.path}', 'SystemOptimizer');
          }
        }
      }
    } catch (e) {
      LogManager.logError('启动文件夹优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 系统服务信息类
  class ServiceInfo {
    final String name; // 服务名称
    final String displayName; // 显示名称
    final String status; // Running, Stopped, Paused
    final String startType; // Automatic, Manual, Disabled
    final bool canOptimize; // 是否可以优化
    
    ServiceInfo({
      required this.name,
      required this.displayName,
      required this.status,
      required this.startType,
      this.canOptimize = true,
    });
  }

  /// 获取所有系统服务
  Future<List<ServiceInfo>> getAllServices() async {
    LogManager.logInfo('获取所有系统服务', 'SystemOptimizer');
    final services = <ServiceInfo>[];
    
    try {
      if (Platform.isWindows) {
        final result = await runExecutableArguments('powershell', [
          '-Command',
          "Get-Service | Select-Object Name, DisplayName, Status, StartType | ForEach-Object { \"$($_.Name)|$($_.DisplayName)|$($_.Status)|$($_.StartType)\" }"
        ]);
        
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          for (var line in lines) {
            line = line.trim();
            if (line.isNotEmpty) {
              final parts = line.split('|');
              if (parts.length >= 4) {
                // 过滤掉系统核心服务，避免误操作
                final canOptimize = !_isEssentialSystemService(parts[0]);
                
                services.add(ServiceInfo(
                  name: parts[0],
                  displayName: parts[1],
                  status: parts[2],
                  startType: parts[3],
                  canOptimize: canOptimize,
                ));
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取系统服务失败: $e', 'SystemOptimizer');
    }
    
    return services;
  }

  /// 检查是否为必要的系统服务
  bool _isEssentialSystemService(String serviceName) {
    // 列出系统核心服务，这些服务不应该被优化
    final essentialServices = [
      'WinDefend', 'WSearch', 'wuauserv', 'TrustedInstaller',
      'WindowsAudio', 'DcomLaunch', 'PlugPlay', 'RpcSs',
      'LanmanWorkstation', 'LanmanServer', 'BITS', 'CryptSvc',
      'dhcp', 'dns', 'EventLog', 'FontCache',
      'lmhosts', 'MpsSvc', 'Spooler', 'TermService',
      'Schedule', 'sysmain', 'TimeBroker', 'wdiservicehost',
      'WpnService', 'WpnUserService', 'ShellHWDetection'
    ];
    
    return essentialServices.contains(serviceName.toLowerCase());
  }

  /// 优化系统服务
  Future<void> _optimizeServices(AppConfig config) async {
    LogManager.logInfo('开始优化系统服务', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 获取所有服务
        final allServices = await getAllServices();
        
        // 找出可以优化的服务（如自动启动但当前未运行的服务）
        final servicesToOptimize = allServices.where((service) {
          return service.canOptimize && 
                 service.startType == 'Automatic' && 
                 service.status != 'Running';
        }).toList();
        
        LogManager.logInfo('发现 ${servicesToOptimize.length} 个潜在可优化的服务', 'SystemOptimizer');
        
        // 对于可优化的服务，将启动类型修改为手动（这里仅记录，不实际修改）
        for (final service in servicesToOptimize) {
          LogManager.logDebug('潜在可优化的服务: ${service.displayName} (${service.name}) - 当前启动类型: ${service.startType}', 'SystemOptimizer');
          // 实际应用中可以根据规则进行优化，这里仅记录
          // await _changeServiceStartType(service.name, 'Manual');
        }
      }
    } catch (e) {
      LogManager.logError('系统服务优化失败: $e', 'SystemOptimizer');
    }
  }

  /// 修改服务启动类型（需要管理员权限）
  Future<bool> _changeServiceStartType(String serviceName, String startType) async {
    try {
      LogManager.logInfo('尝试修改服务 $serviceName 的启动类型为 $startType', 'SystemOptimizer');
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        "Set-Service -Name '$serviceName' -StartupType $startType"
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logInfo('成功修改服务 $serviceName 的启动类型', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logError('修改服务启动类型失败: ${result.stderr}', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('修改服务启动类型时发生异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 磁盘清理结果类
  class DiskCleanupResult {
    final bool success;
    final int cleanedFiles;
    final int freedSpaceMB;
    final List<String> cleanedPaths;
    
    DiskCleanupResult({
      required this.success,
      this.cleanedFiles = 0,
      this.freedSpaceMB = 0,
      this.cleanedPaths = const [],
    });
  }

  /// 清理磁盘空间
  Future<DiskCleanupResult> _cleanDiskSpace(AppConfig config) async {
    LogManager.logInfo('开始清理磁盘空间', 'SystemOptimizer');
    
    int totalCleanedFiles = 0;
    int totalFreedSpaceMB = 0;
    final allCleanedPaths = <String>[];
    
    try {
      // 清理临时文件夹
      final tempResult = await _cleanTempFolders();
      totalCleanedFiles += tempResult.cleanedFiles;
      totalFreedSpaceMB += tempResult.freedSpaceMB;
      allCleanedPaths.addAll(tempResult.cleanedPaths);
      
      // 清理Windows更新缓存（可选功能，默认不执行）
      if (Platform.isWindows) {
        await _cleanWindowsUpdateCache();
      }
      
      // 清理回收站（可选功能，默认不执行）
      await _emptyRecycleBin();
      
      // 清理浏览器缓存
      final browserResult = await _cleanBrowserCache();
      totalCleanedFiles += browserResult.cleanedFiles;
      totalFreedSpaceMB += browserResult.freedSpaceMB;
      allCleanedPaths.addAll(browserResult.cleanedPaths);
      
      LogManager.logInfo('磁盘空间清理完成，清理文件数: $totalCleanedFiles, 释放空间: ${totalFreedSpaceMB}MB', 'SystemOptimizer');
      
      return DiskCleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceMB: totalFreedSpaceMB,
        cleanedPaths: allCleanedPaths,
      );
    } catch (e) {
      LogManager.logError('磁盘空间清理失败: $e', 'SystemOptimizer');
      return DiskCleanupResult(
        success: false,
        cleanedFiles: totalCleanedFiles,
        freedSpaceMB: totalFreedSpaceMB,
        cleanedPaths: allCleanedPaths,
      );
    }
  }
  
  /// 清理临时文件夹
  Future<DiskCleanupResult> _cleanTempFolders() async {
    LogManager.logDebug('清理临时文件夹', 'SystemOptimizer');
    
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];
    
    try {
      if (Platform.isWindows) {
        // 用户临时文件夹
        final userTempPath = Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp';
        // Windows临时文件夹
        final windowsTempPath = 'C:\\Windows\\Temp';
        
        for (final path in [userTempPath, windowsTempPath]) {
          final dir = Directory(path);
          if (await dir.exists()) {
            try {
              final result = await _deleteDirectoryContentsWithStats(dir);
              cleanedFiles += result['files'] ?? 0;
              freedSpaceMB += result['spaceMB'] ?? 0;
              cleanedPaths.add(path);
              LogManager.logDebug('清理临时文件夹 $path: ${result['files']} 个文件, ${result['spaceMB']}MB', 'SystemOptimizer');
            } catch (e) {
              LogManager.logWarning('无法清理临时文件夹 $path: $e', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('清理临时文件夹失败: $e', 'SystemOptimizer');
    }
    
    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  /// 删除目录内容并统计信息
  Future<Map<String, int>> _deleteDirectoryContentsWithStats(Directory directory) async {
    int filesDeleted = 0;
    int totalSizeBytes = 0;
    
    try {
      final entities = directory.list(recursive: true);
      await for (final entity in entities) {
        try {
          if (entity is File) {
            final fileStat = await entity.stat();
            totalSizeBytes += fileStat.size;
            await entity.delete();
            filesDeleted++;
          }
        } catch (e) {
          // 忽略无法删除的文件（如被锁定的文件）
        }
      }
      
      // 删除空目录
      final subDirs = await directory.list().whereType<Directory>().toList();
      for (final subDir in subDirs) {
        try {
          await subDir.delete(recursive: true);
        } catch (e) {
          // 忽略错误
        }
      }
    } catch (e) {
      LogManager.logWarning('删除目录内容时出错: $e', 'SystemOptimizer');
    }
    
    return {
      'files': filesDeleted,
      'spaceMB': totalSizeBytes ~/ (1024 * 1024),
    };
  }
  
  /// 清理Windows更新缓存
  Future<void> _cleanWindowsUpdateCache() async {
    LogManager.logDebug('清理Windows更新缓存', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 注意：清理Windows更新缓存需要管理员权限并可能导致系统更新状态异常
        LogManager.logWarning('Windows更新缓存清理操作需要管理员权限并可能导致系统更新状态异常，仅列出可清理内容', 'SystemOptimizer');
        
        // 实际应用中应添加用户确认步骤，这里仅显示缓存大小
        final SoftwareDistributionPath = 'C:\\Windows\\SoftwareDistribution\\Download';
        final dir = Directory(SoftwareDistributionPath);
        
        if (await dir.exists()) {
          // 计算缓存大小
          final sizeBytes = await _calculateDirectorySize(dir);
          final sizeMB = sizeBytes ~/ (1024 * 1024);
          LogManager.logInfo('Windows更新缓存大小: ${sizeMB}MB', 'SystemOptimizer');
        }
        
        // 实际清理代码（需要管理员权限并用户确认后启用）
        /*
        try {
          // 停止Windows更新服务
          await runExecutableArguments('net', ['stop', 'wuauserv']);
          // 删除SoftwareDistribution文件夹
          await dir.delete(recursive: true);
          // 重新创建空文件夹
          await dir.create();
          // 重启Windows更新服务
          await runExecutableArguments('net', ['start', 'wuauserv']);
          LogManager.logInfo('Windows更新缓存清理成功', 'SystemOptimizer');
        } catch (e) {
          LogManager.logError('清理Windows更新缓存时出错: $e', 'SystemOptimizer');
        }
        */
      }
    } catch (e) {
      LogManager.logError('清理Windows更新缓存失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 计算目录大小
  Future<int> _calculateDirectorySize(Directory directory) async {
    int totalSize = 0;
    
    try {
      final entities = directory.list(recursive: true);
      await for (final entity in entities) {
        if (entity is File) {
          final stat = await entity.stat();
          totalSize += stat.size;
        }
      }
    } catch (e) {
      LogManager.logWarning('计算目录大小时出错: $e', 'SystemOptimizer');
    }
    
    return totalSize;
  }
  
  /// 清空回收站
  Future<void> _emptyRecycleBin() async {
    LogManager.logDebug('检查回收站状态', 'SystemOptimizer');
    
    try {
      if (Platform.isWindows) {
        // 注意：清空回收站会导致已删除文件无法恢复
        LogManager.logWarning('回收站清空操作可能导致数据永久丢失，仅检查回收站状态', 'SystemOptimizer');
        
        // 实际应用中应添加用户确认步骤，这里仅显示回收站大小
        final result = await runExecutableArguments('powershell', [
          '-Command',
          "(New-Object -ComObject Shell.Application).Namespace(0xA).Items().Count"
        ]);
        
        if (result.exitCode == 0) {
          final itemCount = int.tryParse(result.stdout.toString().trim()) ?? 0;
          LogManager.logInfo('回收站中有 $itemCount 个项目', 'SystemOptimizer');
        }
        
        // 实际清空代码（需要用户确认后启用）
        /*
        try {
          await runExecutableArguments('powershell', ['-Command', 'Clear-RecycleBin -Force -ErrorAction SilentlyContinue']);
          LogManager.logInfo('回收站清空成功', 'SystemOptimizer');
        } catch (e) {
          LogManager.logError('清空回收站时出错: $e', 'SystemOptimizer');
        }
        */
      }
    } catch (e) {
      LogManager.logError('清空回收站失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 清理浏览器缓存
  Future<DiskCleanupResult> _cleanBrowserCache() async {
    LogManager.logDebug('清理浏览器缓存', 'SystemOptimizer');
    
    int totalCleanedFiles = 0;
    int totalFreedSpaceMB = 0;
    final cleanedPaths = <String>[];
    
    try {
      if (Platform.isWindows) {
        // 清理Chrome浏览器缓存
        final chromeResult = await _cleanChromeCache();
        totalCleanedFiles += chromeResult.cleanedFiles;
        totalFreedSpaceMB += chromeResult.freedSpaceMB;
        if (chromeResult.cleanedPaths.isNotEmpty) {
          cleanedPaths.addAll(chromeResult.cleanedPaths);
        }
        
        // 清理Firefox浏览器缓存
        final firefoxResult = await _cleanFirefoxCache();
        totalCleanedFiles += firefoxResult.cleanedFiles;
        totalFreedSpaceMB += firefoxResult.freedSpaceMB;
        if (firefoxResult.cleanedPaths.isNotEmpty) {
          cleanedPaths.addAll(firefoxResult.cleanedPaths);
        }
        
        // 清理Edge浏览器缓存
        final edgeResult = await _cleanEdgeCache();
        totalCleanedFiles += edgeResult.cleanedFiles;
        totalFreedSpaceMB += edgeResult.freedSpaceMB;
        if (edgeResult.cleanedPaths.isNotEmpty) {
          cleanedPaths.addAll(edgeResult.cleanedPaths);
        }
      }
    } catch (e) {
      LogManager.logError('清理浏览器缓存失败: $e', 'SystemOptimizer');
    }
    
    return DiskCleanupResult(
      success: true,
      cleanedFiles: totalCleanedFiles,
      freedSpaceMB: totalFreedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  /// 清理Chrome浏览器缓存
  Future<DiskCleanupResult> _cleanChromeCache() async {
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];
    
    try {
      if (Platform.isWindows) {
        final chromeCachePath = '${Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Cache';
        final chromeCacheDir = Directory(chromeCachePath);
        
        if (await chromeCacheDir.exists()) {
          final result = await _deleteDirectoryContentsWithStats(chromeCacheDir);
          cleanedFiles = result['files'] ?? 0;
          freedSpaceMB = result['spaceMB'] ?? 0;
          cleanedPaths.add(chromeCachePath);
          LogManager.logDebug('清理Chrome缓存: $cleanedFiles 个文件, $freedSpaceMB MB', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logWarning('清理Chrome缓存失败: $e', 'SystemOptimizer');
    }
    
    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  /// 清理Firefox浏览器缓存
  Future<DiskCleanupResult> _cleanFirefoxCache() async {
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];
    
    try {
      if (Platform.isWindows) {
        final firefoxProfilesPath = '${Platform.environment['APPDATA']}\\Mozilla\\Firefox\\Profiles';
        final firefoxProfilesDir = Directory(firefoxProfilesPath);
        
        if (await firefoxProfilesDir.exists()) {
          final profiles = firefoxProfilesDir.listSync().whereType<Directory>();
          for (final profile in profiles) {
            final cacheDir = Directory('${profile.path}\\cache2');
            if (await cacheDir.exists()) {
              final result = await _deleteDirectoryContentsWithStats(cacheDir);
              cleanedFiles += result['files'] ?? 0;
              freedSpaceMB += result['spaceMB'] ?? 0;
              cleanedPaths.add(cacheDir.path);
            }
          }
          LogManager.logDebug('清理Firefox缓存: $cleanedFiles 个文件, $freedSpaceMB MB', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logWarning('清理Firefox缓存失败: $e', 'SystemOptimizer');
    }
    
    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  /// 清理Edge浏览器缓存
  Future<DiskCleanupResult> _cleanEdgeCache() async {
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];
    
    try {
      if (Platform.isWindows) {
        final edgeCachePath = '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Cache';
        final edgeCacheDir = Directory(edgeCachePath);
        
        if (await edgeCacheDir.exists()) {
          final result = await _deleteDirectoryContentsWithStats(edgeCacheDir);
          cleanedFiles = result['files'] ?? 0;
          freedSpaceMB = result['spaceMB'] ?? 0;
          cleanedPaths.add(edgeCachePath);
          LogManager.logDebug('清理Edge缓存: $cleanedFiles 个文件, $freedSpaceMB MB', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logWarning('清理Edge缓存失败: $e', 'SystemOptimizer');
    }
    
    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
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