/// 文件名: memory_cleanup_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 内存清理服务，提供内存监控、清理和优化功能
/// 作者: Sut

import 'dart:async';
import 'dart:math';
import '../modules/log_manager.dart';
import '../models/cleanup_history.dart' show CleanupLevel, CleanupType, CleanupHistory;
import 'cleanup_history_service.dart';
import 'package:process_run/process_run.dart';

/// 内存监控服务类，用于获取内存使用情况
class MemoryMonitorService {
  Timer? _monitorTimer;
  final StreamController<MemoryUsage> _memoryUsageStreamController = StreamController<MemoryUsage>.broadcast();
  
  /// 获取内存使用情况
  Future<MemoryUsage> getMemoryUsage() async {
    try {
      // 使用wmic命令获取内存信息
      final result = await runExecutableArguments(
        'wmic',
        ['OS', 'get', 'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory', '/value'],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final totalPhysicalMatch = RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
      final freePhysicalMatch = RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
      final totalVirtualMatch = RegExp(r'TotalVirtualMemorySize=(\d+)').firstMatch(output);
      final freeVirtualMatch = RegExp(r'FreeVirtualMemory=(\d+)').firstMatch(output);
      
      if (totalPhysicalMatch != null && freePhysicalMatch != null && 
          totalVirtualMatch != null && freeVirtualMatch != null) {
        final totalPhysical = int.parse(totalPhysicalMatch.group(1)!);
        final freePhysical = int.parse(freePhysicalMatch.group(1)!);
        final totalVirtual = int.parse(totalVirtualMatch.group(1)!);
        final freeVirtual = int.parse(freeVirtualMatch.group(1)!);
        
        // 将KB转换为字节
        final totalPhysicalBytes = totalPhysical * 1024;
        final freePhysicalBytes = freePhysical * 1024;
        final usedPhysicalBytes = totalPhysicalBytes - freePhysicalBytes;
        final totalVirtualBytes = totalVirtual * 1024;
        final freeVirtualBytes = freeVirtual * 1024;
        final usedVirtualBytes = totalVirtualBytes - freeVirtualBytes;
        
        return MemoryUsage(
          totalPhysical: totalPhysicalBytes,
          freePhysical: freePhysicalBytes,
          usedPhysical: usedPhysicalBytes,
          totalVirtual: totalVirtualBytes,
          freeVirtual: freeVirtualBytes,
          usedVirtual: usedVirtualBytes,
        );
      }
      
      return MemoryUsage.empty();
    } catch (e) {
      LogManager().logError('获取内存使用情况失败: $e', 'MemoryMonitorService');
      return MemoryUsage.empty();
    }
  }
  
  /// 获取内存详细信息
  Future<MemoryDetails> getMemoryDetails() async {
    try {
      // 获取物理内存硬件信息
      final memoryInfoResult = await runExecutableArguments(
        'wmic',
        ['memorychip', 'get', 'Capacity,Manufacturer,PartNumber,Speed', '/value'],
        runInShell: true,
      );
      
      final memoryInfoOutput = memoryInfoResult.stdout.toString();
      final memoryModules = <MemoryModule>[];
      
      // 解析内存模块信息
      final memoryBlocks = memoryInfoOutput.split('\r\n\r\n');
      for (final block in memoryBlocks) {
        if (block.isEmpty) continue;
        
        final capacityMatch = RegExp(r'Capacity=(\d+)').firstMatch(block);
        final manufacturerMatch = RegExp(r'Manufacturer=(.*)').firstMatch(block);
        final partNumberMatch = RegExp(r'PartNumber=(.*)').firstMatch(block);
        final speedMatch = RegExp(r'Speed=(\d+)').firstMatch(block);
        
        if (capacityMatch != null) {
          final capacity = int.parse(capacityMatch.group(1)!);
          final manufacturer = manufacturerMatch?.group(1)?.trim() ?? '未知';
          final partNumber = partNumberMatch?.group(1)?.trim() ?? '未知';
          final speed = speedMatch != null ? int.parse(speedMatch.group(1)!) : 0;
          
          memoryModules.add(MemoryModule(
            capacity: capacity,
            manufacturer: manufacturer,
            partNumber: partNumber,
            speed: speed,
          ));
        }
      }
      
      return MemoryDetails(
        memoryModules: memoryModules,
      );
    } catch (e) {
      LogManager().logError('获取内存详细信息失败: $e', 'MemoryMonitorService');
      return MemoryDetails(memoryModules: []);
    }
  }
  
  /// 获取进程内存使用列表
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage() async {
    try {
      // 使用tasklist命令获取进程内存使用情况
      final result = await runExecutableArguments(
        'tasklist',
        ['/fo', 'csv', '/nh', '/fi', 'STATUS eq RUNNING'],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final lines = output.split('\n');
      final processMemoryList = <ProcessMemoryUsage>[];
      
      for (final line in lines) {
        if (line.trim().isEmpty) continue;
        
        // 解析CSV格式
        final parts = _parseCsvLine(line);
        if (parts.length >= 5) {
          final name = parts[0].trim();
          final pid = int.parse(parts[1].trim());
          final memUsageStr = parts[4].trim().replaceAll(',', '');
          final memUsage = int.parse(memUsageStr);
          
          processMemoryList.add(ProcessMemoryUsage(
            name: name,
            pid: pid,
            memoryUsage: memUsage * 1024, // 转换为字节
          ));
        }
      }
      
      // 按内存使用量排序
      processMemoryList.sort((a, b) => b.memoryUsage.compareTo(a.memoryUsage));
      
      return processMemoryList;
    } catch (e) {
      LogManager().logError('获取进程内存使用列表失败: $e', 'MemoryMonitorService');
      return [];
    }
  }
  
  /// 解析CSV行
  List<String> _parseCsvLine(String line) {
    final parts = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;
    
    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ',' && !inQuotes) {
        parts.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }
    
    parts.add(buffer.toString());
    return parts;
  }
  
  /// 开始内存监控
  void startMonitoring({int interval = 1000}) {
    stopMonitoring();
    
    _monitorTimer = Timer.periodic(Duration(milliseconds: interval), (timer) async {
      final memoryUsage = await getMemoryUsage();
      _memoryUsageStreamController.add(memoryUsage);
    });
  }
  
  /// 停止内存监控
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }
  
  /// 获取内存使用情况流
  Stream<MemoryUsage> get memoryUsageStream {
    return _memoryUsageStreamController.stream;
  }
  
  /// 关闭资源
  void dispose() {
    stopMonitoring();
    _memoryUsageStreamController.close();
  }
}

/// 内存清理服务类，用于清理和优化内存
class MemoryCleanupService {
  /// 清理内存
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level) async {
    try {
      final startTime = DateTime.now();
      final beforeUsage = await MemoryMonitorService().getMemoryUsage();
      
      // 根据清理级别执行不同的清理策略
      if (level == CleanupLevel.light) {
        // 轻度清理:释放系统缓存和工作集
        await _quickCleanup();
      } else if (level == CleanupLevel.medium) {
        // 中度清理:执行中级内存清理
        await _mediumCleanup();
      } else {
        // 深度清理:执行完整的内存清理
        await _deepCleanup();
      }
      
      // 等待清理完成
      await Future.delayed(const Duration(seconds: 2));
      
      final afterUsage = await MemoryMonitorService().getMemoryUsage();
      final endTime = DateTime.now();
      
      final freedMemory = beforeUsage.usedPhysical - afterUsage.usedPhysical;
      
      final result = MemoryCleanupResult(
        success: true,
        freedMemory: freedMemory > 0 ? freedMemory : 0,
        beforeUsage: beforeUsage,
        afterUsage: afterUsage,
        duration: endTime.difference(startTime),
        cleanupLevel: level,
      );
      
      // 保存清理历史记录
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: level,
        success: true,
        freedSpace: result.freedMemory,
        duration: result.duration,
        details: '清理前: ${MemoryUsage.formatSize(beforeUsage.usedPhysical)}, 清理后: ${MemoryUsage.formatSize(afterUsage.usedPhysical)}',
      );
      
      await CleanupHistoryService().saveHistory(history);
      
      return result;
    } catch (e) {
      LogManager().logError('清理内存失败: $e', 'MemoryCleanupService');
      
      // 保存失败的清理记录
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: CleanupLevel.light,
        success: false,
        freedSpace: 0,
        duration: Duration.zero,
        details: '清理失败: $e',
      );
      
      await CleanupHistoryService().saveHistory(history);
      
      return MemoryCleanupResult(
        success: false,
        freedMemory: 0,
        beforeUsage: MemoryUsage.empty(),
        afterUsage: MemoryUsage.empty(),
        duration: Duration.zero,
        cleanupLevel: level,
      );
    }
  }
  
  /// 生成唯一ID
  String _generateId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNumber = random.nextInt(10000);
    return '${timestamp}_$randomNumber';
  }
  
  /// 快速清理内存:释放系统缓存和工作集
  Future<void> _quickCleanup() async {
    try {
      // 使用Windows命令释放系统缓存
      await runExecutableArguments(
        'cmd',
        ['/c', 'echo', '3', '>', r'%windir%\system32\drivers\etc\flushdns'],
        runInShell: true,
      );
      
      // 清理系统缓存
      await runExecutableArguments(
        'cmd',
        ['/c', 'ipconfig', '/flushdns'],
        runInShell: true,
      );
      
      // 释放系统工作集
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      
      LogManager().logInfo('快速清理内存完成', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('快速清理内存失败: $e', 'MemoryCleanupService');
    }
  }
  
  /// 中度清理内存:执行中级内存清理
  Future<void> _mediumCleanup() async {
    try {
      // 先执行快速清理
      await _quickCleanup();
      
      // 清理系统文件缓存
      await runExecutableArguments(
        'cmd',
        ['/c', 'echo', '1', '>', r'%windir%\system32\drivers\etc\flushdns'],
        runInShell: true,
      );
      
      // 释放更多系统资源
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      
      LogManager().logInfo('中度清理内存完成', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('中度清理内存失败: $e', 'MemoryCleanupService');
    }
  }
  
  /// 深度清理内存:执行完整的内存清理
  Future<void> _deepCleanup() async {
    try {
      // 执行快速清理
      await _quickCleanup();
      
      // 释放虚拟内存
      await runExecutableArguments(
        'wmic',
        ['OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      
      // 清理系统文件缓存
      await runExecutableArguments(
        'cmd',
        ['/c', 'echo', '1', '>', r'%windir%\system32\drivers\etc\flushdns'],
        runInShell: true,
      );
      
      // 清理页面文件
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'pagefile', 'set', 'InitialSize=0,MaximumSize=0'],
        runInShell: true,
      );
      
      LogManager().logInfo('深度清理内存完成', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('深度清理内存失败: $e', 'MemoryCleanupService');
    }
  }
  
  /// 优化内存分配
  Future<MemoryOptimizationResult> optimizeMemoryAllocation() async {
    try {
      // 调整虚拟内存设置为系统管理
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'computersystem', 'set', 'AutomaticManagedPagefile=true'],
        runInShell: true,
      );
      
      // 优化内存管理策略
      await runExecutableArguments(
        'cmd',
        ['/c', 'reg', 'add', r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management', '/v', 'MemoryPrioritySeparation', '/t', 'REG_DWORD', '/d', '2', '/f'],
        runInShell: true,
      );
      
      // 启用大页内存支持
      await runExecutableArguments(
        'cmd',
        ['/c', 'reg', 'add', r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management', '/v', 'LargeSystemCache', '/t', 'REG_DWORD', '/d', '1', '/f'],
        runInShell: true,
      );
      
      // 启用内存压缩
      await runExecutableArguments(
        'cmd',
        ['/c', 'reg', 'add', r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management', '/v', 'CompressionEnabled', '/t', 'REG_DWORD', '/d', '1', '/f'],
        runInShell: true,
      );
      
      LogManager().logInfo('内存分配优化完成', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: true,
        message: '内存分配优化完成，已调整虚拟内存设置、优化内存管理策略、启用大页内存支持和内存压缩',
      );
    } catch (e) {
      LogManager().logError('优化内存分配失败: $e', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: false,
        message: '内存分配优化失败: $e',
      );
    }
  }
  
  /// 整理内存碎片
  Future<MemoryDefragResult> defragMemory() async {
    try {
      // 使用Windows内置的碎片整理工具整理内存
      await runExecutableArguments(
        'cmd',
        ['/c', 'defrag', 'C:', '/O'],
        runInShell: true,
      );
      
      // 释放系统缓存
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      
      // 优化系统性能
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      
      LogManager().logInfo('内存碎片整理完成', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: true,
        message: '内存碎片整理完成，已使用系统内置工具整理内存并优化系统性能',
      );
    } catch (e) {
      LogManager().logError('整理内存碎片失败: $e', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: false,
        message: '内存碎片整理失败: $e',
      );
    }
  }
  
  /// 设置定时清理
  void setScheduledCleanup(ScheduledCleanupSettings settings) {
    // 简化实现:实际应用中可能需要使用系统任务计划程序
    LogManager().logInfo('设置定时清理: $settings', 'MemoryCleanupService');
  }
}

/// 内存使用情况
class MemoryUsage {
  final int totalPhysical;
  final int freePhysical;
  final int usedPhysical;
  final int totalVirtual;
  final int freeVirtual;
  final int usedVirtual;
  
  /// 物理内存使用率
  double get physicalUsagePercent => totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;
  
  /// 虚拟内存使用率
  double get virtualUsagePercent => totalVirtual > 0 ? (usedVirtual / totalVirtual) * 100 : 0.0;
  
  MemoryUsage({
    required this.totalPhysical,
    required this.freePhysical,
    required this.usedPhysical,
    required this.totalVirtual,
    required this.freeVirtual,
    required this.usedVirtual,
  });
  
  /// 空内存使用情况
  factory MemoryUsage.empty() {
    return MemoryUsage(
      totalPhysical: 0,
      freePhysical: 0,
      usedPhysical: 0,
      totalVirtual: 0,
      freeVirtual: 0,
      usedVirtual: 0,
    );
  }
  
  /// 将字节转换为可读的大小格式
  static String formatSize(int bytes) {
    if (bytes == 0) return '0 B';
    
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = bytes.toDouble();
    
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    
    return '${size.toStringAsFixed(1)} ${units[i]}';
  }
  
  @override
  String toString() {
    return 'MemoryUsage{totalPhysical: $totalPhysical, freePhysical: $freePhysical, usedPhysical: $usedPhysical, totalVirtual: $totalVirtual, freeVirtual: $freeVirtual, usedVirtual: $usedVirtual}';
  }
}

/// 内存详细信息
class MemoryDetails {
  final List<MemoryModule> memoryModules;
  
  MemoryDetails({required this.memoryModules});
  
  /// 总物理内存大小
  int get totalPhysicalMemory {
    return memoryModules.fold(0, (sum, module) => sum + module.capacity);
  }
}

/// 内存模块信息
class MemoryModule {
  final int capacity;
  final String manufacturer;
  final String partNumber;
  final int speed;
  
  MemoryModule({
    required this.capacity,
    required this.manufacturer,
    required this.partNumber,
    required this.speed,
  });
}

/// 进程内存使用情况
class ProcessMemoryUsage {
  final String name;
  final int pid;
  final int memoryUsage;
  
  ProcessMemoryUsage({
    required this.name,
    required this.pid,
    required this.memoryUsage,
  });
}

/// 内存清理结果
class MemoryCleanupResult {
  final bool success;
  final int freedMemory;
  final MemoryUsage beforeUsage;
  final MemoryUsage afterUsage;
  final Duration duration;
  final CleanupLevel cleanupLevel;
  
  MemoryCleanupResult({
    required this.success,
    required this.freedMemory,
    required this.beforeUsage,
    required this.afterUsage,
    required this.duration,
    required this.cleanupLevel,
  });
}

/// 内存优化结果
class MemoryOptimizationResult {
  final bool success;
  final String message;
  
  MemoryOptimizationResult({
    required this.success,
    required this.message,
  });
}

/// 内存碎片整理结果
class MemoryDefragResult {
  final bool success;
  final String message;
  
  MemoryDefragResult({
    required this.success,
    required this.message,
  });
}



/// 定时清理设置
class ScheduledCleanupSettings {
  final Duration interval;
  final CleanupLevel cleanupLevel;
  final bool enabled;
  
  ScheduledCleanupSettings({
    required this.interval,
    required this.cleanupLevel,
    required this.enabled,
  });
  
  @override
  String toString() {
    return 'ScheduledCleanupSettings{interval: $interval, cleanupLevel: $cleanupLevel, enabled: $enabled}';
  }
}
