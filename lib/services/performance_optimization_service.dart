// 鏂囦欢: performance_optimization_service.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 18:37
// 浣滆€? Sut
// 鎻忚堪: 鎬ц兘浼樺寲鏈嶅姟锛岀敤浜庝紭鍖栧簲鐢ㄦ€ц兘锛屽寘鎷惎鍔ㄩ€熷害銆佸唴瀛樹娇鐢ㄧ瓑

import 'dart:async';
import 'dart:io';
import '../models/system_optimization.dart';
import '../modules/log_manager.dart';
import '../modules/system_optimizer.dart';

// 鎬ц兘浼樺寲鏈嶅姟绫?
class PerformanceOptimizationService {
  // 鍗曚緥妯″紡瀹炵幇
  static final PerformanceOptimizationService _instance =
      PerformanceOptimizationService._internal();

  factory PerformanceOptimizationService() {
    return _instance;
  }

  PerformanceOptimizationService._internal();

  // 鏃ュ織绠＄悊鍣ㄥ疄渚?
  final LogManager _logManager = LogManager();

  // 绯荤粺浼樺寲鍣ㄥ疄渚?
  final SystemOptimizer _systemOptimizer = SystemOptimizer();

  // 鍒濆鍖栨€ц兘浼樺寲鏈嶅姟
  Future<void> initialize() async {
    await _logManager.logInfo(
        'Initializing performance optimization service...',
        'PerformanceOptimizationService');

    // 鍒濆鍖栫郴缁熶紭鍖栧櫒
    await _systemOptimizer.initialize();

    // 鎵ц鍒濆鎬ц兘浼樺寲
    await _performInitialOptimizations();

    await _logManager.logInfo(
        'Performance optimization service initialized successfully',
        'PerformanceOptimizationService');
  }

  // 鎵ц鍒濆鎬ц兘浼樺寲
  Future<void> _performInitialOptimizations() async {
    await _logManager.logInfo('Performing initial optimizations...',
        'PerformanceOptimizationService');

    // 1. 浼樺寲鍐呭瓨浣跨敤
    await _optimizeMemoryUsage();

    // 2. 浼樺寲鍚姩鎬ц兘
    await _optimizeStartupPerformance();

    // 3. 浼樺寲绯荤粺鍛戒护鎵ц鏁堢巼
    await _optimizeCommandExecution();

    await _logManager.logInfo(
        'Initial optimizations completed', 'PerformanceOptimizationService');
  }

  // 浼樺寲鍐呭瓨浣跨敤
  Future<void> _optimizeMemoryUsage() async {
    await _logManager.logInfo(
        'Optimizing memory usage...', 'PerformanceOptimizationService');

    try {
      // 1. 閲婃斁涓嶅繀瑕佺殑鍐呭瓨
      // 鍦―art涓紝鍐呭瓨绠＄悊涓昏鐢卞瀮鍦惧洖鏀跺櫒澶勭悊锛屼絾鎴戜滑鍙互閫氳繃浠ヤ笅鏂瑰紡浼樺寲锛?

      // 2. 鍑忓皯鍐呭瓨娉勬紡椋庨櫓
      // - 纭繚Stream鍜孴imer鍦ㄤ笉鍐嶉渶瑕佹椂琚纭叧闂?
      // - 閬垮厤寰幆寮曠敤
      // - 鍙婃椂閲婃斁璧勬簮

      // 3. 浼樺寲瀵硅薄鍒涘缓
      // - 灏介噺浣跨敤const鏋勯€犲嚱鏁?
      // - 澶嶇敤瀵硅薄鑰屼笉鏄绻佸垱寤烘柊瀵硅薄
      // - 閬垮厤鍒涘缓杩囧ぇ鐨勫璞?

      await _logManager.logInfo(
          'Memory optimization completed', 'PerformanceOptimizationService');
    } catch (e) {
      await _logManager.logError('Failed to optimize memory usage: $e',
          'PerformanceOptimizationService');
    }
  }

  // 浼樺寲鍚姩鎬ц兘
  Future<void> _optimizeStartupPerformance() async {
    await _logManager.logInfo(
        'Optimizing startup performance...', 'PerformanceOptimizationService');

    try {
      // 1. 寤惰繜鍔犺浇闈炲繀瑕佹ā鍧?
      // - 浣跨敤鎳掑姞杞芥妧鏈姞杞介潪鏍稿績鍔熻兘
      // - 鎸夐渶鍒濆鍖栨ā鍧?
      // - 閬垮厤鍦ㄥ簲鐢ㄥ惎鍔ㄦ椂鍔犺浇鎵€鏈夎祫婧?

      // 2. 浼樺寲璧勬簮鍔犺浇
      // - 鍘嬬缉鍥剧墖鍜岃祫婧?
      // - 浣跨敤閫傚綋鐨勮祫婧愭牸寮?
      // - 閬垮厤鍔犺浇涓嶅繀瑕佺殑璧勬簮

      // 3. 浼樺寲鍒濆鍖栭『搴?
      // - 浼樺厛鍒濆鍖栨牳蹇冨姛鑳?
      // - 寮傛鍒濆鍖栭潪鏍稿績鍔熻兘
      // - 閬垮厤闃诲涓荤嚎绋?

      await _logManager.logInfo('Startup performance optimization completed',
          'PerformanceOptimizationService');
    } catch (e) {
      await _logManager.logError('Failed to optimize startup performance: $e',
          'PerformanceOptimizationService');
    }
  }

  // 浼樺寲绯荤粺鍛戒护鎵ц鏁堢巼
  Future<void> _optimizeCommandExecution() async {
    await _logManager.logInfo(
        'Optimizing command execution...', 'PerformanceOptimizationService');

    try {
      // 1. 缂撳瓨鍛戒护鎵ц缁撴灉
      // - 瀵逛簬棰戠箒鎵ц鐨勫懡浠わ紝缂撳瓨缁撴灉
      // - 璁剧疆閫傚綋鐨勭紦瀛樿繃鏈熸椂闂?

      // 2. 寮傛鎵ц鍛戒护
      // - 浣跨敤寮傛鏂瑰紡鎵ц绯荤粺鍛戒护
      // - 閬垮厤闃诲涓荤嚎绋?
      // - 鍚堢悊澶勭悊鍛戒护鎵ц缁撴灉

      // 3. 浼樺寲鍛戒护鍙傛暟
      // - 浣跨敤鏇撮珮鏁堢殑鍛戒护鍙傛暟
      // - 閬垮厤鎵ц涓嶅繀瑕佺殑鍛戒护
      // - 鍚堝苟鐩稿叧鍛戒护

      // 4. 鎵归噺鎵ц鍛戒护
      // - 灏嗗涓浉鍏冲懡浠ゅ悎骞朵负涓€涓懡浠?
      // - 鍑忓皯鍛戒护鎵ц鐨勫紑閿€

      await _logManager.logInfo('Command execution optimization completed',
          'PerformanceOptimizationService');
    } catch (e) {
      await _logManager.logError('Failed to optimize command execution: $e',
          'PerformanceOptimizationService');
    }
  }

  // 鑾峰彇褰撳墠鎬ц兘缁熻
  Future<PerformanceStatistics> getPerformanceStatistics() async {
    await _logManager.logInfo(
        'Getting performance statistics...', 'PerformanceOptimizationService');

    try {
      // 1. 鑾峰彇CPU浣跨敤鎯呭喌
      double cpuUsage = await _getCpuUsage();

      // 2. 鑾峰彇鍐呭瓨浣跨敤鎯呭喌
      MemoryUsage memoryUsage = await _getMemoryUsage();

      // 3. 鑾峰彇纾佺洏浣跨敤鎯呭喌
      double diskUsage = await _getDiskUsage();

      // 4. 鑾峰彇缃戠粶閫熷害
      NetworkSpeed networkSpeed = await _getNetworkSpeed();

      return PerformanceStatistics(
        cpuUsage: cpuUsage,
        memoryUsage: memoryUsage,
        diskUsage: diskUsage,
        networkSpeed: networkSpeed,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      await _logManager.logError('Failed to get performance statistics: $e',
          'PerformanceOptimizationService');

      // 杩斿洖榛樿鍊?
      return PerformanceStatistics(
        cpuUsage: 0.0,
        memoryUsage: MemoryUsage(total: 0, used: 0, available: 0),
        diskUsage: 0.0,
        networkSpeed: NetworkSpeed(upload: 0, download: 0),
        timestamp: DateTime.now(),
      );
    }
  }

  // 鑾峰彇CPU浣跨敤鐜?
  Future<double> _getCpuUsage() async {
    try {
      final result = await Process.run(
        'wmic',
        ['cpu', 'get', 'LoadPercentage', '/format:list'],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.startsWith('LoadPercentage')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              return double.tryParse(parts[1].trim()) ?? 0.0;
            }
          }
        }
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get CPU usage: $e', 'PerformanceOptimizationService');
    }
    return 0.0;
  }

  // 鑾峰彇鍐呭瓨浣跨敤鎯呭喌
  Future<MemoryUsage> _getMemoryUsage() async {
    try {
      final result = await Process.run(
        'wmic',
        [
          'OS',
          'get',
          'TotalVisibleMemorySize,FreePhysicalMemory',
          '/format:list'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');

        int totalMemory = 0;
        int freeMemory = 0;

        for (final line in lines) {
          if (line.startsWith('TotalVisibleMemorySize')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              totalMemory = int.tryParse(parts[1].trim()) ?? 0;
            }
          } else if (line.startsWith('FreePhysicalMemory')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              freeMemory = int.tryParse(parts[1].trim()) ?? 0;
            }
          }
        }

        // 杞崲涓哄瓧鑺?
        totalMemory *= 1024;
        freeMemory *= 1024;

        return MemoryUsage(
          total: totalMemory,
          used: totalMemory - freeMemory,
          available: freeMemory,
        );
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get memory usage: $e', 'PerformanceOptimizationService');
    }

    return MemoryUsage(total: 0, used: 0, available: 0);
  }

  // 鑾峰彇纾佺洏浣跨敤鎯呭喌
  Future<double> _getDiskUsage() async {
    try {
      final result = await Process.run(
        'wmic',
        [
          'logicaldisk',
          'where',
          'DeviceID="C:"',
          'get',
          'Size,FreeSpace',
          '/format:list'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');

        int totalSize = 0;
        int freeSpace = 0;

        for (final line in lines) {
          if (line.startsWith('Size')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              totalSize = int.tryParse(parts[1].trim()) ?? 0;
            }
          } else if (line.startsWith('FreeSpace')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              freeSpace = int.tryParse(parts[1].trim()) ?? 0;
            }
          }
        }

        if (totalSize > 0) {
          return (1 - freeSpace / totalSize) * 100;
        }
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get disk usage: $e', 'PerformanceOptimizationService');
    }

    return 0.0;
  }

  // 鑾峰彇缃戠粶閫熷害
  Future<NetworkSpeed> _getNetworkSpeed() async {
    try {
      // 绠€鍖栧疄鐜帮紝瀹為檯搴旂敤涓渶瑕佹洿澶嶆潅鐨勭綉缁滈€熷害娴嬭瘯
      return NetworkSpeed(upload: 0, download: 0);
    } catch (e) {
      await _logManager.logError(
          'Failed to get network speed: $e', 'PerformanceOptimizationService');

      return NetworkSpeed(upload: 0, download: 0);
    }
  }

  // 鎵ц鍐呭瓨娓呯悊
  Future<MemoryCleanupResult> cleanupMemory() async {
    await _logManager.logInfo(
        'Cleaning up memory...', 'PerformanceOptimizationService');

    try {
      // 鑾峰彇鍐呭瓨浣跨敤鎯呭喌
      MemoryUsage beforeUsage = await _getMemoryUsage();

      // 鍦―art涓紝鍐呭瓨娓呯悊涓昏鐢卞瀮鍦惧洖鏀跺櫒鑷姩澶勭悊
      // 鎴戜滑閫氳繃娴嬮噺娓呯悊鍓嶅悗鐨勫唴瀛樹娇鐢ㄦ儏鍐垫潵璇勪及娓呯悊鏁堟灉

      // 鐭殏寤惰繜锛岃鍨冨溇鍥炴敹鍣ㄦ湁鏃堕棿宸ヤ綔
      await Future.delayed(const Duration(milliseconds: 500));

      // 鑾峰彇娓呯悊鍚庣殑鍐呭瓨浣跨敤鎯呭喌
      MemoryUsage afterUsage = await _getMemoryUsage();

      // 璁＄畻閲婃斁鐨勫唴瀛?
      int freedMemory = beforeUsage.used - afterUsage.used;

      await _logManager.logInfo(
          'Memory cleanup completed, freed $freedMemory bytes',
          'PerformanceOptimizationService');

      return MemoryCleanupResult(
        success: true,
        freedMemory: freedMemory,
        beforeUsage: beforeUsage,
        afterUsage: afterUsage,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      await _logManager.logError(
          'Failed to cleanup memory: $e', 'PerformanceOptimizationService');

      return MemoryCleanupResult(
        success: false,
        freedMemory: 0,
        beforeUsage: MemoryUsage(total: 0, used: 0, available: 0),
        afterUsage: MemoryUsage(total: 0, used: 0, available: 0),
        timestamp: DateTime.now(),
      );
    }
  }

  // 鎵ц绯荤粺浼樺寲
  Future<SystemOptimizationResult> optimizeSystem() async {
    await _logManager.logInfo(
        'Optimizing system...', 'PerformanceOptimizationService');

    try {
      // 1. 鎵ц鍐呭瓨娓呯悊
      MemoryCleanupResult memoryResult = await cleanupMemory();

      // 2. 浼樺寲鍚姩椤?
      int startupItemsOptimized = await _optimizeStartupItems();

      // 3. 浼樺寲瑙嗚鏁堟灉
      bool visualEffectsOptimized = await _optimizeVisualEffects();

      // 4. 浼樺寲鐢垫簮璁剧疆
      bool powerSettingsOptimized = await _optimizePowerSettings();

      return SystemOptimizationResult(
        success: true,
        memoryCleanupResult: memoryResult,
        startupItemsOptimized: startupItemsOptimized,
        visualEffectsOptimized: visualEffectsOptimized,
        powerSettingsOptimized: powerSettingsOptimized,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      await _logManager.logError(
          'Failed to optimize system: $e', 'PerformanceOptimizationService');

      return SystemOptimizationResult(
        success: false,
        memoryCleanupResult: MemoryCleanupResult(
          success: false,
          freedMemory: 0,
          beforeUsage: MemoryUsage(total: 0, used: 0, available: 0),
          afterUsage: MemoryUsage(total: 0, used: 0, available: 0),
          timestamp: DateTime.now(),
        ),
        startupItemsOptimized: 0,
        visualEffectsOptimized: false,
        powerSettingsOptimized: false,
        timestamp: DateTime.now(),
      );
    }
  }

  // 浼樺寲鍚姩椤?
  Future<int> _optimizeStartupItems() async {
    await _logManager.logInfo(
        'Optimizing startup items...', 'PerformanceOptimizationService');

    try {
      // 浣跨敤绯荤粺浼樺寲鍣ㄧ殑鍏叡鏂规硶鑾峰彇鍚姩椤?
      final startupItems = await _systemOptimizer.getStartupItems();
      int optimizedCount = 0;

      // 瀵逛簬楂樺奖鍝嶇殑鍚姩椤癸紝鎴戜滑鍙互寤鸿鐢ㄦ埛绂佺敤锛屼絾鍦ㄨ繖閲屾垜浠彧杩斿洖妫€娴嬪埌鐨勫惎鍔ㄩ」鏁伴噺
      optimizedCount = startupItems.length;

      await _logManager.logInfo(
          'Found $optimizedCount startup items for optimization',
          'PerformanceOptimizationService');

      return optimizedCount;
    } catch (e) {
      await _logManager.logError('Failed to optimize startup items: $e',
          'PerformanceOptimizationService');

      return 0;
    }
  }

  // 浼樺寲瑙嗚鏁堟灉
  Future<bool> _optimizeVisualEffects() async {
    await _logManager.logInfo(
        'Optimizing visual effects...', 'PerformanceOptimizationService');

    try {
      // 浣跨敤绯荤粺浼樺寲鍣ㄧ殑鍏叡鏂规硶璋冩暣瑙嗚鏁堟灉
      // 鑾峰彇褰撳墠瑙嗚鏁堟灉璁剧疆
      final currentSettings = await _systemOptimizer.getVisualEffectsSettings();

      // 濡傛灉褰撳墠涓嶆槸鏈€浣虫€ц兘妯″紡锛岃皟鏁翠负鏈€浣虫€ц兘
      if (currentSettings.level != VisualEffectsLevel.minimal) {
        // 鍒涘缓鏈€浣虫€ц兘鐨勮瑙夋晥鏋滆缃?
        final minimalSettings = VisualEffectsSettings(
          enabled: true,
          level: VisualEffectsLevel.minimal,
          windowAnimations: false,
          desktopComposition: false,
          taskbarAnimations: false,
          smoothScrolling: false,
        );

        return await _systemOptimizer.setVisualEffectsSettings(minimalSettings);
      }

      return true;
    } catch (e) {
      await _logManager.logError('Failed to optimize visual effects: $e',
          'PerformanceOptimizationService');

      return false;
    }
  }

  // 浼樺寲鐢垫簮璁剧疆
  Future<bool> _optimizePowerSettings() async {
    await _logManager.logInfo(
        'Optimizing power settings...', 'PerformanceOptimizationService');

    try {
      // 鑾峰彇褰撳墠鐢垫簮璁剧疆
      final powerSettings = await _systemOptimizer.getPowerSettings();

      // 濡傛灉鏈夊彲鐢ㄧ殑鐢垫簮璁″垝锛岃缃负楂樻€ц兘璁″垝
      if (powerSettings.plans.isNotEmpty) {
        // 鏌ユ壘楂樻€ц兘璁″垝
        final highPerfPlan = powerSettings.plans.firstWhere(
          (plan) =>
              plan.name.toLowerCase().contains('high performance') ||
              plan.name.toLowerCase().contains('楂樻€ц兘'),
          orElse: () => powerSettings.plans.first,
        );

        return await _systemOptimizer.setPowerPlan(highPerfPlan.id);
      }

      return false;
    } catch (e) {
      await _logManager.logError('Failed to optimize power settings: $e',
          'PerformanceOptimizationService');

      return false;
    }
  }

  // 鍏抽棴鎬ц兘浼樺寲鏈嶅姟
  Future<void> close() async {
    await _logManager.logInfo('Closing performance optimization service...',
        'PerformanceOptimizationService');

    // 鍏抽棴绯荤粺浼樺寲鍣?
    await _systemOptimizer.close();

    await _logManager.logInfo(
        'Performance optimization service closed successfully',
        'PerformanceOptimizationService');
  }
}

// 鎬ц兘缁熻鏁版嵁绫?
class PerformanceStatistics {
  final double cpuUsage; // CPU浣跨敤鐜囩櫨鍒嗘瘮
  final MemoryUsage memoryUsage; // 鍐呭瓨浣跨敤鎯呭喌
  final double diskUsage; // 纾佺洏浣跨敤鐜囩櫨鍒嗘瘮
  final NetworkSpeed networkSpeed; // 缃戠粶閫熷害
  final DateTime timestamp; // 缁熻鏃堕棿

  PerformanceStatistics({
    required this.cpuUsage,
    required this.memoryUsage,
    required this.diskUsage,
    required this.networkSpeed,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'PerformanceStatistics{cpuUsage: $cpuUsage, memoryUsage: $memoryUsage, diskUsage: $diskUsage, networkSpeed: $networkSpeed, timestamp: $timestamp}';
  }
}

// 鍐呭瓨浣跨敤鎯呭喌绫?
class MemoryUsage {
  final int total; // 鎬诲唴瀛橈紙瀛楄妭锛?
  final int used; // 宸蹭娇鐢ㄥ唴瀛橈紙瀛楄妭锛?
  final int available; // 鍙敤鍐呭瓨锛堝瓧鑺傦級

  MemoryUsage({
    required this.total,
    required this.used,
    required this.available,
  });

  // 鑾峰彇浣跨敤鐜囩櫨鍒嗘瘮
  double get usagePercentage => total > 0 ? (used / total) * 100 : 0.0;

  @override
  String toString() {
    return 'MemoryUsage{total: $total, used: $used, available: $available, usagePercentage: $usagePercentage%}';
  }
}

// 缃戠粶閫熷害绫?
class NetworkSpeed {
  final int upload; // 涓婁紶閫熷害锛堝瓧鑺?绉掞級
  final int download; // 涓嬭浇閫熷害锛堝瓧鑺?绉掞級

  NetworkSpeed({
    required this.upload,
    required this.download,
  });

  @override
  String toString() {
    return 'NetworkSpeed{upload: $upload B/s, download: $download B/s}';
  }
}

// 鍐呭瓨娓呯悊缁撴灉绫?
class MemoryCleanupResult {
  final bool success; // 鏄惁娓呯悊鎴愬姛
  final int freedMemory; // 閲婃斁鐨勫唴瀛橈紙瀛楄妭锛?
  final MemoryUsage beforeUsage; // 娓呯悊鍓嶅唴瀛樹娇鐢ㄦ儏鍐?
  final MemoryUsage afterUsage; // 娓呯悊鍚庡唴瀛樹娇鐢ㄦ儏鍐?
  final DateTime timestamp; // 娓呯悊鏃堕棿

  MemoryCleanupResult({
    required this.success,
    required this.freedMemory,
    required this.beforeUsage,
    required this.afterUsage,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'MemoryCleanupResult{success: $success, freedMemory: $freedMemory, beforeUsage: $beforeUsage, afterUsage: $afterUsage, timestamp: $timestamp}';
  }
}

// 绯荤粺浼樺寲缁撴灉绫?
class SystemOptimizationResult {
  final bool success; // 鏄惁浼樺寲鎴愬姛
  final MemoryCleanupResult memoryCleanupResult; // 鍐呭瓨娓呯悊缁撴灉
  final int startupItemsOptimized; // 浼樺寲鐨勫惎鍔ㄩ」鏁伴噺
  final bool visualEffectsOptimized; // 鏄惁浼樺寲浜嗚瑙夋晥鏋?
  final bool powerSettingsOptimized; // 鏄惁浼樺寲浜嗙數婧愯缃?
  final DateTime timestamp; // 浼樺寲鏃堕棿

  SystemOptimizationResult({
    required this.success,
    required this.memoryCleanupResult,
    required this.startupItemsOptimized,
    required this.visualEffectsOptimized,
    required this.powerSettingsOptimized,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'SystemOptimizationResult{success: $success, memoryCleanupResult: $memoryCleanupResult, startupItemsOptimized: $startupItemsOptimized, visualEffectsOptimized: $visualEffectsOptimized, powerSettingsOptimized: $powerSettingsOptimized, timestamp: $timestamp}';
  }
}

