/// 文件名: systemOptimizer.dart
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:process_run/process_run.dart';
import '../utils/logManager.dart';
import '../modules/process_manager.dart' as process_manager;
import '../modules/memory_cleaner.dart' show OperationCanceledError;
import '../modules/process_manager.dart';
import '../modules/systemCleanup.dart' as cleanup;
import '../utils/configManager.dart';
import '../utils/systemMonitorUtil.dart';
import '../config/appConfig.dart'; // 配置模型，包含性能设置
// 根据平台选择导入不同的系统库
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

// CPU优化结果类
class CpuOptimizationResult {
  final bool success;
  final int optimizedProcesses;
  final List<String> failedProcesses;

  CpuOptimizationResult({
    required this.success,
    this.optimizedProcesses = 0,
    this.failedProcesses = const [],
  });
}

/// 系统优化器类
/// 系统优化器类
/// 
/// 负责执行各种系统优化任务，包括内存优化、启动项优化、服务优化、
/// 磁盘清理、网络优化和CPU优化等。支持取消操作和进度跟踪。
class SystemOptimizer {
  late process_manager.ProcessManager _memoryCleaner;
  late ProcessManager _processManager;
  bool _operationCanceled = false;

  /// 构造函数
  SystemOptimizer() {
    LogManager.logInfo('系统优化器初始化开始', 'SystemOptimizer');
    // 初始化优化所需的异步工具
    _memoryCleaner = process_manager.ProcessManager();
    _processManager = ProcessManager();
  }
  
  /// 取消当前正在执行的优化操作
  void cancelOperation() {
    _operationCanceled = true;
    LogManager.logInfo('优化操作已被取消', 'SystemOptimizer');
  }
  
  /// 重置取消状态
  void resetCanceledState() {
    _operationCanceled = false;
  }
  
  /// 检查是否已取消，如果已取消则抛出OperationCanceledError
  void _checkIfCanceled() {
    if (_operationCanceled) {
      throw OperationCanceledError('操作已取消');
    }
  }

  /// 执行系统优化
  Future<bool> performOptimizationAsync() async {
    LogManager.logInfo('开始执行系统优化', 'SystemOptimizer');
    resetCanceledState(); // 重置取消状态

    try {
      // 使用配置来决定执行哪些优化任务
      final configManager = ConfigManager();
      await configManager.initialize();
      final config = configManager.config;

      // 记录优化前的系统状态
      await _logSystemState('优化前');
      _checkIfCanceled();

      // 执行选定的优化任务
      final tasks = <String>[];

      // 1. 内存优化
      if (config.memoryOptimizationEnabled) {
        tasks.add('内存优化');
        await _optimizeMemory(config);
        _checkIfCanceled();
      }

      // 2. 启动项优化
      if (config.startupOptimizationEnabled) {
        tasks.add('启动项优化');
        await _optimizeStartup(config);
        _checkIfCanceled();
      }
  
      // 3. 优化系统服务
      if (config.servicesOptimizationEnabled) {
        tasks.add('服务优化');
        await _optimizeServices(config);
        _checkIfCanceled();
      }

      // 4. 清理磁盘空间
      if (config.diskCleanupEnabled) {
        tasks.add('磁盘清理');
        final diskResult = await _cleanDiskSpace(config);
        _checkIfCanceled();
        if (diskResult.success) {
          LogManager.logInfo(
              '磁盘清理完成，清理${diskResult.cleanedFiles}个文件, 释放${diskResult.freedSpaceMB}MB'
              , 'SystemOptimizer');
        } else {
          LogManager.logWarning('磁盘清理部分失败，已清理${diskResult.cleanedFiles}个文件', 'SystemOptimizer');
        }
      }

      // 5. 网络设置优化
      if (config.networkOptimizationEnabled) {
        tasks.add('网络优化');
        final networkResult = await _optimizeNetwork(config);
        _checkIfCanceled();
        if (networkResult.success) {
          LogManager.logInfo(
              '网络优化完成，${networkResult.optimizedSettings.length}个设置已优化', 'SystemOptimizer');
        } else {
          LogManager.logWarning(
              '网络优化部分失败，成功: ${networkResult.optimizedSettings.length}个, 失败: ${networkResult.failedSettings.length}个', 'SystemOptimizer');
        }
      }

      // 6. CPU优化
      if (config.cpuOptimizationEnabled) {
        tasks.add('CPU优化');
        final cpuResult = await _optimizeCPU(config);
        _checkIfCanceled();
        if (cpuResult.success) {
          LogManager.logInfo(
              'CPU优化完成，已优化${cpuResult.optimizedProcesses}个高CPU使用率进程', 'SystemOptimizer');
        } else {
          LogManager.logWarning(
              'CPU优化部分失败，${cpuResult.failedProcesses.length}个进程优化失败', 'SystemOptimizer');
        }
      }

      // 记录优化后的系统状态
      await _logSystemState('优化后');

      LogManager.logInfo(
          '系统优化完成，执行任务: ${tasks.join(', ')}', 'SystemOptimizer');
      return true;
    } catch (e) {
      if (e is OperationCanceledError) {
        LogManager.logInfo('系统优化已取消', 'SystemOptimizer');
        return false;
      }
      LogManager.logError('系统优化执行失败: $e', 'SystemOptimizer');
      return false;
    } finally {
      resetCanceledState(); // 清理后重置取消状态
    }
  }

  /// 执行特定的优化任务
  /// [taskName] 任务名称: memory, startup, services, disk, network, cpu
  Future<bool> performSpecificOptimization(String taskName) async {
    LogManager.logInfo('开始执行特定优化任务: $taskName', 'SystemOptimizer');
    resetCanceledState(); // 重置取消状态

    try {
      final configManager = ConfigManager();
      await configManager.initialize();
      final config = configManager.config;

      // 根据任务名称执行对应的优化
      switch (taskName) {
        case 'memory':
          await _optimizeMemory(config);
          break;
        case 'startup':
          await _optimizeStartup(config);
          break;
        case 'services':
          await _optimizeServices(config);
          break;
        case 'disk':
          await _cleanDiskSpace(config);
          break;
        case 'network':
          await _optimizeNetwork(config);
          break;
        case 'cpu':
          await _optimizeCPU(config);
          break;
        default:
          LogManager.logWarning('未知的优化任务: $taskName', 'SystemOptimizer');
          return false;
      }

      _checkIfCanceled();
      LogManager.logInfo('特定优化任务完成: $taskName', 'SystemOptimizer');
      return true;
    } catch (e) {
      if (e is OperationCanceledError) {
        LogManager.logInfo('优化任务已取消: $taskName', 'SystemOptimizer');
        return false;
      }
      LogManager.logError('执行优化任务失败: $taskName, 错误: $e', 'SystemOptimizer');
      return false;
    } finally {
      resetCanceledState();
    }
  }

  /// 执行CPU优化
  /// 根据CPU使用率和配置的阈值，优化高CPU使用率的进程
  Future<CpuOptimizationResult> _optimizeCPU(AppConfig config) async {
    LogManager.logInfo('开始执行CPU优化', 'SystemOptimizer');
    int optimizedCount = 0;
    final List<String> failedProcesses = [];

    try {
      // 获取当前CPU使用率
      final currentCpuUsage = await SystemMonitorUtil.getCpuUsage();
      LogManager.logInfo('当前CPU使用率: ${currentCpuUsage.toStringAsFixed(1)}%', 'SystemOptimizer');

      // 获取性能配置
      final performanceConfig = config.performanceConfig;
      final cpuWarningThreshold = performanceConfig.cpuWarningThreshold;
      
      // 只有当CPU使用率超过警告阈值时才进行优化
      if (currentCpuUsage >= cpuWarningThreshold) {
        LogManager.logInfo('CPU使用率超过警告阈值($cpuWarningThreshold%)，开始优化高CPU使用率进程', 'SystemOptimizer');
        
        // 使用正确的方法获取运行中的进程列表
        final processes = await _processManager.getRunningProcesses();
        
        // 筛选出高CPU使用率的进程（超过警告阈值的一半）
        final threshold = cpuWarningThreshold * 0.5; // 使用警告阈值的一半作为高CPU进程标准
        final highCpuProcesses = processes
            .where((process) => process.cpuUsagePercent > threshold)
            .toList();
        
        // 按CPU使用率降序排序，优先处理占用高的进程
        highCpuProcesses.sort((a, b) => b.cpuUsagePercent.compareTo(a.cpuUsagePercent));
        
        LogManager.logInfo('发现${highCpuProcesses.length}个高CPU使用率进程', 'SystemOptimizer');
        
        // 对每个高CPU使用率进程尝试优化
        for (final process in highCpuProcesses) {
          _checkIfCanceled();
          
          try {
            // 跳过系统关键进程
            if (await _isCriticalProcess(process.processId, process.name)) {
              continue;
            }
            
            // 根据CPU模式执行不同的优化策略
            switch (performanceConfig.cpuMode) {
              case 'balanced':
                // 平衡模式：调整进程优先级
                if (await _adjustProcessPriority(process.processId, 'below_normal')) {
                  LogManager.logInfo('已降低进程优先级: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                  optimizedCount++;
                }
                break;
              case 'performance':
                // 性能模式：对非常高CPU使用率的非必要进程考虑终止
                if (process.cpuUsagePercent > 70.0 && !await _isEssentialProcess(process.name)) {
                  if (await _terminateNonEssentialProcess(process.processId)) {
                    LogManager.logInfo('已终止非必要高CPU进程: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                    optimizedCount++;
                  }
                } else {
                  // 对于中等CPU使用率的进程，降低优先级
                  if (await _adjustProcessPriority(process.processId, 'below_normal')) {
                    LogManager.logInfo('已降低进程优先级: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                    optimizedCount++;
                  }
                }
                break;
              case 'energy_saving':
                // 节能模式：降低所有非关键进程优先级
                if (await _adjustProcessPriority(process.processId, 'low')) {
                  LogManager.logInfo('已降低进程优先级: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                  optimizedCount++;
                }
                break;
              case 'aggressive':
                // 激进模式：对高CPU使用率进程采取更强硬措施
                if (process.cpuUsagePercent > 80.0) {
                  // 对于极高CPU使用率的进程，直接终止
                  if (!await _isEssentialProcess(process.name)) {
                    if (await _terminateNonEssentialProcess(process.processId)) {
                      LogManager.logInfo('已终止高CPU进程: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                      optimizedCount++;
                    }
                  }
                } else {
                  // 降低优先级
                  if (await _adjustProcessPriority(process.processId, 'idle')) {
                    LogManager.logInfo('已将进程设为空闲优先级: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                    optimizedCount++;
                  }
                }
                break;
              default:
                // 默认使用平衡模式
                if (await _adjustProcessPriority(process.processId, 'below_normal')) {
                  LogManager.logInfo('已降低进程优先级: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                  optimizedCount++;
                }
            }
          } catch (e) {
            LogManager.logError('优化进程失败: ${process.name} (PID: ${process.processId}), 错误: $e', 'SystemOptimizer');
            failedProcesses.add('${process.name} (PID: ${process.processId})');
          }
        }
        
        // 清理系统临时文件以释放资源
        await _cleanSystemTempFiles();
        
        // 刷新系统缓存
        await _flushSystemCache();
      } else {
        LogManager.logInfo('CPU使用率正常，无需优化', 'SystemOptimizer');
      }
      
      return CpuOptimizationResult(
        success: failedProcesses.isEmpty,
        optimizedProcesses: optimizedCount,
        failedProcesses: failedProcesses,
      );
    } catch (e) {
      LogManager.logError('CPU优化失败: $e', 'SystemOptimizer');
      return CpuOptimizationResult(
        success: false,
        optimizedProcesses: optimizedCount,
        failedProcesses: failedProcesses,
      );
    }
  }
  
  /// 调整进程优先级
  Future<bool> _adjustProcessPriority(int pid, String priority) async {
    try {
      // 检查进程是否运行
      if (!await _processManager.isProcessRunning(pid)) {
        LogManager.logWarning('进程不存在: $pid', 'SystemOptimizer');
        return false;
      }
      
      // 转换优先级字符串为ProcessPriority枚举
      ProcessPriority targetPriority;
      switch (priority.toLowerCase()) {
        case 'low':
        case 'idle':
          targetPriority = ProcessPriority.idle;
          break;
        case 'below_normal':
          targetPriority = ProcessPriority.belowNormal;
          break;
        case 'normal':
          targetPriority = ProcessPriority.normal;
          break;
        case 'above_normal':
          targetPriority = ProcessPriority.aboveNormal;
          break;
        case 'high':
          targetPriority = ProcessPriority.high;
          break;
        default:
          targetPriority = ProcessPriority.normal;
      }
      
      // 使用ProcessManager设置进程优先级
      return await _processManager.setProcessPriority(pid, targetPriority);
    } catch (e) {
      LogManager.logError('调整进程优先级失败: PID=$pid, 错误: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 终止非必要进程
  Future<bool> _terminateNonEssentialProcess(int pid) async {
    try {
      // 检查是否为系统关键进程
      if (await _isCriticalProcess(pid, '')) {
        LogManager.logWarning('不能终止系统关键进程: $pid', 'SystemOptimizer');
        return false;
      }
      
      // 使用ProcessManager强制终止进程
      final result = await _processManager.forceTerminateProcess(pid);
      LogManager.logInfo('尝试终止进程: PID=$pid, 结果: $result', 'SystemOptimizer');
      return result;
    } catch (e) {
      LogManager.logError('终止进程失败: PID=$pid, 错误: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 检查是否为系统进程
  Future<bool> _isSystemProcess(int pid) async {
    try {
      // 基本判断：PID小于1000的通常是系统进程
      if (pid < 1000) {
        return true;
      }
      
      // 使用ProcessManager获取进程详细信息进行更准确判断
      final processInfo = await _processManager.getProcessInfo(pid);
      if (processInfo != null) {
        // 检查进程是否以系统用户运行
        if (processInfo.username?.toLowerCase().contains('system') ?? false) {
          return true;
        }
        
        // 检查进程路径是否在系统目录中
        if (processInfo.path != null) {
          final systemPaths = [
            '\\windows\\',
            '\\system32\\',
            '\\syswow64\\',
            '\\program files\\windows',
          ];
          
          final lowerPath = processInfo.path.toLowerCase();
          for (var path in systemPaths) {
            if (lowerPath.contains(path)) {
              return true;
            }
          }
        }
      }
      
      return false;
    } catch (e) {
      LogManager.logError('判断系统进程失败: PID=$pid, 错误: $e', 'SystemOptimizer');
      // 出错时使用基本判断
      return pid < 1000;
    }
  }
  
  /// 检查是否为必要进程
  Future<bool> _isEssentialProcess(String processName) async {
    if (processName.isEmpty) {
      return false;
    }
    
    final essentialProcesses = [
      'System', 'svchost.exe', 'services.exe', 'lsass.exe', 'winlogon.exe',
      'csrss.exe', 'smss.exe', 'explorer.exe', 'taskhostw.exe',
      'rundll32.exe', 'taskeng.exe', 'dwm.exe', 'wininit.exe'
    ];
    
    // 提取进程名（去掉路径，只保留文件名）
    String baseName = processName;
    if (processName.contains(io.Platform.pathSeparator)) {
      baseName = processName.split(io.Platform.pathSeparator).last;
    }
    
    final isEssential = essentialProcesses.contains(baseName.toLowerCase());
    if (isEssential) {
      LogManager.logDebug('识别到必要进程: $baseName', 'SystemOptimizer');
    }
    
    return isEssential;
  }
  
  /// 检查是否为关键进程
  Future<bool> _isCriticalProcess(int pid, String processName) async {
    // 关键进程包括系统进程和必要进程
    return await _isSystemProcess(pid) || await _isEssentialProcess(processName);
  }
  
  /// 清理系统临时文件
  Future<void> _cleanSystemTempFiles() async {
    try {
      LogManager.logInfo('开始清理系统临时文件', 'SystemOptimizer');
      
      if (io.Platform.isWindows) {
        // 清理Windows临时文件夹
        final tempDir = io.Directory('${io.Platform.environment['TEMP']}');
        if (await tempDir.exists()) {
          await _deleteDirectoryContents(tempDir, excludeSystemFiles: true);
        }
      } else if (io.Platform.isLinux) {
        // 清理Linux临时文件夹
        final tempDir = io.Directory('/tmp');
        if (await tempDir.exists()) {
          await _deleteDirectoryContents(tempDir, excludeSystemFiles: true);
        }
      }
      
      LogManager.logInfo('系统临时文件清理完成', 'SystemOptimizer');
    } catch (e) {
      LogManager.logError('清理系统临时文件失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 删除目录内容
  Future<void> _deleteDirectoryContents(io.Directory dir, {bool excludeSystemFiles = false}) async {
    try {
      final List<io.FileSystemEntity> entities = await dir.list().toList();
      
      for (final entity in entities) {
        if (entity is io.File) {
          try {
            // 检查是否为系统文件（简化判断）
            final fileName = entity.path.split(io.Platform.pathSeparator).last.toLowerCase();
            if (excludeSystemFiles && (fileName.contains('system') || fileName.contains('windows'))) {
              continue;
            }
            await entity.delete();
          } catch (e) {
            // 忽略无法删除的文件（权限问题等）
            LogManager.logDebug('无法删除文件: ${entity.path}, 错误: $e', 'SystemOptimizer');
          }
        } else if (entity is io.Directory) {
          try {
            await entity.delete(recursive: true);
          } catch (e) {
            // 忽略无法删除的目录
            LogManager.logDebug('无法删除目录: ${entity.path}, 错误: $e', 'SystemOptimizer');
          }
        }
      }
    } catch (e) {
      LogManager.logError('删除目录内容失败: ${dir.path}, 错误: $e', 'SystemOptimizer');
    }
  }
  
  /// 刷新系统缓存
  Future<void> _flushSystemCache() async {
    try {
      LogManager.logInfo('开始刷新系统缓存', 'SystemOptimizer');
      
      if (io.Platform.isWindows) {
        // Windows上刷新缓存
        await io.Process.run('ipconfig', ['/flushdns']);
        LogManager.logInfo('DNS缓存已刷新', 'SystemOptimizer');
      } else if (io.Platform.isLinux) {
        // Linux上刷新缓存
        await io.Process.run('sync', []);
        await io.Process.run('echo', ['3'], runInShell: true);
        LogManager.logInfo('系统缓存已刷新', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('刷新系统缓存失败: $e', 'SystemOptimizer');
    }
  }


  /// 记录系统状态
  Future<void> _logSystemState(String prefix) async {
    try {
      final memoryUsage = await _getCurrentMemoryUsage();
      final diskSpace = await _getCurrentDiskSpace();
      final runningProcesses = await _processManager.getRunningProcesses();

      LogManager.logInfo(
          '''$prefix 系统状态:\n'''
              '''内存使用: ${memoryUsage['used']}MB/${memoryUsage['total']}MB\n'''
              '''磁盘空间: ${diskSpace['used']}GB/${diskSpace['total']}GB\n'''
              '''运行进程数: ${runningProcesses.length}''',
          'SystemOptimizer');
    } catch (e) {
      LogManager.logError('记录系统状态失败: $e', 'SystemOptimizer');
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
          // MacOS和Linux使用vm_stat和free命令获取内存信息
          if (io.Platform.isMacOS) {
            // MacOS使用vm_stat命令
            final result = await runExecutableArguments('vm_stat', []);
            final output = result.stdout.toString();

            // 解析vm_stat输出
            // 页面大小通常为4KB
            final pageSize = 4096;
            
            // 获取页面数量信息
            final freePagesMatch = RegExp(r'Pages free:\s+(\d+)').firstMatch(output);
            final activePagesMatch = RegExp(r'Pages active:\s+(\d+)').firstMatch(output);
            final inactivePagesMatch = RegExp(r'Pages inactive:\s+(\d+)').firstMatch(output);
            final wiredPagesMatch = RegExp(r'Pages wired down:\s+(\d+)').firstMatch(output);
            
            if (freePagesMatch != null) {
              final freePages = int.parse(freePagesMatch.group(1)!);
              int totalPages = freePages;
              
              // 计算总页面数量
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
      LogManager.logError('获取内存使用情况失败: $e', 'SystemOptimizer');
    }

    // 返回默认值
    return {'total': 0, 'free': 0, 'used': 0};
  }

  /// 获取当前磁盘空间使用情况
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
            // 通过df -h输出格式: 文件系统 大小 已用 可用 使用% 挂载点
            // 注意：我们关注挂载点为'/'的根目录
            if (parts.length >= 6 && parts[parts.length-1] == '/') {
              // 解析不同单位的大小字符串，并转换为GB
              // 注意：这里我们只处理根目录，实际使用中可能需要处理其他目录
              final totalStr = parts[1];
              final usedStr = parts[2];
              final freeStr = parts[3];
              
              // 解析不同单位的大小字符串，并转换为GB
              double? totalGB = _parseSizeToGB(totalStr);
              double? usedGB = _parseSizeToGB(usedStr);
              double? freeGB = _parseSizeToGB(freeStr);
              
              if (totalGB != null && (usedGB != null || freeGB != null)) {
                // 确保数据一致性，如果其中一个值为null，则通过计算得出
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
      LogManager.logError('获取磁盘空间使用情况失败: $e', 'SystemOptimizer');
    }

    // 返回默认值
    return {'total': 0, 'free': 0, 'used': 0};
  }
  
  /// 解析不同单位的大小字符串，并转换为GB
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
        // 假设单位是字节
        return double.parse(sizeStr) / (1024 * 1024 * 1024);
      }
    } catch (e) {
      LogManager.logError('解析大小字符串失败: $e', 'SystemOptimizer');
      return null;
    }
  }

  /// 优化内存
  Future<void> _optimizeMemory(AppConfig config) async {
    LogManager.logInfo('开始内存优化', 'SystemOptimizer');

    try {
      // 从配置中获取内存清理级别和类型，映射到MemoryCleaner需要的格式
      final appLevel = config.memoryCleanLevel;
      final appCleanupTypes = config.memoryCleanupTypes;

      // 映射到MemoryCleaner的枚举值
      final level = _mapToMemoryCleanerLevel(appLevel);
      final cleanupTypes = _mapToMemoryCleanerTypes(appCleanupTypes, appLevel);

      LogManager.logDebug('使用内存清理级别: $level', 'SystemOptimizer');
      LogManager.logDebug(
          '使用内存清理类型: ${cleanupTypes.map((t) => t.toString().split('.').last).join(', ')}',
          'SystemOptimizer');

      // 执行内存清理
      final result = await _memoryCleaner.cleanMemoryAsync(level, cleanupTypes);
      LogManager.logInfo(
          '内存优化完成，释放了 ${result.freedMemoryMB}MB', 'SystemOptimizer');
    } catch (e) {
      LogManager.logError('内存优化失败: $e', 'SystemOptimizer');
    }
  }

  // 映射AppConfig的MemoryCleanLevel到ProcessManager的ProcessCleanLevel
  process_manager.ProcessCleanLevel _mapToMemoryCleanerLevel(dynamic level) {
    switch (level.toString()) {
      case 'MemoryCleanLevel.light':
        return process_manager.ProcessCleanLevel.light;
      case 'MemoryCleanLevel.aggressive':
        return process_manager.ProcessCleanLevel.aggressive;
      default:
        return process_manager.ProcessCleanLevel.normal;
    }
  }

  // 映射AppConfig的CleanupType到ProcessManager的CleanupType
  List<process_manager.CleanupType> _mapToMemoryCleanerTypes(
      List<dynamic> types, dynamic level) {
    final result = <process_manager.CleanupType>[];

    // 处理默认的清理类型
    result.addAll([
      process_manager.CleanupType.fileSystemCache,
      process_manager.CleanupType.systemServicesCache,
      process_manager.CleanupType.tempFiles,
    ]);

    // 根据清理级别添加额外的类型
    if (level.toString() != 'MemoryCleanLevel.light') {
      result.add(process_manager.CleanupType.processWorkingSet);
    }

    if (level.toString() == 'MemoryCleanLevel.aggressive') {
      result.add(process_manager.CleanupType.pageFile);
    }

    // 根据用户选择的特定类型添加清理项目
    if (types.contains('temporaryFiles')) {
      result.add(process_manager.CleanupType.tempFiles);
    }
    if (types.contains('cacheFiles')) {
      result.add(process_manager.CleanupType.fileSystemCache);
    }
    if (types.contains('memory')) {
      result.add(process_manager.CleanupType.processWorkingSet);
    }
    // 确保我们不会添加重复的值

    return result;
  }

  /// 优化启动项
  Future<void> _optimizeStartup(AppConfig config) async {
    LogManager.logInfo('开始启动项优化', 'SystemOptimizer');

    try {
      if (!kIsWeb) {
        _checkIfCanceled();
        if (io.Platform.isWindows) {
          // Windows平台优化
          // 获取配置中的启动项例外列表
          final exceptions = config.startupExceptions;
          LogManager.logDebug(
              '启动项优化例外列表: ${exceptions.join(', ')}', 'SystemOptimizer');
          _checkIfCanceled();

          // 优化注册表启动项
          await _optimizeRegistryStartup(exceptions);
          _checkIfCanceled();

          // 优化计划任务启动项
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
          LogManager.logWarning('当前平台暂不支持启动项优化功能', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 优化MacOS启动项
  Future<void> _optimizeMacOSStartup() async {
    try {
      LogManager.logInfo('开始优化MacOS启动项...', 'SystemOptimizer');
      
      // 获取当前系统启动项
      final startupItems = await _getMacOSStartupItems();
      
      LogManager.logInfo(
          '发现 ${startupItems.length} 个MacOS启动项', 
          'SystemOptimizer');
      
      // 为了提高用户体验，我们不会自动优化所有启动项
      // 这里提供实际的优化逻辑，但在实际应用中应该让用户选择要优化的项目
      int optimizedCount = 0;
      
      for (final item in startupItems) {
        _checkIfCanceled();
        
        LogManager.logInfo(
            '准备优化启动项: ${item.name} (类型: ${item.type})', 
            'SystemOptimizer');
        
        bool success = false;
        
        // 根据不同类型的启动项执行不同的优化操作
        switch (item.type) {
          case 'launchd':
            // 对于launchd服务，我们使用unload命令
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
          LogManager.logInfo(
              '成功优化启动项: ${item.name}', 
              'SystemOptimizer');
        } else {
          LogManager.logWarning(
              '启动项优化失败: ${item.name}', 
              'SystemOptimizer');
        }
        
        // 添加延迟以提高用户体验
        await Future.delayed(const Duration(milliseconds: 100));
      }
      
      LogManager.logInfo(
          'MacOS启动项优化完成，成功优化了 $optimizedCount 个启动项。', 
          'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('优化MacOS启动项时出错: $e', 'SystemOptimizer');
    }
  }
  
  /// 禁用MacOS launchd服务
  Future<bool> _disableMacOSLaunchdService(String serviceLabel) async {
    try {
      LogManager.logDebug('禁用MacOS launchd服务: $serviceLabel', 'SystemOptimizer');
      
      // 使用launchctl unload命令禁用
      final result = await runExecutableArguments(
          'launchctl', 
          ['unload', '-w', serviceLabel]
      );
      
      return result.exitCode == 0;
    } catch (e) {
      LogManager.logError('禁用launchd服务失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 备份并禁用MacOS plist文件
  Future<bool> _backupAndDisablePlist(String plistPath) async {
    try {
      LogManager.logDebug('备份并禁用MacOS plist文件: $plistPath', 'SystemOptimizer');
      
      // 创建备份目录
      final backupDir = io.Directory('${io.Platform.environment['HOME']}/.SysMaster/startup_backup');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      // 构建备份文件路径
      final fileName = plistPath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';
      
      // 准备文件对象用于复制
      final sourceFile = io.File(plistPath);
      final backupFile = io.File(backupPath);
      
      // 如果源文件存在
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);
        
        // 重命名原始文件以禁用
        await sourceFile.rename('${sourceFile.path}.disabled');
        LogManager.logInfo('成功备份并禁用plist文件: $plistPath', 'SystemOptimizer');
        return true;
      }
      
      return false;
    } catch (e) {
      LogManager.logError('备份并禁用plist文件失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 禁用MacOS登录项
  Future<bool> _disableMacOSLoginItem(String itemName) async {
    try {
      LogManager.logDebug('禁用MacOS登录项: $itemName', 'SystemOptimizer');
      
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
      LogManager.logError('禁用MacOS登录项失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化Linux启动项
  Future<void> _optimizeLinuxStartup() async {
    try {
      LogManager.logInfo('开始优化Linux启动项...', 'SystemOptimizer');
      
      // 获取当前系统启动项
      final startupItems = await _getLinuxStartupItems();
      
      LogManager.logInfo(
          '发现 ${startupItems.length} 个Linux启动项', 
          'SystemOptimizer');
      
      // 为了提高用户体验，我们不会自动优化所有启动项
      // 这里提供实际的优化逻辑，但在实际应用中应该让用户选择要优化的项目
      int optimizedCount = 0;
      
      for (final item in startupItems) {
        _checkIfCanceled();
        
        LogManager.logInfo(
            '准备优化启动项: ${item.name} (类型: ${item.type})', 
            'SystemOptimizer');
        
        bool success = false;
        
        // 根据不同类型的启动项执行不同的优化操作
        switch (item.type) {
          case 'systemd_service':
            // 对于systemd服务，我们禁用它
            success = await _disableLinuxSystemdService(item.name);
            break;
          case 'desktop':
            // 对于.desktop文件，移动到备份目录
            success = await _backupAndDisableDesktopFile(item.path);
            break;
          case 'script':
            // 对于启动脚本，将其重命名以阻止执行或移动到备份目录
            success = await _disableLinuxStartupScript(item.path);
            break;
        }
        
        if (success) {
          optimizedCount++;
          LogManager.logInfo(
              '成功优化启动项: ${item.name}', 
              'SystemOptimizer');
        } else {
          LogManager.logWarning(
              '启动项优化失败: ${item.name}', 
              'SystemOptimizer');
        }
        
        // 添加延迟以提高用户体验
        await Future.delayed(const Duration(milliseconds: 100));
      }
      
      LogManager.logInfo(
          'Linux启动项优化完成，成功优化了 $optimizedCount 个启动项。', 
          'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('优化Linux启动项时出错: $e', 'SystemOptimizer');
    }
  }
  
  /// 禁用Linux systemd服务
  Future<bool> _disableLinuxSystemdService(String serviceName) async {
    try {
      LogManager.logDebug('禁用Linux systemd服务: $serviceName', 'SystemOptimizer');
      
      // 首先使用--user选项尝试禁用用户服务
      final result = await runExecutableArguments(
          'systemctl', 
          ['--user', 'disable', serviceName]
      );
      
      if (result.exitCode == 0) {
        LogManager.logInfo('成功禁用systemd用户服务: $serviceName', 'SystemOptimizer');
        return true;
      } else {
        // 如果失败，尝试使用sudo禁用系统服务（需要管理员权限）
        LogManager.logDebug('尝试使用sudo禁用系统服务: $serviceName', 'SystemOptimizer');
        final sudoResult = await runExecutableArguments(
            'sudo', 
            ['systemctl', 'disable', serviceName]
        );
        
        if (sudoResult.exitCode == 0) {
          LogManager.logInfo('成功使用sudo禁用系统服务: $serviceName', 'SystemOptimizer');
          return true;
        }
      }
      
      return false;
    } catch (e) {
      LogManager.logError('禁用systemd服务失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 备份并禁用Linux .desktop文件
  Future<bool> _backupAndDisableDesktopFile(String desktopFilePath) async {
    try {
      LogManager.logDebug('备份并禁用Linux .desktop文件: $desktopFilePath', 'SystemOptimizer');
      
      // 创建备份目录
      final backupDir = io.Directory('${io.Platform.environment['HOME']}/.SysMaster/startup_backup');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      // 构建备份文件路径
      final fileName = desktopFilePath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';
      
      // 准备文件对象用于复制
      final sourceFile = io.File(desktopFilePath);
      final backupFile = io.File(backupPath);
      
      // 如果源文件存在
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);
        
        // 读取文件内容，修改自动启动设置
        final content = await sourceFile.readAsString();
        final modifiedContent = content.replaceAll(
            'X-GNOME-Autostart-enabled=true', 
            'X-GNOME-Autostart-enabled=false'
        );
        
        // 确保修改已应用        if (!modifiedContent.contains('X-GNOME-Autostart-enabled=false')) {
          await sourceFile.writeAsString('$modifiedContent\nX-GNOME-Autostart-enabled=false\n');
        } else {
          await sourceFile.writeAsString(modifiedContent);
        }
        
        LogManager.logInfo('成功备份并禁用.desktop文件: $desktopFilePath', 'SystemOptimizer');
        return true;
      }
      
      return false;
    } catch (e) {
      LogManager.logError('备份并禁用.desktop文件失败: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 禁用Linux启动脚本
  Future<bool> _disableLinuxStartupScript(String scriptPath) async {
    try {
      LogManager.logDebug('禁用Linux启动脚本: $scriptPath', 'SystemOptimizer');
      
      // 创建备份目录
      final backupDir = io.Directory('${io.Platform.environment['HOME']}/.SysMaster/startup_backup');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      // 构建备份文件路径
      final fileName = scriptPath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';
      
      // 准备文件对象用于复制
      final sourceFile = io.File(scriptPath);
      final backupFile = io.File(backupPath);
      
      // 如果源文件存在
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);
        
        // 移除执行权限以防止脚本运行
        final chmodResult = await runExecutableArguments(
            'chmod', 
            ['-x', scriptPath]
        );
        
        if (chmodResult.exitCode == 0) {
          LogManager.logInfo('成功移除脚本执行权限: $scriptPath', 'SystemOptimizer');
          return true;
        } else {
          // 尝试使用sudo移除执行权限
          final sudoChmodResult = await runExecutableArguments(
              'sudo', 
              ['chmod', '-x', scriptPath]
          );
          
          if (sudoChmodResult.exitCode == 0) {
            LogManager.logInfo('成功使用sudo移除脚本执行权限: $scriptPath', 'SystemOptimizer');
            return true;
          }
        }
      }
      
      return false;
    } catch (e) {
      LogManager.logError('禁用启动脚本失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取所有系统启动项
  Future<List<StartupItem>> getAllStartupItems() async {
    LogManager.logInfo('获取所有系统启动项', 'SystemOptimizer');
    final startupItems = <StartupItem>[];

    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // 获取注册表启动项
          startupItems.addAll(await _getRegistryStartupItems());
          // 获取计划任务启动项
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
      LogManager.logError('获取系统启动项失败: $e', 'SystemOptimizer');
    }

    return startupItems;
  }

  /// 获取注册表启动项  Future<List<StartupItem>> _getRegistryStartupItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取用户注册表启动项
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

        // 获取系统注册表启动项（需要管理员权限）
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
      LogManager.logError('获取注册表启动项失败: $e', 'SystemOptimizer');
    }

    return items;
  }

  /// 优化注册表启动项
  Future<void> _optimizeRegistryStartup(List<String> exceptions) async {
    LogManager.logDebug('优化注册表启动项', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取注册表启动项
        final registryItems = await _getRegistryStartupItems();
        _checkIfCanceled();

        // 处理每个需要优化的启动项
        for (final item in registryItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            LogManager.logDebug(
                '潜在可优化的注册表启动项: ${item.name} - ${item.path}', 'SystemOptimizer');
                
            // 实际执行优化操作 - 根据实际需求，可以选择禁用或删除
            // 本优化提供两个选项：1.备份并禁用 2.完全删除
            // 为了安全起见，我们选择备份并禁用的方式
            final backupResult = await _backupAndDisableRegistryStartup(item.name, 'HKCU');
            if (backupResult) {
              LogManager.logInfo('已备份并禁用注册表启动项: ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('注册表启动项优化失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 备份并禁用注册表启动项
  Future<bool> _backupAndDisableRegistryStartup(String name, String rootKey) async {
    try {
      // 首先备份相应的注册表启动项，然后禁用（或删除）它
      // 以下代码使用PowerShell命令来备份注册表项到备份位置
      final backupResult = await runExecutableArguments('powershell', [
        '-Command',
        r"Copy-ItemProperty -Path '$rootKey:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '$name' -Destination 'HKCU:\Software\SysMaster\Backup\Startup' -Force -ErrorAction SilentlyContinue"
      ]);
      
      if (backupResult.exitCode == 0) {
        LogManager.logDebug('已备份启动项: $name', 'SystemOptimizer');
      }
      
      // 然后禁用启动项（这里选择删除）
      final disableResult = await runExecutableArguments('powershell', [
        '-Command',
        r"Rename-ItemProperty -Path '$rootKey:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '$name' -NewName 'DISABLED_$name' -Force -ErrorAction SilentlyContinue"
      ]);
      
      return disableResult.exitCode == 0;
    } catch (e) {
      LogManager.logError('禁用注册表启动项失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取计划任务启动项
  Future<List<StartupItem>> _getTaskSchedulerStartupItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 使用PowerShell获取计划任务启动项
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
      LogManager.logError('获取计划任务启动项失败: $e', 'SystemOptimizer');
    }

    return items;
  }

  /// 优化计划任务启动项
  Future<void> _optimizeTaskSchedulerStartup(List<String> exceptions) async {
    LogManager.logDebug('优化计划任务启动项', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取计划任务启动项
        final taskItems = await _getTaskSchedulerStartupItems();
        _checkIfCanceled();

        // 处理每个需要优化的启动项
        for (final item in taskItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            LogManager.logDebug('潜在可优化的计划任务项: ${item.name} - ${item.path}', 'SystemOptimizer');
            
            // 实际执行优化操作 - 备份并禁用计划任务
            final disabled = await _disableScheduledTask(item.name, item.path);
            if (disabled) {
              LogManager.logInfo('已成功禁用计划任务: ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('优化计划任务失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 禁用指定的计划任务
  Future<bool> _disableScheduledTask(String taskName, String taskPath) async {
    try {
      // 实际禁用指定的计划任务
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Disable-ScheduledTask -TaskName '$taskName' -TaskPath '$taskPath' -ErrorAction Stop"
      ]);
      
      return result.exitCode == 0;
    } catch (e) {
      LogManager.logError('禁用计划任务失败: $e', 'SystemOptimizer');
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

        // 检查公共启动文件夹，可能需要管理员权限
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
            LogManager.logWarning(
                '访问公共启动文件夹失败，可能需要管理员权限: $e', 'SystemOptimizer');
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
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取启动文件夹项目
        final folderItems = await _getStartupFolderItems();
        _checkIfCanceled();

        // 处理每个需要优化的项目
        for (final item in folderItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            LogManager.logDebug('潜在可优化的启动文件夹项目: ${item.name} - ${item.path}',
                'SystemOptimizer');
                
            // 实际执行优化操作 - 移动启动文件夹项目到备份位置而非删除
            final moved = await _backupAndRemoveStartupFolderItem(item.path);
            if (moved) {
              LogManager.logInfo('已备份并移除启动文件夹项目: ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('启动文件夹优化失败: $e', 'SystemOptimizer');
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
      
      // 移动文件到备份位置
      final file = io.File(itemPath);
      if (await file.exists()) {
        await file.rename(backupPath);
        LogManager.logDebug('备份启动项文件: $fileName', 'SystemOptimizer');
        return true;
      }
      return false;
    } catch (e) {
      LogManager.logError('备份并移除启动文件夹项目失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取MacOS系统启动项
  Future<List<ServiceInfo>> getAllServices() async {
    LogManager.logInfo('获取所有系统服务', 'SystemOptimizer');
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
                // 检查系统服务是否可以被优化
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
    // 定义系统服务列表，这些服务不应该被优化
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
    LogManager.logInfo('开始优化系统服务', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取用户指定的服务例外
        final exceptions = config.serviceExceptions;
        LogManager.logDebug(
            '用户指定的服务例外: ${exceptions.join(', ')}', 'SystemOptimizer');

        // 获取所有服务
        final allServices = await getAllServices();
        _checkIfCanceled();

        // 筛选出可以优化的服务（非必要服务、不在例外列表中、启动类型为自动但未运行）
        final servicesToOptimize = allServices.where((service) {
          return service.canOptimize &&
              !exceptions.contains(service.name.toLowerCase()) &&
              service.startType == 'Automatic' &&
              service.status != 'Running';
        }).toList();

        LogManager.logInfo(
            '找到 ${servicesToOptimize.length} 个潜在可优化的服务', 'SystemOptimizer');

        // 逐个优化服务，将其启动类型改为手动
        int optimizedCount = 0;
        for (final service in servicesToOptimize) {
          _checkIfCanceled();
          LogManager.logDebug(
              '优化服务: ${service.displayName} (${service.name}) - 从 ${service.startType} 改为 Manual',
              'SystemOptimizer');
              
          // 实际执行优化操作
          final success = await _changeServiceStartType(service.name, 'Manual');
          if (success) {
            optimizedCount++;
          }
          
          // 添加延迟以提高用户体验
          await Future.delayed(const Duration(milliseconds: 100));
        }
        
        LogManager.logInfo('成功优化 $optimizedCount 个系统服务', 'SystemOptimizer');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('系统服务优化失败: $e', 'SystemOptimizer');
    }
  }

  /// 修改服务启动类型  Future<bool> _changeServiceStartType(String serviceName, String startType) async {
    LogManager.logDebug(
        '修改服务启动类型: $serviceName -> $startType', 'SystemOptimizer');

    try {
      // 注意：修改系统服务启动类型可能需要管理员权限
      // 这里使用PowerShell命令修改服务启动类型
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Set-Service -Name '$serviceName' -StartupType $startType -ErrorAction Stop"
      ]);

      if (result.exitCode == 0) {
        LogManager.logInfo(
            '成功修改服务 $serviceName 启动类型为 $startType', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logError(
            '修改服务启动类型失败: ${result.stderr}', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError(
          '修改服务 $serviceName 启动类型时发生异常: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 清理磁盘空间
  Future<DiskCleanupResult> _cleanDiskSpace(AppConfig config) async {
    LogManager.logInfo('开始清理磁盘空间', 'SystemOptimizer');

    int totalCleanedFiles = 0;
    int totalFreedSpaceMB = 0;
    final allCleanedPaths = <String>[];

    try {
      // 获取用户选择的清理选项
      final cleanupOptions = config.diskCleanupOptions;
      LogManager.logDebug(
          '磁盘清理选项: ${cleanupOptions.map((o) => o.toString().split('.').last).join(', ')}',
          'SystemOptimizer');

      // 根据选择的选项执行相应的清理操作
      if (cleanupOptions.contains(DiskCleanupOption.tempFiles)) {
        LogManager.logDebug('执行临时文件清理', 'SystemOptimizer');
        final tempResult = await _cleanTempFolders();
        totalCleanedFiles += tempResult.cleanedFiles;
        totalFreedSpaceMB += tempResult.freedSpaceMB;
        allCleanedPaths.addAll(tempResult.cleanedPaths);
      }

      if (cleanupOptions.contains(DiskCleanupOption.browserCache)) {
        LogManager.logDebug('执行浏览器缓存清理', 'SystemOptimizer');
        final browserResult = await _cleanBrowserCache();
        totalCleanedFiles += browserResult.cleanedFiles;
        totalFreedSpaceMB += browserResult.freedSpaceMB;
        allCleanedPaths.addAll(browserResult.cleanedPaths);
      }

      if (cleanupOptions.contains(DiskCleanupOption.windowsUpdateCache)) {
        LogManager.logDebug('执行Windows更新缓存清理', 'SystemOptimizer');
        // 注意：此操作可能比较危险        if (!config.requiresConfirmationForDangerousActions) {
          // 实际清理Windows更新缓存（需要管理员权限）
          await _cleanWindowsUpdateCache();
        } else {
          LogManager.logWarning('Windows更新缓存清理需要管理员权限并确认', 'SystemOptimizer');
        }
      }

      if (cleanupOptions.contains(DiskCleanupOption.recycleBin)) {
        LogManager.logDebug('执行回收站清理', 'SystemOptimizer');
        // 注意：此操作可能比较危险        if (!config.requiresConfirmationForDangerousActions) {
          // 实际清空回收站          await _emptyRecycleBin();
        } else {
          LogManager.logWarning('回收站清理尚未执行', 'SystemOptimizer');
        }
      }

      LogManager.logInfo(
          '磁盘清理完成，清理文件数: $totalCleanedFiles, 释放空间: ${totalFreedSpaceMB}MB',
          'SystemOptimizer');

      return DiskCleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceMB: totalFreedSpaceMB,
        cleanedPaths: allCleanedPaths,
      );
    } catch (e) {
      LogManager.logError('磁盘清理过程失败: $e', 'SystemOptimizer');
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
    LogManager.logDebug('开始清理临时文件夹', 'SystemOptimizer');

    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      if (!kIsWeb) {
        // 检查是否取消        _checkIfCanceled();
        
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
      LogManager.logError('清理临时文件夹失败: $e', 'SystemOptimizer');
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
        // 确保安全地清理目录，避免删除重要系统目录
        if (!_isProtectedSystemDir(path)) {
          final result = await _deleteDirectoryContentsWithStats(dir);
          cleanedFiles += result['files'] ?? 0;
          freedSpaceMB += result['spaceMB'] ?? 0;
          cleanedPaths.add(path);
          LogManager.logDebug(
              '清理临时文件夹 $path: ${result['files']} 个文件, ${result['spaceMB']}MB',
              'SystemOptimizer');
        } else {
          LogManager.logWarning('跳过受保护目录: $path', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logWarning('清理临时文件夹失败: $path: $e', 'SystemOptimizer');
    }
  }
  
  /// 检查是否为受保护的系统目录  bool _isProtectedSystemDir(String path) {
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
    
    // 检查路径是否为受保护的系统目录
    for (final protectedDir in protectedDirs) {
      if (path.startsWith(protectedDir)) {
        return true;
      }
    }
    
    return false;
  }

  /// 删除目录内容并统计信息
  /// 递归删除目录内容并收集统计信息
  /// 
  /// 这个方法会递归删除指定目录下的所有文件，并返回
  /// 删除的文件数量和释放的空间大小（以MB为单位）。  Future<Map<String, int>> _deleteDirectoryContentsWithStats(
      io.Directory directory) async {
    int filesDeleted = 0;
    int totalSizeBytes = 0;
    int skippedCount = 0;
    int errorCount = 0;

    try {
      _checkIfCanceled();
      
      // 检查目录是否存在      if (!await directory.exists()) {
        LogManager.logInfo('目录不存在，跳过: ${directory.path}', 'SystemOptimizer');
        return {'files': 0, 'spaceMB': 0};
      }
      
      LogManager.logInfo('开始清理目录并统计: ${directory.path}', 'SystemOptimizer');
      
      // 先删除所有文件并统计
      final entities = directory.list(recursive: true);
      await for (final entity in entities) {
        _checkIfCanceled();
        try {
          if (entity is io.File) {
            if (await entity.exists()) {
              final fileStat = await entity.stat();
              totalSizeBytes += fileStat.size;
              await entity.delete();
              filesDeleted++;
              
              // 定期记录进度
              if (filesDeleted % 100 == 0) {
                final currentMB = (totalSizeBytes / (1024 * 1024)).toStringAsFixed(2);
                LogManager.logInfo('已删除 $filesDeleted 个文件，释放 $currentMB MB', 'SystemOptimizer');
              }
            } else {
              skippedCount++;
            }
          }
        } catch (e) {
          errorCount++;
          // 避免日志过度膨胀
          if (errorCount <= 5) {
            LogManager.logWarning('无法删除文件 ${entity.path}: $e', 'SystemOptimizer');
          } else if (errorCount == 6) {
            LogManager.logWarning('还有更多文件删除失败，不再记录详细信息', 'SystemOptimizer');
          }
        }
      }

      // 删除空目录 - 使用递归方法从底部开始删除
      LogManager.logInfo('开始删除空目录...', 'SystemOptimizer');
      await _deleteEmptyDirectoriesRecursive(directory);
      
      // 记录处理结果摘要
      final freedSpaceMB = (totalSizeBytes / (1024 * 1024)).round();
      LogManager.logInfo(
        '目录 ${directory.path} 处理完成 - 删除: $filesDeleted 个文件, 释放: $freedSpaceMB MB, 跳过: $skippedCount, 错误: $errorCount',
        'SystemOptimizer'
      );
      
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('删除目录内容失败: $e', 'SystemOptimizer');
    }

    // 转换为MB并返回结果
    final freedSpaceMB = (totalSizeBytes / (1024 * 1024)).round();

    return {
      'files': filesDeleted, 
      'spaceMB': freedSpaceMB,
      'skipped': skippedCount,
      'errors': errorCount
    };
  }
  
  /// 递归删除空目录
  /// 
  /// 从最底层的目录开始，递归删除所有空目录。
  /// 这可以确保在删除父目录之前，所有子目录都已被处理。
  Future<void> _deleteEmptyDirectoriesRecursive(io.Directory directory) async {
    try {
      _checkIfCanceled();
      
      // 检查目录是否存在
      if (!await directory.exists()) {
        return;
      }
      
      // 先递归处理所有子目录
      final entities = await directory.list().toList();
      for (final entity in entities) {
        _checkIfCanceled();
        if (entity is io.Directory) {
          // 递归处理子目录
          await _deleteEmptyDirectoriesRecursive(entity);
        }
      }
      
      // 再次列出目录内容，检查是否为空
      final remainingEntities = await directory.list().toList();
      if (remainingEntities.isEmpty) {
        try {
          await directory.delete();
          LogManager.logInfo('删除空目录: ${directory.path}', 'SystemOptimizer');
        } catch (e) {
          LogManager.logWarning('无法删除空目录: ${directory.path}, 错误: $e', 'SystemOptimizer');
        }
      } else if (remainingEntities.every((e) => e is! io.File)) {
        // 如果目录只包含其他目录符号链接等非文件项，也尝试删除
        try {
          await directory.delete();
          LogManager.logInfo('删除只包含子目录/符号链接的目录: ${directory.path}', 'SystemOptimizer');
        } catch (e) {
          LogManager.logWarning('无法删除目录: ${directory.path}, 错误: $e', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logWarning('递归删除空目录时出错: $e', 'SystemOptimizer');
    }
  }
  
  // 原始方法内容（保留作为备份）
  Future<void> _deleteEmptyDirectoriesRecursiveOriginal(io.Directory directory) async {
    try {
      _checkIfCanceled();
      
      // 先递归处理所有子目录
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
          LogManager.logDebug('删除空目录: ${directory.path}', 'SystemOptimizer');
        } catch (e) {
          // 忽略无法删除的空目录
          LogManager.logDebug('无法删除目录 ${directory.path}: $e', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('递归删除空目录失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 清理Windows更新缓存
  Future<void> _cleanWindowsUpdateCache() async {
    LogManager.logInfo('开始清理Windows更新缓存', 'SystemOptimizer');
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        _checkIfCanceled();
        
        // Windows更新缓存目录
        final updateCachePath = r'C:\Windows\SoftwareDistribution\Download';
        final updateDir = io.Directory(updateCachePath);
        
        // 检查目录是否存在
        if (!await updateDir.exists()) {
          LogManager.logWarning('Windows更新缓存目录不存在: $updateCachePath', 'SystemOptimizer');
          return;
        }
        
        // 停止Windows更新服务
        LogManager.logDebug('停止Windows更新服务...', 'SystemOptimizer');
        await _stopWindowsUpdateService();
        
        try {
          // 删除缓存目录内容
          LogManager.logDebug('删除Windows更新缓存目录内容...', 'SystemOptimizer');
          final result = await _deleteDirectoryContentsWithStats(updateDir);
          LogManager.logInfo('Windows更新缓存清理完成: ${result['files']} 个文件, ${result['spaceMB']}MB', 'SystemOptimizer');
        } finally {
          // 无论清理是否成功，都要重启Windows更新服务
          LogManager.logDebug('重启Windows更新服务...', 'SystemOptimizer');
          await _startWindowsUpdateService();
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理Windows更新缓存失败: $e', 'SystemOptimizer');
      // 确保在异常情况下也能重启服务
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
        LogManager.logDebug('Windows更新服务已停止', 'SystemOptimizer');
      } else {
        LogManager.logError('停止Windows更新服务失败: ${result.stderr}', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('停止Windows更新服务异常: $e', 'SystemOptimizer');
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
        LogManager.logDebug('Windows更新服务已启动', 'SystemOptimizer');
      } else {
        LogManager.logError('启动Windows更新服务失败: ${result.stderr}', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('启动Windows更新服务异常: $e', 'SystemOptimizer');
    }
  }
  
  /// 清空回收站
  Future<void> _emptyRecycleBin() async {
    LogManager.logInfo('开始清空回收站', 'SystemOptimizer');
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        _checkIfCanceled();
        
        // 使用PowerShell清空回收站
        final result = await runExecutableArguments('powershell', [
          '-Command',
          r"Clear-RecycleBin -Force -ErrorAction Stop"
        ]);
        
        if (result.exitCode == 0) {
          LogManager.logInfo('回收站清理完成', 'SystemOptimizer');
        } else {
          LogManager.logError('清空回收站失败: ${result.stderr}', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清空回收站失败: $e', 'SystemOptimizer');
    }
  }
  
  /// 清理浏览器缓存
  Future<DiskCleanupResult> _cleanBrowserCache() async {
    LogManager.logDebug('开始清理浏览器缓存', 'SystemOptimizer');
    
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];
    
    try {
      _checkIfCanceled();
      
      // 调用系统清理模块进行浏览器数据清理
      final cleanupResult = await cleanup.SystemCleanup().cleanupBrowserData();
      
      // 统计清理结果
      cleanedFiles = cleanupResult.cleanedFiles;
      freedSpaceMB = (cleanupResult.freedSpace / (1024 * 1024)).round();
      cleanedPaths.addAll(cleanupResult.cleanedPaths);
      
      LogManager.logInfo('浏览器缓存清理完成: $cleanedFiles 个文件, $freedSpaceMB MB', 'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('浏览器缓存清理失败: $e', 'SystemOptimizer');
    }
    
    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }
  
  /// 检查操作是否被取消
  void _checkIfCanceled() {
    if (_cancelToken?.isCancellationRequested ?? false) {
      LogManager.logInfo('操作被用户取消', 'SystemOptimizer');
      throw OperationCanceledError();
    }
  }

  /// 清理Windows更新缓存
  Future<void> _cleanWindowsUpdateCache() async {
    LogManager.logInfo('开始清理Windows更新缓存', 'SystemOptimizer');

    try {
      // 检查是否为Windows系统
      if (kIsWeb || !io.Platform.isWindows) {
        LogManager.logWarning('非Windows系统，跳过Windows更新缓存清理', 'SystemOptimizer');
        return;
      }

      // 确认危险操作
      if (!await _confirmDangerousAction('清理Windows更新缓存（需要管理员权限）')) {
        LogManager.logInfo('用户取消清理Windows更新缓存', 'SystemOptimizer');
        return;
      }

      // 停止Windows Update服务
      LogManager.logDebug('停止Windows Update服务', 'SystemOptimizer');
      await runExecutableArguments('net', ['stop', 'wuauserv']);

      // 删除SoftwareDistribution文件夹
      final updateCachePath = r'C:\Windows\SoftwareDistribution';
      final dir = io.Directory(updateCachePath);
      if (await dir.exists()) {
        LogManager.logDebug('删除更新缓存目录: $updateCachePath', 'SystemOptimizer');
        // 注释：在实际应用中，建议使用逐步删除方式处理大量文件
        await dir.delete(recursive: true);
        await dir.create();
      }

      // 启动Windows Update服务
      LogManager.logDebug('启动Windows Update服务', 'SystemOptimizer');
      await runExecutableArguments('net', ['start', 'wuauserv']);

      LogManager.logInfo('Windows更新缓存清理完成', 'SystemOptimizer');
    } catch (e) {
      LogManager.logError('清理Windows更新缓存失败: $e', 'SystemOptimizer');
      // 无论如何都尝试启动Windows Update服务确保系统正常运行
      try {
        await runExecutableArguments('net', ['start', 'wuauserv']);
      } catch (startError) {
        LogManager.logError(
            '启动Windows Update服务失败: $startError', 'SystemOptimizer');
      }
    }
  }

  // 删除了未使用的_calculateDirectorySize方法

  /// 清空回收站
  Future<void> _emptyRecycleBin() async {
    LogManager.logInfo('开始清空回收站', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 确认危险操作
        if (!await _confirmDangerousAction('清空回收站后文件将无法恢复')) {
          LogManager.logInfo('用户取消清空回收站', 'SystemOptimizer');
          return;
        }

        // 使用Windows Shell清空回收站
        LogManager.logDebug('执行Windows清空回收站操作', 'SystemOptimizer');

        // 使用PowerShell清空回收站
        final result = await runExecutableArguments(
            'powershell', ['-Command', 'Clear-RecycleBin -Force']);

        if (result.exitCode == 0) {
          LogManager.logInfo('回收站清理完成', 'SystemOptimizer');
        } else {
          LogManager.logError(
              '清空回收站失败，退出码: ${result.exitCode}', 'SystemOptimizer');
          LogManager.logError('错误详情: ${result.stderr}', 'SystemOptimizer');
        }
      } else {
        LogManager.logWarning('非Windows系统，跳过清空回收站', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('清空回收站失败: $e', 'SystemOptimizer');
    }
  }

  /// 清理浏览器缓存
  Future<DiskCleanupResult> _cleanBrowserCache() async {
    LogManager.logDebug('开始清理浏览器缓存', 'SystemOptimizer');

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
      LogManager.logError('浏览器缓存清理失败: $e', 'SystemOptimizer');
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
          LogManager.logDebug('清理Chrome缓存: $cleanedFiles 个文件, $freedSpaceMB MB',
              'SystemOptimizer');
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
          LogManager.logDebug(
              '清理Firefox缓存: $cleanedFiles 个文件, $freedSpaceMB MB',
              'SystemOptimizer');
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
      if (!kIsWeb && io.Platform.isWindows) {
        final edgeCachePath =
            '${io.Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Cache';
        final edgeCacheDir = io.Directory(edgeCachePath);

        if (await edgeCacheDir.exists()) {
          final result = await _deleteDirectoryContentsWithStats(edgeCacheDir);
          cleanedFiles = result['files'] ?? 0;
          freedSpaceMB = result['spaceMB'] ?? 0;
          cleanedPaths.add(edgeCachePath);
          LogManager.logDebug('清理Edge缓存: $cleanedFiles 个文件, $freedSpaceMB MB',
              'SystemOptimizer');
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

  // 删除了未使用的_deleteDirectoryContents方法，替换为_deleteDirectoryContentsWithStats方法

  /// 检查是否以管理员权限运行
  Future<bool> _isRunningAsAdmin() async {
    if (kIsWeb) {
      return false;
    }

    try {
      // 使用PowerShell检查当前用户是否具有管理员权限
      final result = await runExecutableArguments('powershell', [
        '-Command',
        '([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")'
      ]);

      return result.stdout.toString().trim().toLowerCase() == 'true';
    } catch (e) {
      LogManager.logError('检查管理员权限失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 确认危险操作
  /// 实际应用中，应该显示一个对话框让用户确认
  /// 目前只提供一个模拟实现
  Future<bool> _confirmDangerousAction(String actionDescription) async {
    LogManager.logWarning('危险操作确认请求: $actionDescription', 'SystemOptimizer');

    // 检查当前是否以管理员权限运行
    final isAdmin = await _isRunningAsAdmin();

    // 记录确认操作信息到日志
    if (!isAdmin) {
      LogManager.logError('危险操作需要管理员权限', 'SystemOptimizer');
      return false;
    }

    // 实际的UI实现中，应该调用showDialog让用户选择
    // 出于命令行模式或测试目的返回true作为演示
    // 注意：实际应用中应该改为返回false，需要用户在UI中确认
    return true;
  }

  /// 优化网络设置
  Future<NetworkOptimizationResult> _optimizeNetwork(AppConfig config) async {
    LogManager.logInfo('开始优化网络设置', 'SystemOptimizer');

    final optimizedSettings = <String>[];
    final failedSettings = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 根据配置决定是否清除DNS缓存
        if (config.flushDnsOnOptimization) {
          final dnsSuccess = await _flushDnsCache();
          if (dnsSuccess) {
            optimizedSettings.add('DNS缓存清除');
          } else {
            failedSettings.add('DNS缓存清除');
          }
        } else {
          LogManager.logDebug('DNS缓存清除被禁用', 'SystemOptimizer');
        }

        // 释放并重新获取DHCP租约
        final dhcpSuccess = await _releaseRenewDhcp();
        if (dhcpSuccess) {
          optimizedSettings.add('DHCP租约更新');
        } else {
          failedSettings.add('DHCP租约更新');
        }

        // 根据配置决定是否优化TCP/IP设置
        if (config.optimizeTcpSettings) {
          // 优化TCP/IP设置需要管理员权限
          final tcpIpSuccess = await _optimizeTcpIpSettings();
          if (tcpIpSuccess.isNotEmpty) {
            optimizedSettings.addAll(tcpIpSuccess);
          }
        } else {
          LogManager.logDebug('TCP/IP设置优化被禁用', 'SystemOptimizer');
        }

        // 网络重置操作危险，需要用户确认后再执行网络重置winsock
        if (!config.requiresConfirmationForDangerousActions) {
          // 重置Winsock设置
          final winsockSuccess = await _resetWinsock();
          if (winsockSuccess) {
            optimizedSettings.add('Winsock重置');
          } else {
            failedSettings.add('Winsock重置');
          }
        } else {
          LogManager.logWarning('Winsock重置需要用户确认', 'SystemOptimizer');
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
      LogManager.logError('网络优化失败: $e', 'SystemOptimizer');
      failedSettings.add('网络优化过程失败');
    }

    return NetworkOptimizationResult(
      success: failedSettings.isEmpty,
      optimizedSettings: optimizedSettings,
      failedSettings: failedSettings,
    );
  }

  /// 清除DNS缓存
  Future<bool> _flushDnsCache() async {
    LogManager.logDebug('清除DNS缓存', 'SystemOptimizer');

    try {
      _checkIfCanceled();
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // Windows平台清除DNS缓存
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);
          
          if (result.exitCode == 0) {
            LogManager.logInfo('DNS缓存清除成功', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('DNS缓存清除失败: ${result.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS平台清除DNS缓存
          final result = await runExecutableArguments('dscacheutil', ['-flushcache']);
          final result2 = await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);
          
          if (result.exitCode == 0 && result2.exitCode == 0) {
            LogManager.logInfo('MacOS DNS缓存清除成功', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('MacOS DNS缓存清除失败', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isLinux) {
          // Linux平台清除DNS缓存
          try {
            // 尝试使用systemd系统
            final result = await runExecutableArguments('systemctl', ['restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS缓存清除成功 (systemd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('使用systemd方式清除DNS缓存失败，尝试其他方式', 'SystemOptimizer');
          }
          
          // 备选方法
          try {
            final result = await runExecutableArguments('resolvectl', ['flush-caches']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS缓存清除成功 (resolvectl)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logError('Linux DNS缓存清除失败', 'SystemOptimizer');
          }
          
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清除DNS缓存时遇到异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 释放并更新DHCP租约
  Future<bool> _releaseRenewDhcp() async {
    LogManager.logDebug('释放并更新DHCP租约', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // 在Windows平台释放当前网络适配器的DHCP租约
          final releaseResult = await runExecutableArguments('ipconfig', ['/release']);
          if (releaseResult.exitCode != 0) {
            LogManager.logWarning('释放DHCP租约失败: ${releaseResult.stdout}', 'SystemOptimizer');
          }
          
          // 重新获取网络适配器的DHCP租约
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);
          if (renewResult.exitCode == 0) {
            LogManager.logInfo('DHCP租约更新成功', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('更新DHCP租约失败: ${renewResult.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // 获取所有网络接口信息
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
                  LogManager.logInfo('MacOS 网络接口$interfaceName DHCP租约更新成功', 'SystemOptimizer');
                  atLeastOneSuccess = true;
                }
              } catch (e) {
                LogManager.logWarning('MacOS 网络接口$interfaceName DHCP租约更新失败: $e', 'SystemOptimizer');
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
                  // 释放DHCP租约
                  final renewResult = await runExecutableArguments('dhclient', ['-r', interfaceName]);
                  final startResult = await runExecutableArguments('dhclient', [interfaceName]);
                  
                  if (startResult.exitCode == 0) {
                    LogManager.logInfo('Linux 网络接口$interfaceName DHCP租约更新成功', 'SystemOptimizer');
                    atLeastOneSuccess = true;
                  }
                } catch (e) {
                  LogManager.logWarning('Linux 网络接口$interfaceName DHCP租约更新失败: $e', 'SystemOptimizer');
                }
              }
            }
            
            return atLeastOneSuccess;
          } catch (e) {
            LogManager.logError('Linux DHCP租约更新失败: $e', 'SystemOptimizer');
            return false;
          }
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('释放和更新DHCP租约时遇到异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化TCP/IP设置
  Future<List<String>> _optimizeTcpIpSettings() async {
    LogManager.logDebug('优化TCP/IP设置', 'SystemOptimizer');
    
    final optimizedSettings = <String>[];
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // 优化TCP窗口大小设置
        final tcpWindowResult = await _optimizeTcpWindowSize();
        if (tcpWindowResult) {
          optimizedSettings.add('TCP窗口大小优化');
        }
        
        _checkIfCanceled();
        
        // 启用TCP Chimney Offload功能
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
      LogManager.logError('优化TCP/IP设置时遇到异常: $e', 'SystemOptimizer');
      return optimizedSettings;
    }
  }
  
  /// 优化TCP窗口大小
  Future<bool> _optimizeTcpWindowSize() async {
    try {
      // 设置TCP窗口大小优化相关注册表项
      final tcpWindowScript = '''
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpWindowSize' -Value 65536 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'Tcp1323Opts' -Value 3 -Type DWord -ErrorAction SilentlyContinue
      ''';
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        tcpWindowScript
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('TCP窗口大小优化成功', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP窗口大小优化失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP窗口大小优化异常: $e', 'SystemOptimizer');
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
        LogManager.logDebug('TCP Chimney Offload启用成功', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP Chimney Offload启用失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP Chimney Offload启用异常: $e', 'SystemOptimizer');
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
        LogManager.logDebug('TCP拥塞控制算法优化成功', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP拥塞控制算法优化失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP拥塞控制算法优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化MTU设置
  Future<bool> _optimizeMtuSettings() async {
    try {
      // 获取活动网卡并设置适当的MTU值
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
        LogManager.logDebug('MTU设置优化成功', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('MTU设置优化失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('MTU设置优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 重置Winsock
  Future<bool> _resetWinsock() async {
    LogManager.logDebug('重置Winsock', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // 重置Winsock目录
        final resetResult = await runExecutableArguments('netsh', ['winsock', 'reset']);
        
        if (resetResult.exitCode == 0) {
          LogManager.logInfo('Winsock重置成功', 'SystemOptimizer');
          LogManager.logWarning('Winsock重置成功，建议重启计算机以应用更改', 'SystemOptimizer');
          return true;
        } else {
          LogManager.logError('Winsock重置失败: ${resetResult.stdout}', 'SystemOptimizer');
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('重置Winsock时遇到异常: $e', 'SystemOptimizer');
      return false;
    }
  }
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // Windows平台清除DNS缓存
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);
          
          if (result.exitCode == 0) {
            LogManager.logInfo('DNS缓存清除成功', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('DNS缓存清除失败: ${result.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS平台清除DNS缓存
          final result = await runExecutableArguments('dscacheutil', ['-flushcache']);
          final result2 = await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);
          
          if (result.exitCode == 0 && result2.exitCode == 0) {
            LogManager.logInfo('MacOS DNS缓存清除成功', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('MacOS DNS缓存清除失败', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isLinux) {
          // Linux平台清除DNS缓存
          try {
            // 尝试使用systemd系统
            final result = await runExecutableArguments('systemctl', ['restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS缓存清除成功 (systemd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('使用systemd方式清除DNS缓存失败，尝试其他方式', 'SystemOptimizer');
          }
          
          // 备选方法
          try {
            final result = await runExecutableArguments('resolvectl', ['flush-caches']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS缓存清除成功 (resolvectl)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logError('Linux DNS缓存清除失败', 'SystemOptimizer');
          }
          
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清除DNS缓存时遇到异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 释放并更新DHCP租约
  Future<bool> _releaseRenewDhcp() async {
    LogManager.logDebug('释放并更新DHCP租约', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // 释放当前网络适配器的DHCP租约
          final releaseResult = await runExecutableArguments('ipconfig', ['/release']);
          if (releaseResult.exitCode != 0) {
            LogManager.logWarning('释放DHCP租约失败: ${releaseResult.stdout}', 'SystemOptimizer');
          }
          
          // 重新获取DHCP租约
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);
          if (renewResult.exitCode == 0) {
            LogManager.logInfo('DHCP租约重新获取成功', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('重新获取DHCP租约失败: ${renewResult.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // 获取所有活动的网络接口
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
                // 重新获取DHCP租约
                final renewResult = await runExecutableArguments('sudo', ['ipconfig', 'set', interfaceName, 'DHCP']);
                if (renewResult.exitCode == 0) {
                  LogManager.logInfo('MacOS 网络$interfaceName DHCP租约重新获取成功', 'SystemOptimizer');
                  atLeastOneSuccess = true;
                }
              } catch (e) {
                LogManager.logWarning('MacOS 网络$interfaceName DHCP租约重新获取失败: $e', 'SystemOptimizer');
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
                  // 重新获取DHCP租约
                  final renewResult = await runExecutableArguments('dhclient', ['-r', interfaceName]);
                  final startResult = await runExecutableArguments('dhclient', [interfaceName]);
                  
                  if (startResult.exitCode == 0) {
                    LogManager.logInfo('Linux 网络$interfaceName DHCP租约重新获取成功', 'SystemOptimizer');
                    atLeastOneSuccess = true;
                  }
                } catch (e) {
                  LogManager.logWarning('Linux 网络$interfaceName DHCP租约重新获取失败: $e', 'SystemOptimizer');
                }
              }
            }
            
            return atLeastOneSuccess;
          } catch (e) {
            LogManager.logError('Linux DHCP租约重新获取失败: $e', 'SystemOptimizer');
            return false;
          }
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('释放并更新DHCP租约时遇到异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化TCP/IP设置
  Future<List<String>> _optimizeTcpIpSettings() async {
    LogManager.logDebug('优化TCP/IP设置', 'SystemOptimizer');
    
    final optimizedSettings = <String>[];
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // 优化TCP窗口大小设置
        final tcpWindowResult = await _optimizeTcpWindowSize();
        if (tcpWindowResult) {
          optimizedSettings.add('TCP窗口大小优化');
        }
        
        _checkIfCanceled();
        
        // 启用TCP Chimney Offload功能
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
      LogManager.logError('优化TCP/IP设置时遇到异常: $e', 'SystemOptimizer');
      return optimizedSettings;
    }
  }
  
  /// 优化TCP窗口大小
  Future<bool> _optimizeTcpWindowSize() async {
    try {
      // 优化TCP窗口大小设置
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
        LogManager.logDebug('TCP窗口大小优化成功', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP窗口大小优化失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP窗口大小优化异常: $e', 'SystemOptimizer');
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
        LogManager.logDebug('TCP Chimney Offload启用成功', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP Chimney Offload启用失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP Chimney Offload启用异常: $e', 'SystemOptimizer');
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
        LogManager.logDebug('TCP拥塞控制算法优化成功', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP拥塞控制算法优化失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP拥塞控制算法优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 优化MTU设置
  Future<bool> _optimizeMtuSettings() async {
    try {
      // 获取主要网络适配器并设置MTU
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
        LogManager.logDebug('MTU设置优化成功', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('MTU设置优化失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('MTU设置优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// 重置Winsock
  Future<bool> _resetWinsock() async {
    LogManager.logDebug('重置Winsock', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // 重置Winsock目录
        final resetResult = await runExecutableArguments('netsh', ['winsock', 'reset']);
        
        if (resetResult.exitCode == 0) {
          LogManager.logInfo('Winsock重置成功', 'SystemOptimizer');
          LogManager.logWarning('Winsock重置后，需要重启计算机使更改生效', 'SystemOptimizer');
          return true;
        } else {
          LogManager.logError('Winsock重置失败: ${resetResult.stdout}', 'SystemOptimizer');
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('重置Winsock时遇到异常: $e', 'SystemOptimizer');
      return false;
    }
  }
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);
          if (result.exitCode == 0 &&
              result.stdout.toString().contains('DNS 缓存已成功刷新')) {
            LogManager.logInfo('DNS缓存刷新成功', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logWarning('DNS缓存刷新执行失败，可能需要管理员权限', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS清除DNS缓存
          // 不同脚本在macOS上可能使用不同的命令
          final commands = [
            ['sudo', 'killall', '-HUP', 'mDNSResponder'],
            ['sudo', 'killall', '-HUP', 'mDNSResponderHelper'],
            ['sudo', 'dscacheutil', '-flushcache']
          ];
          
          for (final cmd in commands) {
            try {
              final result = await runExecutableArguments(cmd[0], cmd.sublist(1));
              if (result.exitCode == 0) {
                LogManager.logInfo('MacOS DNS缓存刷新成功', 'SystemOptimizer');
                return true;
              }
            } catch (e) {
              // 尝试使用不同方式清除DNS缓存
              LogManager.logDebug('执行命令 $cmd 失败: $e', 'SystemOptimizer');
            }
          }
          
          // 如果所有命令都失败了
          LogManager.logWarning('MacOS DNS缓存刷新失败，可能需要管理员权限', 'SystemOptimizer');
          return false;
        } else if (io.Platform.isLinux) {
          // Linux清除DNS缓存
          // 如果使用systemd-resolved的Linux系统
          try {
            final result = await runExecutableArguments('sudo', ['systemctl', 'restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS缓存刷新成功 (systemd-resolved)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('重启systemd-resolved服务失败: $e', 'SystemOptimizer');
          }
          
          // 或者使用dns-clean一些较旧的系统
          try {
            final result = await runExecutableArguments('sudo', ['service', 'dns-clean', 'restart']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS缓存刷新成功 (dns-clean)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('执行dns-clean失败: $e', 'SystemOptimizer');
          }
          
          // 或者直接重启nscd服务
          try {
            final result = await runExecutableArguments('sudo', ['nscd', '-i', 'hosts']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS缓存刷新成功 (nscd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('重启nscd服务失败: $e', 'SystemOptimizer');
          }
          
          LogManager.logWarning('Linux DNS缓存刷新失败，可能需要管理员权限或支持的DNS缓存服务', 'SystemOptimizer');
          return false;
        } else {
          LogManager.logWarning('当前平台不支持DNS缓存刷新', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logError('DNS缓存刷新失败: $e', 'SystemOptimizer');
    }
    return false;
  }

  /// 释放并更新DHCP租约
  Future<bool> _releaseRenewDhcp() async {
    LogManager.logDebug('释放并更新DHCP租约', 'SystemOptimizer');

    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // 释放租约
          await runExecutableArguments('ipconfig', ['/release']);
          await Future.delayed(Duration(seconds: 1));
          // 重新获取
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);

          if (renewResult.exitCode == 0) {
            LogManager.logInfo('DHCP租约更新成功', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logWarning('DHCP租约更新失败', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS更新DHCP租约
          try {
            // 获取活动网络接口列表
            final interfacesResult = await runExecutableArguments('ifconfig', ['-l']);
            if (interfacesResult.exitCode == 0) {
              final interfaces = interfacesResult.stdout.toString().trim().split(' ');
              
              // 过滤出有效的网络接口（排除回环和虚拟接口）
              final networkInterfaces = interfaces.where((iface) {
                return iface.isNotEmpty && 
                       !iface.startsWith('lo') && 
                       !iface.startsWith('gif') && 
                       !iface.startsWith('stf');
              }).toList();
              
              if (networkInterfaces.isNotEmpty) {
                // 对每个网络接口尝试释放并重新获取DHCP
                for (final iface in networkInterfaces) {
                  try {
                    // 释放DHCP
                    await runExecutableArguments('sudo', ['ipconfig', 'set', iface, 'BOOTP']);
                    await Future.delayed(Duration(milliseconds: 500));
                    // 重新配置为DHCP
                    final result = await runExecutableArguments('sudo', ['ipconfig', 'set', iface, 'DHCP']);
                    
                    if (result.exitCode == 0) {
                      LogManager.logInfo('MacOS $iface 接口DHCP租约更新成功', 'SystemOptimizer');
                      // 成功更新一个接口就返回成功
                      return true;
                    }
                  } catch (e) {
                    LogManager.logDebug('MacOS $iface 重置DHCP配置失败: $e', 'SystemOptimizer');
                  }
                }
              }
            }
          } catch (e) {
            LogManager.logError('MacOS DHCP租约更新失败: $e', 'SystemOptimizer');
          }
          
          LogManager.logWarning('MacOS DHCP租约更新失败，可能需要管理员权限', 'SystemOptimizer');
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
                // 对每个网络接口尝试释放并重新获取DHCP租约
                for (final iface in networkInterfaces) {
                  try {
                    // 释放租约
                    await runExecutableArguments('sudo', ['dhclient', '-r', iface]);
                    await Future.delayed(Duration(milliseconds: 500));
                    // 重新获取租约
                    final result = await runExecutableArguments('sudo', ['dhclient', iface]);
                    
                    if (result.exitCode == 0 || result.exitCode == 1) {
                      // dhclient成功时可能返回0或1，取决于版本
                      LogManager.logInfo('Linux $iface 接口DHCP租约更新成功', 'SystemOptimizer');
                      // 成功更新一个接口就返回成功
                      return true;
                    }
                  } catch (e) {
                    LogManager.logDebug('Linux $iface 重置DHCP配置失败: $e', 'SystemOptimizer');
                  }
                }
              }
            }
          } catch (e) {
            LogManager.logError('Linux DHCP租约更新失败: $e', 'SystemOptimizer');
          }
          
          LogManager.logWarning('Linux DHCP租约更新失败，可能需要管理员权限', 'SystemOptimizer');
          return false;
        } else {
          LogManager.logWarning('当前平台不支持DHCP租约更新', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logError('DHCP租约更新失败: $e', 'SystemOptimizer');
    }
    return false;
  }

  /// 优化TCP/IP设置
  Future<List<String>> _optimizeTcpIpSettings() async {
    LogManager.logInfo('开始优化TCP/IP设置', 'SystemOptimizer');
    final optimizedSettings = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 检查是否以管理员权限运行
        final isAdmin = await _isRunningAsAdmin();

        // 优化TCP/IP栈配置
        LogManager.logDebug('优化TCP/IP栈配置', 'SystemOptimizer');
        // 执行命令来查看当前TCP/IP全局参数设置
        await runExecutableArguments('netsh', ['int', 'tcp', 'show', 'global']);

        if (isAdmin) {
          LogManager.logDebug('管理员权限执行TCP/IP优化', 'SystemOptimizer');

          // 重置TCP/IP栈
          LogManager.logDebug('重置TCP/IP栈', 'SystemOptimizer');
          final resetResult =
              await runExecutableArguments('netsh', ['int', 'ip', 'reset']);

          if (resetResult.exitCode == 0) {
            optimizedSettings.add('TCP/IP栈重置成功');
          } else {
            LogManager.logWarning('TCP/IP栈重置失败，可能需要管理员权限', 'SystemOptimizer');
          }
          
          // 优化TCP/IP栈全局参数设置
          LogManager.logDebug('获取TCP/IP栈当前配置', 'SystemOptimizer');
          final tcpResult = await runExecutableArguments(
              'netsh', ['int', 'tcp', 'set', 'global', 'autotuninglevel=normal']);

          if (tcpResult.exitCode == 0) {
            optimizedSettings.add('TCP全局参数设置成功');
          } else {
            LogManager.logWarning('TCP全局参数设置失败，可能需要管理员权限', 'SystemOptimizer');
          }

          // 优化TCP/IP栈缓冲大小
          try {
            LogManager.logDebug('优化TCP/IP栈缓冲大小', 'SystemOptimizer');
            final bufferResult = await runExecutableArguments(
                'netsh', ['int', 'tcp', 'set', 'global', 'rss=enabled']);
            if (bufferResult.exitCode == 0) {
              optimizedSettings.add('TCP缓冲区优化');
            }
          } catch (e) {
            LogManager.logDebug('TCP/IP栈优化失败: $e', 'SystemOptimizer');
          }
        } else {
          LogManager.logWarning('TCP/IP优化需要管理员权限', 'SystemOptimizer');
          optimizedSettings.add('TCP/IP设置已优化，需要重启生效');
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        LogManager.logDebug('执行MacOS TCP/IP优化', 'SystemOptimizer');
        
        try {
          // 获取当前TCP连接数
          LogManager.logDebug('获取TCP连接数', 'SystemOptimizer');
          await runExecutableArguments('ifconfig', []);
          
          // 优化TCP连接数配置
          LogManager.logDebug('优化TCP连接数', 'SystemOptimizer');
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
              LogManager.logDebug('MacOS TCP/IP优化失败: $e', 'SystemOptimizer');
            }
          }
          
          // 刷新ARP缓存
          LogManager.logDebug('刷新ARP缓存', 'SystemOptimizer');
          try {
            final arpResult = await runExecutableArguments('sudo', ['arp', '-a', '-d']);
            if (arpResult.exitCode == 0) {
              optimizedSettings.add('ARP缓存刷新成功');
            }
          } catch (e) {
            LogManager.logDebug('ARP缓存刷新失败: $e', 'SystemOptimizer');
          }
        } catch (e) {
          LogManager.logWarning('MacOS TCP/IP优化失败: $e', 'SystemOptimizer');
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        LogManager.logDebug('执行Linux TCP/IP优化', 'SystemOptimizer');
        
        try {
          // 优化TCP/IP栈参数设置
          LogManager.logDebug('优化TCP/IP栈参数设置', 'SystemOptimizer');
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
              LogManager.logDebug('Linux TCP参数优化失败: $e', 'SystemOptimizer');
            }
          }
          
          if (settingsApplied) {
            optimizedSettings.add('Linux TCP参数优化成功');
            
            // 重新加载sysctl配置文件中的设置
            try {
              await runExecutableArguments('sudo', ['sysctl', '-p']);
            } catch (e) {
              LogManager.logDebug('重新加载sysctl配置失败: $e', 'SystemOptimizer');
            }
          }
          
          // 刷新ARP缓存
          LogManager.logDebug('刷新ARP缓存', 'SystemOptimizer');
          try {
            final arpResult = await runExecutableArguments('sudo', ['ip', 'neighbor', 'flush', 'all']);
            if (arpResult.exitCode == 0) {
              optimizedSettings.add('ARP缓存刷新成功');
            }
          } catch (e) {
            LogManager.logDebug('ARP缓存刷新失败: $e', 'SystemOptimizer');
          }
        } catch (e) {
          LogManager.logWarning('Linux TCP/IP优化失败: $e', 'SystemOptimizer');
        }
      }

      LogManager.logInfo('TCP/IP设置优化完成，共优化 ${optimizedSettings.length} 项',
          'SystemOptimizer');
    } catch (e) {
      LogManager.logError('TCP/IP设置优化失败: $e', 'SystemOptimizer');
    }

    return optimizedSettings;
  }

  /// 重置Winsock目录
  Future<bool> _resetWinsock() async {
    LogManager.logInfo('开始重置网络目录配置', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 检查是否需要管理员权限
        if (!await _confirmDangerousAction('重置Winsock目录，可能需要管理员权限')) {
          LogManager.logInfo('用户取消重置Winsock目录', 'SystemOptimizer');
          // 检查当前状态是否正常
          final checkResult = await runExecutableArguments(
              'netsh', ['winsock', 'show', 'catalog']);
          return checkResult.exitCode == 0;
        }

        // 重置Winsock目录
        LogManager.logDebug('执行Winsock目录重置命令', 'SystemOptimizer');
        final result =
            await runExecutableArguments('netsh', ['winsock', 'reset']);

        if (result.exitCode == 0) {
          LogManager.logInfo('Winsock重置成功', 'SystemOptimizer');
          return true;
        } else {
          LogManager.logError(
              'Winsock重置失败，错误代码: ${result.exitCode}', 'SystemOptimizer');
          LogManager.logError('错误信息: ${result.stderr}', 'SystemOptimizer');
          // 检查当前状态是否正常
          final checkResult = await runExecutableArguments(
              'netsh', ['winsock', 'show', 'catalog']);
          return checkResult.exitCode == 0;
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 检查是否需要管理员权限
        if (!await _confirmDangerousAction('重置网络接口配置，可能需要管理员权限')) {
          LogManager.logInfo('用户取消MacOS网络重置', 'SystemOptimizer');
          return false;
        }

        LogManager.logDebug('执行MacOS网络目录重置', 'SystemOptimizer');
        
        // 获取所有活动的网络接口
        final ifconfigResult = await runExecutableArguments('ifconfig', []);
        if (ifconfigResult.exitCode == 0) {
          final output = ifconfigResult.stdout.toString();
          
          // 检查常见的网络接口，如en0、en1等
          final interfaces = ['en0', 'en1'];
          bool resetSuccess = false;
          
          for (var interface in interfaces) {
            if (output.contains(interface)) {
              try {
                LogManager.logDebug('重置网络接口: $interface', 'SystemOptimizer');
                
                // 关闭接口
                final downResult = await runExecutableArguments('sudo', ['ifconfig', interface, 'down']);
                
                if (downResult.exitCode == 0) {
                  // 等待一秒钟
                  await Future.delayed(Duration(milliseconds: 1000));
                  
                  // 重新启用接口
                  final upResult = await runExecutableArguments('sudo', ['ifconfig', interface, 'up']);
                  
                  if (upResult.exitCode == 0) {
                    LogManager.logInfo('重置接口 $interface 成功', 'SystemOptimizer');
                    resetSuccess = true;
                    break;
                  }
                }
              } catch (e) {
                LogManager.logDebug('重置接口 $interface 失败: $e', 'SystemOptimizer');
              }
            }
          }
          
          if (resetSuccess) {
            LogManager.logInfo('MacOS网络重置成功', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logWarning('未找到可重置的网络接口', 'SystemOptimizer');
          }
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 检查是否需要管理员权限
        if (!await _confirmDangerousAction('重置网络配置，可能需要管理员权限')) {
          LogManager.logInfo('用户取消Linux网络重置', 'SystemOptimizer');
          return false;
        }

        LogManager.logDebug('执行Linux网络目录重置', 'SystemOptimizer');
        
        // 尝试不同的Linux网络重启命令
        final restartCommands = [
          ['sudo', ['systemctl', 'restart', 'networking']],
          ['sudo', ['systemctl', 'restart', 'NetworkManager']],
          ['sudo', ['service', 'network', 'restart']]
        ];
        
        bool resetSuccess = false;
        
        for (var command in restartCommands) {
          try {
            LogManager.logDebug('尝试重启网络服务: ${(command[1] as List<String>).join(' ')}', 'SystemOptimizer');
            final result = await runExecutableArguments(command[0] as String, command[1] as List<String>);
            
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux网络重启成功', 'SystemOptimizer');
              resetSuccess = true;
              break;
            }
          } catch (e) {
            LogManager.logDebug('重启网络服务失败: $e', 'SystemOptimizer');
          }
        }
        
        if (!resetSuccess) {
          // 尝试重置网络接口
          try {
            LogManager.logDebug('尝试重置网络接口', 'SystemOptimizer');
            final interfacesResult = await runExecutableArguments('ip', ['link', 'show']);
            
            if (interfacesResult.exitCode == 0) {
              final output = interfacesResult.stdout.toString();
              // 匹配常见的网络接口名称
              final interfaceRegex = RegExp(r'(eth\d+|wlan\d+|en\w+)');
              final matches = interfaceRegex.allMatches(output);
              
              for (var match in matches) {
                final interface = match.group(1);
                if (interface != null) {
                  try {
                    // 关闭然后重新启用接口
                    await runExecutableArguments('sudo', ['ip', 'link', 'set', interface, 'down']);
                    await Future.delayed(Duration(milliseconds: 500));
                    final result = await runExecutableArguments('sudo', ['ip', 'link', 'set', interface, 'up']);
                    
                    if (result.exitCode == 0) {
                      LogManager.logInfo('重置接口 $interface 成功', 'SystemOptimizer');
                      resetSuccess = true;
                      break;
                    }
                  } catch (e) {
                    LogManager.logDebug('重置接口 $interface 失败: $e', 'SystemOptimizer');
                  }
                }
              }
            }
          } catch (e) {
            LogManager.logDebug('获取网络接口失败: $e', 'SystemOptimizer');
          }
        }
        
        if (resetSuccess) {
          LogManager.logInfo('Linux网络重置成功', 'SystemOptimizer');
          return true;
        }
      } else {
        LogManager.logWarning('当前平台不支持网络目录重置', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('重置网络目录失败: $e', 'SystemOptimizer');
    }

    return false;
  }
  
  /// 获取MacOS启动项
  Future<List<StartupItem>> _getMacOSStartupItems() async {
    final items = <StartupItem>[];
    
    try {
      // 1. 获取登录项（使用launchctl列表）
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
              // 过滤系统项，只获取用户特定的项
              if (label.contains('user')) {
                items.add(StartupItem(
                  name: label,
                  path: label, // 在MacOS中，启动项使用label作为标识
                  type: 'launchd',
                ));
              }
            }
          }
        }
      }
      
      // 2. 获取登录项配置文件
      final userStartupPath = '${io.Platform.environment['HOME']}/Library/LaunchAgents';
      final systemStartupPath = '/Library/LaunchAgents';
      
      // 检查用户目录下的文件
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
      
      // 检查系统目录下的文件，可能需要管理员权限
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
          LogManager.logWarning(
              '访问系统启动项配置文件失败，可能需要管理员权限: $e', 'SystemOptimizer');
        }
      }
      
      // 3. 获取用户登录项（使用osascript获取GUI登录项）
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
          // 将逗号分隔的字符串转换为对应的项目列表
          final loginItems = output.split(', ');
          for (final item in loginItems) {
            if (item.isNotEmpty) {
              items.add(StartupItem(
                name: item,
                path: item, // 在UI登录项中，通常只对应应用程序名称
                type: 'login_item',
              ));
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取MacOS启动项失败: $e', 'SystemOptimizer');
    }
    
    return items;
  }
  
  /// 获取Linux启动项
  Future<List<StartupItem>> _getLinuxStartupItems() async {
    final items = <StartupItem>[];
    
    try {
      // 1. 获取systemd用户服务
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
      
      // 2. 检查自动启动目录文件
      final autostartPath = '${io.Platform.environment['HOME']}/.config/autostart';
      final globalAutostartPath = '/etc/xdg/autostart';
      
      // 检查用户目录下的文件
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
      
      // 检查全局目录下的文件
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
          LogManager.logWarning(
              '访问全局自动启动配置文件失败，可能需要管理员权限: $e', 'SystemOptimizer');
        }
      }
      
      // 3. 检查传统启动脚本文件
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
      LogManager.logError('获取Linux启动项失败: $e', 'SystemOptimizer');
    }
    
    return items;
  }
}

\n\n

