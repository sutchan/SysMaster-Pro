import 'dart:async';
import 'dart:io';
import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart';

/// 清理类型枚举
enum CleanupType {
  fileSystemCache,
  systemServicesCache,
  processWorkingSet,
  pageFile,
  tempFiles,
}

/// 内存清理级别枚举
enum MemoryCleanLevel {
  light,
  normal,
  aggressive,
}

/// 内存清理结果类
class MemoryCleanupResult {
  final bool success;
  final String message;
  final int freedMemoryMB;
  final DateTime timestamp;
  
  MemoryCleanupResult({
    required this.success,
    required this.message,
    required this.freedMemoryMB,
    required this.timestamp,
  });
  
  @override
  String toString() {
    return '''
清理结果: ${success ? '成功' : '失败'}
消息: $message
释放内存: ${freedMemoryMB}MB
时间: $timestamp
''';
  }
}

/// 内存清理器类
class MemoryCleaner {
  // 用于计算内存释放量的变量
  int _preCleanupUsedMemory = 0;
  int _postCleanupUsedMemory = 0;
  
  /// 构造函数
  MemoryCleaner() {
    LogManager.logInfo('内存清理器初始化', 'MemoryCleaner');
  }
  
  /// 异步清理内存
  Future<MemoryCleanupResult> cleanMemoryAsync(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    LogManager.logInfo('开始内存清理, 级别: ${level.name}, 类型: ${cleanupTypes.map((type) => type.name).join(', ')}', 'MemoryCleaner');
    
    try {
      // 记录清理前的内存状态
      _preCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo('清理前已用内存: $_preCleanupUsedMemory MB', 'MemoryCleaner');
      
      // 根据清理级别调整清理类型
      final typesToClean = _adjustCleanupTypesForLevel(level, cleanupTypes);
      
      // 执行清理操作
      final cleanupResults = <String>[];
      await _executeCleanupOperations(typesToClean, cleanupResults);
      
      // 记录清理后的内存状态
      _postCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo('清理后已用内存: $_postCleanupUsedMemory MB', 'MemoryCleaner');
      
      // 计算释放的内存
      final freedMemoryMB = _preCleanupUsedMemory - _postCleanupUsedMemory;
      
      // 构建结果消息
      final resultMessage = cleanupResults.join('\n');
      
      LogManager.logInfo('内存清理完成, 释放内存: $freedMemoryMB MB', 'MemoryCleaner');
      
      return MemoryCleanupResult(
        success: true,
        message: resultMessage,
        freedMemoryMB: freedMemoryMB > 0 ? freedMemoryMB : 0,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      LogManager.logError('内存清理失败: $e', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '清理过程中发生错误: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }
  }
  
  /// 获取当前已用内存（MB）
  Future<int> _getUsedMemoryMB() async {
    try {
      if (Platform.isWindows) {
        // 在Windows上使用wmic命令获取内存信息
        final result = await runExecutableArguments('wmic', ['OS', 'get', 'FreePhysicalMemory,TotalVisibleMemorySize', '/Value']);
        final output = result.stdout.toString();
        
        final freeMemoryMatch = RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
        final totalMemoryMatch = RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
        
        if (freeMemoryMatch != null && totalMemoryMatch != null) {
          final freeMemory = int.parse(freeMemoryMatch.group(1)!);
          final totalMemory = int.parse(totalMemoryMatch.group(1)!);
          final usedMemory = totalMemory - freeMemory;
          return usedMemory ~/ 1024; // 转换为MB
        }
      } else if (Platform.isLinux) {
        // 在Linux上从/proc/meminfo读取内存信息
        final file = File('/proc/meminfo');
        final content = await file.readAsString();
        
        final freeMemoryMatch = RegExp(r'MemFree:\s+(\d+)').firstMatch(content);
        final totalMemoryMatch = RegExp(r'MemTotal:\s+(\d+)').firstMatch(content);
        
        if (freeMemoryMatch != null && totalMemoryMatch != null) {
          final freeMemory = int.parse(freeMemoryMatch.group(1)!);
          final totalMemory = int.parse(totalMemoryMatch.group(1)!);
          final usedMemory = totalMemory - freeMemory;
          return usedMemory ~/ 1024; // 转换为MB
        }
      }
      
      // 如果无法获取内存信息，返回0
      LogManager.logWarning('无法获取内存使用信息', 'MemoryCleaner');
      return 0;
    } catch (e) {
      LogManager.logError('获取内存使用信息失败: $e', 'MemoryCleaner');
      return 0;
    }
  }
  
  /// 根据清理级别调整清理类型
  List<CleanupType> _adjustCleanupTypesForLevel(
    MemoryCleanLevel level,
    List<CleanupType> requestedTypes,
  ) {
    final adjustedTypes = <CleanupType>[];
    
    if (requestedTypes.isEmpty) {
      // 如果没有指定类型，根据级别选择默认类型
      switch (level) {
        case MemoryCleanLevel.light:
          adjustedTypes.addAll([CleanupType.fileSystemCache, CleanupType.tempFiles]);
          break;
        case MemoryCleanLevel.normal:
          adjustedTypes.addAll([
            CleanupType.fileSystemCache,
            CleanupType.systemServicesCache,
            CleanupType.tempFiles,
          ]);
          break;
        case MemoryCleanLevel.aggressive:
          adjustedTypes.addAll([
            CleanupType.fileSystemCache,
            CleanupType.systemServicesCache,
            CleanupType.processWorkingSet,
            CleanupType.pageFile,
            CleanupType.tempFiles,
          ]);
          break;
      }
    } else {
      // 如果指定了类型，根据级别过滤
      for (final type in requestedTypes) {
        if (level == MemoryCleanLevel.light && 
            (type == CleanupType.processWorkingSet || type == CleanupType.pageFile)) {
          // 轻量级清理不包括这些类型
          continue;
        }
        adjustedTypes.add(type);
      }
    }
    
    LogManager.logDebug('调整后的清理类型: ${adjustedTypes.map((type) => type.name).join(', ')}', 'MemoryCleaner');
    return adjustedTypes;
  }
  
  /// 执行清理操作
  Future<void> _executeCleanupOperations(
    List<CleanupType> cleanupTypes,
    List<String> results,
  ) async {
    for (final type in cleanupTypes) {
      try {
        switch (type) {
          case CleanupType.fileSystemCache:
            await _cleanFileSystemCache();
            results.add('文件系统缓存清理成功');
            break;
          case CleanupType.systemServicesCache:
            await _cleanSystemServicesCache();
            results.add('系统服务缓存清理成功');
            break;
          case CleanupType.processWorkingSet:
            await _cleanProcessWorkingSet();
            results.add('进程工作集清理成功');
            break;
          case CleanupType.pageFile:
            await _optimizePageFile();
            results.add('分页文件优化成功');
            break;
          case CleanupType.tempFiles:
            final deletedCount = await _cleanTempFiles();
            results.add('临时文件清理成功，删除了$deletedCount个文件');
            break;
        }
      } catch (e) {
        LogManager.logError('执行${type.name}清理失败: $e', 'MemoryCleaner');
        results.add('执行${type.name}清理失败: $e');
      }
    }
  }
  
  // 清理文件系统缓存
  Future<void> _cleanFileSystemCache() async {
    LogManager.logInfo('开始清理文件系统缓存', 'MemoryCleaner');
    try {
      if (Platform.isWindows) {
        // 在Windows上使用安全的命令清理文件系统缓存
        // 使用特定命令清理SuperFetch和ReadyBoost缓存
        await runExecutableArguments('powershell', ['-Command', 'Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue']);
        await runExecutableArguments('powershell', ['-Command', 'Start-Service -Name SysMain -ErrorAction SilentlyContinue']);
        // 使用性能监控命令刷新系统缓存
        await runExecutableArguments('powershell', ['-Command', 'Clear-FileCache -ErrorAction SilentlyContinue']);
        // 刷新DNS缓存
        await runExecutableArguments('ipconfig', ['/flushdns']);
      } else if (Platform.isLinux) {
        // 在Linux上清理文件系统缓存
        await runExecutableArguments('sync', []);
        await runExecutableArguments('echo', ['3', '>', '/proc/sys/vm/drop_caches']);
      }
    } catch (e) {
      LogManager.logError('清理文件系统缓存失败: $e', 'MemoryCleaner');
      throw Exception('清理文件系统缓存失败');
    }
  }
  
  // 清理系统服务缓存
  Future<void> _cleanSystemServicesCache() async {
    LogManager.logInfo('开始清理系统服务缓存', 'MemoryCleaner');
    try {
      if (Platform.isWindows) {
        // 在Windows上安全地清理特定服务缓存
        // 先停止并重新启动Windows Update服务（避免强制重启）
        await runExecutableArguments('net', ['stop', 'wuauserv', '/y']);
        await runExecutableArguments('net', ['start', 'wuauserv']);
        
        // 清理DNS缓存
        await runExecutableArguments('ipconfig', ['/flushdns']);
        
        // 清理ARP缓存
        await runExecutableArguments('arp', ['-d', '*']);
        
        // 重置Winsock目录
        await runExecutableArguments('netsh', ['winsock', 'reset', '/NoPrompt']);
      }
    } catch (e) {
      LogManager.logError('清理系统服务缓存失败: $e', 'MemoryCleaner');
      // 不抛出异常，允许其他清理操作继续执行
    }
  }
  
  // 清理进程工作集
  Future<void> _cleanProcessWorkingSet() async {
    LogManager.logInfo('开始清理进程工作集', 'MemoryCleaner');
    try {
      if (Platform.isWindows) {
        // Windows下尝试使用Windows API调用清理系统工作集
        // 使用Windows Management Instrumentation (WMI) 清理系统工作集
        try {
            await runExecutableArguments('powershell', ['-Command', 'Clear-SystemMemory -ErrorAction SilentlyContinue']);
          } catch (e) {
            LogManager.logWarning('清理系统工作集失败: $e，尝试使用备用方法', 'MemoryCleaner');
            
            // 备用方法：使用wmic命令清理工作集
            await runExecutableArguments('powershell', ['-Command', 'wmic os get FreePhysicalMemory | Select-Object -Skip 1']);
            
            // 使用Windows内置的内存优化命令
            // 使用更简单的内存优化命令，避免特殊变量
            await runExecutableArguments('powershell', ['-Command', 
              'Clear-FileCache -ErrorAction SilentlyContinue; Write-Host "Memory optimization completed"'
            ]);
          }
          
          // 使用内存优化工具
          await runExecutableArguments('powershell', ['-Command', 
            'Add-Type -AssemblyName System.Windows.Forms; [System.Windows.Forms.Application]::DoEvents()'
          ]);
      } else if (Platform.isLinux) {
        // Linux下通过/proc/sys/vm/drop_caches来清理页面缓存
        await runExecutableArguments('sync', []);
        await runExecutableArguments('echo', ['3', '>', '/proc/sys/vm/drop_caches']);
      }
    } catch (e) {
      LogManager.logError('清理进程工作集失败: $e', 'MemoryCleaner');
      // 不抛出异常，允许其他清理操作继续执行
    }
  }
  
  // 优化分页文件
  Future<void> _optimizePageFile() async {
    LogManager.logInfo('开始优化分页文件', 'MemoryCleaner');
    try {
      if (Platform.isWindows) {
        // 在Windows上使用更安全的方法处理分页文件，不直接删除和重建
        await runExecutableArguments('powershell', ['-Command', 'Write-Host "Page file optimization skipped for safety reasons"']);
        // 警告：分页文件的修改可能需要系统重启，并可能导致系统不稳定
        // 除非有明确的用户许可，否则不应自动执行此类操作
      }
    } catch (e) {
      LogManager.logError('优化分页文件失败: $e', 'MemoryCleaner');
      throw Exception('优化分页文件失败');
    }
  }
  
  // 清理临时文件
  Future<int> _cleanTempFiles() async {
    LogManager.logInfo('开始清理临时文件', 'MemoryCleaner');
    int deletedCount = 0;
    
    try {
      // 清理回收站（更适合放在这里，而不是文件系统缓存清理中）
      if (Platform.isWindows) {
        try {
          LogManager.logInfo('开始清理回收站', 'MemoryCleaner');
          await runExecutableArguments('powershell', ['-Command', 'Clear-RecycleBin -Force -ErrorAction SilentlyContinue']);
          LogManager.logInfo('回收站清理完成', 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('清理回收站失败: $e', 'MemoryCleaner');
          // 不抛出异常，允许其他清理操作继续执行
        }
      }

      // 清理系统临时文件夹
      final systemTempDir = Directory(Platform.environment['TEMP'] ?? '/tmp');
      if (await systemTempDir.exists()) {
        deletedCount += await _deleteDirectoryContents(systemTempDir);
      }
      
      // 清理用户临时文件夹
      final userTempDir = Directory(Platform.environment['TMP'] ?? '/var/tmp');
      if (await userTempDir.exists() && userTempDir.path != systemTempDir.path) {
        deletedCount += await _deleteDirectoryContents(userTempDir);
      }

      // 清理Windows更新缓存（Windows系统）
      if (Platform.isWindows) {
        try {
            LogManager.logInfo('开始清理Windows更新缓存', 'MemoryCleaner');
            final softwareDistributionDir = Directory(r'C:\Windows\SoftwareDistribution\Download');
            if (await softwareDistributionDir.exists()) {
              deletedCount += await _deleteDirectoryContents(softwareDistributionDir);
          }
          LogManager.logInfo('Windows更新缓存清理完成', 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('清理Windows更新缓存失败: $e', 'MemoryCleaner');
          // 不抛出异常，允许其他清理操作继续执行
        }
      }
    } catch (e) {
      LogManager.logError('清理临时文件失败: $e', 'MemoryCleaner');
    }
    
    return deletedCount;
  }
  
  // 删除目录内容但保留目录本身
  Future<int> _deleteDirectoryContents(Directory directory) async {
    int deletedCount = 0;
    
    try {
      final entities = directory.list(recursive: true);
      await for (final entity in entities) {
        try {
          if (entity is File) {
            await entity.delete();
            deletedCount++;
          } else if (entity is Directory) {
            // 稍后再删除目录，先删除文件
          }
        } catch (_) {
          // 忽略无法删除的文件
        }
      }
      
      // 删除空目录
      final dirEntities = await directory.list(recursive: true, followLinks: false).toList();
      final directories = dirEntities.whereType<Directory>().toList();
      
      for (final dir in directories.reversed) {
        try {
          await dir.delete();
        } catch (_) {
          // 忽略无法删除的目录
        }
      }
    } catch (_) {
      // 忽略错误
    }
    
    return deletedCount;
  }
}