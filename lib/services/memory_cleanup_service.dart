/// 鏂囦欢鍚? memory_cleanup_service.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-11-30
/// 鎻忚堪: 鍐呭瓨娓呯悊鏈嶅姟锛屾彁渚涘唴瀛樼洃鎺с€佹竻鐞嗗拰浼樺寲鍔熻兘
/// 浣滆€? Sut

import 'dart:async';
import 'dart:math';
import '../modules/log_manager.dart';
import '../models/cleanup_history.dart' show CleanupLevel, CleanupType, CleanupHistory;
import 'cleanup_history_service.dart';
import 'package:process_run/process_run.dart';

/// 鍐呭瓨鐩戞帶鏈嶅姟绫伙紝鐢ㄤ簬鑾峰彇鍐呭瓨浣跨敤鎯呭喌
class MemoryMonitorService {
  Timer? _monitorTimer;
  final StreamController<MemoryUsage> _memoryUsageStreamController = StreamController<MemoryUsage>.broadcast();
  
  /// 鑾峰彇鍐呭瓨浣跨敤鎯呭喌
  Future<MemoryUsage> getMemoryUsage() async {
    try {
      // 浣跨敤wmic鍛戒护鑾峰彇鍐呭瓨淇℃伅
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
        
        // 灏咾B杞崲涓哄瓧鑺?        final totalPhysicalBytes = totalPhysical * 1024;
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
      LogManager.logError('鑾峰彇鍐呭瓨浣跨敤鎯呭喌澶辫触: $e', 'MemoryMonitorService');
      return MemoryUsage.empty();
    }
  }
  
  /// 鑾峰彇鍐呭瓨璇︾粏淇℃伅
  Future<MemoryDetails> getMemoryDetails() async {
    try {
      // 鑾峰彇鐗╃悊鍐呭瓨纭欢淇℃伅
      final memoryInfoResult = await runExecutableArguments(
        'wmic',
        ['memorychip', 'get', 'Capacity,Manufacturer,PartNumber,Speed', '/value'],
        runInShell: true,
      );
      
      final memoryInfoOutput = memoryInfoResult.stdout.toString();
      final memoryModules = <MemoryModule>[];
      
      // 瑙ｆ瀽鍐呭瓨妯″潡淇℃伅
      final memoryBlocks = memoryInfoOutput.split('\r\n\r\n');
      for (final block in memoryBlocks) {
        if (block.isEmpty) continue;
        
        final capacityMatch = RegExp(r'Capacity=(\d+)').firstMatch(block);
        final manufacturerMatch = RegExp(r'Manufacturer=(.*)').firstMatch(block);
        final partNumberMatch = RegExp(r'PartNumber=(.*)').firstMatch(block);
        final speedMatch = RegExp(r'Speed=(\d+)').firstMatch(block);
        
        if (capacityMatch != null) {
          final capacity = int.parse(capacityMatch.group(1)!);
          final manufacturer = manufacturerMatch?.group(1)?.trim() ?? '鏈煡';
          final partNumber = partNumberMatch?.group(1)?.trim() ?? '鏈煡';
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
      LogManager.logError('鑾峰彇鍐呭瓨璇︾粏淇℃伅澶辫触: $e', 'MemoryMonitorService');
      return MemoryDetails(memoryModules: []);
    }
  }
  
  /// 鑾峰彇杩涚▼鍐呭瓨浣跨敤鍒楄〃
  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage() async {
    try {
      // 浣跨敤tasklist鍛戒护鑾峰彇杩涚▼鍐呭瓨浣跨敤鎯呭喌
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
        
        // 瑙ｆ瀽CSV鏍煎紡
        final parts = _parseCsvLine(line);
        if (parts.length >= 5) {
          final name = parts[0].trim();
          final pid = int.parse(parts[1].trim());
          final memUsageStr = parts[4].trim().replaceAll(',', '');
          final memUsage = int.parse(memUsageStr);
          
          processMemoryList.add(ProcessMemoryUsage(
            name: name,
            pid: pid,
            memoryUsage: memUsage * 1024, // 杞崲涓哄瓧鑺?          ));
        }
      }
      
      // 鎸夊唴瀛樹娇鐢ㄩ噺鎺掑簭
      processMemoryList.sort((a, b) => b.memoryUsage.compareTo(a.memoryUsage));
      
      return processMemoryList;
    } catch (e) {
      LogManager.logError('鑾峰彇杩涚▼鍐呭瓨浣跨敤鍒楄〃澶辫触: $e', 'MemoryMonitorService');
      return [];
    }
  }
  
  /// 瑙ｆ瀽CSV琛?  List<String> _parseCsvLine(String line) {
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
  
  /// 寮€濮嬪唴瀛樼洃鎺?  void startMonitoring({int interval = 1000}) {
    stopMonitoring();
    
    _monitorTimer = Timer.periodic(Duration(milliseconds: interval), (timer) async {
      final memoryUsage = await getMemoryUsage();
      _memoryUsageStreamController.add(memoryUsage);
    });
  }
  
  /// 鍋滄鍐呭瓨鐩戞帶
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }
  
  /// 鑾峰彇鍐呭瓨浣跨敤鎯呭喌娴?  Stream<MemoryUsage> get memoryUsageStream {
    return _memoryUsageStreamController.stream;
  }
  
  /// 鍏抽棴璧勬簮
  void dispose() {
    stopMonitoring();
    _memoryUsageStreamController.close();
  }
}

/// 鍐呭瓨娓呯悊鏈嶅姟绫伙紝鐢ㄤ簬娓呯悊鍜屼紭鍖栧唴瀛?class MemoryCleanupService {
  /// 娓呯悊鍐呭瓨
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level) async {
    try {
      final startTime = DateTime.now();
      final beforeUsage = await MemoryMonitorService().getMemoryUsage();
      
      // 鏍规嵁娓呯悊绾у埆鎵ц涓嶅悓鐨勬竻鐞嗙瓥鐣?      if (level == CleanupLevel.quick) {
        // 蹇€熸竻鐞嗭細閲婃斁绯荤粺缂撳瓨鍜屽伐浣滈泦
        await _quickCleanup();
      } else {
        // 娣卞害娓呯悊锛氭墽琛屽畬鏁寸殑鍐呭瓨娓呯悊
        await _deepCleanup();
      }
      
      // 绛夊緟娓呯悊瀹屾垚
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
      
      // 淇濆瓨娓呯悊鍘嗗彶璁板綍
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: level,
        success: true,
        freedSpace: result.freedMemory,
        duration: result.duration,
        details: '娓呯悊鍓? ${MemoryUsage.formatSize(beforeUsage.usedPhysical)}, 娓呯悊鍚? ${MemoryUsage.formatSize(afterUsage.usedPhysical)}',
      );
      
      await CleanupHistoryService().saveHistory(history);
      
      return result;
    } catch (e) {
      LogManager.logError('娓呯悊鍐呭瓨澶辫触: $e', 'MemoryCleanupService');
      
      // 淇濆瓨澶辫触鐨勬竻鐞嗗巻鍙茶褰?      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: CleanupLevel.quick,
        success: false,
        freedSpace: 0,
        duration: Duration.zero,
        details: '娓呯悊澶辫触: $e',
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
  
  /// 鐢熸垚鍞竴ID
  String _generateId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNumber = random.nextInt(10000);
    return '${timestamp}_$randomNumber';
  }
  
  /// 蹇€熸竻鐞嗗唴瀛橈細閲婃斁绯荤粺缂撳瓨鍜屽伐浣滈泦
  Future<void> _quickCleanup() async {
    try {
      // 浣跨敤Windows鍛戒护閲婃斁绯荤粺缂撳瓨
      await runExecutableArguments(
        'cmd',
        ['/c', 'echo', '3', '>', r'%windir%\system32\drivers\etc\flushdns'],
        runInShell: true,
      );
      
      // 娓呯悊绯荤粺缂撳瓨
      await runExecutableArguments(
        'cmd',
        ['/c', 'ipconfig', '/flushdns'],
        runInShell: true,
      );
      
      // 閲婃斁绯荤粺宸ヤ綔闆?      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      
      LogManager.logInfo('蹇€熸竻鐞嗗唴瀛樺畬鎴?, 'MemoryCleanupService');
    } catch (e) {
      LogManager.logError('蹇€熸竻鐞嗗唴瀛樺け璐? $e', 'MemoryCleanupService');
    }
  }
  
  /// 娣卞害娓呯悊鍐呭瓨锛氭墽琛屽畬鏁寸殑鍐呭瓨娓呯悊
  Future<void> _deepCleanup() async {
    try {
      // 鎵ц蹇€熸竻鐞?      await _quickCleanup();
      
      // 閲婃斁寰呮満鍐呭瓨
      await runExecutableArguments(
        'wmic',
        ['OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      
      // 娓呯悊绯荤粺鏂囦欢缂撳瓨
      await runExecutableArguments(
        'cmd',
        ['/c', 'echo', '1', '>', r'%windir%\system32\drivers\etc\flushdns'],
        runInShell: true,
      );
      
      // 娓呯悊椤甸潰鏂囦欢
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'pagefile', 'set', 'InitialSize=0,MaximumSize=0'],
        runInShell: true,
      );
      
      LogManager.logInfo('娣卞害娓呯悊鍐呭瓨瀹屾垚', 'MemoryCleanupService');
    } catch (e) {
      LogManager.logError('娣卞害娓呯悊鍐呭瓨澶辫触: $e', 'MemoryCleanupService');
    }
  }
  
  /// 浼樺寲鍐呭瓨鍒嗛厤
  Future<MemoryOptimizationResult> optimizeMemoryAllocation() async {
    try {
      // 璋冩暣铏氭嫙鍐呭瓨璁剧疆涓虹郴缁熺鐞?      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'computersystem', 'set', 'AutomaticManagedPagefile=true'],
        runInShell: true,
      );
      
      // 浼樺寲鍐呭瓨绠＄悊绛栫暐
      await runExecutableArguments(
        'cmd',
        ['/c', 'reg', 'add', r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management', '/v', 'MemoryPrioritySeparation', '/t', 'REG_DWORD', '/d', '2', '/f'],
        runInShell: true,
      );
      
      // 鍚敤澶ч〉鍐呭瓨鏀寔
      await runExecutableArguments(
        'cmd',
        ['/c', 'reg', 'add', r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management', '/v', 'LargeSystemCache', '/t', 'REG_DWORD', '/d', '1', '/f'],
        runInShell: true,
      );
      
      // 鍚敤鍐呭瓨鍘嬬缉
      await runExecutableArguments(
        'cmd',
        ['/c', 'reg', 'add', r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management', '/v', 'CompressionEnabled', '/t', 'REG_DWORD', '/d', '1', '/f'],
        runInShell: true,
      );
      
      LogManager.logInfo('鍐呭瓨鍒嗛厤浼樺寲瀹屾垚', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: true,
        message: '鍐呭瓨鍒嗛厤浼樺寲瀹屾垚锛屽凡璋冩暣铏氭嫙鍐呭瓨璁剧疆銆佷紭鍖栧唴瀛樼鐞嗙瓥鐣ャ€佸惎鐢ㄥぇ椤靛唴瀛樻敮鎸佸拰鍐呭瓨鍘嬬缉',
      );
    } catch (e) {
      LogManager.logError('浼樺寲鍐呭瓨鍒嗛厤澶辫触: $e', 'MemoryCleanupService');
      return MemoryOptimizationResult(
        success: false,
        message: '鍐呭瓨鍒嗛厤浼樺寲澶辫触: $e',
      );
    }
  }
  
  /// 鏁寸悊鍐呭瓨纰庣墖
  Future<MemoryDefragResult> defragMemory() async {
    try {
      // 浣跨敤Windows鍐呯疆鐨勭鐗囨暣鐞嗗伐鍏锋暣鐞嗗唴瀛?      await runExecutableArguments(
        'cmd',
        ['/c', 'defrag', 'C:', '/O'],
        runInShell: true,
      );
      
      // 閲婃斁绯荤粺缂撳瓨
      await runExecutableArguments(
        'cmd',
        ['/c', 'wmic', 'OS', 'Call', 'FreeSpace', '/value'],
        runInShell: true,
      );
      
      // 浼樺寲绯荤粺鎬ц兘
      await runExecutableArguments(
        'cmd',
        ['/c', 'rundll32.exe', 'advapi32.dll,ProcessIdleTasks'],
        runInShell: true,
      );
      
      LogManager.logInfo('鍐呭瓨纰庣墖鏁寸悊瀹屾垚', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: true,
        message: '鍐呭瓨纰庣墖鏁寸悊瀹屾垚锛屽凡浣跨敤绯荤粺鍐呯疆宸ュ叿鏁寸悊鍐呭瓨骞朵紭鍖栫郴缁熸€ц兘',
      );
    } catch (e) {
      LogManager.logError('鏁寸悊鍐呭瓨纰庣墖澶辫触: $e', 'MemoryCleanupService');
      return MemoryDefragResult(
        success: false,
        message: '鍐呭瓨纰庣墖鏁寸悊澶辫触: $e',
      );
    }
  }
  
  /// 璁剧疆瀹氭椂娓呯悊
  void setScheduledCleanup(ScheduledCleanupSettings settings) {
    // 绠€鍖栧疄鐜帮細瀹為檯搴旂敤涓彲鑳介渶瑕佷娇鐢ㄧ郴缁熶换鍔¤鍒掔▼搴?    LogManager.logInfo('璁剧疆瀹氭椂娓呯悊: $settings', 'MemoryCleanupService');
  }
}

/// 鍐呭瓨浣跨敤鎯呭喌
class MemoryUsage {
  final int totalPhysical;
  final int freePhysical;
  final int usedPhysical;
  final int totalVirtual;
  final int freeVirtual;
  final int usedVirtual;
  
  /// 鐗╃悊鍐呭瓨浣跨敤鐜?  double get physicalUsagePercent => totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;
  
  /// 铏氭嫙鍐呭瓨浣跨敤鐜?  double get virtualUsagePercent => totalVirtual > 0 ? (usedVirtual / totalVirtual) * 100 : 0.0;
  
  MemoryUsage({
    required this.totalPhysical,
    required this.freePhysical,
    required this.usedPhysical,
    required this.totalVirtual,
    required this.freeVirtual,
    required this.usedVirtual,
  });
  
  /// 绌哄唴瀛樹娇鐢ㄦ儏鍐?  factory MemoryUsage.empty() {
    return MemoryUsage(
      totalPhysical: 0,
      freePhysical: 0,
      usedPhysical: 0,
      totalVirtual: 0,
      freeVirtual: 0,
      usedVirtual: 0,
    );
  }
  
  /// 灏嗗瓧鑺傝浆鎹负鍙鐨勫ぇ灏忔牸寮?  static String formatSize(int bytes) {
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

/// 鍐呭瓨璇︾粏淇℃伅
class MemoryDetails {
  final List<MemoryModule> memoryModules;
  
  MemoryDetails({required this.memoryModules});
  
  /// 鎬荤墿鐞嗗唴瀛樺ぇ灏?  int get totalPhysicalMemory {
    return memoryModules.fold(0, (sum, module) => sum + module.capacity);
  }
}

/// 鍐呭瓨妯″潡淇℃伅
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

/// 杩涚▼鍐呭瓨浣跨敤鎯呭喌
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

/// 鍐呭瓨娓呯悊缁撴灉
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

/// 鍐呭瓨浼樺寲缁撴灉
class MemoryOptimizationResult {
  final bool success;
  final String message;
  
  MemoryOptimizationResult({
    required this.success,
    required this.message,
  });
}

/// 鍐呭瓨纰庣墖鏁寸悊缁撴灉
class MemoryDefragResult {
  final bool success;
  final String message;
  
  MemoryDefragResult({
    required this.success,
    required this.message,
  });
}



/// 瀹氭椂娓呯悊璁剧疆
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

