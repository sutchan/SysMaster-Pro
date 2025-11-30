/// :? memory_cleanup_service.dart
/// : 1.0.7
/// : 2025-11-30
/// : 
/// : Sut

import 'dart:async';
import 'dart:math';
import '../modules/log_manager.dart';
import '../models/cleanup_history.dart' show CleanupLevel, CleanupType, CleanupHistory;
import 'cleanup_history_service.dart';
import 'package:process_run/process_run.dart';

/// 
class MemoryMonitorService {
  Timer? _monitorTimer;
  final StreamController<MemoryUsage> _memoryUsageStreamController = StreamController<MemoryUsage>.broadcast();
  
  /// 
  Future<MemoryUsage> getMemoryUsage() async {
    try {
      // wmic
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
        
        // B?        final totalPhysicalBytes = totalPhysical * 1024;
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
      LogManager().logError(': $e', 'MemoryMonitorService');
      return MemoryUsage.empty();
    }
  }
  
  /// 
  Future<MemoryDetails> getMemoryDetails() async {
    try {
      // 
      final memoryInfoResult = await runExecutableArguments(
        'wmic',
        ['memorychip', 'get', 'Capacity,Manufacturer,PartNumber,Speed', '/value'],
        runInShell: true,
      );
      
      final memoryInfoOutput = memoryInfoResult.stdout.toString();
      final memoryModules = <MemoryModule>[];
      
      // 
      final memoryBlocks = memoryInfoOutput.split('\r\n\r\n');
      for (final block in memoryBlocks) {
        if (block.isEmpty) continue;
        
        final capacityMatch = RegExp(r'Capacity=(\d+)').firstMatch(block);
        final manufacturerMatch = RegExp(r'Manufacturer=(.*)').firstMatch(block);
        final partNumberMatch = RegExp(r'PartNumber=(.*)').firstMatch(block);
        final speedMatch = RegExp(r'Speed=(\d+)').firstMatch(block);
        
        if (capacityMatch != null) {
          final capacity = int.parse(capacityMatch.group(1)!);
          final manufacturer = manufacturerMatch?.group(1)?.trim() ?? '';
          final partNumber = partNumberMatch?.group(1)?.trim() ?? '';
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
      LogManager().logError(': $e', 'MemoryMonitorService');
      return MemoryDetails(memoryModules: []);
    }
  }
  
  /// 
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage() async {
    try {
      // tasklist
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
        
        // CSV
        final parts = _parseCsvLine(line);
        if (parts.length >= 5) {
          final name = parts[0].trim();
          final pid = int.parse(parts[1].trim());
          final memUsageStr = parts[4].trim().replaceAll(',', '');
          final memUsage = int.parse(memUsageStr);
          
          processMemoryList.add(ProcessMemoryUsage(
            name: name,
            pid: pid,
            memoryUsage: memUsage * 1024, // ?          ));
        }
      }
      
      // 
      processMemoryList.sort((a, b) => b.memoryUsage.compareTo(a.memoryUsage));
      
      return processMemoryList;
    } catch (e) {
      LogManager().logError(': $e', 'MemoryMonitorService');
      return [];
    }
  }
  
  /// CSV?  List<String> _parseCsvLine(String line) {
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
  
  /// ?  void startMonitoring({int interval = 1000}) {
    stopMonitoring();
    
    _monitorTimer = Timer.periodic(Duration(milliseconds: interval), (timer) async {
      final memoryUsage = await getMemoryUsage();
      _memoryUsageStreamController.add(memoryUsage);
    });
  }
  
  /// 
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }
  
  /// ?  Stream<MemoryUsage> get memoryUsageStream {
    return _memoryUsageStreamController.stream;
  }
  
  /// 
  void dispose() {
    stopMonitoring();
    _memoryUsageStreamController.close();
  }
}

/// ?class MemoryCleanupService {
  /// 
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level) async {
    try {
      final startTime = DateTime.now();
      final beforeUsage = await MemoryMonitorService().getMemoryUsage();
      
      // ?      if (level == CleanupLevel.light) {
        // :
        await _quickCleanup();
      } else if (level == CleanupLevel.medium) {
        // :
        await _mediumCleanup();
      } else {
        // :?        await _deepCleanup();
      }
      
      // 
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
      
      // 
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: level,
        success: true,
        freedSpace: result.freedMemory,
        duration: result.duration,
        details: '? ${MemoryUsage.formatSize(beforeUsage.usedPhysical)}, ? ${MemoryUsage.formatSize(afterUsage.usedPhysical)}',
      );
      
      await CleanupHistoryService().saveHistory(history);
      
      return result;
    } catch (e) {
      LogManager().logError(': $e', 'MemoryCleanupService');
      
      // ?      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: CleanupLevel.light,
        success: false,
        freedSpace: 0,
        duration: Duration.zero,
        details: ': $e',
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
  
  /// ID
  String _generateId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNumber = random.nextInt(10000);
    return '${timestamp}_$randomNumber';
  }
  
  /// ?
  Future<void> _quickCleanup() async {
    try {
      // Windows
      await runExecutableArguments(
        'cmd',
        ['/c', 'echo', '3', '>', r'%windir%\system32\drivers\etc\flushdns'],
        runInShell: true,
      );
      
      // 
      await runExecutableArguments(
        'cmd',
        ['/c', 'ipconfig', '/flushdns'],
        runInShell: true,
      );
      
      // ?      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      
      LogManager().logInfo('?, 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError('? $e', 'MemoryCleanupService');
    }
  }
  
  /// :
  Future<void> _mediumCleanup() async {
    try {
      // ?      await _quickCleanup();
      
      // :
      await runExecutableArguments(
        'cmd',
        ['/c', 'echo', '1', '>', r'%windir%\system32\drivers\etc\flushdns'],
        runInShell: true,
      );
      
      // 
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      
      LogManager().logInfo('', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError(': $e', 'MemoryCleanupService');
    }
  }
  
  /// :?  Future<void> _deepCleanup() async {
    try {
      // ?      await _quickCleanup();
      
      // 
      await runExecutableArguments(
        'wmic',
        ['OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      
      // :
      await runExecutableArguments(
        'cmd',
        ['/c', 'echo', '1', '>', r'%windir%\system32\drivers\etc\flushdns'],
        runInShell: true,
      );
      
      // :
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'pagefile', 'set', 'InitialSize=0,MaximumSize=0'],
        runInShell: true,
      );
      
      LogManager().logInfo('', 'MemoryCleanupService');
    } catch (e) {
      LogManager().logError(': $e', 'MemoryCleanupService');
    }
  }
  
  /// 
  Future<MemoryOptimizationResult> optimizeMemoryAllocation() async {
    try {
      // ?      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'computersystem', 'set', 'AutomaticManagedPagefile=true'],
        runInShell: true,
      );
      
      // 
      await runExecutableArguments(
        'cmd',
        ['/c', 'reg', 'add', r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management', '/v', 'MemoryPrioritySeparation', '/t', 'REG_DWORD', '/d', '2', '/f'],
        runInShell: true,
      );
      
      // 
      await runExecutableArguments(
        'cmd',
        ['/c', 'reg', 'add', r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management', '/v', 'LargeSystemCache', '/t', 'REG_DWORD', '/d', '1', '/f'],
        runInShell: true,
      );
      
      // 
      await runExecutableArguments(
        'cmd',
        ['/c', 'reg', 'add', r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management', '/v', 'CompressionEnabled', '/t', 'REG_DWORD', '/d', '1', '/f'],
        runInShell: true,
      );
      
      LogManager().logInfo('', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: true,
        message: '',
      );
    } catch (e) {
      LogManager().logError(': $e', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: false,
        message: ': $e',
      );
    }
  }
  
  /// 
  Future<MemoryDefragResult> defragMemory() async {
    try {
      // Windows?      await runExecutableArguments(
        'cmd',
        ['/c', 'defrag', 'C:', '/O'],
        runInShell: true,
      );
      
      // 
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      
      // 
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      
      LogManager().logInfo('', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: true,
        message: '',
      );
    } catch (e) {
      LogManager().logError(': $e', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: false,
        message: ': $e',
      );
    }
  }
  
  /// 
  void setScheduledCleanup(ScheduledCleanupSettings settings) {
    // ??    LogManager().logInfo(': $settings', 'MemoryCleanupService');
  }
}

/// 
class MemoryUsage {
  final int totalPhysical;
  final int freePhysical;
  final int usedPhysical;
  final int totalVirtual;
  final int freeVirtual;
  final int usedVirtual;
  
  /// ?  double get physicalUsagePercent => totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;
  
  /// ?  double get virtualUsagePercent => totalVirtual > 0 ? (usedVirtual / totalVirtual) * 100 : 0.0;
  
  MemoryUsage({
    required this.totalPhysical,
    required this.freePhysical,
    required this.usedPhysical,
    required this.totalVirtual,
    required this.freeVirtual,
    required this.usedVirtual,
  });
  
  /// ?  factory MemoryUsage.empty() {
    return MemoryUsage(
      totalPhysical: 0,
      freePhysical: 0,
      usedPhysical: 0,
      totalVirtual: 0,
      freeVirtual: 0,
      usedVirtual: 0,
    );
  }
  
  /// ?  static String formatSize(int bytes) {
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

/// 
class MemoryDetails {
  final List<MemoryModule> memoryModules;
  
  MemoryDetails({required this.memoryModules});
  
  /// ?  int get totalPhysicalMemory {
    return memoryModules.fold(0, (sum, module) => sum + module.capacity);
  }
}

/// 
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

/// 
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

/// 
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

/// 
class MemoryOptimizationResult {
  final bool success;
  final String message;
  
  MemoryOptimizationResult({
    required this.success,
    required this.message,
  });
}

/// 
class MemoryDefragResult {
  final bool success;
  final String message;
  
  MemoryDefragResult({
    required this.success,
    required this.message,
  });
}



/// 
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

