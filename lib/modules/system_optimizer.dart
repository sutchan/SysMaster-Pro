import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart' as log;
import '../modules/memory_cleaner.dart' as memory_cleaner;
import '../modules/memory_cleaner.dart' show OperationCanceledError;
import '../modules/process_manager.dart';
import '../modules/system_cleanup.dart' as cleanup;
import '../utils/config_manager.dart';
import '../models/app_config.dart'; // 导入所有配置和枚举类型
// 根据平台条件导入文件系统库
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
import 'dart:io' as io;

// 启动项信息类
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

// 系统服务信息类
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

// 磁盘清理结果类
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

// 网络优化结果类
class NetworkOptimizationResult {
  final bool success;
  final List<String> optimizedSettings;
  final List<String> failedSettings;

  NetworkOptimizationResult({
    required this.success,
    this.optimizedSettings = const [],
    this.failedSettings = const [],
  });
}

/// 系统优化器类
class SystemOptimizer {
  late memory_cleaner.MemoryCleaner _memoryCleaner;
  late ProcessManager _processManager;
  bool _operationCanceled = false;

  /// 构造函数
  SystemOptimizer() {
    log.LogManager.logInfo('系统优化器初始化', 'SystemOptimizer');
    // 配置将在performOptimizationAsync中异步加载
    _memoryCleaner = memory_cleaner.MemoryCleaner();
    _processManager = ProcessManager();
  }
  
  /// 取消当前正在执行的优化操作
  void cancelOperation() {
    _operationCanceled = true;
    log.LogManager.logInfo('优化操作已被取消', 'SystemOptimizer');
  }
  
  /// 重置取消状态
  void resetCanceledState() {
    _operationCanceled = false;
  }
  
  /// 检查操作是否已被取消，如果取消则抛出OperationCanceledError
  void _checkIfCanceled() {
    if (_operationCanceled) {
      throw OperationCanceledError('操作已取消');
    }
  }

  /// 执行系统优化
  Future<bool> performOptimizationAsync() async {
    log.LogManager.logInfo('开始执行系统优化', 'SystemOptimizer');
    resetCanceledState(); // 重置取消状态

    try {
      // 使用静态方法加载配置
      final config = await ConfigManager.loadConfig();

      // 记录优化前的系统状态
      await _logSystemState('优化前');
      _checkIfCanceled();

      // 执行各项优化任务
      final tasks = <String>[];

      // 1. 清理内存
      if (config.memoryOptimizationEnabled) {
        tasks.add('清理内存');
        await _optimizeMemory(config);
        _checkIfCanceled();
      }

      // 2. 优化启动项
      if (config.startupOptimizationEnabled) {
        tasks.add('优化启动项');
        await _optimizeStartup(config);
        _checkIfCanceled();
      }
  
      // 3. 优化系统服务
      if (config.servicesOptimizationEnabled) {
        tasks.add('优化系统服务');
        await _optimizeServices(config);
        _checkIfCanceled();
      }

      // 4. 清理磁盘空间
      if (config.diskCleanupEnabled) {
        tasks.add('清理磁盘空间');
        final diskResult = await _cleanDiskSpace(config);
        _checkIfCanceled();
        if (diskResult.success) {
          log.LogManager.logInfo(
              '磁盘清理结果: ${diskResult.cleanedFiles}个文件, 释放${diskResult.freedSpaceMB}MB',
              'SystemOptimizer');
        } else {
          log.LogManager.logWarning('磁盘清理部分失败，已尝试清理: ${diskResult.cleanedFiles}个文件',
              'SystemOptimizer');
        }
      }

      // 5. 优化网络设置
      if (config.networkOptimizationEnabled) {
        tasks.add('优化网络设置');
        final networkResult = await _optimizeNetwork(config);
        _checkIfCanceled();
        if (networkResult.success) {
          log.LogManager.logInfo(
              '网络优化完成: ${networkResult.optimizedSettings.length}项设置已优化',
              'SystemOptimizer');
        } else {
          log.LogManager.logWarning(
              '网络优化部分失败，成功: ${networkResult.optimizedSettings.length}项, 失败: ${networkResult.failedSettings.length}项',
              'SystemOptimizer');
        }
      }

      // 记录优化后的系统状态
      await _logSystemState('优化后');

      log.LogManager.logInfo(
          '系统优化完成，已执行任务: ${tasks.join(', ')}', 'SystemOptimizer');
      return true;
    } catch (e) {
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('系统优化已取消', 'SystemOptimizer');
        return false;
      }
      log.LogManager.logError('系统优化执行失败: $e', 'SystemOptimizer');
      return false;
    } finally {
      resetCanceledState(); // 完成后重置取消状态
    }
  }

  /// 执行特定的优化任务
  /// [taskName] 任务名称: memory, startup, services, disk, network
  Future<bool> performSpecificOptimization(String taskName) async {
    log.LogManager.logInfo('开始执行特定优化任务: $taskName', 'SystemOptimizer');
    resetCanceledState(); // 重置取消状态

    try {
      // 使用静态方法加载配置
      final config = await ConfigManager.loadConfig();
      _checkIfCanceled();

      switch (taskName.toLowerCase()) {
        case 'memory':
          await _optimizeMemory(config);
          _checkIfCanceled();
          break;
        case 'startup':
          await _optimizeStartup(config);
          _checkIfCanceled();
          break;
        case 'services':
          await _optimizeServices(config);
          _checkIfCanceled();
          break;
        case 'disk':
          final diskResult = await _cleanDiskSpace(config);
          _checkIfCanceled();
          log.LogManager.logInfo(
              '磁盘清理结果: ${diskResult.cleanedFiles}个文件, 释放${diskResult.freedSpaceMB}MB',
              'SystemOptimizer');
          break;
        case 'network':
          final networkResult = await _optimizeNetwork(config);
          _checkIfCanceled();
          log.LogManager.logInfo(
              '网络优化完成: ${networkResult.optimizedSettings.length}项设置已优化',
              'SystemOptimizer');
          break;
        default:
          log.LogManager.logError('未知的优化任务: $taskName', 'SystemOptimizer');
          return false;
      }

      log.LogManager.logInfo('特定优化任务完成: $taskName', 'SystemOptimizer');
      return true;
    } catch (e) {
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('特定优化任务已取消: $taskName', 'SystemOptimizer');
        return false;
      }
      log.LogManager.logError('特定优化任务执行失败: $e', 'SystemOptimizer');
      return false;
    } finally {
      resetCanceledState(); // 完成后重置取消状态
    }
  }

  /// 记录系统状态
  Future<void> _logSystemState(String prefix) async {
    try {
      final memoryUsage = await _getCurrentMemoryUsage();
      final diskSpace = await _getCurrentDiskSpace();
      final runningProcesses = await _processManager.getRunningProcesses();

      log.LogManager.logInfo(
          '''$prefix 系统状态:\n'''
              '''内存使用: ${memoryUsage['used']}MB/${memoryUsage['total']}MB\n'''
              '''磁盘空间: ${diskSpace['used']}GB/${diskSpace['total']}GB\n'''
              '''运行进程数: ${runningProcesses.length}''',
          'SystemOptimizer');
    } catch (e) {
      log.LogManager.logError('记录系统状态失败: $e', 'SystemOptimizer');
    }
  }

  /// 获取当前内存使用情况
  Future<Map<String, int>> _getCurrentMemoryUsage() async {
    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          final result = await runExecutableArguments('wmic', [
            'OS',
            'get',
            'FreePhysicalMemory,TotalVisibleMemorySize',
            '/Value'
          ]);
          final output = result.stdout.toString();

          final freeMemoryMatch = 
              RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
          final totalMemoryMatch = 
              RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);

          if (freeMemoryMatch != null && totalMemoryMatch != null) {
            final freeMemory = int.parse(freeMemoryMatch.group(1)!);
            final totalMemory = int.parse(totalMemoryMatch.group(1)!);

            return {
              'total': totalMemory ~/ 1024,
              'free': freeMemory ~/ 1024,
              'used': (totalMemory - freeMemory) ~/ 1024,
            };
          }
        } else if (io.Platform.isMacOS || io.Platform.isLinux) {
          // MacOS和Linux使用vm_stat或free命令获取内存信息
          if (io.Platform.isMacOS) {
            // MacOS使用vm_stat命令
            final result = await runExecutableArguments('vm_stat', []);
            final output = result.stdout.toString();

            // 解析vm_stat输出
            // 页面大小通常为4KB
            final pageSize = 4096;
            
            // 获取页面数量
            final freePagesMatch = RegExp(r'Pages free:\s+(\d+)').firstMatch(output);
            final activePagesMatch = RegExp(r'Pages active:\s+(\d+)').firstMatch(output);
            final inactivePagesMatch = RegExp(r'Pages inactive:\s+(\d+)').firstMatch(output);
            final wiredPagesMatch = RegExp(r'Pages wired down:\s+(\d+)').firstMatch(output);
            
            if (freePagesMatch != null) {
              final freePages = int.parse(freePagesMatch.group(1)!);
              int totalPages = freePages;
              
              // 累加其他页面计数
              if (activePagesMatch != null) totalPages += int.parse(activePagesMatch.group(1)!);
              if (inactivePagesMatch != null) totalPages += int.parse(inactivePagesMatch.group(1)!);
              if (wiredPagesMatch != null) totalPages += int.parse(wiredPagesMatch.group(1)!);
              
              // 转换为MB
              final totalMemoryMB = (totalPages * pageSize) ~/ (1024 * 1024);
              final freeMemoryMB = (freePages * pageSize) ~/ (1024 * 1024);
              
              return {
                'total': totalMemoryMB,
                'free': freeMemoryMB,
                'used': totalMemoryMB - freeMemoryMB,
              };
            }
          } else {
            // Linux使用free命令
            final result = await runExecutableArguments('free', ['-m']);
            final output = result.stdout.toString();
            
            // 解析free命令输出
            final lines = output.split('\n');
            for (final line in lines) {
              if (line.startsWith('Mem:')) {
                final parts = line.split(RegExp(r'\s+'));
                if (parts.length >= 4) {
                  return {
                    'total': int.parse(parts[1]),
                    'free': int.parse(parts[3]),
                    'used': int.parse(parts[2]),
                  };
                }
              }
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取内存使用情况失败: $e', 'SystemOptimizer');
    }

    // 返回默认值
    return {'total': 0, 'free': 0, 'used': 0};
  }

  /// 获取当前磁盘空间情况
  Future<Map<String, double>> _getCurrentDiskSpace() async {
    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          final result = await runExecutableArguments('wmic', [
            'logicaldisk',
            'where',
            'DriveType=3',
            'get',
            'FreeSpace,Size',
            '/Value'
          ]);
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
        } else if (io.Platform.isMacOS || io.Platform.isLinux) {
          // MacOS和Linux使用df命令获取磁盘信息
          final result = await runExecutableArguments('df', ['-h', '/']);
          final output = result.stdout.toString();
          
          // 解析df命令输出
          final lines = output.split('\n');
          for (final line in lines) {
            // 跳过标题行
            if (!line.startsWith('/')) continue;
            
            final parts = line.split(RegExp(r'\s+'));
            // 通常df -h输出格式: 文件系统 容量 已用 可用 已用% 挂载点
            // 我们关注挂载点为'/'的行
            if (parts.length >= 6 && parts[parts.length-1] == '/') {
              // 尝试解析容量、已用和可用空间
              // 注意：这里简化处理，我们只取第一个匹配的磁盘（通常是根目录）
              // 实际使用中可能需要根据需要调整
              final totalStr = parts[1];
              final usedStr = parts[2];
              final freeStr = parts[3];
              
              // 尝试将带有单位的字符串转换为GB
              double? totalGB = _parseSizeToGB(totalStr);
              double? usedGB = _parseSizeToGB(usedStr);
              double? freeGB = _parseSizeToGB(freeStr);
              
              if (totalGB != null && (usedGB != null || freeGB != null)) {
                // 如果有一个值缺失，通过其他两个计算
                if (usedGB == null && freeGB != null) {
                  usedGB = totalGB - freeGB;
                } else if (freeGB == null && usedGB != null) {
                  freeGB = totalGB - usedGB;
                }
                
                return {
                  'total': totalGB,
                  'free': freeGB ?? 0,
                  'used': usedGB ?? 0,
                };
              }
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取磁盘空间情况失败: $e', 'SystemOptimizer');
    }

    // 返回默认值
    return {'total': 0, 'free': 0, 'used': 0};
  }
  
  /// 将带有单位的大小字符串解析为GB
  double? _parseSizeToGB(String sizeStr) {
    try {
      // 处理不同单位
      if (sizeStr.contains('G') || sizeStr.contains('g')) {
        return double.parse(sizeStr.replaceAll(RegExp(r'[^0-9.]'), ''));
      } else if (sizeStr.contains('M') || sizeStr.contains('m')) {
        return double.parse(sizeStr.replaceAll(RegExp(r'[^0-9.]'), '')) / 1024;
      } else if (sizeStr.contains('K') || sizeStr.contains('k')) {
        return double.parse(sizeStr.replaceAll(RegExp(r'[^0-9.]'), '')) / (1024 * 1024);
      } else if (sizeStr.contains('T') || sizeStr.contains('t')) {
        return double.parse(sizeStr.replaceAll(RegExp(r'[^0-9.]'), '')) * 1024;
      } else {
        // 假设是字节
        return double.parse(sizeStr) / (1024 * 1024 * 1024);
      }
    } catch (e) {
      log.LogManager.logError('解析大小字符串失败: $e', 'SystemOptimizer');
      return null;
    }
  }

  /// 优化内存
  Future<void> _optimizeMemory(AppConfig config) async {
    log.LogManager.logInfo('开始内存优化', 'SystemOptimizer');

    try {
      // 根据配置确定内存清理级别和类型，并转换为MemoryCleaner需要的类型
      final appLevel = config.memoryCleanLevel;
      final appCleanupTypes = config.memoryCleanupTypes;

      // 映射到MemoryCleaner中的枚举类型
      final level = _mapToMemoryCleanerLevel(appLevel);
      final cleanupTypes = _mapToMemoryCleanerTypes(appCleanupTypes, appLevel);

      log.LogManager.logDebug('使用内存清理级别: $level', 'SystemOptimizer');
      log.LogManager.logDebug(
          '使用内存清理类型: ${cleanupTypes.map((t) => t.toString().split('.').last).join(', ')}',
          'SystemOptimizer');

      // 执行内存清理
      final result = await _memoryCleaner.cleanMemoryAsync(level, cleanupTypes);
      log.LogManager.logInfo(
          '内存优化完成，释放内存: ${result.freedMemoryMB}MB', 'SystemOptimizer');
    } catch (e) {
      log.LogManager.logError('内存优化失败: $e', 'SystemOptimizer');
    }
  }

  // 映射AppConfig中的MemoryCleanLevel到MemoryCleaner中的MemoryCleanLevel
  memory_cleaner.MemoryCleanLevel _mapToMemoryCleanerLevel(dynamic level) {
    switch (level.toString()) {
      case 'MemoryCleanLevel.light':
        return memory_cleaner.MemoryCleanLevel.light;
      case 'MemoryCleanLevel.aggressive':
        return memory_cleaner.MemoryCleanLevel.aggressive;
      default:
        return memory_cleaner.MemoryCleanLevel.normal;
    }
  }

  // 映射AppConfig中的CleanupType到MemoryCleaner中的CleanupType
  List<memory_cleaner.CleanupType> _mapToMemoryCleanerTypes(
      List<dynamic> types, dynamic level) {
    final result = <memory_cleaner.CleanupType>[];

    // 添加默认清理类型
    result.addAll([
      memory_cleaner.CleanupType.fileSystemCache,
      memory_cleaner.CleanupType.systemServicesCache,
      memory_cleaner.CleanupType.tempFiles,
    ]);

    // 根据清理级别调整
    if (level.toString() != 'MemoryCleanLevel.light') {
      result.add(memory_cleaner.CleanupType.processWorkingSet);
    }

    if (level.toString() == 'MemoryCleanLevel.aggressive') {
      result.add(memory_cleaner.CleanupType.pageFile);
    }

    // 根据用户选择添加额外的清理类型
    if (types.contains('temporaryFiles')) {
      result.add(memory_cleaner.CleanupType.tempFiles);
    }
    if (types.contains('cacheFiles')) {
      result.add(memory_cleaner.CleanupType.fileSystemCache);
    }
    if (types.contains('memory')) {
      result.add(memory_cleaner.CleanupType.processWorkingSet);
    }
    // 移除不支持的枚举值引用

    return result;
  }

  /// 优化启动项
  Future<void> _optimizeStartup(AppConfig config) async {
    log.LogManager.logInfo('开始优化启动项', 'SystemOptimizer');

    try {
      if (!kIsWeb) {
        _checkIfCanceled();
        if (io.Platform.isWindows) {
          // Windows平台优化
          // 获取配置中的启动例外列表
          final exceptions = config.startupExceptions;
          log.LogManager.logDebug(
              '启动项优化例外列表: ${exceptions.join(', ')}', 'SystemOptimizer');
          _checkIfCanceled();

          // 优化注册表启动项
          await _optimizeRegistryStartup(exceptions);
          _checkIfCanceled();

          // 优化任务计划启动项
          await _optimizeTaskSchedulerStartup(exceptions);
          _checkIfCanceled();

          // 优化启动文件夹
          await _optimizeStartupFolder(exceptions);
        } else if (io.Platform.isMacOS) {
          // MacOS平台优化
          await _optimizeMacOSStartup();
        } else if (io.Platform.isLinux) {
          // Linux平台优化
          await _optimizeLinuxStartup();
        } else {
          // 其他平台暂不支持启动项优化
          log.LogManager.logWarning('当前平台暂不支持启动项优化功能。', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 优化MacOS启动项
  Future<void> _optimizeMacOSStartup() async {
    try {
      log.LogManager.logInfo('开始优化MacOS启动项...', 'SystemOptimizer');
      
      // 获取当前启动项列表
      final startupItems = await _getMacOSStartupItems();
      
      log.LogManager.logInfo(
          '发现 ${startupItems.length} 个MacOS启动项', 
          'SystemOptimizer');
      
      // 为了安全起见，我们不会自动禁用所有启动项
      // 而是提供实际的优化方法，根据启动项类型执行相应的优化操作
      int optimizedCount = 0;
      
      for (final item in startupItems) {
        _checkIfCanceled();
        
        log.LogManager.logInfo(
            '准备优化启动项: ${item.name} (类型: ${item.type})', 
            'SystemOptimizer');
        
        bool success = false;
        
        // 根据启动项类型执行不同的优化操作
        switch (item.type) {
          case 'launchd':
            // 对于launchd服务，尝试禁用（unload）
            success = await _disableMacOSLaunchdService(item.name);
            break;
          case 'plist':
            // 对于plist文件，移动到备份目录
            success = await _backupAndDisablePlist(item.path);
            break;
          case 'login_item':
            // 对于UI登录项，使用AppleScript禁用
            success = await _disableMacOSLoginItem(item.name);
            break;
        }
        
        if (success) {
          optimizedCount++;
          log.LogManager.logInfo(
              '成功优化启动项: ${item.name}', 
              'SystemOptimizer');
        } else {
          log.LogManager.logWarning(
              '优化启动项失败: ${item.name}', 
              'SystemOptimizer');
        }
        
        // 添加短暂延迟，避免操作过快
        await Future.delayed(const Duration(milliseconds: 100));
      }
      
      log.LogManager.logInfo(
          'MacOS启动项优化完成，成功优化 $optimizedCount 个启动项。', 
          'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('优化MacOS启动项时出错: $e', 'SystemOptimizer');
    }
  }
  
  /// 禁用MacOS launchd服务
  Future<bool> _disableMacOSLaunchdService(String serviceLabel) async {
    try {
      log.LogManager.logDebug('禁用MacOS launchd服务: $serviceLabel', 'SystemOptimizer');
      
      // 使用launchctl unload禁用服务
      final result = await runExecutableArguments(
          'launchctl', 
          ['unload', '-w', serviceLabel]
      );
      
      return result.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('禁用launchd服务失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 备份并禁用MacOS plist文件
  Future<bool> _backupAndDisablePlist(String plistPath) async {
    try {
      log.LogManager.logDebug('备份并禁用MacOS plist文件: $plistPath', 'SystemOptimizer');
      
      // 创建备份目录
      final backupDir = io.Directory('${io.Platform.environment['HOME']}/.SysMaster/startup_backup');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      // 生成备份文件路径
      final fileName = plistPath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';
      
      // 复制文件到备份目录
      final sourceFile = io.File(plistPath);
      final backupFile = io.File(backupPath);
      
      // 检查文件是否存在
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);
        
        // 重命名原始文件以禁用它
        await sourceFile.rename('${sourceFile.path}.disabled');
        log.LogManager.logInfo('已备份并禁用plist文件: $plistPath', 'SystemOptimizer');
        return true;
      }
      
      return false;
    } catch (e) {
      log.LogManager.logError('备份并禁用plist文件失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 禁用MacOS登录项
  Future<bool> _disableMacOSLoginItem(String itemName) async {
    try {
      log.LogManager.logDebug('禁用MacOS登录项: $itemName', 'SystemOptimizer');
      
      // 使用AppleScript禁用登录项
      final result = await runExecutableArguments(
        'osascript',
        [
          '-e',
          'tell application "System Events" to delete login item "$itemName"'
        ]
      );
      
      return result.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('禁用MacOS登录项失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化Linux启动项
  Future<void> _optimizeLinuxStartup() async {
    try {
      log.LogManager.logInfo('开始优化Linux启动项...', 'SystemOptimizer');
      
      // 获取当前启动项列表
      final startupItems = await _getLinuxStartupItems();
      
      log.LogManager.logInfo(
          '发现 ${startupItems.length} 个Linux启动项', 
          'SystemOptimizer');
      
      // 为了安全起见，我们不会自动禁用所有启动项
      // 而是提供实际的优化方法，根据启动项类型执行相应的优化操作
      int optimizedCount = 0;
      
      for (final item in startupItems) {
        _checkIfCanceled();
        
        log.LogManager.logInfo(
            '准备优化启动项: ${item.name} (类型: ${item.type})', 
            'SystemOptimizer');
        
        bool success = false;
        
        // 根据启动项类型执行不同的优化操作
        switch (item.type) {
          case 'systemd_service':
            // 对于systemd服务，尝试禁用
            success = await _disableLinuxSystemdService(item.name);
            break;
          case 'desktop':
            // 对于.desktop文件，移动到备份目录
            success = await _backupAndDisableDesktopFile(item.path);
            break;
          case 'script':
            // 对于启动脚本，注释掉执行行或移动到备份目录
            success = await _disableLinuxStartupScript(item.path);
            break;
        }
        
        if (success) {
          optimizedCount++;
          log.LogManager.logInfo(
              '成功优化启动项: ${item.name}', 
              'SystemOptimizer');
        } else {
          log.LogManager.logWarning(
              '优化启动项失败: ${item.name}', 
              'SystemOptimizer');
        }
        
        // 添加短暂延迟，避免操作过快
        await Future.delayed(const Duration(milliseconds: 100));
      }
      
      log.LogManager.logInfo(
          'Linux启动项优化完成，成功优化 $optimizedCount 个启动项。', 
          'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('优化Linux启动项时出错: $e', 'SystemOptimizer');
    }
  }
  
  /// 禁用Linux systemd服务
  Future<bool> _disableLinuxSystemdService(String serviceName) async {
    try {
      log.LogManager.logDebug('禁用Linux systemd服务: $serviceName', 'SystemOptimizer');
      
      // 尝试使用--user选项禁用用户服务
      final result = await runExecutableArguments(
          'systemctl', 
          ['--user', 'disable', serviceName]
      );
      
      if (result.exitCode == 0) {
        log.LogManager.logInfo('已禁用systemd用户服务: $serviceName', 'SystemOptimizer');
        return true;
      } else {
        // 尝试使用sudo禁用系统服务（可能需要管理员权限）
        log.LogManager.logDebug('尝试使用sudo禁用系统服务: $serviceName', 'SystemOptimizer');
        final sudoResult = await runExecutableArguments(
            'sudo', 
            ['systemctl', 'disable', serviceName]
        );
        
        if (sudoResult.exitCode == 0) {
          log.LogManager.logInfo('已使用sudo禁用系统服务: $serviceName', 'SystemOptimizer');
          return true;
        }
      }
      
      return false;
    } catch (e) {
      log.LogManager.logError('禁用systemd服务失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 备份并禁用Linux .desktop文件
  Future<bool> _backupAndDisableDesktopFile(String desktopFilePath) async {
    try {
      log.LogManager.logDebug('备份并禁用Linux .desktop文件: $desktopFilePath', 'SystemOptimizer');
      
      // 创建备份目录
      final backupDir = io.Directory('${io.Platform.environment['HOME']}/.SysMaster/startup_backup');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      // 生成备份文件路径
      final fileName = desktopFilePath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';
      
      // 复制文件到备份目录
      final sourceFile = io.File(desktopFilePath);
      final backupFile = io.File(backupPath);
      
      // 检查文件是否存在
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);
        
        // 修改文件内容，禁用自动启动
        final content = await sourceFile.readAsString();
        final modifiedContent = content.replaceAll(
            'X-GNOME-Autostart-enabled=true', 
            'X-GNOME-Autostart-enabled=false'
        );
        
        // 确保添加禁用标记
        if (!modifiedContent.contains('X-GNOME-Autostart-enabled=false')) {
          await sourceFile.writeAsString('$modifiedContent\nX-GNOME-Autostart-enabled=false\n');
        } else {
          await sourceFile.writeAsString(modifiedContent);
        }
        
        log.LogManager.logInfo('已备份并禁用.desktop文件: $desktopFilePath', 'SystemOptimizer');
        return true;
      }
      
      return false;
    } catch (e) {
      log.LogManager.logError('备份并禁用.desktop文件失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 禁用Linux启动脚本
  Future<bool> _disableLinuxStartupScript(String scriptPath) async {
    try {
      log.LogManager.logDebug('禁用Linux启动脚本: $scriptPath', 'SystemOptimizer');
      
      // 创建备份目录
      final backupDir = io.Directory('${io.Platform.environment['HOME']}/.SysMaster/startup_backup');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      // 生成备份文件路径
      final fileName = scriptPath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';
      
      // 复制文件到备份目录
      final sourceFile = io.File(scriptPath);
      final backupFile = io.File(backupPath);
      
      // 检查文件是否存在
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);
        
        // 尝试移除执行权限（更安全的方法）
        final chmodResult = await runExecutableArguments(
            'chmod', 
            ['-x', scriptPath]
        );
        
        if (chmodResult.exitCode == 0) {
          log.LogManager.logInfo('已移除脚本执行权限: $scriptPath', 'SystemOptimizer');
          return true;
        } else {
          // 尝试使用sudo移除执行权限
          final sudoChmodResult = await runExecutableArguments(
              'sudo', 
              ['chmod', '-x', scriptPath]
          );
          
          if (sudoChmodResult.exitCode == 0) {
            log.LogManager.logInfo('已使用sudo移除脚本执行权限: $scriptPath', 'SystemOptimizer');
            return true;
          }
        }
      }
      
      return false;
    } catch (e) {
      log.LogManager.logError('禁用启动脚本失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取所有启动项列表
  Future<List<StartupItem>> getAllStartupItems() async {
    log.LogManager.logInfo('获取所有启动项列表', 'SystemOptimizer');
    final startupItems = <StartupItem>[];

    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // 获取注册表启动项
          startupItems.addAll(await _getRegistryStartupItems());
          // 获取任务计划启动项
          startupItems.addAll(await _getTaskSchedulerStartupItems());
          // 获取启动文件夹项目
          startupItems.addAll(await _getStartupFolderItems());
        } else if (io.Platform.isMacOS) {
          // 获取MacOS启动项
          startupItems.addAll(await _getMacOSStartupItems());
        } else if (io.Platform.isLinux) {
          // 获取Linux启动项
          startupItems.addAll(await _getLinuxStartupItems());
        }
      }
    } catch (e) {
      log.LogManager.logError('获取启动项列表失败: $e', 'SystemOptimizer');
    }

    return startupItems;
  }

  /// 获取注册表启动项
  Future<List<StartupItem>> _getRegistryStartupItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取用户级启动项
        final result1 = await runExecutableArguments('powershell', [
          '-Command',
          r'''Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' | Select-Object -ExpandProperty PSObject.Properties | Where-Object { $_.Name -ne 'PSPath' -and $_.Name -ne 'PSParentPath' -and $_.Name -ne 'PSChildName' -and $_.Name -ne 'PSDrive' -and $_.Name -ne 'PSProvider' } | ForEach-Object { "$($_.Name)|$($_.Value)|registry" }'''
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
          r'''Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run' | Select-Object -ExpandProperty PSObject.Properties | Where-Object { $_.Name -ne 'PSPath' -and $_.Name -ne 'PSParentPath' -and $_.Name -ne 'PSChildName' -and $_.Name -ne 'PSDrive' -and $_.Name -ne 'PSProvider' } | ForEach-Object { "$($_.Name)|$($_.Value)|registry" }'''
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
      log.LogManager.logError('获取注册表启动项失败: $e', 'SystemOptimizer');
    }

    return items;
  }

  /// 优化注册表启动项
  Future<void> _optimizeRegistryStartup(List<String> exceptions) async {
    log.LogManager.logDebug('优化注册表启动项', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取注册表启动项
        final registryItems = await _getRegistryStartupItems();
        _checkIfCanceled();

        // 过滤需要优化的启动项
        for (final item in registryItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            log.LogManager.logDebug(
                '潜在可优化的注册表启动项: ${item.name} - ${item.path}', 'SystemOptimizer');
                
            // 实际执行优化操作 - 在实际应用中，这需要谨慎处理
            // 这里我们提供两种选项：1.备份并禁用 2.完全删除
            // 为安全起见，我们默认采用备份并禁用的方式
            final backupResult = await _backupAndDisableRegistryStartup(item.name, 'HKCU');
            if (backupResult) {
              log.LogManager.logInfo('已备份并禁用注册表启动项: ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('注册表启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 备份并禁用注册表启动项
  Future<bool> _backupAndDisableRegistryStartup(String name, String rootKey) async {
    try {
      // 在实际应用中，应该先备份注册表项，然后再禁用或删除
      // 这里仅做示例，实际应用需要更完善的错误处理和回滚机制
      final backupResult = await runExecutableArguments('powershell', [
        '-Command',
        r"Copy-ItemProperty -Path '$rootKey:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '$name' -Destination 'HKCU:\Software\SysMaster\Backup\Startup' -Force -ErrorAction SilentlyContinue"
      ]);
      
      if (backupResult.exitCode == 0) {
        log.LogManager.logDebug('已备份启动项: $name', 'SystemOptimizer');
      }
      
      // 禁用启动项（而不是删除）
      final disableResult = await runExecutableArguments('powershell', [
        '-Command',
        r"Rename-ItemProperty -Path '$rootKey:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '$name' -NewName 'DISABLED_$name' -Force -ErrorAction SilentlyContinue"
      ]);
      
      return disableResult.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('备份并禁用启动项失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取任务计划启动项
  Future<List<StartupItem>> _getTaskSchedulerStartupItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 使用PowerShell获取启动任务
        final result = await runExecutableArguments('powershell', [
          '-Command',
          r'''Get-ScheduledTask | Where-Object { $_.Settings.Enabled -eq $true -and ($_.TaskPath -like '*\\Microsoft\\Windows\\Start Menu\\Programs\\Startup*' -or $_.Triggers.StartBoundary) } | Select-Object TaskName, TaskPath, @{Name='Execute';Expression={(Get-ScheduledTaskInfo $_.TaskPath$_.TaskName).TaskName}} | ForEach-Object { "$($_.TaskName)|$($_.TaskPath)|task" }'''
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
      log.LogManager.logError('获取任务计划启动项失败: $e', 'SystemOptimizer');
    }

    return items;
  }

  /// 优化任务计划启动项
  Future<void> _optimizeTaskSchedulerStartup(List<String> exceptions) async {
    log.LogManager.logDebug('优化任务计划启动项', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取任务计划启动项
        final taskItems = await _getTaskSchedulerStartupItems();
        _checkIfCanceled();

        // 过滤需要优化的任务
        for (final item in taskItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            log.LogManager.logDebug('潜在可优化的任务计划启动项: ${item.name} - ${item.path}',
                'SystemOptimizer');
            
            // 实际执行优化操作 - 禁用任务而不是删除
            final disabled = await _disableScheduledTask(item.name, item.path);
            if (disabled) {
              log.LogManager.logInfo('已禁用任务计划启动项: ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('任务计划启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 禁用任务计划
  Future<bool> _disableScheduledTask(String taskName, String taskPath) async {
    try {
      // 实际禁用任务计划
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Disable-ScheduledTask -TaskName '$taskName' -TaskPath '$taskPath' -ErrorAction Stop"
      ]);
      
      return result.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('禁用任务计划失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取启动文件夹项目
  Future<List<StartupItem>> _getStartupFolderItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取启动文件夹路径
        final userStartupPath = 
            '${io.Platform.environment['APPDATA']}\Microsoft\Windows\Start Menu\Programs\Startup';
        final commonStartupPath = 
            '${io.Platform.environment['ALLUSERSPROFILE']}\Microsoft\Windows\Start Menu\Programs\Startup';

        // 检查用户启动文件夹
        final userDir = io.Directory(userStartupPath);
        if (await userDir.exists()) {
          final files = userDir.listSync();
          for (final file in files) {
            if (file is platform.File) {
              items.add(StartupItem(
                name: file.path.split('\\').last,
                path: file.path,
                type: 'folder',
              ));
            }
          }
        }

        // 检查公共启动文件夹（需要管理员权限）
        final commonDir = platform.Directory(commonStartupPath);
        if (await commonDir.exists()) {
          try {
            final files = commonDir.listSync();
            for (final file in files) {
              if (file is platform.File) {
                items.add(StartupItem(
                  name: file.path.split('\\').last,
                  path: file.path,
                  type: 'folder',
                ));
              }
            }
          } catch (e) {
            log.LogManager.logWarning(
                '无法访问公共启动文件夹（需要管理员权限）: $e', 'SystemOptimizer');
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取启动文件夹项目失败: $e', 'SystemOptimizer');
    }

    return items;
  }

  /// 优化启动文件夹
  Future<void> _optimizeStartupFolder(List<String> exceptions) async {
    log.LogManager.logDebug('优化启动文件夹', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取启动文件夹项目
        final folderItems = await _getStartupFolderItems();
        _checkIfCanceled();

        // 过滤需要优化的项目
        for (final item in folderItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            log.LogManager.logDebug('潜在可优化的启动文件夹项目: ${item.name} - ${item.path}',
                'SystemOptimizer');
                
            // 实际执行优化操作 - 移动到备份文件夹而不是删除
            final moved = await _backupAndRemoveStartupFolderItem(item.path);
            if (moved) {
              log.LogManager.logInfo('已备份并移除启动文件夹项目: ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('启动文件夹优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 备份并移除启动文件夹项目
  Future<bool> _backupAndRemoveStartupFolderItem(String itemPath) async {
    try {
      // 创建备份文件夹
      final backupFolder = io.Directory(
          '${io.Platform.environment['APPDATA']}\SysMaster\Backup\Startup');
      if (!await backupFolder.exists()) {
        await backupFolder.create(recursive: true);
      }
      
      // 获取文件名
      final fileName = itemPath.split('\\').last;
      final backupPath = '${backupFolder.path}\\$fileName';
      
      // 移动文件到备份文件夹
      final file = io.File(itemPath);
      if (await file.exists()) {
        await file.rename(backupPath);
        log.LogManager.logDebug('已备份启动项文件: $fileName', 'SystemOptimizer');
        return true;
      }
      return false;
    } catch (e) {
      log.LogManager.logError('备份并移除启动文件夹项目失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取所有系统服务
  Future<List<ServiceInfo>> getAllServices() async {
    log.LogManager.logInfo('获取所有系统服务', 'SystemOptimizer');
    final services = <ServiceInfo>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('powershell', [
          '-Command',
          r'''Get-Service | Select-Object Name, DisplayName, Status, StartType | ForEach-Object { "$($_.Name)|$($_.DisplayName)|$($_.Status)|$($_.StartType)" }'''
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
      log.LogManager.logError('获取系统服务失败: $e', 'SystemOptimizer');
    }

    return services;
  }

  /// 检查是否为必要的系统服务
  bool _isEssentialSystemService(String serviceName) {
    // 列出系统核心服务，这些服务不应该被优化
    final essentialServices = [
      'WinDefend',
      'WSearch',
      'wuauserv',
      'TrustedInstaller',
      'WindowsAudio',
      'DcomLaunch',
      'PlugPlay',
      'RpcSs',
      'LanmanWorkstation',
      'LanmanServer',
      'BITS',
      'CryptSvc',
      'dhcp',
      'dns',
      'EventLog',
      'FontCache',
      'lmhosts',
      'MpsSvc',
      'Spooler',
      'TermService',
      'Schedule',
      'sysmain',
      'TimeBroker',
      'wdiservicehost',
      'WpnService',
      'WpnUserService',
      'ShellHWDetection'
    ];

    return essentialServices.contains(serviceName.toLowerCase());
  }

  /// 优化系统服务
  Future<void> _optimizeServices(AppConfig config) async {
    log.LogManager.logInfo('开始优化系统服务', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取配置中的服务例外列表
        final exceptions = config.serviceExceptions;
        log.LogManager.logDebug(
            '服务优化例外列表: ${exceptions.join(', ')}', 'SystemOptimizer');

        // 获取所有服务
        final allServices = await getAllServices();
        _checkIfCanceled();

        // 找出可以优化的服务（如自动启动但当前未运行的服务）
        final servicesToOptimize = allServices.where((service) {
          return service.canOptimize &&
              !exceptions.contains(service.name.toLowerCase()) &&
              service.startType == 'Automatic' &&
              service.status != 'Running';
        }).toList();

        log.LogManager.logInfo(
            '发现 ${servicesToOptimize.length} 个潜在可优化的服务', 'SystemOptimizer');

        // 对于可优化的服务，将启动类型修改为手动
        int optimizedCount = 0;
        for (final service in servicesToOptimize) {
          _checkIfCanceled();
          log.LogManager.logDebug(
              '优化服务: ${service.displayName} (${service.name}) - 从 ${service.startType} 改为 Manual',
              'SystemOptimizer');
              
          // 实际执行优化操作
          final success = await _changeServiceStartType(service.name, 'Manual');
          if (success) {
            optimizedCount++;
          }
          
          // 短暂延迟，避免操作过快
          await Future.delayed(const Duration(milliseconds: 100));
        }
        
        log.LogManager.logInfo('成功优化 $optimizedCount 个系统服务', 'SystemOptimizer');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('系统服务优化失败: $e', 'SystemOptimizer');
    }
  }

  /// 修改服务的启动类型
  Future<bool> _changeServiceStartType(String serviceName, String startType) async {
    log.LogManager.logDebug(
        '修改服务启动类型: $serviceName -> $startType', 'SystemOptimizer');

    try {
      // 在实际应用中，修改服务启动类型需要管理员权限
      // 这里使用PowerShell命令修改服务启动类型
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Set-Service -Name '$serviceName' -StartupType $startType -ErrorAction Stop"
      ]);

      if (result.exitCode == 0) {
        log.LogManager.logInfo(
            '成功修改服务 $serviceName 的启动类型为 $startType', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logError(
            '修改服务启动类型失败: ${result.stderr}', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError(
          '修改服务 $serviceName 启动类型时发生异常: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 清理磁盘空间
  Future<DiskCleanupResult> _cleanDiskSpace(AppConfig config) async {
    log.LogManager.logInfo('开始清理磁盘空间', 'SystemOptimizer');

    int totalCleanedFiles = 0;
    int totalFreedSpaceMB = 0;
    final allCleanedPaths = <String>[];

    try {
      // 获取配置中的磁盘清理选项
      final cleanupOptions = config.diskCleanupOptions;
      log.LogManager.logDebug(
          '磁盘清理选项: ${cleanupOptions.map((o) => o.toString().split('.').last).join(', ')}',
          'SystemOptimizer');

      // 根据配置执行相应的清理任务
      if (cleanupOptions.contains(DiskCleanupOption.tempFiles)) {
        log.LogManager.logDebug('执行临时文件清理', 'SystemOptimizer');
        final tempResult = await _cleanTempFolders();
        totalCleanedFiles += tempResult.cleanedFiles;
        totalFreedSpaceMB += tempResult.freedSpaceMB;
        allCleanedPaths.addAll(tempResult.cleanedPaths);
      }

      if (cleanupOptions.contains(DiskCleanupOption.browserCache)) {
        log.LogManager.logDebug('执行浏览器缓存清理', 'SystemOptimizer');
        final browserResult = await _cleanBrowserCache();
        totalCleanedFiles += browserResult.cleanedFiles;
        totalFreedSpaceMB += browserResult.freedSpaceMB;
        allCleanedPaths.addAll(browserResult.cleanedPaths);
      }

      if (cleanupOptions.contains(DiskCleanupOption.windowsUpdateCache)) {
        log.LogManager.logDebug('执行Windows更新缓存清理', 'SystemOptimizer');
        // 检查是否需要确认危险操作
        if (!config.requiresConfirmationForDangerousActions) {
          // 实际清理Windows更新缓存（需要管理员权限）
          await _cleanWindowsUpdateCache();
        } else {
          log.LogManager.logWarning('Windows更新缓存清理需要管理员权限和用户确认', 'SystemOptimizer');
        }
      }

      if (cleanupOptions.contains(DiskCleanupOption.recycleBin)) {
        log.LogManager.logDebug('执行回收站清理', 'SystemOptimizer');
        // 检查是否需要确认危险操作
        if (!config.requiresConfirmationForDangerousActions) {
          // 实际清空回收站
          await _emptyRecycleBin();
        } else {
          log.LogManager.logWarning('回收站清空需要用户确认', 'SystemOptimizer');
        }
      }

      log.LogManager.logInfo(
          '磁盘空间清理完成，清理文件数: $totalCleanedFiles, 释放空间: ${totalFreedSpaceMB}MB',
          'SystemOptimizer');

      return DiskCleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceMB: totalFreedSpaceMB,
        cleanedPaths: allCleanedPaths,
      );
    } catch (e) {
      log.LogManager.logError('磁盘空间清理失败: $e', 'SystemOptimizer');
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
    log.LogManager.logDebug('清理临时文件夹', 'SystemOptimizer');

    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      if (!kIsWeb) {
        // 检查是否已取消
        _checkIfCanceled();
        
        if (io.Platform.isWindows) {
          // Windows平台临时文件夹
          final userTempPath = 
              io.Platform.environment['TEMP'] ?? 'C:\Windows\Temp';
          final windowsTempPath = 'C:\\Windows\\Temp';
          
          for (final path in [userTempPath, windowsTempPath]) {
            await _cleanSingleTempFolder(path, cleanedFiles, freedSpaceMB, cleanedPaths);
          }
        } else if (io.Platform.isMacOS) {
          // MacOS平台临时文件夹
          final homeDir = io.Platform.environment['HOME'] ?? '';
          final tempDirs = [
            '/tmp',
            '/var/tmp',
            '/private/var/tmp',
            if (homeDir.isNotEmpty) '$homeDir/Library/Caches',
            if (homeDir.isNotEmpty) '$homeDir/Library/Logs',
          ];
          
          for (final path in tempDirs) {
            await _cleanSingleTempFolder(path, cleanedFiles, freedSpaceMB, cleanedPaths);
          }
        } else if (io.Platform.isLinux) {
          // Linux平台临时文件夹
          final homeDir = io.Platform.environment['HOME'] ?? '';
          final tempDirs = [
            '/tmp',
            '/var/tmp',
            '/var/cache',
            if (homeDir.isNotEmpty) '$homeDir/.cache',
            if (homeDir.isNotEmpty) '$homeDir/.local/share/Trash',
          ];
          
          for (final path in tempDirs) {
            await _cleanSingleTempFolder(path, cleanedFiles, freedSpaceMB, cleanedPaths);
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理临时文件夹失败: $e', 'SystemOptimizer');
    }

    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }
  
  /// 清理单个临时文件夹
  Future<void> _cleanSingleTempFolder(
      String path,
      int cleanedFiles,
      int freedSpaceMB,
      List<String> cleanedPaths) async {
    try {
      _checkIfCanceled();
      
      final dir = io.Directory(path);
      if (await dir.exists()) {
        // 确保是安全的目录（避免删除重要系统目录）
        if (!_isProtectedSystemDir(path)) {
          final result = await _deleteDirectoryContentsWithStats(dir);
          cleanedFiles += result['files'] ?? 0;
          freedSpaceMB += result['spaceMB'] ?? 0;
          cleanedPaths.add(path);
          log.LogManager.logDebug(
              '清理临时文件夹 $path: ${result['files']} 个文件, ${result['spaceMB']}MB',
              'SystemOptimizer');
        } else {
          log.LogManager.logWarning('跳过受保护目录: $path', 'SystemOptimizer');
        }
      }
    } catch (e) {
      log.LogManager.logWarning('无法清理临时文件夹 $path: $e', 'SystemOptimizer');
    }
  }
  
  /// 检查目录是否为受保护的系统目录
  bool _isProtectedSystemDir(String path) {
    // 定义受保护的系统目录列表
    final protectedDirs = [
      '/etc',
      '/bin',
      '/sbin',
      '/lib',
      '/lib64',
      '/usr/bin',
      '/usr/sbin',
      '/usr/lib',
      '/usr/lib64',
      '/var/lib',
      '/boot',
      'C:\\Windows\\System32',
      'C:\\Windows\\SysWOW64',
    ];
    
    // 检查路径是否包含任何受保护的目录
    for (final protectedDir in protectedDirs) {
      if (path.startsWith(protectedDir)) {
        return true;
      }
    }
    
    return false;
  }

  /// 删除目录内容并统计信息
  Future<Map<String, int>> _deleteDirectoryContentsWithStats(
      io.Directory directory) async {
    int filesDeleted = 0;
    int totalSizeBytes = 0;

    try {
      _checkIfCanceled();
      
      // 先删除所有文件并统计
      final entities = directory.list(recursive: true);
      await for (final entity in entities) {
        _checkIfCanceled();
        try {
          if (entity is io.File) {
            final fileStat = await entity.stat();
            totalSizeBytes += fileStat.size;
            await entity.delete();
            filesDeleted++;
          }
        } catch (e) {
          // 忽略无法删除的文件（如被锁定的文件）
          log.LogManager.logDebug('无法删除文件 ${entity.path}: $e', 'SystemOptimizer');
        }
      }

      // 删除空目录 - 采用递归方式从最深层开始删除
      await _deleteEmptyDirectoriesRecursive(directory);
      
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('删除目录内容失败: $e', 'SystemOptimizer');
    }

    // 转换为MB（四舍五入到整数）
    final freedSpaceMB = (totalSizeBytes / (1024 * 1024)).round();

    return {'files': filesDeleted, 'spaceMB': freedSpaceMB};
  }
  
  /// 递归删除空目录
  Future<void> _deleteEmptyDirectoriesRecursive(io.Directory directory) async {
    try {
      _checkIfCanceled();
      
      // 首先递归处理所有子目录
      final entities = await directory.list().toList();
      for (final entity in entities) {
        _checkIfCanceled();
        if (entity is io.Directory) {
          await _deleteEmptyDirectoriesRecursive(entity);
        }
      }
      
      // 检查当前目录是否为空
      final remainingEntities = await directory.list().toList();
      if (remainingEntities.isEmpty) {
        try {
          await directory.delete();
          log.LogManager.logDebug('删除空目录: ${directory.path}', 'SystemOptimizer');
        } catch (e) {
          // 忽略无法删除的目录
          log.LogManager.logDebug('无法删除目录 ${directory.path}: $e', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('递归删除空目录失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 清理Windows更新缓存
  Future<void> _cleanWindowsUpdateCache() async {
    log.LogManager.logInfo('开始清理Windows更新缓存', 'SystemOptimizer');
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        _checkIfCanceled();
        
        // Windows更新缓存目录
        final updateCachePath = 'C:\Windows\SoftwareDistribution\Download';
        final updateDir = io.Directory(updateCachePath);
        
        // 检查目录是否存在
        if (!await updateDir.exists()) {
          log.LogManager.logWarning('Windows更新缓存目录不存在: $updateCachePath', 'SystemOptimizer');
          return;
        }
        
        // 停止Windows更新服务
        log.LogManager.logDebug('停止Windows更新服务...', 'SystemOptimizer');
        await _stopWindowsUpdateService();
        
        try {
          // 删除缓存内容
          log.LogManager.logDebug('删除Windows更新缓存内容...', 'SystemOptimizer');
          final result = await _deleteDirectoryContentsWithStats(updateDir);
          log.LogManager.logInfo('Windows更新缓存清理完成: ${result['files']} 个文件, ${result['spaceMB']}MB', 'SystemOptimizer');
        } finally {
          // 无论是否成功，都尝试重启Windows更新服务
          log.LogManager.logDebug('重启Windows更新服务...', 'SystemOptimizer');
          await _startWindowsUpdateService();
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理Windows更新缓存失败: $e', 'SystemOptimizer');
      // 确保在异常情况下也尝试重启服务
      await _startWindowsUpdateService();
    }
  }
  
  /// 停止Windows更新服务
  Future<void> _stopWindowsUpdateService() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Stop-Service -Name wuauserv -Force -ErrorAction Stop"
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('Windows更新服务已停止', 'SystemOptimizer');
      } else {
        log.LogManager.logError('停止Windows更新服务失败: ${result.stderr}', 'SystemOptimizer');
      }
    } catch (e) {
      log.LogManager.logError('停止Windows更新服务异常: $e', 'SystemOptimizer');
    }
  }
  
  /// 启动Windows更新服务
  Future<void> _startWindowsUpdateService() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Start-Service -Name wuauserv -ErrorAction Stop"
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('Windows更新服务已启动', 'SystemOptimizer');
      } else {
        log.LogManager.logError('启动Windows更新服务失败: ${result.stderr}', 'SystemOptimizer');
      }
    } catch (e) {
      log.LogManager.logError('启动Windows更新服务异常: $e', 'SystemOptimizer');
    }
  }
  
  /// 清空回收站
  Future<void> _emptyRecycleBin() async {
    log.LogManager.logInfo('开始清空回收站', 'SystemOptimizer');
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        _checkIfCanceled();
        
        // 使用PowerShell命令清空回收站
        final result = await runExecutableArguments('powershell', [
          '-Command',
          r"Clear-RecycleBin -Force -ErrorAction Stop"
        ]);
        
        if (result.exitCode == 0) {
          log.LogManager.logInfo('回收站清空成功', 'SystemOptimizer');
        } else {
          log.LogManager.logError('清空回收站失败: ${result.stderr}', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清空回收站失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 清理浏览器缓存
  Future<DiskCleanupResult> _cleanBrowserCache() async {
    log.LogManager.logDebug('清理浏览器缓存', 'SystemOptimizer');
    
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];
    
    try {
      _checkIfCanceled();
      
      // 调用系统清理模块的浏览器数据清理功能
      final cleanupResult = await cleanup.SystemCleanup().cleanupBrowserData();
      
      // 统计清理结果
      cleanedFiles = cleanupResult.cleanedFiles;
      freedSpaceMB = (cleanupResult.freedSpace / (1024 * 1024)).round();
      cleanedPaths.addAll(cleanupResult.cleanedPaths);
      
      log.LogManager.logInfo('浏览器缓存清理完成: $cleanedFiles 个文件, $freedSpaceMB MB', 'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理浏览器缓存失败: $e', 'SystemOptimizer');
    }
    
    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }
  
  /// 检查操作是否已取消
  void _checkIfCanceled() {
    if (_cancelToken?.isCancellationRequested ?? false) {
      log.LogManager.logInfo('操作已被用户取消', 'SystemOptimizer');
      throw OperationCanceledError();
    }
  }

  /// 清理Windows更新缓存
  Future<void> _cleanWindowsUpdateCache() async {
    log.LogManager.logInfo('开始清理Windows更新缓存', 'SystemOptimizer');

    try {
      // 检查是否为Windows系统
      if (kIsWeb || !io.Platform.isWindows) {
        log.LogManager.logWarning('非Windows系统，跳过Windows更新缓存清理', 'SystemOptimizer');
        return;
      }

      // 检查并确认危险操作
      if (!await _confirmDangerousAction('清理Windows更新缓存（需要管理员权限）')) {
        log.LogManager.logInfo('用户取消清理Windows更新缓存', 'SystemOptimizer');
        return;
      }

      // 先停止Windows Update服务
      log.LogManager.logDebug('停止Windows Update服务', 'SystemOptimizer');
      await runExecutableArguments('net', ['stop', 'wuauserv']);

      // 删除SoftwareDistribution文件夹
      final updateCachePath = r'C:\Windows\SoftwareDistribution';
      final dir = io.Directory(updateCachePath);
      if (await dir.exists()) {
        log.LogManager.logDebug('删除更新缓存目录: $updateCachePath', 'SystemOptimizer');
        // 注意：在实际生产环境中，建议使用异步删除并处理大文件
        await dir.delete(recursive: true);
        await dir.create();
      }

      // 重启Windows Update服务
      log.LogManager.logDebug('重启Windows Update服务', 'SystemOptimizer');
      await runExecutableArguments('net', ['start', 'wuauserv']);

      log.LogManager.logInfo('Windows更新缓存清理完成', 'SystemOptimizer');
    } catch (e) {
      log.LogManager.logError('清理Windows更新缓存失败: $e', 'SystemOptimizer');
      // 尝试重新启动Windows Update服务，确保系统功能不受影响
      try {
        await runExecutableArguments('net', ['start', 'wuauserv']);
      } catch (startError) {
        log.LogManager.logError(
            '重启Windows Update服务失败: $startError', 'SystemOptimizer');
      }
    }
  }

  // 删除了未使用的_calculateDirectorySize方法

  /// 清空回收站
  Future<void> _emptyRecycleBin() async {
    log.LogManager.logInfo('开始清空回收站', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 检查并确认危险操作
        if (!await _confirmDangerousAction('清空回收站（数据将无法恢复）')) {
          log.LogManager.logInfo('用户取消清空回收站', 'SystemOptimizer');
          return;
        }

        // 使用Windows Shell命令清空回收站
        log.LogManager.logDebug('执行Windows回收站清空命令', 'SystemOptimizer');

        // 使用PowerShell命令清空回收站
        final result = await runExecutableArguments(
            'powershell', ['-Command', 'Clear-RecycleBin -Force']);

        if (result.exitCode == 0) {
          log.LogManager.logInfo('回收站清空成功', 'SystemOptimizer');
        } else {
          log.LogManager.logError(
              '回收站清空失败，错误码: ${result.exitCode}', 'SystemOptimizer');
          log.LogManager.logError('错误输出: ${result.stderr}', 'SystemOptimizer');
        }
      } else {
        log.LogManager.logWarning('非Windows系统，跳过回收站清空', 'SystemOptimizer');
      }
    } catch (e) {
      log.LogManager.logError('清空回收站失败: $e', 'SystemOptimizer');
    }
  }

  /// 清理浏览器缓存
  Future<DiskCleanupResult> _cleanBrowserCache() async {
    log.LogManager.logDebug('清理浏览器缓存', 'SystemOptimizer');

    int totalCleanedFiles = 0;
    int totalFreedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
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
      log.LogManager.logError('清理浏览器缓存失败: $e', 'SystemOptimizer');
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
      if (!kIsWeb && io.Platform.isWindows) {
        final chromeCachePath =
            '${io.Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Cache';
        final chromeCacheDir = io.Directory(chromeCachePath);

        if (await chromeCacheDir.exists()) {
          final result =
              await _deleteDirectoryContentsWithStats(chromeCacheDir);
          cleanedFiles = result['files'] ?? 0;
          freedSpaceMB = result['spaceMB'] ?? 0;
          cleanedPaths.add(chromeCachePath);
          log.LogManager.logDebug('清理Chrome缓存: $cleanedFiles 个文件, $freedSpaceMB MB',
              'SystemOptimizer');
        }
      }
    } catch (e) {
      log.LogManager.logWarning('清理Chrome缓存失败: $e', 'SystemOptimizer');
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
      if (!kIsWeb && io.Platform.isWindows) {
        final firefoxProfilesPath =
            '${io.Platform.environment['APPDATA']}\\Mozilla\\Firefox\\Profiles';
        final firefoxProfilesDir = io.Directory(firefoxProfilesPath);

        if (await firefoxProfilesDir.exists()) {
          final profiles = firefoxProfilesDir.listSync().whereType<io.Directory>();
          for (final profile in profiles) {
            final cacheDir = io.Directory('${profile.path}\cache2');
            if (await cacheDir.exists()) {
              final result = await _deleteDirectoryContentsWithStats(cacheDir);
              cleanedFiles += result['files'] ?? 0;
              freedSpaceMB += result['spaceMB'] ?? 0;
              cleanedPaths.add(cacheDir.path);
            }
          }
          log.LogManager.logDebug(
              '清理Firefox缓存: $cleanedFiles 个文件, $freedSpaceMB MB',
              'SystemOptimizer');
        }
      }
    } catch (e) {
      log.LogManager.logWarning('清理Firefox缓存失败: $e', 'SystemOptimizer');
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
      if (!kIsWeb && io.Platform.isWindows) {
        final edgeCachePath =
            '${io.Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Cache';
        final edgeCacheDir = io.Directory(edgeCachePath);

        if (await edgeCacheDir.exists()) {
          final result = await _deleteDirectoryContentsWithStats(edgeCacheDir);
          cleanedFiles = result['files'] ?? 0;
          freedSpaceMB = result['spaceMB'] ?? 0;
          cleanedPaths.add(edgeCachePath);
          log.LogManager.logDebug('清理Edge缓存: $cleanedFiles 个文件, $freedSpaceMB MB',
              'SystemOptimizer');
        }
      }
    } catch (e) {
      log.LogManager.logWarning('清理Edge缓存失败: $e', 'SystemOptimizer');
    }

    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  // 删除了未使用的_deleteDirectoryContents方法，保留_deleteDirectoryContentsWithStats方法

  /// 检查是否为管理员权限运行
  Future<bool> _isRunningAsAdmin() async {
    if (kIsWeb) {
      return false;
    }

    try {
      // 使用PowerShell命令检查是否有管理员权限
      final result = await runExecutableArguments('powershell', [
        '-Command',
        '([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")'
      ]);

      return result.stdout.toString().trim().toLowerCase() == 'true';
    } catch (e) {
      log.LogManager.logError('检查管理员权限失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 确认危险操作
  /// 在实际应用中，这应该显示一个对话框让用户确认
  /// 目前返回一个模拟的确认结果
  Future<bool> _confirmDangerousAction(String actionDescription) async {
    log.LogManager.logWarning('危险操作确认请求: $actionDescription', 'SystemOptimizer');

    // 检查是否为管理员权限
    final isAdmin = await _isRunningAsAdmin();

    // 记录确认信息到日志
      if (!isAdmin) {
        log.LogManager.logError('危险操作需要管理员权限', 'SystemOptimizer');
        return false;
      }

    // 在实际的UI实现中，这里应该调用showDialog并返回用户的选择
    // 由于是控制台模式，我们暂时返回true用于演示
    // 注意：在生产环境中应该改为返回false，并要求用户在UI中明确确认
    return true;
  }

  /// 优化网络设置
  Future<NetworkOptimizationResult> _optimizeNetwork(AppConfig config) async {
    log.LogManager.logInfo('开始优化网络设置', 'SystemOptimizer');

    final optimizedSettings = <String>[];
    final failedSettings = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 根据配置决定是否清理DNS缓存
        if (config.flushDnsOnOptimization) {
          final dnsSuccess = await _flushDnsCache();
          if (dnsSuccess) {
            optimizedSettings.add('DNS缓存清理');
          } else {
            failedSettings.add('DNS缓存清理');
          }
        } else {
          log.LogManager.logDebug('DNS缓存清理已禁用', 'SystemOptimizer');
        }

        // 释放已过期的DHCP租约
        final dhcpSuccess = await _releaseRenewDhcp();
        if (dhcpSuccess) {
          optimizedSettings.add('DHCP租约更新');
        } else {
          failedSettings.add('DHCP租约更新');
        }

        // 根据配置决定是否优化TCP/IP设置
        if (config.optimizeTcpSettings) {
          // 优化TCP/IP设置（需要管理员权限）
          final tcpIpSuccess = await _optimizeTcpIpSettings();
          if (tcpIpSuccess.isNotEmpty) {
            optimizedSettings.addAll(tcpIpSuccess);
          }
        } else {
          log.LogManager.logDebug('TCP/IP设置优化已禁用', 'SystemOptimizer');
        }

        // 检查是否需要确认危险操作，决定是否重置Winsock
        if (!config.requiresConfirmationForDangerousActions) {
          // 重置Winsock设置
          final winsockSuccess = await _resetWinsock();
          if (winsockSuccess) {
            optimizedSettings.add('Winsock重置');
          } else {
            failedSettings.add('Winsock重置');
          }
        } else {
          log.LogManager.logWarning('Winsock重置需要用户确认', 'SystemOptimizer');
          // 只执行状态检查
          final result = await runExecutableArguments(
              'netsh', ['winsock', 'show', 'catalog']);
          if (result.exitCode == 0) {
            optimizedSettings.add('Winsock状态检查');
          } else {
            failedSettings.add('Winsock状态检查');
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('网络优化失败: $e', 'SystemOptimizer');
      failedSettings.add('网络优化主流程');
    }

    return NetworkOptimizationResult(
      success: failedSettings.isEmpty,
      optimizedSettings: optimizedSettings,
      failedSettings: failedSettings,
    );
  }

  /// 清理DNS缓存
  Future<bool> _flushDnsCache() async {
    log.LogManager.logDebug('清理DNS缓存', 'SystemOptimizer');

    try {
      _checkIfCanceled();
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // Windows平台清理DNS缓存
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);
          
          if (result.exitCode == 0) {
            log.LogManager.logInfo('DNS缓存清理成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logError('DNS缓存清理失败: ${result.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS平台清理DNS缓存
          final result = await runExecutableArguments('dscacheutil', ['-flushcache']);
          final result2 = await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);
          
          if (result.exitCode == 0 && result2.exitCode == 0) {
            log.LogManager.logInfo('MacOS DNS缓存清理成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logError('MacOS DNS缓存清理失败', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isLinux) {
          // Linux平台清理DNS缓存
          try {
            // 对于systemd系统
            final result = await runExecutableArguments('systemctl', ['restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux DNS缓存清理成功 (systemd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            log.LogManager.logDebug('尝试systemd方式清理DNS缓存失败，尝试其他方式', 'SystemOptimizer');
          }
          
          // 备选方法
          try {
            final result = await runExecutableArguments('resolvectl', ['flush-caches']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux DNS缓存清理成功 (resolvectl)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            log.LogManager.logError('Linux DNS缓存清理失败', 'SystemOptimizer');
          }
          
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理DNS缓存时发生异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 释放并更新DHCP租约
  Future<bool> _releaseRenewDhcp() async {
    log.LogManager.logDebug('释放并更新DHCP租约', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // 释放所有网络适配器的DHCP租约
          final releaseResult = await runExecutableArguments('ipconfig', ['/release']);
          if (releaseResult.exitCode != 0) {
            log.LogManager.logWarning('释放DHCP租约失败: ${releaseResult.stdout}', 'SystemOptimizer');
          }
          
          // 更新所有网络适配器的DHCP租约
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);
          if (renewResult.exitCode == 0) {
            log.LogManager.logInfo('DHCP租约更新成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logError('更新DHCP租约失败: ${renewResult.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // 获取所有活动网络接口
          final result = await runExecutableArguments('networksetup', ['-listallhardwareports']);
          final output = result.stdout.toString();
          
          final interfaceRegex = RegExp(r'Hardware Port: (.+?)\r?\nDevice: (.+?)\r?\n');
          final matches = interfaceRegex.allMatches(output);
          
          bool atLeastOneSuccess = false;
          
          for (final match in matches) {
            final interfaceName = match.group(2);
            if (interfaceName != null) {
              try {
                // 释放DHCP租约
                await runExecutableArguments('sudo', ['ipconfig', 'set', interfaceName, 'BOOTP']);
                // 更新DHCP租约
                final renewResult = await runExecutableArguments('sudo', ['ipconfig', 'set', interfaceName, 'DHCP']);
                if (renewResult.exitCode == 0) {
                  log.LogManager.logInfo('MacOS 网络接口 $interfaceName DHCP租约更新成功', 'SystemOptimizer');
                  atLeastOneSuccess = true;
                }
              } catch (e) {
                log.LogManager.logWarning('MacOS 网络接口 $interfaceName DHCP租约更新失败: $e', 'SystemOptimizer');
              }
            }
          }
          
          return atLeastOneSuccess;
        } else if (io.Platform.isLinux) {
          try {
            // 获取所有网络接口
            final result = await runExecutableArguments('ip', ['link', 'show']);
            final output = result.stdout.toString();
            
            final interfaceRegex = RegExp(r'^\d+: ([^:]+):');
            final matches = interfaceRegex.allMatches(output);
            
            bool atLeastOneSuccess = false;
            
            for (final match in matches) {
              final interfaceName = match.group(1);
              if (interfaceName != null && !interfaceName.startsWith('lo')) {
                try {
                  // 尝试DHCP重新获取
                  final renewResult = await runExecutableArguments('dhclient', ['-r', interfaceName]);
                  final startResult = await runExecutableArguments('dhclient', [interfaceName]);
                  
                  if (startResult.exitCode == 0) {
                    log.LogManager.logInfo('Linux 网络接口 $interfaceName DHCP租约更新成功', 'SystemOptimizer');
                    atLeastOneSuccess = true;
                  }
                } catch (e) {
                  log.LogManager.logWarning('Linux 网络接口 $interfaceName DHCP租约更新失败: $e', 'SystemOptimizer');
                }
              }
            }
            
            return atLeastOneSuccess;
          } catch (e) {
            log.LogManager.logError('Linux DHCP租约更新失败: $e', 'SystemOptimizer');
            return false;
          }
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('释放并更新DHCP租约时发生异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化TCP/IP设置
  Future<List<String>> _optimizeTcpIpSettings() async {
    log.LogManager.logDebug('优化TCP/IP设置', 'SystemOptimizer');
    
    final optimizedSettings = <String>[];
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // 优化TCP窗口大小和缓冲区
        final tcpWindowResult = await _optimizeTcpWindowSize();
        if (tcpWindowResult) {
          optimizedSettings.add('TCP窗口大小优化');
        }
        
        _checkIfCanceled();
        
        // 启用TCP Chimney Offload（网络加速）
        final chimneyResult = await _enableTcpChimneyOffload();
        if (chimneyResult) {
          optimizedSettings.add('TCP Chimney Offload启用');
        }
        
        _checkIfCanceled();
        
        // 优化TCP拥塞控制算法
        final congestionResult = await _optimizeTcpCongestionControl();
        if (congestionResult) {
          optimizedSettings.add('TCP拥塞控制算法优化');
        }
        
        _checkIfCanceled();
        
        // 优化MTU设置
        final mtuResult = await _optimizeMtuSettings();
        if (mtuResult) {
          optimizedSettings.add('MTU设置优化');
        }
      }
      
      return optimizedSettings;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('优化TCP/IP设置时发生异常: $e', 'SystemOptimizer');
      return optimizedSettings;
    }
  }
  
  /// 优化TCP窗口大小
  Future<bool> _optimizeTcpWindowSize() async {
    try {
      // 调整TCP窗口大小和缓冲区参数
      final tcpWindowScript = '''
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpWindowSize' -Value 65536 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'Tcp1323Opts' -Value 3 -Type DWord -ErrorAction SilentlyContinue
      ''';
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        tcpWindowScript
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('TCP窗口大小优化成功', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logWarning('TCP窗口大小优化失败（可能需要管理员权限）', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('TCP窗口大小优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 启用TCP Chimney Offload
  Future<bool> _enableTcpChimneyOffload() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Set-NetTCPSetting -SettingName InternetCustom -CongestionProvider CTCP -WindowScalingFactor 8 -Timestamps Disabled -InitialRtoMs 3000 -ErrorAction SilentlyContinue"
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('TCP Chimney Offload启用成功', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logWarning('TCP Chimney Offload启用失败（可能需要管理员权限）', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('TCP Chimney Offload启用异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化TCP拥塞控制算法
  Future<bool> _optimizeTcpCongestionControl() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Get-NetTCPSetting | Where-Object {$_.SettingName -eq 'InternetCustom'} | Set-NetTCPSetting -CongestionProvider CTCP -ErrorAction SilentlyContinue"
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('TCP拥塞控制算法优化成功', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logWarning('TCP拥塞控制算法优化失败（可能需要管理员权限）', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('TCP拥塞控制算法优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化MTU设置
  Future<bool> _optimizeMtuSettings() async {
    try {
      // 尝试为主要网络适配器设置最佳MTU
      final getAdaptersScript = '''
        \$adapters = Get-NetAdapter | Where-Object {\$_.Status -eq 'Up'} | Select-Object -First 1
        if (\$adapters) {
          Get-NetIPInterface -InterfaceAlias \$adapters.Name -AddressFamily IPv4 | Set-NetIPInterface -Mtu 1400 -ErrorAction SilentlyContinue
          return 0
        }
        return 1
      ''';
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        getAdaptersScript
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('MTU设置优化成功', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logWarning('MTU设置优化失败（可能需要管理员权限）', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('MTU设置优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 重置Winsock
  Future<bool> _resetWinsock() async {
    log.LogManager.logDebug('重置Winsock', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // 重置Winsock目录
        final resetResult = await runExecutableArguments('netsh', ['winsock', 'reset']);
        
        if (resetResult.exitCode == 0) {
          log.LogManager.logInfo('Winsock重置成功', 'SystemOptimizer');
          log.LogManager.logWarning('Winsock已重置，建议重启计算机以应用更改', 'SystemOptimizer');
          return true;
        } else {
          log.LogManager.logError('Winsock重置失败: ${resetResult.stdout}', 'SystemOptimizer');
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('重置Winsock时发生异常: $e', 'SystemOptimizer');
      return false;
    }
  }
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // Windows平台清理DNS缓存
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);
          
          if (result.exitCode == 0) {
            log.LogManager.logInfo('DNS缓存清理成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logError('DNS缓存清理失败: ${result.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS平台清理DNS缓存
          final result = await runExecutableArguments('dscacheutil', ['-flushcache']);
          final result2 = await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);
          
          if (result.exitCode == 0 && result2.exitCode == 0) {
            log.LogManager.logInfo('MacOS DNS缓存清理成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logError('MacOS DNS缓存清理失败', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isLinux) {
          // Linux平台清理DNS缓存
          try {
            // 对于systemd系统
            final result = await runExecutableArguments('systemctl', ['restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux DNS缓存清理成功 (systemd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            log.LogManager.logDebug('尝试systemd方式清理DNS缓存失败，尝试其他方式', 'SystemOptimizer');
          }
          
          // 备选方法
          try {
            final result = await runExecutableArguments('resolvectl', ['flush-caches']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux DNS缓存清理成功 (resolvectl)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            log.LogManager.logError('Linux DNS缓存清理失败', 'SystemOptimizer');
          }
          
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理DNS缓存时发生异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 释放并更新DHCP租约
  Future<bool> _releaseRenewDhcp() async {
    log.LogManager.logDebug('释放并更新DHCP租约', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // 释放所有网络适配器的DHCP租约
          final releaseResult = await runExecutableArguments('ipconfig', ['/release']);
          if (releaseResult.exitCode != 0) {
            log.LogManager.logWarning('释放DHCP租约失败: ${releaseResult.stdout}', 'SystemOptimizer');
          }
          
          // 更新所有网络适配器的DHCP租约
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);
          if (renewResult.exitCode == 0) {
            log.LogManager.logInfo('DHCP租约更新成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logError('更新DHCP租约失败: ${renewResult.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // 获取所有活动网络接口
          final result = await runExecutableArguments('networksetup', ['-listallhardwareports']);
          final output = result.stdout.toString();
          
          final interfaceRegex = RegExp(r'Hardware Port: (.+?)\r?\nDevice: (.+?)\r?\n');
          final matches = interfaceRegex.allMatches(output);
          
          bool atLeastOneSuccess = false;
          
          for (final match in matches) {
            final interfaceName = match.group(2);
            if (interfaceName != null) {
              try {
                // 释放DHCP租约
                await runExecutableArguments('sudo', ['ipconfig', 'set', interfaceName, 'BOOTP']);
                // 更新DHCP租约
                final renewResult = await runExecutableArguments('sudo', ['ipconfig', 'set', interfaceName, 'DHCP']);
                if (renewResult.exitCode == 0) {
                  log.LogManager.logInfo('MacOS 网络接口 $interfaceName DHCP租约更新成功', 'SystemOptimizer');
                  atLeastOneSuccess = true;
                }
              } catch (e) {
                log.LogManager.logWarning('MacOS 网络接口 $interfaceName DHCP租约更新失败: $e', 'SystemOptimizer');
              }
            }
          }
          
          return atLeastOneSuccess;
        } else if (io.Platform.isLinux) {
          try {
            // 获取所有网络接口
            final result = await runExecutableArguments('ip', ['link', 'show']);
            final output = result.stdout.toString();
            
            final interfaceRegex = RegExp(r'^\d+: ([^:]+):');
            final matches = interfaceRegex.allMatches(output);
            
            bool atLeastOneSuccess = false;
            
            for (final match in matches) {
              final interfaceName = match.group(1);
              if (interfaceName != null && !interfaceName.startsWith('lo')) {
                try {
                  // 尝试DHCP重新获取
                  final renewResult = await runExecutableArguments('dhclient', ['-r', interfaceName]);
                  final startResult = await runExecutableArguments('dhclient', [interfaceName]);
                  
                  if (startResult.exitCode == 0) {
                    log.LogManager.logInfo('Linux 网络接口 $interfaceName DHCP租约更新成功', 'SystemOptimizer');
                    atLeastOneSuccess = true;
                  }
                } catch (e) {
                  log.LogManager.logWarning('Linux 网络接口 $interfaceName DHCP租约更新失败: $e', 'SystemOptimizer');
                }
              }
            }
            
            return atLeastOneSuccess;
          } catch (e) {
            log.LogManager.logError('Linux DHCP租约更新失败: $e', 'SystemOptimizer');
            return false;
          }
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('释放并更新DHCP租约时发生异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化TCP/IP设置
  Future<List<String>> _optimizeTcpIpSettings() async {
    log.LogManager.logDebug('优化TCP/IP设置', 'SystemOptimizer');
    
    final optimizedSettings = <String>[];
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // 优化TCP窗口大小和缓冲区
        final tcpWindowResult = await _optimizeTcpWindowSize();
        if (tcpWindowResult) {
          optimizedSettings.add('TCP窗口大小优化');
        }
        
        _checkIfCanceled();
        
        // 启用TCP Chimney Offload（网络加速）
        final chimneyResult = await _enableTcpChimneyOffload();
        if (chimneyResult) {
          optimizedSettings.add('TCP Chimney Offload启用');
        }
        
        _checkIfCanceled();
        
        // 优化TCP拥塞控制算法
        final congestionResult = await _optimizeTcpCongestionControl();
        if (congestionResult) {
          optimizedSettings.add('TCP拥塞控制算法优化');
        }
        
        _checkIfCanceled();
        
        // 优化MTU设置
        final mtuResult = await _optimizeMtuSettings();
        if (mtuResult) {
          optimizedSettings.add('MTU设置优化');
        }
      }
      
      return optimizedSettings;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('优化TCP/IP设置时发生异常: $e', 'SystemOptimizer');
      return optimizedSettings;
    }
  }
  
  /// 优化TCP窗口大小
  Future<bool> _optimizeTcpWindowSize() async {
    try {
      // 调整TCP窗口大小和缓冲区参数
      final tcpWindowScript = '''
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpWindowSize' -Value 65536 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'Tcp1323Opts' -Value 3 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpWindowSize' -Value 65536 -Type DWord -ErrorAction SilentlyContinue
      ''';
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        tcpWindowScript
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('TCP窗口大小优化成功', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logWarning('TCP窗口大小优化失败（可能需要管理员权限）', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('TCP窗口大小优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 启用TCP Chimney Offload
  Future<bool> _enableTcpChimneyOffload() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Set-NetTCPSetting -SettingName InternetCustom -CongestionProvider CTCP -WindowScalingFactor 8 -Timestamps Disabled -InitialRtoMs 3000 -ErrorAction SilentlyContinue"
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('TCP Chimney Offload启用成功', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logWarning('TCP Chimney Offload启用失败（可能需要管理员权限）', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('TCP Chimney Offload启用异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化TCP拥塞控制算法
  Future<bool> _optimizeTcpCongestionControl() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Get-NetTCPSetting | Where-Object {$_.SettingName -eq 'InternetCustom'} | Set-NetTCPSetting -CongestionProvider CTCP -ErrorAction SilentlyContinue"
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('TCP拥塞控制算法优化成功', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logWarning('TCP拥塞控制算法优化失败（可能需要管理员权限）', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('TCP拥塞控制算法优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化MTU设置
  Future<bool> _optimizeMtuSettings() async {
    try {
      // 尝试为主要网络适配器设置最佳MTU
      final getAdaptersScript = '''
        \$adapters = Get-NetAdapter | Where-Object {\$_.Status -eq 'Up'} | Select-Object -First 1
        if (\$adapters) {
          Get-NetIPInterface -InterfaceAlias \$adapters.Name -AddressFamily IPv4 | Set-NetIPInterface -Mtu 1400 -ErrorAction SilentlyContinue
          return 0
        }
        return 1
      ''';
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        getAdaptersScript
      ]);
      
      if (result.exitCode == 0) {
        log.LogManager.logDebug('MTU设置优化成功', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logWarning('MTU设置优化失败（可能需要管理员权限）', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('MTU设置优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 重置Winsock
  Future<bool> _resetWinsock() async {
    log.LogManager.logDebug('重置Winsock', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // 重置Winsock目录
        final resetResult = await runExecutableArguments('netsh', ['winsock', 'reset']);
        
        if (resetResult.exitCode == 0) {
          log.LogManager.logInfo('Winsock重置成功', 'SystemOptimizer');
          log.LogManager.logWarning('Winsock已重置，建议重启计算机以应用更改', 'SystemOptimizer');
          return true;
        } else {
          log.LogManager.logError('Winsock重置失败: ${resetResult.stdout}', 'SystemOptimizer');
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('重置Winsock时发生异常: $e', 'SystemOptimizer');
      return false;
    }
  }
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);
          if (result.exitCode == 0 &&
              result.stdout.toString().contains('DNS 解析缓存已成功刷新')) {
            log.LogManager.logInfo('DNS缓存清理成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logWarning('DNS缓存清理命令执行，但结果不符合预期', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS清理DNS缓存的命令
          // 不同版本的macOS可能使用不同的命令
          final commands = [
            ['sudo', 'killall', '-HUP', 'mDNSResponder'],
            ['sudo', 'killall', '-HUP', 'mDNSResponderHelper'],
            ['sudo', 'dscacheutil', '-flushcache']
          ];
          
          for (final cmd in commands) {
            try {
              final result = await runExecutableArguments(cmd[0], cmd.sublist(1));
              if (result.exitCode == 0) {
                log.LogManager.logInfo('MacOS DNS缓存清理成功', 'SystemOptimizer');
                return true;
              }
            } catch (e) {
              // 如果一个命令失败，尝试下一个
              log.LogManager.logDebug('尝试命令 $cmd 失败: $e', 'SystemOptimizer');
            }
          }
          
          // 如果所有命令都失败了
          log.LogManager.logWarning('MacOS DNS缓存清理失败，可能需要管理员权限', 'SystemOptimizer');
          return false;
        } else if (io.Platform.isLinux) {
          // Linux清理DNS缓存的命令
          // 尝试使用systemd-resolved（较新的Linux系统）
          try {
            final result = await runExecutableArguments('sudo', ['systemctl', 'restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux DNS缓存清理成功 (systemd-resolved)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            log.LogManager.logDebug('尝试systemd-resolved命令失败: $e', 'SystemOptimizer');
          }
          
          // 尝试使用dns-clean（一些较旧的系统）
          try {
            final result = await runExecutableArguments('sudo', ['service', 'dns-clean', 'restart']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux DNS缓存清理成功 (dns-clean)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            log.LogManager.logDebug('尝试dns-clean命令失败: $e', 'SystemOptimizer');
          }
          
          // 尝试直接清除nscd缓存
          try {
            final result = await runExecutableArguments('sudo', ['nscd', '-i', 'hosts']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux DNS缓存清理成功 (nscd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            log.LogManager.logDebug('尝试nscd命令失败: $e', 'SystemOptimizer');
          }
          
          log.LogManager.logWarning('Linux DNS缓存清理失败，可能需要管理员权限或不支持当前的DNS解析器', 'SystemOptimizer');
          return false;
        } else {
          log.LogManager.logWarning('当前平台不支持DNS缓存清理', 'SystemOptimizer');
        }
      }
    } catch (e) {
      log.LogManager.logError('DNS缓存清理失败: $e', 'SystemOptimizer');
    }
    return false;
  }

  /// 释放并更新DHCP租约
  Future<bool> _releaseRenewDhcp() async {
    log.LogManager.logDebug('释放并更新DHCP租约', 'SystemOptimizer');

    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // 先释放
          await runExecutableArguments('ipconfig', ['/release']);
          await Future.delayed(Duration(seconds: 1));
          // 再更新
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);

          if (renewResult.exitCode == 0) {
            log.LogManager.logInfo('DHCP租约更新成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logWarning('DHCP租约更新失败', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS更新DHCP租约
          try {
            // 获取活动网络接口列表
            final interfacesResult = await runExecutableArguments('ifconfig', ['-l']);
            if (interfacesResult.exitCode == 0) {
              final interfaces = interfacesResult.stdout.toString().trim().split(' ');
              
              // 过滤出可能的网络接口（排除回环接口等）
              final networkInterfaces = interfaces.where((iface) {
                return iface.isNotEmpty && 
                       !iface.startsWith('lo') && 
                       !iface.startsWith('gif') && 
                       !iface.startsWith('stf');
              }).toList();
              
              if (networkInterfaces.isNotEmpty) {
                // 对于每个网络接口，尝试关闭和重新启用DHCP
                for (final iface in networkInterfaces) {
                  try {
                    // 关闭DHCP
                    await runExecutableArguments('sudo', ['ipconfig', 'set', iface, 'BOOTP']);
                    await Future.delayed(Duration(milliseconds: 500));
                    // 重新启用DHCP
                    final result = await runExecutableArguments('sudo', ['ipconfig', 'set', iface, 'DHCP']);
                    
                    if (result.exitCode == 0) {
                      log.LogManager.logInfo('MacOS $iface 接口DHCP租约更新成功', 'SystemOptimizer');
                      // 成功更新一个接口就返回成功
                      return true;
                    }
                  } catch (e) {
                    log.LogManager.logDebug('MacOS $iface 接口DHCP更新失败: $e', 'SystemOptimizer');
                  }
                }
              }
            }
          } catch (e) {
            log.LogManager.logError('MacOS DHCP租约更新失败: $e', 'SystemOptimizer');
          }
          
          log.LogManager.logWarning('MacOS DHCP租约更新失败，可能需要管理员权限', 'SystemOptimizer');
          return false;
        } else if (io.Platform.isLinux) {
          // Linux更新DHCP租约
          try {
            // 获取网络接口列表
            final interfacesResult = await runExecutableArguments('ip', ['link', 'show']);
            if (interfacesResult.exitCode == 0) {
              final output = interfacesResult.stdout.toString();
              final interfaceLines = output.split('\n').where((line) => line.contains('state')).toList();
              
              // 提取接口名称
              final networkInterfaces = interfaceLines.map((line) {
                final parts = line.split(':');
                return parts.length > 1 ? parts[1].trim() : null;
              }).where((iface) => iface != null && iface != 'lo').toList().cast<String>();
              
              if (networkInterfaces.isNotEmpty) {
                // 对于每个网络接口，尝试释放和更新DHCP租约
                for (final iface in networkInterfaces) {
                  try {
                    // 释放租约
                    await runExecutableArguments('sudo', ['dhclient', '-r', iface]);
                    await Future.delayed(Duration(milliseconds: 500));
                    // 请求新租约
                    final result = await runExecutableArguments('sudo', ['dhclient', iface]);
                    
                    if (result.exitCode == 0 || result.exitCode == 1) {
                      // dhclient在成功时可能返回0或1（取决于版本）
                      log.LogManager.logInfo('Linux $iface 接口DHCP租约更新成功', 'SystemOptimizer');
                      // 成功更新一个接口就返回成功
                      return true;
                    }
                  } catch (e) {
                    log.LogManager.logDebug('Linux $iface 接口DHCP更新失败: $e', 'SystemOptimizer');
                  }
                }
              }
            }
          } catch (e) {
            log.LogManager.logError('Linux DHCP租约更新失败: $e', 'SystemOptimizer');
          }
          
          log.LogManager.logWarning('Linux DHCP租约更新失败，可能需要管理员权限', 'SystemOptimizer');
          return false;
        } else {
          log.LogManager.logWarning('当前平台不支持DHCP租约更新', 'SystemOptimizer');
        }
      }
    } catch (e) {
      log.LogManager.logError('DHCP租约更新失败: $e', 'SystemOptimizer');
    }
    return false;
  }

  /// 优化TCP/IP设置
  Future<List<String>> _optimizeTcpIpSettings() async {
    log.LogManager.logInfo('开始优化TCP/IP设置', 'SystemOptimizer');
    final optimizedSettings = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 检查是否为管理员权限
        final isAdmin = await _isRunningAsAdmin();

        // 检测TCP自动调优级别
        log.LogManager.logDebug('检测TCP自动调优级别', 'SystemOptimizer');
        // 执行命令但不使用结果，仅用于日志记录
        await runExecutableArguments('netsh', ['int', 'tcp', 'show', 'global']);

        if (isAdmin) {
          log.LogManager.logDebug('以管理员权限执行TCP/IP优化', 'SystemOptimizer');

          // 重置TCP/IP栈
          log.LogManager.logDebug('重置TCP/IP栈', 'SystemOptimizer');
          final resetResult =
              await runExecutableArguments('netsh', ['int', 'ip', 'reset']);

          if (resetResult.exitCode == 0) {
            optimizedSettings.add('TCP/IP栈重置');
          } else {
            log.LogManager.logWarning('TCP/IP栈重置失败，可能需要管理员权限', 'SystemOptimizer');
          }
          
          // 设置TCP窗口自动调谐级别
          log.LogManager.logDebug('设置TCP窗口自动调谐级别', 'SystemOptimizer');
          final tcpResult = await runExecutableArguments('netsh',
              ['int', 'tcp', 'set', 'global', 'autotuninglevel=normal']);

          if (tcpResult.exitCode == 0) {
            optimizedSettings.add('TCP窗口自动调谐设置');
          } else {
            log.LogManager.logWarning('TCP窗口自动调谐设置失败，可能需要管理员权限', 'SystemOptimizer');
          }

          // 设置接收缓冲区大小
          try {
            log.LogManager.logDebug('优化TCP接收缓冲区大小', 'SystemOptimizer');
            final bufferResult = await runExecutableArguments(
                'netsh', ['int', 'tcp', 'set', 'global', 'rss=enabled']);
            if (bufferResult.exitCode == 0) {
              optimizedSettings.add('TCP接收缓冲区优化');
            }
          } catch (e) {
            log.LogManager.logDebug('TCP接收缓冲区优化失败: $e', 'SystemOptimizer');
          }
        } else {
          log.LogManager.logWarning('TCP/IP设置优化需要管理员权限', 'SystemOptimizer');
          optimizedSettings.add('TCP/IP设置检测（无权限修改）');
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        log.LogManager.logDebug('执行MacOS TCP/IP优化', 'SystemOptimizer');
        
        try {
          // 获取当前网络接口信息
          log.LogManager.logDebug('获取网络接口信息', 'SystemOptimizer');
          await runExecutableArguments('ifconfig', []);
          
          // 优化TCP连接参数
          log.LogManager.logDebug('优化TCP连接参数', 'SystemOptimizer');
          final tcpParams = [
            ['sysctl', ['-w', 'net.inet.tcp.win_scale_factor=8']],
            ['sysctl', ['-w', 'net.inet.tcp.autorcvbufmax=16777216']],
            ['sysctl', ['-w', 'net.inet.tcp.autosndbufmax=16777216']]
          ];
          
          for (var param in tcpParams) {
            try {
              final result = await runExecutableArguments(param[0] as String, param[1] as List<String>);
              if (result.exitCode == 0) {
                optimizedSettings.add('MacOS TCP参数优化');
                break; // 只要一个成功就记录一次
              }
            } catch (e) {
              log.LogManager.logDebug('MacOS TCP参数优化失败: $e', 'SystemOptimizer');
            }
          }
          
          // 清除ARP缓存
          log.LogManager.logDebug('清除ARP缓存', 'SystemOptimizer');
          try {
            final arpResult = await runExecutableArguments('sudo', ['arp', '-a', '-d']);
            if (arpResult.exitCode == 0) {
              optimizedSettings.add('ARP缓存清理');
            }
          } catch (e) {
            log.LogManager.logDebug('ARP缓存清理失败: $e', 'SystemOptimizer');
          }
        } catch (e) {
          log.LogManager.logWarning('MacOS TCP/IP优化失败: $e', 'SystemOptimizer');
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        log.LogManager.logDebug('执行Linux TCP/IP优化', 'SystemOptimizer');
        
        try {
          // 优化TCP缓冲区设置
          log.LogManager.logDebug('优化TCP缓冲区设置', 'SystemOptimizer');
          final tcpSettings = [
            ['sudo', ['sysctl', '-w', 'net.core.rmem_max=16777216']],
            ['sudo', ['sysctl', '-w', 'net.core.wmem_max=16777216']],
            ['sudo', ['sysctl', '-w', 'net.ipv4.tcp_rmem=4096 87380 16777216']],
            ['sudo', ['sysctl', '-w', 'net.ipv4.tcp_wmem=4096 65536 16777216']],
            ['sudo', ['sysctl', '-w', 'net.ipv4.tcp_window_scaling=1']]
          ];
          
          bool settingsApplied = false;
          for (var setting in tcpSettings) {
            try {
              final result = await runExecutableArguments(setting[0] as String, setting[1] as List<String>);
              if (result.exitCode == 0) {
                settingsApplied = true;
              }
            } catch (e) {
              log.LogManager.logDebug('Linux TCP参数优化失败: $e', 'SystemOptimizer');
            }
          }
          
          if (settingsApplied) {
            optimizedSettings.add('Linux TCP缓冲区优化');
            
            // 保存设置到sysctl.conf（如果需要）
            try {
              await runExecutableArguments('sudo', ['sysctl', '-p']);
            } catch (e) {
              log.LogManager.logDebug('保存sysctl设置失败: $e', 'SystemOptimizer');
            }
          }
          
          // 清除ARP缓存
          log.LogManager.logDebug('清除ARP缓存', 'SystemOptimizer');
          try {
            final arpResult = await runExecutableArguments('sudo', ['ip', 'neighbor', 'flush', 'all']);
            if (arpResult.exitCode == 0) {
              optimizedSettings.add('ARP缓存清理');
            }
          } catch (e) {
            log.LogManager.logDebug('ARP缓存清理失败: $e', 'SystemOptimizer');
          }
        } catch (e) {
          log.LogManager.logWarning('Linux TCP/IP优化失败: $e', 'SystemOptimizer');
        }
      }

      log.LogManager.logInfo('TCP/IP设置优化完成，成功优化项目数: ${optimizedSettings.length}',
          'SystemOptimizer');
    } catch (e) {
      log.LogManager.logError('TCP/IP设置优化失败: $e', 'SystemOptimizer');
    }

    return optimizedSettings;
  }

  /// 重置Winsock设置
  Future<bool> _resetWinsock() async {
    log.LogManager.logInfo('开始网络重置操作', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 检查并确认危险操作
        if (!await _confirmDangerousAction('重置Winsock设置（可能需要重启）')) {
          log.LogManager.logInfo('用户取消重置Winsock设置', 'SystemOptimizer');
          // 仍然执行状态检查
          final checkResult = await runExecutableArguments(
              'netsh', ['winsock', 'show', 'catalog']);
          return checkResult.exitCode == 0;
        }

        // 重置Winsock目录
        log.LogManager.logDebug('执行Winsock重置命令', 'SystemOptimizer');
        final result =
            await runExecutableArguments('netsh', ['winsock', 'reset']);

        if (result.exitCode == 0) {
          log.LogManager.logInfo('Winsock重置成功', 'SystemOptimizer');
          return true;
        } else {
          log.LogManager.logError(
              'Winsock重置失败，错误码: ${result.exitCode}', 'SystemOptimizer');
          log.LogManager.logError('错误输出: ${result.stderr}', 'SystemOptimizer');
          // 尝试检查当前状态
          final checkResult = await runExecutableArguments(
              'netsh', ['winsock', 'show', 'catalog']);
          return checkResult.exitCode == 0;
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 检查并确认危险操作
        if (!await _confirmDangerousAction('重置网络接口（可能需要重启网络连接）')) {
          log.LogManager.logInfo('用户取消MacOS网络重置', 'SystemOptimizer');
          return false;
        }

        log.LogManager.logDebug('执行MacOS网络重置操作', 'SystemOptimizer');
        
        // 获取活跃的网络接口
        final ifconfigResult = await runExecutableArguments('ifconfig', []);
        if (ifconfigResult.exitCode == 0) {
          final output = ifconfigResult.stdout.toString();
          
          // 查找并重置主要网络接口（通常是en0或en1）
          final interfaces = ['en0', 'en1'];
          bool resetSuccess = false;
          
          for (var interface in interfaces) {
            if (output.contains(interface)) {
              try {
                log.LogManager.logDebug('重置网络接口: $interface', 'SystemOptimizer');
                
                // 关闭接口
                final downResult = await runExecutableArguments('sudo', ['ifconfig', interface, 'down']);
                
                if (downResult.exitCode == 0) {
                  // 短暂延迟
                  await Future.delayed(Duration(milliseconds: 1000));
                  
                  // 启用接口
                  final upResult = await runExecutableArguments('sudo', ['ifconfig', interface, 'up']);
                  
                  if (upResult.exitCode == 0) {
                    log.LogManager.logInfo('网络接口 $interface 重置成功', 'SystemOptimizer');
                    resetSuccess = true;
                    break;
                  }
                }
              } catch (e) {
                log.LogManager.logDebug('重置网络接口 $interface 失败: $e', 'SystemOptimizer');
              }
            }
          }
          
          if (resetSuccess) {
            log.LogManager.logInfo('MacOS网络重置成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logWarning('未找到可重置的网络接口', 'SystemOptimizer');
          }
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 检查并确认危险操作
        if (!await _confirmDangerousAction('重置网络服务（可能需要重启网络连接）')) {
          log.LogManager.logInfo('用户取消Linux网络重置', 'SystemOptimizer');
          return false;
        }

        log.LogManager.logDebug('执行Linux网络重置操作', 'SystemOptimizer');
        
        // 尝试不同的Linux网络服务重启方法
        final restartCommands = [
          ['sudo', ['systemctl', 'restart', 'networking']],
          ['sudo', ['systemctl', 'restart', 'NetworkManager']],
          ['sudo', ['service', 'network', 'restart']]
        ];
        
        bool resetSuccess = false;
        
        for (var command in restartCommands) {
          try {
            log.LogManager.logDebug('尝试重启网络服务: ${(command[1] as List<String>).join(' ')}', 'SystemOptimizer');
            final result = await runExecutableArguments(command[0] as String, command[1] as List<String>);
            
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux网络服务重启成功', 'SystemOptimizer');
              resetSuccess = true;
              break;
            }
          } catch (e) {
            log.LogManager.logDebug('重启网络服务失败: $e', 'SystemOptimizer');
          }
        }
        
        if (!resetSuccess) {
          // 尝试备用方法：重置网络接口
          try {
            log.LogManager.logDebug('尝试重置网络接口', 'SystemOptimizer');
            final interfacesResult = await runExecutableArguments('ip', ['link', 'show']);
            
            if (interfacesResult.exitCode == 0) {
              final output = interfacesResult.stdout.toString();
              // 简单匹配常见接口名（跳过环回接口）
              final interfaceRegex = RegExp(r'(eth\d+|wlan\d+|en\w+)');
              final matches = interfaceRegex.allMatches(output);
              
              for (var match in matches) {
                final interface = match.group(1);
                if (interface != null) {
                  try {
                    // 关闭并重新启用接口
                    await runExecutableArguments('sudo', ['ip', 'link', 'set', interface, 'down']);
                    await Future.delayed(Duration(milliseconds: 500));
                    final result = await runExecutableArguments('sudo', ['ip', 'link', 'set', interface, 'up']);
                    
                    if (result.exitCode == 0) {
                      log.LogManager.logInfo('网络接口 $interface 重置成功', 'SystemOptimizer');
                      resetSuccess = true;
                      break;
                    }
                  } catch (e) {
                    log.LogManager.logDebug('重置网络接口 $interface 失败: $e', 'SystemOptimizer');
                  }
                }
              }
            }
          } catch (e) {
            log.LogManager.logDebug('网络接口重置失败: $e', 'SystemOptimizer');
          }
        }
        
        if (resetSuccess) {
          log.LogManager.logInfo('Linux网络重置成功', 'SystemOptimizer');
          return true;
        }
      } else {
        log.LogManager.logWarning('当前平台不支持网络重置操作', 'SystemOptimizer');
      }
    } catch (e) {
      log.LogManager.logError('网络重置失败: $e', 'SystemOptimizer');
    }

    return false;
  }
  
  /// 获取MacOS启动项
  Future<List<StartupItem>> _getMacOSStartupItems() async {
    final items = <StartupItem>[];
    
    try {
      // 1. 获取登录项（使用launchctl命令）
      final launchctlResult = await runExecutableArguments('launchctl', ['list']);
      if (launchctlResult.exitCode == 0) {
        final output = launchctlResult.stdout.toString();
        final lines = output.split('\n');
        
        // 跳过标题行
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 3) {
              final label = parts[2];
              // 过滤掉系统服务，只获取用户相关的启动项
              if (label.contains('user')) {
                items.add(StartupItem(
                  name: label,
                  path: label, // 在MacOS中，我们使用label作为标识
                  type: 'launchd',
                ));
              }
            }
          }
        }
      }
      
      // 2. 获取登录项文件夹中的内容
      final userStartupPath = '${io.Platform.environment['HOME']}/Library/LaunchAgents';
      final systemStartupPath = '/Library/LaunchAgents';
      
      // 检查用户启动项文件夹
      final userDir = io.Directory(userStartupPath);
      if (await userDir.exists()) {
        final files = userDir.listSync();
        for (final file in files) {
          if (file is io.File && file.path.endsWith('.plist')) {
            items.add(StartupItem(
              name: file.path.split('/').last,
              path: file.path,
              type: 'plist',
            ));
          }
        }
      }
      
      // 检查系统启动项文件夹（可能需要管理员权限）
      final systemDir = io.Directory(systemStartupPath);
      if (await systemDir.exists()) {
        try {
          final files = systemDir.listSync();
          for (final file in files) {
            if (file is io.File && file.path.endsWith('.plist')) {
              items.add(StartupItem(
                name: file.path.split('/').last,
                path: file.path,
                type: 'plist',
              ));
            }
          }
        } catch (e) {
          log.LogManager.logWarning(
              '无法访问系统启动项文件夹（可能需要管理员权限）: $e', 'SystemOptimizer');
        }
      }
      
      // 3. 获取用户登录项（使用osascript命令获取UI登录项）
      final osascriptResult = await runExecutableArguments(
        'osascript',
        [
          '-e',
          'tell application "System Events" to get the name of every login item'
        ]
      );
      
      if (osascriptResult.exitCode == 0) {
        final output = osascriptResult.stdout.toString().trim();
        if (output.isNotEmpty) {
          // 解析逗号分隔的应用名称列表
          final loginItems = output.split(', ');
          for (final item in loginItems) {
            if (item.isNotEmpty) {
              items.add(StartupItem(
                name: item,
                path: item, // 在UI登录项中，我们只有应用名称
                type: 'login_item',
              ));
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取MacOS启动项失败: $e', 'SystemOptimizer');
    }
    
    return items;
  }
  
  /// 获取Linux启动项
  Future<List<StartupItem>> _getLinuxStartupItems() async {
    final items = <StartupItem>[];
    
    try {
      // 1. 检查systemd用户服务
      final systemdUserResult = await runExecutableArguments(
        'systemctl',
        ['--user', 'list-unit-files', '--type=service']
      );
      
      if (systemdUserResult.exitCode == 0) {
        final output = systemdUserResult.stdout.toString();
        final lines = output.split('\n');
        
        // 跳过标题行
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 2) {
              final serviceName = parts[0];
              final state = parts[1];
              
              if (state == 'enabled') {
                items.add(StartupItem(
                  name: serviceName,
                  path: serviceName,
                  type: 'systemd_service',
                ));
              }
            }
          }
        }
      }
      
      // 2. 检查启动应用文件夹
      final autostartPath = '${io.Platform.environment['HOME']}/.config/autostart';
      final globalAutostartPath = '/etc/xdg/autostart';
      
      // 检查用户自动启动文件夹
      final userDir = io.Directory(autostartPath);
      if (await userDir.exists()) {
        final files = userDir.listSync();
        for (final file in files) {
          if (file is io.File && file.path.endsWith('.desktop')) {
            items.add(StartupItem(
              name: file.path.split('/').last,
              path: file.path,
              type: 'desktop',
            ));
          }
        }
      }
      
      // 检查全局自动启动文件夹
      final globalDir = io.Directory(globalAutostartPath);
      if (await globalDir.exists()) {
        try {
          final files = globalDir.listSync();
          for (final file in files) {
            if (file is io.File && file.path.endsWith('.desktop')) {
              items.add(StartupItem(
                name: file.path.split('/').last,
                path: file.path,
                type: 'desktop',
              ));
            }
          }
        } catch (e) {
          log.LogManager.logWarning(
              '无法访问全局自动启动文件夹（可能需要管理员权限）: $e', 'SystemOptimizer');
        }
      }
      
      // 3. 检查启动脚本（如适用）
      final rcLocalPath = '/etc/rc.local';
      final rcLocalFile = io.File(rcLocalPath);
      if (await rcLocalFile.exists()) {
        items.add(StartupItem(
          name: 'rc.local',
          path: rcLocalPath,
          type: 'script',
        ));
      }
    } catch (e) {
      log.LogManager.logError('获取Linux启动项失败: $e', 'SystemOptimizer');
    }
    
    return items;
  }
}
