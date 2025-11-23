/// 文件名: systemOptimizer.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 系统优化模块，负责执行内存优化、启动项优化、服务优化等系统优化任务

import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:process_run/process_run.dart';
import 'log.LogManager.dart' as log;
import 'processManager.dart' as process_manager;
import 'systemCleanup.dart' show OperationCanceledError, BrowserType, BrowserDataType;
import 'processManager.dart' as process;
import 'systemCleanup.dart' as cleanup;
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

// 系统服务信息�?class ServiceInfo {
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

// 磁盘清理结果�?class DiskCleanupResult {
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

// 网络优化结果�?class NetworkOptimizationResult {
  final bool success;
  final List<String> optimizedSettings;
  final List<String> failedSettings;

  NetworkOptimizationResult({
    required this.success,
    this.optimizedSettings = const [],
    this.failedSettings = const [],
  });
}

// CPU优化结果�?class CpuOptimizationResult {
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
///
/// 负责执行各种系统优化任务，包括内存优化、启动项优化、服务优化�?/// 磁盘清理、网络优化和CPU优化等。支持取消操作和进度跟踪�?class SystemOptimizer {
  late process_manager.ProcessManager _memoryCleaner;
  late process_manager.ProcessManager _processManager;
  bool _operationCanceled = false;
  bool? _cancelToken;

  /// 构造函�?  SystemOptimizer() {
    log.log.LogManager.logInfo('系统优化器初始化开�?, 'SystemOptimizer');
    // 初始化优化所需的异步工�?    _memoryCleaner = process_manager.ProcessManager();
    _processManager = process_manager.ProcessManager();
  }

  /// 取消当前正在执行的优化操�?  void cancelOperation() {
    _operationCanceled = true;
    log.log.LogManager.logInfo('优化操作已被取消', 'SystemOptimizer');
  }

  /// 重置取消状�?  void resetCanceledState() {
    _operationCanceled = false;
  }

  /// 检查是否已取消，如果已取消则抛出OperationCanceledError
  void _checkIfCanceled() {
    if (_operationCanceled) {
      throw Exception('操作已取�?);
    }
  }

  /// 执行系统优化
  Future<bool> performOptimizationAsync() async {
    log.log.LogManager.logInfo('开始执行系统优�?, 'SystemOptimizer');
    resetCanceledState(); // 重置取消状�?
    try {
      // 使用配置来决定执行哪些优化任�?      final configManager = ConfigManager();
      await configManager.initialize('SysMaster-Pro');
      final config = configManager.config;

      // 记录优化前的系统状�?      await _logSystemState('优化�?);
      _checkIfCanceled();

      // 执行选定的优化任�?      final tasks = <String>[];

      // 1. 内存优化
      if (config.memoryOptimizationEnabled) {
        tasks.add('内存优化');
        await _optimizeMemory(config);
        _checkIfCanceled();
      }

      // 2. 启动项优�?      if (config.startupOptimizationEnabled) {
        tasks.add('启动项优�?);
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
          log.log.LogManager.logInfo(
              '磁盘清理完成，清�?{diskResult.cleanedFiles}个文�? 释放${diskResult.freedSpaceMB}MB'
              , 'SystemOptimizer');
        } else {
          log.log.LogManager.logWarning('磁盘清理部分失败，已清理${diskResult.cleanedFiles}个文�?, 'SystemOptimizer');
        }
      }

      // 5. 网络设置优化
      if (config.networkOptimizationEnabled) {
        tasks.add('网络优化');
        final networkResult = await _optimizeNetwork(config);
        _checkIfCanceled();
        if (networkResult.success) {
          log.log.LogManager.logInfo(
              '网络优化完成�?{networkResult.optimizedSettings.length}个设置已优化', 'SystemOptimizer');
        } else {
          log.log.LogManager.logWarning(
              '网络优化部分失败，成�? ${networkResult.optimizedSettings.length}�? 失败: ${networkResult.failedSettings.length}�?, 'SystemOptimizer');
        }
      }

      // 6. CPU优化
      if (config.cpuOptimizationEnabled) {
        tasks.add('CPU优化');
        final cpuResult = await _optimizeCPU(config);
        _checkIfCanceled();
        if (cpuResult.success) {
          log.log.LogManager.logInfo(
              'CPU优化完成，已优化${cpuResult.optimizedProcesses}个高CPU使用率进�?, 'SystemOptimizer');
        } else {
          log.log.LogManager.logWarning(
              'CPU优化部分失败�?{cpuResult.failedProcesses.length}个进程优化失�?, 'SystemOptimizer');
        }
      }

      // 记录优化后的系统状�?      await _logSystemState('优化�?);

      log.LogManager.logInfo(
          '系统优化完成，执行任�? ${tasks.join(', ')}', 'SystemOptimizer');
      return true;
    } catch (e) {
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('系统优化已取�?, 'SystemOptimizer');
        return false;
      }
      log.LogManager.logError('系统优化执行失败: $e', 'SystemOptimizer');
      return false;
    } finally {
      resetCanceledState(); // 清理后重置取消状�?    }
  }

  /// 执行特定的优化任�?  /// [taskName] 任务名称: memory, startup, services, disk, network, cpu
  Future<bool> performSpecificOptimization(String taskName) async {
    log.LogManager.logInfo('开始执行特定优化任�? $taskName', 'SystemOptimizer');
    resetCanceledState(); // 重置取消状�?
    try {
      final configManager = ConfigManager();
      await configManager.initialize('SysMaster-Pro');
      final config = configManager.config;

      // 根据任务名称执行对应的优�?      switch (taskName) {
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
          log.LogManager.logWarning('未知的优化任�? $taskName', 'SystemOptimizer');
          return false;
      }

      _checkIfCanceled();
      log.LogManager.logInfo('特定优化任务完成: $taskName', 'SystemOptimizer');
      return true;
    } catch (e) {
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('优化任务已取�? $taskName', 'SystemOptimizer');
        return false;
      }
      log.LogManager.logError('执行优化任务失败: $taskName, 错误: $e', 'SystemOptimizer');
      return false;
    } finally {
      resetCanceledState();
    }
  }

  /// 执行CPU优化
  /// 根据CPU使用率和配置的阈值，优化高CPU使用率的进程
  Future<CpuOptimizationResult> _optimizeCPU(AppConfig config) async {
    log.LogManager.logInfo('开始执行CPU优化', 'SystemOptimizer');
    int optimizedCount = 0;
    final List<String> failedProcesses = [];

    try {
      // 获取当前CPU使用�?      final currentCpuUsage = await SystemMonitorUtil.getCpuUsage();
      log.LogManager.logInfo('当前CPU使用�? ${currentCpuUsage.toStringAsFixed(1)}%', 'SystemOptimizer');

      // 获取性能配置
      final performanceConfig = config.performanceConfig;
      final cpuWarningThreshold = performanceConfig.cpuWarningThreshold;

      // 只有当CPU使用率超过警告阈值时才进行优�?      if (currentCpuUsage >= cpuWarningThreshold) {
        log.LogManager.logInfo('CPU使用率超过警告阈�?$cpuWarningThreshold%)，开始优化高CPU使用率进�?, 'SystemOptimizer');

        // 使用正确的方法获取运行中的进程列�?        final processes = await _processManager.getRunningProcesses();

        // 筛选出高CPU使用率的进程（超过警告阈值的一半）
        final threshold = cpuWarningThreshold * 0.5; // 使用警告阈值的一半作为高CPU进程标准
        final highCpuProcesses = processes
            .where((process) => process.cpuUsagePercent > threshold)
            .toList();

        // 按CPU使用率降序排序，优先处理占用高的进程
        highCpuProcesses.sort((a, b) => b.cpuUsagePercent.compareTo(a.cpuUsagePercent));

        log.LogManager.logInfo('发现${highCpuProcesses.length}个高CPU使用率进�?, 'SystemOptimizer');

        // 对每个高CPU使用率进程尝试优�?        for (final process in highCpuProcesses) {
          _checkIfCanceled();

          try {
            // 跳过系统关键进程
            if (await _isCriticalProcess(process.processId, process.name)) {
              continue;
            }

            // 根据CPU模式执行不同的优化策�?            switch (performanceConfig.cpuMode) {
              case 'balanced':
                // 平衡模式：调整进程优先级
                if (await _adjustProcessPriority(process.processId, 'below_normal')) {
                  log.LogManager.logInfo('已降低进程优先级: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                  optimizedCount++;
                }
                break;
              case 'performance':
                // 性能模式：对非常高CPU使用率的非必要进程考虑终止
                if (process.cpuUsagePercent > 70.0 && !await _isEssentialProcess(process.name)) {
                  if (await _terminateNonEssentialProcess(process.processId)) {
                    log.LogManager.logInfo('已终止非必要高CPU进程: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                    optimizedCount++;
                  }
                } else {
                  // 对于中等CPU使用率的进程，降低优先级
                  if (await _adjustProcessPriority(process.processId, 'below_normal')) {
                    log.LogManager.logInfo('已降低进程优先级: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                    optimizedCount++;
                  }
                }
                break;
              case 'energy_saving':
                // 节能模式：降低所有非关键进程优先�?                if (await _adjustProcessPriority(process.processId, 'low')) {
                  log.LogManager.logInfo('已降低进程优先级: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                  optimizedCount++;
                }
                break;
              case 'aggressive':
                // 激进模式：对高CPU使用率进程采取更强硬措施
                if (process.cpuUsagePercent > 80.0) {
                  // 对于极高CPU使用率的进程，直接终�?                  if (!await _isEssentialProcess(process.name)) {
                    if (await _terminateNonEssentialProcess(process.processId)) {
                      log.LogManager.logInfo('已终止高CPU进程: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                      optimizedCount++;
                    }
                  }
                } else {
                  // 降低优先�?                  if (await _adjustProcessPriority(process.processId, 'idle')) {
                    log.LogManager.logInfo('已将进程设为空闲优先�? ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                    optimizedCount++;
                  }
                }
                break;
              default:
                // 默认使用平衡模式
                if (await _adjustProcessPriority(process.processId, 'below_normal')) {
                  log.LogManager.logInfo('已降低进程优先级: ${process.name} (PID: ${process.processId})', 'SystemOptimizer');
                  optimizedCount++;
                }
            }
          } catch (e) {
            log.LogManager.logError('优化进程失败: ${process.name} (PID: ${process.processId}), 错误: $e', 'SystemOptimizer');
            failedProcesses.add('${process.name} (PID: ${process.processId})');
          }
        }

        // 清理系统临时文件以释放资�?        await _cleanSystemTempFiles();

        // 刷新系统缓存
        await _flushSystemCache();
      } else {
        log.LogManager.logInfo('CPU使用率正常，无需优化', 'SystemOptimizer');
      }

      return CpuOptimizationResult(
        success: failedProcesses.isEmpty,
        optimizedProcesses: optimizedCount,
        failedProcesses: failedProcesses,
      );
    } catch (e) {
      log.LogManager.logError('CPU优化失败: $e', 'SystemOptimizer');
      return CpuOptimizationResult(
        success: false,
        optimizedProcesses: optimizedCount,
        failedProcesses: failedProcesses,
      );
    }
  }

  /// 调整进程优先�?  Future<bool> _adjustProcessPriority(int pid, String priority) async {
    try {
      // 检查进程是否运�?      if (!await _processManager.isProcessRunning(pid)) {
        log.LogManager.logWarning('进程不存�? $pid', 'SystemOptimizer');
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

      // 使用ProcessManager设置进程优先�?      return await _processManager.setProcessPriority(pid, targetPriority);
    } catch (e) {
      log.LogManager.logError('调整进程优先级失�? PID=$pid, 错误: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 终止非必要进�?  Future<bool> _terminateNonEssentialProcess(int pid) async {
    try {
      // 检查是否为系统关键进程
      if (await _isCriticalProcess(pid, '')) {
        log.LogManager.logWarning('不能终止系统关键进程: $pid', 'SystemOptimizer');
        return false;
      }

      // 使用ProcessManager强制终止进程
      final result = await _processManager.forceTerminateProcess(pid);
      log.LogManager.logInfo('尝试终止进程: PID=$pid, 结果: $result', 'SystemOptimizer');
      return result;
    } catch (e) {
      log.LogManager.logError('终止进程失败: PID=$pid, 错误: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 检查是否为系统进程
  Future<bool> _isSystemProcess(int pid) async {
    try {
      // 基本判断：PID小于1000的通常是系统进�?      if (pid < 1000) {
        return true;
      }

      // 使用ProcessManager获取进程详细信息进行更准确判�?      final processInfo = await _processManager.getProcessInfo(pid);
      if (processInfo != null) {
        // 检查进程是否以系统用户运行
        if (processInfo.username?.toLowerCase().contains('system') ?? false) {
          return true;
        }

        // 检查进程路径是否在系统目录�?        if (processInfo.path != null) {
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
      log.LogManager.logError('判断系统进程失败: PID=$pid, 错误: $e', 'SystemOptimizer');
      // 出错时使用基本判�?      return pid < 1000;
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
      log.LogManager.logDebug('识别到必要进�? $baseName', 'SystemOptimizer');
    }

    return isEssential;
  }

  /// 检查是否为关键进程
  Future<bool> _isCriticalProcess(int pid, String processName) async {
    // 关键进程包括系统进程和必要进�?    return await _isSystemProcess(pid) || await _isEssentialProcess(processName);
  }

  /// 清理系统临时文件
  Future<void> _cleanSystemTempFiles() async {
    try {
      log.LogManager.logInfo('开始清理系统临时文�?, 'SystemOptimizer');

      if (io.Platform.isWindows) {
        // 清理Windows临时文件�?        final tempDir = io.Directory('${io.Platform.environment['TEMP']}');
        if (await tempDir.exists()) {
          final result = await _deleteDirectoryContentsWithStats(tempDir);
          log.LogManager.logInfo('Windows临时文件清理完成: ${result['files']} 个文�? ${result['spaceMB']}MB', 'SystemOptimizer');
        }
      } else if (io.Platform.isLinux) {
        // 清理Linux临时文件�?        final tempDir = io.Directory('/tmp');
        if (await tempDir.exists()) {
          final result = await _deleteDirectoryContentsWithStats(tempDir);
          log.LogManager.logInfo('Linux临时文件清理完成: ${result['files']} 个文�? ${result['spaceMB']}MB', 'SystemOptimizer');
        }
      }

      log.LogManager.logInfo('系统临时文件清理完成', 'SystemOptimizer');
    } catch (e) {
      log.LogManager.logError('清理系统临时文件失败: $e', 'SystemOptimizer');
    }
  }

  /// 刷新系统缓存
  Future<void> _flushSystemCache() async {
    try {
      log.LogManager.logInfo('开始刷新系统缓�?, 'SystemOptimizer');

      if (io.Platform.isWindows) {
        // Windows上刷新缓�?        await io.Process.run('ipconfig', ['/flushdns']);
        log.LogManager.logInfo('DNS缓存已刷�?, 'SystemOptimizer');
      } else if (io.Platform.isLinux) {
        // Linux上刷新缓�?        await io.Process.run('sync', []);
        await io.Process.run('echo', ['3'], runInShell: true);
        log.LogManager.logInfo('系统缓存已刷�?, 'SystemOptimizer');
      }
    } catch (e) {
      log.LogManager.logError('刷新系统缓存失败: $e', 'SystemOptimizer');
    }
  }


  /// 记录系统状�?  Future<void> _logSystemState(String prefix) async {
    try {
      final memoryUsage = await _getCurrentMemoryUsage();
      final diskSpace = await _getCurrentDiskSpace();
      final runningProcesses = await _processManager.getRunningProcesses();

      log.LogManager.logInfo(
          '''$prefix 系统状�?\n'''
              '''内存使用: ${memoryUsage['used']}MB/${memoryUsage['total']}MB\n'''
              '''磁盘空间: ${diskSpace['used']}GB/${diskSpace['total']}GB\n'''
              '''运行进程�? ${runningProcesses.length}''',
          'SystemOptimizer');
    } catch (e) {
      log.LogManager.logError('记录系统状态失�? $e', 'SystemOptimizer');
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
            // 页面大小通常�?KB
            final pageSize = 4096;

            // 获取页面数量信息
            final freePagesMatch = RegExp(r'Pages free:\s+(\d+)').firstMatch(output);
            final activePagesMatch = RegExp(r'Pages active:\s+(\d+)').firstMatch(output);
            final inactivePagesMatch = RegExp(r'Pages inactive:\s+(\d+)').firstMatch(output);
            final wiredPagesMatch = RegExp(r'Pages wired down:\s+(\d+)').firstMatch(output);

            if (freePagesMatch != null) {
              final freePages = int.parse(freePagesMatch.group(1)!);
              int totalPages = freePages;

              // 计算总页面数�?              if (activePagesMatch != null) totalPages += int.parse(activePagesMatch.group(1)!);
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

    // 返回默认�?    return {'total': 0, 'free': 0, 'used': 0};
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
            // 跳过标题�?            if (!line.startsWith('/')) continue;

            final parts = line.split(RegExp(r'\s+'));
            // 通过df -h输出格式: 文件系统 大小 已用 可用 使用% 挂载�?            // 注意：我们关注挂载点�?/'的根目录
            if (parts.length >= 6 && parts[parts.length-1] == '/') {
              // 解析不同单位的大小字符串，并转换为GB
              // 注意：这里我们只处理根目录，实际使用中可能需要处理其他目�?              final totalStr = parts[1];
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
      log.LogManager.logError('获取磁盘空间使用情况失败: $e', 'SystemOptimizer');
    }

    // 返回默认�?    return {'total': 0, 'free': 0, 'used': 0};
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
        // 假设单位是字�?        return double.parse(sizeStr) / (1024 * 1024 * 1024);
      }
    } catch (e) {
      log.LogManager.logError('解析大小字符串失�? $e', 'SystemOptimizer');
      return null;
    }
  }

  /// 优化内存
  Future<void> _optimizeMemory(AppConfig config) async {
    log.LogManager.logInfo('开始内存优�?, 'SystemOptimizer');

    try {
      // 从配置中获取内存清理级别和类型，映射到MemoryCleaner需要的格式
      final appLevel = config.memoryCleanLevel;
      final appCleanupTypes = config.memoryCleanupTypes;

      // 映射到MemoryCleaner的枚举�?      final level = _mapToMemoryCleanerLevel(appLevel);
      final cleanupTypes = _mapToMemoryCleanerTypes(appCleanupTypes, appLevel);

      log.LogManager.logDebug('使用内存清理级别: $level', 'SystemOptimizer');
      log.LogManager.logDebug(
          '使用内存清理类型: ${cleanupTypes.map((t) => t.toString().split('.').last).join(', ')}',
          'SystemOptimizer');

      // 执行内存清理
      final result = await _memoryCleaner.cleanMemoryAsync(level, cleanupTypes);
      log.LogManager.logInfo(
          '内存优化完成，释放了 ${result.freedMemoryMB}MB', 'SystemOptimizer');
    } catch (e) {
      log.LogManager.logError('内存优化失败: $e', 'SystemOptimizer');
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

    // 处理默认的清理类�?    result.addAll([
      process_manager.CleanupType.fileSystemCache,
      process_manager.CleanupType.systemServicesCache,
      process_manager.CleanupType.tempFiles,
    ]);

    // 根据清理级别添加额外的类�?    if (level.toString() != 'MemoryCleanLevel.light') {
      result.add(process_manager.CleanupType.processWorkingSet);
    }

    if (level.toString() == 'MemoryCleanLevel.aggressive') {
      result.add(process_manager.CleanupType.pageFile);
    }

    // 根据用户选择的特定类型添加清理项�?    if (types.contains('temporaryFiles')) {
      result.add(process_manager.CleanupType.tempFiles);
    }
    if (types.contains('cacheFiles')) {
      result.add(process_manager.CleanupType.fileSystemCache);
    }
    if (types.contains('memory')) {
      result.add(process_manager.CleanupType.processWorkingSet);
    }
    // 确保我们不会添加重复的�?
    return result;
  }

  /// 优化启动�?  Future<void> _optimizeStartup(AppConfig config) async {
    log.LogManager.logInfo('开始启动项优化', 'SystemOptimizer');

    try {
      if (!kIsWeb) {
        _checkIfCanceled();
        if (io.Platform.isWindows) {
          // Windows平台优化
          // 获取配置中的启动项例外列�?          final exceptions = config.startupExceptions;
          log.LogManager.logDebug(
              '启动项优化例外列�? ${exceptions.join(', ')}', 'SystemOptimizer');
          _checkIfCanceled();

          // 优化注册表启动项
          await _optimizeRegistryStartup(exceptions);
          _checkIfCanceled();

          // 优化计划任务启动�?          await _optimizeTaskSchedulerStartup(exceptions);
          _checkIfCanceled();

          // 优化启动文件�?          await _optimizeStartupFolder(exceptions);
        } else if (io.Platform.isMacOS) {
          // MacOS平台优化
          await _optimizeMacOSStartup();
        } else if (io.Platform.isLinux) {
          // Linux平台优化
          await _optimizeLinuxStartup();
        } else {
          // 其他平台暂不支持启动项优�?          log.LogManager.logWarning('当前平台暂不支持启动项优化功�?, 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('启动项优化失�? $e', 'SystemOptimizer');
    }
  }

  /// 优化MacOS启动�?  Future<void> _optimizeMacOSStartup() async {
    try {
      log.LogManager.logInfo('开始优化MacOS启动�?..', 'SystemOptimizer');

      // 获取当前系统启动�?      final startupItems = await _getMacOSStartupItems();

      log.LogManager.logInfo(
          '发现 ${startupItems.length} 个MacOS启动�?,
          'SystemOptimizer');

      // 为了提高用户体验，我们不会自动优化所有启动项
      // 这里提供实际的优化逻辑，但在实际应用中应该让用户选择要优化的项目
      int optimizedCount = 0;

      for (final item in startupItems) {
        _checkIfCanceled();

        log.LogManager.logInfo(
            '准备优化启动�? ${item.name} (类型: ${item.type})',
            'SystemOptimizer');

        bool success = false;

        // 根据不同类型的启动项执行不同的优化操�?        switch (item.type) {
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
          log.LogManager.logInfo(
              '成功优化启动�? ${item.name}',
              'SystemOptimizer');
        } else {
          log.LogManager.logWarning(
              '启动项优化失�? ${item.name}',
              'SystemOptimizer');
        }

        // 添加延迟以提高用户体�?        await Future.delayed(const Duration(milliseconds: 100));
      }

      log.LogManager.logInfo(
          'MacOS启动项优化完成，成功优化�?$optimizedCount 个启动项�?,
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

      // 使用launchctl unload命令禁用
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

      // 构建备份文件路径
      final fileName = plistPath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';

      // 准备文件对象用于复制
      final sourceFile = io.File(plistPath);
      final backupFile = io.File(backupPath);

      // 如果源文件存�?      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);

        // 重命名原始文件以禁用
        await sourceFile.rename('${sourceFile.path}.disabled');
        log.LogManager.logInfo('成功备份并禁用plist文件: $plistPath', 'SystemOptimizer');
        return true;
      }

      return false;
    } catch (e) {
      log.LogManager.logError('备份并禁用plist文件失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 禁用MacOS登录�?  Future<bool> _disableMacOSLoginItem(String itemName) async {
    try {
      log.LogManager.logDebug('禁用MacOS登录�? $itemName', 'SystemOptimizer');

      // 使用AppleScript禁用登录�?      final result = await runExecutableArguments(
        'osascript',
        [
          '-e',
          'tell application "System Events" to delete login item "$itemName"'
        ]
      );

      return result.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('禁用MacOS登录项失�? $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 优化Linux启动�?  Future<void> _optimizeLinuxStartup() async {
    try {
      log.LogManager.logInfo('开始优化Linux启动�?..', 'SystemOptimizer');

      // 获取当前系统启动�?      final startupItems = await _getLinuxStartupItems();

      log.LogManager.logInfo(
          '发现 ${startupItems.length} 个Linux启动�?,
          'SystemOptimizer');

      // 为了提高用户体验，我们不会自动优化所有启动项
      // 这里提供实际的优化逻辑，但在实际应用中应该让用户选择要优化的项目
      int optimizedCount = 0;

      for (final item in startupItems) {
        _checkIfCanceled();

        log.LogManager.logInfo(
            '准备优化启动�? ${item.name} (类型: ${item.type})',
            'SystemOptimizer');

        bool success = false;

        // 根据不同类型的启动项执行不同的优化操�?        switch (item.type) {
          case 'systemd_service':
            // 对于systemd服务，我们禁用它
            success = await _disableLinuxSystemdService(item.name);
            break;
          case 'desktop':
            // 对于.desktop文件，移动到备份目录
            success = await _backupAndDisableDesktopFile(item.path);
            break;
          case 'script':
            // 对于启动脚本，将其重命名以阻止执行或移动到备份目�?            success = await _disableLinuxStartupScript(item.path);
            break;
        }

        if (success) {
          optimizedCount++;
          log.LogManager.logInfo(
              '成功优化启动�? ${item.name}',
              'SystemOptimizer');
        } else {
          log.LogManager.logWarning(
              '启动项优化失�? ${item.name}',
              'SystemOptimizer');
        }

        // 添加延迟以提高用户体�?        await Future.delayed(const Duration(milliseconds: 100));
      }

      log.LogManager.logInfo(
          'Linux启动项优化完成，成功优化�?$optimizedCount 个启动项�?,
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

      // 首先使用--user选项尝试禁用用户服务
      final result = await runExecutableArguments(
          'systemctl',
          ['--user', 'disable', serviceName]
      );

      if (result.exitCode == 0) {
        log.LogManager.logInfo('成功禁用systemd用户服务: $serviceName', 'SystemOptimizer');
        return true;
      } else {
        // 如果失败，尝试使用sudo禁用系统服务（需要管理员权限�?        log.LogManager.logDebug('尝试使用sudo禁用系统服务: $serviceName', 'SystemOptimizer');
        final sudoResult = await runExecutableArguments(
            'sudo',
            ['systemctl', 'disable', serviceName]
        );

        if (sudoResult.exitCode == 0) {
          log.LogManager.logInfo('成功使用sudo禁用系统服务: $serviceName', 'SystemOptimizer');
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

      // 构建备份文件路径
      final fileName = desktopFilePath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';

      // 准备文件对象用于复制
      final sourceFile = io.File(desktopFilePath);
      final backupFile = io.File(backupPath);

      // 如果源文件存�?      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);

        // 读取文件内容，修改自动启动设�?        final content = await sourceFile.readAsString();
        final modifiedContent = content.replaceAll(
            'X-GNOME-Autostart-enabled=true',
            'X-GNOME-Autostart-enabled=false'
        );

        // 确保修改已应�?       if (!modifiedContent.contains('X-GNOME-Autostart-enabled=false')) {
          await sourceFile.writeAsString('$modifiedContent\nX-GNOME-Autostart-enabled=false\n');
        } else {
          await sourceFile.writeAsString(modifiedContent);
        }

        log.LogManager.logInfo('成功备份并禁�?desktop文件: $desktopFilePath', 'SystemOptimizer');
        return true;
      }

      return false;
    } catch (e) {
      log.LogManager.logError('备份并禁�?desktop文件失败: $e', 'SystemOptimizer');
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

      // 构建备份文件路径
      final fileName = scriptPath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';

      // 准备文件对象用于复制
      final sourceFile = io.File(scriptPath);
      final backupFile = io.File(backupPath);

      // 如果源文件存�?      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);

        // 移除执行权限以防止脚本运�?        final chmodResult = await runExecutableArguments(
            'chmod',
            ['-x', scriptPath]
        );

        if (chmodResult.exitCode == 0) {
          log.LogManager.logInfo('成功移除脚本执行权限: $scriptPath', 'SystemOptimizer');
          return true;
        } else {
          // 尝试使用sudo移除执行权限
          final sudoChmodResult = await runExecutableArguments(
              'sudo',
              ['chmod', '-x', scriptPath]
          );

          if (sudoChmodResult.exitCode == 0) {
            log.LogManager.logInfo('成功使用sudo移除脚本执行权限: $scriptPath', 'SystemOptimizer');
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

  /// 获取所有系统启动项
  Future<List<StartupItem>> getAllStartupItems() async {
    log.LogManager.logInfo('获取所有系统启动项', 'SystemOptimizer');
    final startupItems = <StartupItem>[];

    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // 获取注册表启动项
          startupItems.addAll(await _getRegistryStartupItems());
          // 获取计划任务启动�?          startupItems.addAll(await _getTaskSchedulerStartupItems());
          // 获取启动文件夹项�?          startupItems.addAll(await _getStartupFolderItems());
        } else if (io.Platform.isMacOS) {
          // 获取MacOS启动�?          startupItems.addAll(await _getMacOSStartupItems());
        } else if (io.Platform.isLinux) {
          // 获取Linux启动�?          startupItems.addAll(await _getLinuxStartupItems());
        }
      }
    } catch (e) {
      log.LogManager.logError('获取系统启动项失�? $e', 'SystemOptimizer');
    }

    return startupItems;
  }

  /// 获取注册表启动项
  Future<List<StartupItem>> _getRegistryStartupItems() async {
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

        // 获取系统注册表启动项（需要管理员权限�?        final result2 = await runExecutableArguments('powershell', [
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

        // 处理每个需要优化的启动�?        for (final item in registryItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            log.LogManager.logDebug(
                '潜在可优化的注册表启动项: ${item.name} - ${item.path}', 'SystemOptimizer');

            // 实际执行优化操作 - 根据实际需求，可以选择禁用或删�?            // 本优化提供两个选项�?.备份并禁�?2.完全删除
            // 为了安全起见，我们选择备份并禁用的方式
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

  /// 备份并禁用注册表启动�?  Future<bool> _backupAndDisableRegistryStartup(String name, String rootKey) async {
    try {
      // 首先备份相应的注册表启动项，然后禁用（或删除）它
      // 以下代码使用PowerShell命令来备份注册表项到备份位置
      final backupResult = await runExecutableArguments('powershell', [
        '-Command',
        r"Copy-ItemProperty -Path '$rootKey:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '$name' -Destination 'HKCU:\Software\SysMaster\Backup\Startup' -Force -ErrorAction SilentlyContinue"
      ]);

      if (backupResult.exitCode == 0) {
        log.LogManager.logDebug('已备份启动项: $name', 'SystemOptimizer');
      }

      // 然后禁用启动项（这里选择删除�?      final disableResult = await runExecutableArguments('powershell', [
        '-Command',
        r"Rename-ItemProperty -Path '$rootKey:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '$name' -NewName 'DISABLED_$name' -Force -ErrorAction SilentlyContinue"
      ]);

      return disableResult.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('禁用注册表启动项失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取计划任务启动�?  Future<List<StartupItem>> _getTaskSchedulerStartupItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 使用PowerShell获取计划任务启动�?        final result = await runExecutableArguments('powershell', [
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
      log.LogManager.logError('获取计划任务启动项失�? $e', 'SystemOptimizer');
    }

    return items;
  }

  /// 优化计划任务启动�?  Future<void> _optimizeTaskSchedulerStartup(List<String> exceptions) async {
    log.LogManager.logDebug('优化计划任务启动�?, 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取计划任务启动�?        final taskItems = await _getTaskSchedulerStartupItems();
        _checkIfCanceled();

        // 处理每个需要优化的启动�?        for (final item in taskItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            log.LogManager.logDebug('潜在可优化的计划任务�? ${item.name} - ${item.path}', 'SystemOptimizer');

            // 实际执行优化操作 - 备份并禁用计划任�?            final disabled = await _disableScheduledTask(item.name, item.path);
            if (disabled) {
              log.LogManager.logInfo('已成功禁用计划任�? ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('优化计划任务失败: $e', 'SystemOptimizer');
    }
  }

  /// 禁用指定的计划任�?  Future<bool> _disableScheduledTask(String taskName, String taskPath) async {
    try {
      // 实际禁用指定的计划任�?      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Disable-ScheduledTask -TaskName '$taskName' -TaskPath '$taskPath' -ErrorAction Stop"
      ]);

      return result.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('禁用计划任务失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取启动文件夹项�?  Future<List<StartupItem>> _getStartupFolderItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取启动文件夹路�?        final userStartupPath =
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
            log.LogManager.logWarning(
                '访问公共启动文件夹失败，可能需要管理员权限: $e', 'SystemOptimizer');
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取启动文件夹项目失�? $e', 'SystemOptimizer');
    }

    return items;
  }

  /// 优化启动文件�?  Future<void> _optimizeStartupFolder(List<String> exceptions) async {
    log.LogManager.logDebug('优化启动文件�?, 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取启动文件夹项�?        final folderItems = await _getStartupFolderItems();
        _checkIfCanceled();

        // 处理每个需要优化的项目
        for (final item in folderItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            log.LogManager.logDebug('潜在可优化的启动文件夹项�? ${item.name} - ${item.path}',
                'SystemOptimizer');

            // 实际执行优化操作 - 移动启动文件夹项目到备份位置而非删除
            final moved = await _backupAndRemoveStartupFolderItem(item.path);
            if (moved) {
              log.LogManager.logInfo('已备份并移除启动文件夹项�? ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('启动文件夹优化失�? $e', 'SystemOptimizer');
    }
  }

  /// 备份并移除启动文件夹项目
  Future<bool> _backupAndRemoveStartupFolderItem(String itemPath) async {
    try {
      // 创建备份文件�?      final backupFolder = io.Directory(
          '${io.Platform.environment['APPDATA']}\SysMaster\Backup\Startup');
      if (!await backupFolder.exists()) {
        await backupFolder.create(recursive: true);
      }

      // 获取文件�?      final fileName = itemPath.split('\\').last;
      final backupPath = '${backupFolder.path}\\$fileName';

      // 移动文件到备份位�?      final file = io.File(itemPath);
      if (await file.exists()) {
        await file.rename(backupPath);
        log.LogManager.logDebug('备份启动项文�? $fileName', 'SystemOptimizer');
        return true;
      }
      return false;
    } catch (e) {
      log.LogManager.logError('备份并移除启动文件夹项目失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 获取MacOS系统启动�?  Future<List<ServiceInfo>> getAllServices() async {
    log.LogManager.logInfo('获取所有系统服�?, 'SystemOptimizer');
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
      log.LogManager.logError('获取系统服务失败: $e', 'SystemOptimizer');
    }

    return services;
  }

  /// 检查是否为必要的系统服�?  bool _isEssentialSystemService(String serviceName) {
    // 定义系统服务列表，这些服务不应该被优�?    final essentialServices = [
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
    log.LogManager.logInfo('开始优化系统服�?, 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 获取用户指定的服务例�?        final exceptions = config.serviceExceptions;
        log.LogManager.logDebug(
            '用户指定的服务例�? ${exceptions.join(', ')}', 'SystemOptimizer');

        // 获取所有服�?        final allServices = await getAllServices();
        _checkIfCanceled();

        // 筛选出可以优化的服务（非必要服务、不在例外列表中、启动类型为自动但未运行�?        final servicesToOptimize = allServices.where((service) {
          return service.canOptimize &&
              !exceptions.contains(service.name.toLowerCase()) &&
              service.startType == 'Automatic' &&
              service.status != 'Running';
        }).toList();

        log.LogManager.logInfo(
            '找到 ${servicesToOptimize.length} 个潜在可优化的服�?, 'SystemOptimizer');

        // 逐个优化服务，将其启动类型改为手�?        int optimizedCount = 0;
        for (final service in servicesToOptimize) {
          _checkIfCanceled();
          log.LogManager.logDebug(
              '优化服务: ${service.displayName} (${service.name}) - �?${service.startType} 改为 Manual',
              'SystemOptimizer');

          // 实际执行优化操作
          final success = await _changeServiceStartType(service.name, 'Manual');
          if (success) {
            optimizedCount++;
          }

          // 添加延迟以提高用户体�?          await Future.delayed(const Duration(milliseconds: 100));
        }

        log.LogManager.logInfo('成功优化 $optimizedCount 个系统服�?, 'SystemOptimizer');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('系统服务优化失败: $e', 'SystemOptimizer');
    }
  }

  /// 修改服务启动类型
  Future<bool> _changeServiceStartType(String serviceName, String startType) async {
    log.LogManager.logDebug(
        '修改服务启动类型: $serviceName -> $startType', 'SystemOptimizer');

    try {
      // 注意：修改系统服务启动类型可能需要管理员权限
      // 这里使用PowerShell命令修改服务启动类型
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Set-Service -Name '$serviceName' -StartupType $startType -ErrorAction Stop"
      ]);

      if (result.exitCode == 0) {
        log.LogManager.logInfo(
            '成功修改服务 $serviceName 启动类型�?$startType', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logError(
            '修改服务启动类型失败: ${result.stderr}', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError(
          '修改服务 $serviceName 启动类型时发生异�? $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 清理磁盘空间
  Future<DiskCleanupResult> _cleanDiskSpace(AppConfig config) async {
    log.LogManager.logInfo('开始清理磁盘空�?, 'SystemOptimizer');

    int totalCleanedFiles = 0;
    int totalFreedSpaceMB = 0;
    final allCleanedPaths = <String>[];

    try {
      // 获取用户选择的清理选项
      final cleanupOptions = config.diskCleanupOptions;
      log.LogManager.logDebug(
          '磁盘清理选项: ${cleanupOptions.map((o) => o.toString().split('.').last).join(', ')}',
          'SystemOptimizer');

      // 根据选择的选项执行相应的清理操�?      if (cleanupOptions.contains(DiskCleanupOption.tempFiles)) {
        log.LogManager.logDebug('执行临时文件清理', 'SystemOptimizer');
        final tempResult = await _cleanTempFolders();
        totalCleanedFiles += tempResult.cleanedFiles;
        totalFreedSpaceMB += tempResult.freedSpaceMB;
        allCleanedPaths.addAll(tempResult.cleanedPaths);
      }

      if (cleanupOptions.contains(DiskCleanupOption.browserCache)) {
        log.LogManager.logDebug('执行浏览器缓存清�?, 'SystemOptimizer');
        final browserResult = await _cleanBrowserCache();
        totalCleanedFiles += browserResult.cleanedFiles;
        totalFreedSpaceMB += browserResult.freedSpaceMB;
        allCleanedPaths.addAll(browserResult.cleanedPaths);
      }

      if (cleanupOptions.contains(DiskCleanupOption.windowsUpdateCache)) {
        log.LogManager.logDebug('执行Windows更新缓存清理', 'SystemOptimizer');
        // 注意：此操作可能比较危险
        if (!config.requiresConfirmationForDangerousActions) {
          // 实际清理Windows更新缓存（需要管理员权限�?          await _cleanWindowsUpdateCache();
        } else {
          log.LogManager.logWarning('Windows更新缓存清理需要管理员权限并确�?, 'SystemOptimizer');
        }
      }

      if (cleanupOptions.contains(DiskCleanupOption.recycleBin)) {
        log.LogManager.logDebug('执行回收站清�?, 'SystemOptimizer');
        // 注意：此操作可能比较危险
        if (!config.requiresConfirmationForDangerousActions) {
          // 实际清空回收�?          await _emptyRecycleBin();
        } else {
          log.LogManager.logWarning('回收站清理尚未执�?, 'SystemOptimizer');
        }
      }

      log.LogManager.logInfo(
          '磁盘清理完成，清理文件数: $totalCleanedFiles, 释放空间: ${totalFreedSpaceMB}MB',
          'SystemOptimizer');

      return DiskCleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceMB: totalFreedSpaceMB,
        cleanedPaths: allCleanedPaths,
      );
    } catch (e) {
      log.LogManager.logError('磁盘清理过程失败: $e', 'SystemOptimizer');
      return DiskCleanupResult(
        success: false,
        cleanedFiles: totalCleanedFiles,
        freedSpaceMB: totalFreedSpaceMB,
        cleanedPaths: allCleanedPaths,
      );
    }
  }

  /// 清理临时文件�?  Future<DiskCleanupResult> _cleanTempFolders() async {
    log.LogManager.logDebug('开始清理临时文件夹', 'SystemOptimizer');

    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      if (!kIsWeb) {
        // 检查是否取�?        _checkIfCanceled();

        if (io.Platform.isWindows) {
          // Windows平台临时文件�?          final userTempPath =
              io.Platform.environment['TEMP'] ?? 'C:\Windows\Temp';
          final windowsTempPath = 'C:\\Windows\\Temp';

          for (final path in [userTempPath, windowsTempPath]) {
            final result = await _cleanSingleTempFolder(path);
            cleanedFiles += result['files'] ?? 0;
            freedSpaceMB += result['spaceMB'] ?? 0;
            cleanedPaths.add(result['path']);
          }
        } else if (io.Platform.isMacOS) {
          // MacOS平台临时文件�?          final homeDir = io.Platform.environment['HOME'] ?? '';
          final tempDirs = [
            '/tmp',
            '/var/tmp',
            '/private/var/tmp',
            if (homeDir.isNotEmpty) '$homeDir/Library/Caches',
            if (homeDir.isNotEmpty) '$homeDir/Library/Logs',
          ];

          for (final path in tempDirs) {
            final result = await _cleanSingleTempFolder(path);
            cleanedFiles += result['files'] ?? 0;
            freedSpaceMB += result['spaceMB'] ?? 0;
            cleanedPaths.add(result['path']);
          }
        } else if (io.Platform.isLinux) {
          // Linux平台临时文件�?          final homeDir = io.Platform.environment['HOME'] ?? '';
          final tempDirs = [
            '/tmp',
            '/var/tmp',
            '/var/cache',
            if (homeDir.isNotEmpty) '$homeDir/.cache',
            if (homeDir.isNotEmpty) '$homeDir/.local/share/Trash',
          ];

          for (final path in tempDirs) {
            final result = await _cleanSingleTempFolder(path);
            cleanedFiles += result['files'] ?? 0;
            freedSpaceMB += result['spaceMB'] ?? 0;
            cleanedPaths.add(result['path']);
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理临时文件夹失�? $e', 'SystemOptimizer');
    }

    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  /// 清理单个临时文件�?  Future<Map<String, dynamic>> _cleanSingleTempFolder(String path) async {
    int cleanedFiles = 0;
    int freedSpaceMB = 0;

    try {
      _checkIfCanceled();

      final dir = io.Directory(path);
      if (await dir.exists()) {
        // 确保安全地清理目录，避免删除重要系统目录
        if (!_isProtectedSystemDir(path)) {
          final result = await _deleteDirectoryContentsWithStats(dir);
          cleanedFiles = result['files'] ?? 0;
          freedSpaceMB = result['spaceMB'] ?? 0;
          log.LogManager.logDebug(
              '清理临时文件�?$path: ${result['files']} 个文�? ${result['spaceMB']}MB',
              'SystemOptimizer');
        } else {
          log.LogManager.logWarning('跳过受保护目�? $path', 'SystemOptimizer');
        }
      }
    } catch (e) {
      log.LogManager.logWarning('清理临时文件夹失�? $path: $e', 'SystemOptimizer');
    }

    return {
      'path': path,
      'files': cleanedFiles,
      'spaceMB': freedSpaceMB,
    };
  }

  /// 检查是否为受保护的系统目录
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

    // 检查路径是否为受保护的系统目录
    for (final protectedDir in protectedDirs) {
      if (path.startsWith(protectedDir)) {
        return true;
      }
    }

    return false;
  }

  /// 删除目录内容并统计信�?  /// 递归删除目录内容并收集统计信�?  ///
  /// 这个方法会递归删除指定目录下的所有文件，并返�?  /// 删除的文件数量和释放的空间大小（以MB为单位）�?  Future<Map<String, int>> _deleteDirectoryContentsWithStats(
      io.Directory directory) async {
    int filesDeleted = 0;
    int totalSizeBytes = 0;
    int skippedCount = 0;
    int errorCount = 0;

    try {
      _checkIfCanceled();

      // 检查目录是否存�?      if (!await directory.exists()) {
        log.LogManager.logInfo('目录不存在，跳过: ${directory.path}', 'SystemOptimizer');
        return {'files': 0, 'spaceMB': 0};
      }

      log.LogManager.logInfo('开始清理目录并统计: ${directory.path}', 'SystemOptimizer');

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
                log.LogManager.logInfo('已删�?$filesDeleted 个文件，释放 $currentMB MB', 'SystemOptimizer');
              }
            } else {
              skippedCount++;
            }
          }
        } catch (e) {
          errorCount++;
          // 避免日志过度膨胀
          if (errorCount <= 5) {
            log.LogManager.logWarning('无法删除文件 ${entity.path}: $e', 'SystemOptimizer');
          } else if (errorCount == 6) {
            log.LogManager.logWarning('还有更多文件删除失败，不再记录详细信�?, 'SystemOptimizer');
          }
        }
      }

      // 删除空目�?- 使用递归方法从底部开始删�?      log.LogManager.logInfo('开始删除空目录...', 'SystemOptimizer');
      await _deleteEmptyDirectoriesRecursive(directory);

      // 记录处理结果摘要
      final freedSpaceMB = (totalSizeBytes / (1024 * 1024)).round();
      log.LogManager.logInfo(
        '目录 ${directory.path} 处理完成 - 删除: $filesDeleted 个文�? 释放: $freedSpaceMB MB, 跳过: $skippedCount, 错误: $errorCount',
        'SystemOptimizer'
      );

    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('删除目录内容失败: $e', 'SystemOptimizer');
    }

    // 转换为MB并返回结�?    final freedSpaceMB = (totalSizeBytes / (1024 * 1024)).round();

    return {
      'files': filesDeleted,
      'spaceMB': freedSpaceMB,
      'skipped': skippedCount,
      'errors': errorCount
    };
  }

  /// 递归删除空目�?  ///
  /// 从最底层的目录开始，递归删除所有空目录�?  /// 这可以确保在删除父目录之前，所有子目录都已被处理�?  Future<void> _deleteEmptyDirectoriesRecursive(io.Directory directory) async {
    try {
      _checkIfCanceled();

      // 检查目录是否存�?      if (!await directory.exists()) {
        return;
      }

      // 先递归处理所有子目录
      final entities = await directory.list().toList();
      for (final entity in entities) {
        _checkIfCanceled();
        if (entity is io.Directory) {
          // 递归处理子目�?          await _deleteEmptyDirectoriesRecursive(entity);
        }
      }

      // 再次列出目录内容，检查是否为�?      final remainingEntities = await directory.list().toList();
      if (remainingEntities.isEmpty) {
        try {
          await directory.delete();
          log.LogManager.logInfo('删除空目�? ${directory.path}', 'SystemOptimizer');
        } catch (e) {
          log.LogManager.logWarning('无法删除空目�? ${directory.path}, 错误: $e', 'SystemOptimizer');
        }
      } else if (remainingEntities.every((e) => e is! io.File)) {
        // 如果目录只包含其他目录符号链接等非文件项，也尝试删除
        try {
          await directory.delete();
          log.LogManager.logInfo('删除只包含子目录/符号链接的目�? ${directory.path}', 'SystemOptimizer');
        } catch (e) {
          log.LogManager.logWarning('无法删除目录: ${directory.path}, 错误: $e', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logWarning('递归删除空目录时出错: $e', 'SystemOptimizer');
    }
  }

  // 原始方法内容（保留作为备份）


  /// 清理Windows更新缓存
  Future<void> _cleanWindowsUpdateCache() async {
    log.LogManager.logInfo('开始清理Windows更新缓存', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        _checkIfCanceled();

        // Windows更新缓存目录
        final updateCachePath = r'C:\Windows\SoftwareDistribution\Download';
        final updateDir = io.Directory(updateCachePath);

        // 检查目录是否存�?        if (!await updateDir.exists()) {
          log.LogManager.logWarning('Windows更新缓存目录不存�? $updateCachePath', 'SystemOptimizer');
          return;
        }

        // 停止Windows更新服务
        log.LogManager.logDebug('停止Windows更新服务...', 'SystemOptimizer');
        await _stopWindowsUpdateService();

        try {
          // 删除缓存目录内容
          log.LogManager.logDebug('删除Windows更新缓存目录内容...', 'SystemOptimizer');
          final result = await _deleteDirectoryContentsWithStats(updateDir);
          log.LogManager.logInfo('Windows更新缓存清理完成: ${result['files']} 个文�? ${result['spaceMB']}MB', 'SystemOptimizer');
        } finally {
          // 无论清理是否成功，都要重启Windows更新服务
          log.LogManager.logDebug('重启Windows更新服务...', 'SystemOptimizer');
          await _startWindowsUpdateService();
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清理Windows更新缓存失败: $e', 'SystemOptimizer');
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
        log.LogManager.logDebug('Windows更新服务已停�?, 'SystemOptimizer');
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
        log.LogManager.logDebug('Windows更新服务已启�?, 'SystemOptimizer');
      } else {
        log.LogManager.logError('启动Windows更新服务失败: ${result.stderr}', 'SystemOptimizer');
      }
    } catch (e) {
      log.LogManager.logError('启动Windows更新服务异常: $e', 'SystemOptimizer');
    }
  }

  /// 清空回收�?  Future<void> _emptyRecycleBin() async {
    log.LogManager.logInfo('开始清空回收站', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        _checkIfCanceled();

        // 使用PowerShell清空回收�?        final result = await runExecutableArguments('powershell', [
          '-Command',
          r"Clear-RecycleBin -Force -ErrorAction Stop"
        ]);

        if (result.exitCode == 0) {
          log.LogManager.logInfo('回收站清理完�?, 'SystemOptimizer');
        } else {
          log.LogManager.logError('清空回收站失�? ${result.stderr}', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清空回收站失�? $e', 'SystemOptimizer');
    }
  }

  /// 清理浏览器缓�?  Future<DiskCleanupResult> _cleanBrowserCache() async {
    log.LogManager.logDebug('开始清理浏览器缓存', 'SystemOptimizer');

    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      _checkIfCanceled();

      // 调用系统清理模块进行浏览器数据清�?      final cleanupResult = await cleanup.SystemCleanup().cleanBrowserData(
        browser: BrowserType.chrome,
        dataTypes: [BrowserDataType.cache],
        userHomeDir: io.Platform.environment['USERPROFILE'] ?? '',
      );

      // 统计清理结果
      cleanedFiles = cleanupResult.cleanedFiles;
      freedSpaceMB = (cleanupResult.freedSpace / (1024 * 1024)).round();
      cleanedPaths.addAll(cleanupResult.cleanedPaths);

      log.LogManager.logInfo('浏览器缓存清理完�? $cleanedFiles 个文�? $freedSpaceMB MB', 'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('浏览器缓存清理失�? $e', 'SystemOptimizer');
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
      log.LogManager.logInfo('操作被用户取�?, 'SystemOptimizer');
      throw OperationCanceledError();
    }
  }



  // 删除了未使用的_calculateDirectorySize方法





  /// 清理Chrome浏览器缓�?  Future<DiskCleanupResult> _cleanChromeCache() async {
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
          log.LogManager.logDebug('清理Chrome缓存: $cleanedFiles 个文�? $freedSpaceMB MB',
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

  /// 清理Firefox浏览器缓�?  Future<DiskCleanupResult> _cleanFirefoxCache() async {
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
              '清理Firefox缓存: $cleanedFiles 个文�? $freedSpaceMB MB',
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

  /// 清理Edge浏览器缓�?  Future<DiskCleanupResult> _cleanEdgeCache() async {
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
          log.LogManager.logDebug('清理Edge缓存: $cleanedFiles 个文�? $freedSpaceMB MB',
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

  // 删除了未使用的_deleteDirectoryContents方法，替换为_deleteDirectoryContentsWithStats方法

  /// 检查是否以管理员权限运�?  Future<bool> _isRunningAsAdmin() async {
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
      log.LogManager.logError('检查管理员权限失败: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 确认危险操作
  /// 实际应用中，应该显示一个对话框让用户确�?  /// 目前只提供一个模拟实�?  Future<bool> _confirmDangerousAction(String actionDescription) async {
    log.LogManager.logWarning('危险操作确认请求: $actionDescription', 'SystemOptimizer');

    // 检查当前是否以管理员权限运�?    final isAdmin = await _isRunningAsAdmin();

    // 记录确认操作信息到日�?    if (!isAdmin) {
      log.LogManager.logError('危险操作需要管理员权限', 'SystemOptimizer');
      return false;
    }

    // 实际的UI实现中，应该调用showDialog让用户选择
    // 出于命令行模式或测试目的返回true作为演示
    // 注意：实际应用中应该改为返回false，需要用户在UI中确�?    return true;
  }

  /// 优化网络设置
  Future<NetworkOptimizationResult> _optimizeNetwork(AppConfig config) async {
    log.LogManager.logInfo('开始优化网络设�?, 'SystemOptimizer');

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
          log.LogManager.logDebug('DNS缓存清除被禁�?, 'SystemOptimizer');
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
          log.LogManager.logDebug('TCP/IP设置优化被禁�?, 'SystemOptimizer');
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
          log.LogManager.logWarning('Winsock重置需要用户确�?, 'SystemOptimizer');
          // 只执行状态检�?          final result = await runExecutableArguments(
              'netsh', ['winsock', 'show', 'catalog']);
          if (result.exitCode == 0) {
            optimizedSettings.add('Winsock状态检�?);
          } else {
            failedSettings.add('Winsock状态检�?);
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('网络优化失败: $e', 'SystemOptimizer');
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
    log.LogManager.logDebug('清除DNS缓存', 'SystemOptimizer');

    try {
      _checkIfCanceled();

      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // Windows平台清除DNS缓存
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);

          if (result.exitCode == 0) {
            log.LogManager.logInfo('DNS缓存清除成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logError('DNS缓存清除失败: ${result.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS平台清除DNS缓存
          final result = await runExecutableArguments('dscacheutil', ['-flushcache']);
          final result2 = await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);

          if (result.exitCode == 0 && result2.exitCode == 0) {
            log.LogManager.logInfo('MacOS DNS缓存清除成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logError('MacOS DNS缓存清除失败', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isLinux) {
          // Linux平台清除DNS缓存
          try {
            // 尝试使用systemd系统
            final result = await runExecutableArguments('systemctl', ['restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux DNS缓存清除成功 (systemd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            log.LogManager.logDebug('使用systemd方式清除DNS缓存失败，尝试其他方�?, 'SystemOptimizer');
          }

          // 备选方�?          try {
            final result = await runExecutableArguments('resolvectl', ['flush-caches']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('Linux DNS缓存清除成功 (resolvectl)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            log.LogManager.logError('Linux DNS缓存清除失败', 'SystemOptimizer');
          }

          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      log.LogManager.logError('清除DNS缓存时遇到异�? $e', 'SystemOptimizer');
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
          // 在Windows平台释放当前网络适配器的DHCP租约
          final releaseResult = await runExecutableArguments('ipconfig', ['/release']);
          if (releaseResult.exitCode != 0) {
            log.LogManager.logWarning('释放DHCP租约失败: ${releaseResult.stdout}', 'SystemOptimizer');
          }

          // 重新获取网络适配器的DHCP租约
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);
          if (renewResult.exitCode == 0) {
            log.LogManager.logInfo('DHCP租约更新成功', 'SystemOptimizer');
            return true;
          } else {
            log.LogManager.logError('更新DHCP租约失败: ${renewResult.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // 获取所有网络接口信�?          final result = await runExecutableArguments('networksetup', ['-listallhardwareports']);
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
                  log.LogManager.logInfo('MacOS 网络接口$interfaceName DHCP租约更新成功', 'SystemOptimizer');
                  atLeastOneSuccess = true;
                }
              } catch (e) {
                log.LogManager.logWarning('MacOS 网络接口$interfaceName DHCP租约更新失败: $e', 'SystemOptimizer');
              }
            }
          }

          return atLeastOneSuccess;
        } else if (io.Platform.isLinux) {
          try {
            // 获取所有网络接�?            final result = await runExecutableArguments('ip', ['link', 'show']);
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
                    log.LogManager.logInfo('Linux 网络接口$interfaceName DHCP租约更新成功', 'SystemOptimizer');
                    atLeastOneSuccess = true;
                  }
                } catch (e) {
                  log.LogManager.logWarning('Linux 网络接口$interfaceName DHCP租约更新失败: $e', 'SystemOptimizer');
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
      log.LogManager.logError('释放和更新DHCP租约时遇到异�? $e', 'SystemOptimizer');
      return false;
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
        log.LogManager.logDebug('TCP窗口大小优化成功', 'SystemOptimizer');
        return true;
      } else {
        log.LogManager.logWarning('TCP窗口大小优化失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('TCP窗口大小优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 启用TCP Chimney Offload


  /// 优化TCP拥塞控制算法


  /// 优化MTU设置
  Future<bool> _optimizeMtuSettings() async {
    try {
      // 获取活动网卡并设置适当的MTU�?      final getAdaptersScript = '''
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
        log.LogManager.logWarning('MTU设置优化失败，可能需要管理员权限', 'SystemOptimizer');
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
          log.LogManager.logWarning('Winsock重置成功，建议重启计算机以应用更�?, 'SystemOptimizer');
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
      log.LogManager.logError('重置Winsock时遇到异�? $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 清除DNS缓存




  /// 优化TCP/IP设置
  Future<List<String>> _optimizeTcpIpSettings() async {
    log.LogManager.logDebug('优化TCP/IP设置', 'SystemOptimizer');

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
      log.LogManager.logError('优化TCP/IP设置时遇到异�? $e', 'SystemOptimizer');
      return optimizedSettings;
    }
  }

  /// 优化TCP窗口大小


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
        log.LogManager.logWarning('TCP Chimney Offload启用失败，可能需要管理员权限', 'SystemOptimizer');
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
        log.LogManager.logWarning('TCP拥塞控制算法优化失败，可能需要管理员权限', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      log.LogManager.logError('TCP拥塞控制算法优化异常: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// 优化MTU设置












  /// 获取MacOS启动�?  Future<List<StartupItem>> _getMacOSStartupItems() async {
    final items = <StartupItem>[];

    try {
      // 1. 获取登录项（使用launchctl列表�?      final launchctlResult = await runExecutableArguments('launchctl', ['list']);
      if (launchctlResult.exitCode == 0) {
        final output = launchctlResult.stdout.toString();
        final lines = output.split('\n');

        // 跳过标题�?        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 3) {
              final label = parts[2];
              // 过滤系统项，只获取用户特定的�?              if (label.contains('user')) {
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

      // 2. 获取登录项配置文�?      final userStartupPath = '${io.Platform.environment['HOME']}/Library/LaunchAgents';
      final systemStartupPath = '/Library/LaunchAgents';

      // 检查用户目录下的文�?      final userDir = io.Directory(userStartupPath);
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
          log.LogManager.logWarning(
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
                path: item, // 在UI登录项中，通常只对应应用程序名�?                type: 'login_item',
              ));
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取MacOS启动项失�? $e', 'SystemOptimizer');
    }

    return items;
  }

  /// 获取Linux启动�?  Future<List<StartupItem>> _getLinuxStartupItems() async {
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

        // 跳过标题�?        for (int i = 1; i < lines.length; i++) {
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

      // 2. 检查自动启动目录文�?      final autostartPath = '${io.Platform.environment['HOME']}/.config/autostart';
      final globalAutostartPath = '/etc/xdg/autostart';

      // 检查用户目录下的文�?      final userDir = io.Directory(autostartPath);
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
          log.LogManager.logWarning(
              '访问全局自动启动配置文件失败，可能需要管理员权限: $e', 'SystemOptimizer');
        }
      }

      // 3. 检查传统启动脚本文�?      final rcLocalPath = '/etc/rc.local';
      final rcLocalFile = io.File(rcLocalPath);
      if (await rcLocalFile.exists()) {
        items.add(StartupItem(
          name: 'rc.local',
          path: rcLocalPath,
          type: 'script',
        ));
      }
    } catch (e) {
      log.LogManager.logError('获取Linux启动项失�? $e', 'SystemOptimizer');
    }

    return items;
  }
}

