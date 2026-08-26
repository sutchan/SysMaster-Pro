// lib/modules/startup_manager.dart v1.8.50
import 'dart:async';
import 'dart:io';
import 'package:sysmaster_pro/models/system_optimization.dart' as sys_opt;
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/services/service_ports.dart';

// Startup manager service class
class StartupManager implements StartupManagerPort {
  // Singleton pattern implementation
  static final StartupManager _instance = StartupManager._internal();
  factory StartupManager() => _instance;
  StartupManager._internal();
  // Log manager instance
  final LogManager _logManager = LogManager();
  // 已加载启动项的 id -> 路径 索引（用于启用时写回注册表）
  final Map<String, String> _itemPaths = {};
  // 已禁用启动项的 id -> 路径 缓存（用于启用时恢复）
  final Map<String, String> _disabledPaths = {};
  // Initialize the startup manager
  Future<void> initialize() async {
    await _logManager.logInfo(
      'Initializing startup manager...',
      'StartupManager',
    );
    await _logManager.logInfo(
      'Startup manager initialized successfully',
      'StartupManager',
    );
  }

  // Get all startup items
  @override
  Future<List<sys_opt.StartupApp>> getStartupItems() async {
    await _logManager.logInfo('Getting startup items...', 'StartupManager');
    final List<sys_opt.StartupApp> startupItems = [];
    try {
      // Get startup items from multiple registry locations
      // 1. HKCU Run key
      final result1 = await CommandExecutor.run('reg', [
        'query',
        'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
        '/v',
        '*',
      ], runInShell: false);
      if (result1.exitCode == 0) {
        final items = _parseStartupItems(result1.stdout.toString(), 'HKCU');
        startupItems.addAll(items);
        for (final it in items) {
          _itemPaths[it.id] = it.path;
        }
      }
      // 2. HKLM Run key
      final result2 = await CommandExecutor.run('reg', [
        'query',
        'HKLM\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
        '/v',
        '*',
      ], runInShell: false);
      if (result2.exitCode == 0) {
        final items = _parseStartupItems(result2.stdout.toString(), 'HKLM');
        startupItems.addAll(items);
        for (final it in items) {
          _itemPaths[it.id] = it.path;
        }
      }
      await _logManager.logInfo(
        'Found ${startupItems.length} startup items',
        'StartupManager',
      );
      return startupItems;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to get startup items: $e',
        'StartupManager',
      );
      return [];
    }
  }

  // Parse startup items from registry output
  List<sys_opt.StartupApp> _parseStartupItems(
    String output,
    String registryHive,
  ) {
    final List<sys_opt.StartupApp> items = [];
    final lines = output.split('\n');
    for (final line in lines) {
      if (line.contains('REG_SZ')) {
        final parts = line.split('REG_SZ');
        if (parts.length == 2) {
          final name = parts[0].trim();
          final path = parts[1].trim();
          // Skip empty names or paths
          if (name.isEmpty || path.isEmpty) continue;
          // Create startup item with registry hive info
          final item = sys_opt.StartupApp(
            id: '$registryHive\\$name',
            name: name,
            path: path,
            enabled: true,
            delay: 0,
          );
          items.add(item);
        }
      }
    }
    return items;
  }

  // Enable a startup item（将此前禁用的项写回注册表 Run 键）
  @override
  Future<bool> enableStartupItem(String itemId) async {
    await _logManager.logInfo(
      'Enabling startup item: $itemId',
      'StartupManager',
    );
    try {
      // 解析 itemId（格式：hive\name）
      final parts = itemId.split('\\');
      if (parts.length != 2) {
        await _logManager.logError(
          'Invalid itemId format: $itemId',
          'StartupManager',
        );
        return false;
      }
      final registryHive = parts[0];
      final valueName = parts[1];

      // 优先从禁用缓存取路径，否则从已加载索引取
      final path = _disabledPaths[itemId] ?? _itemPaths[itemId];
      if (path == null || path.isEmpty) {
        await _logManager.logError(
          'Unknown startup item path: $itemId',
          'StartupManager',
        );
        return false;
      }

      final registryPath =
          '$registryHive\\Software\\Microsoft\\Windows\\CurrentVersion\\Run';
      final result = await CommandExecutor.run('reg', [
        'add',
        registryPath,
        '/v',
        valueName,
        '/t',
        'REG_SZ',
        '/d',
        path,
        '/f',
      ], runInShell: false);
      if (result.exitCode == 0) {
        _itemPaths[itemId] = path;
        _disabledPaths.remove(itemId);
        await _logManager.logInfo(
          'Startup item enabled: $itemId',
          'StartupManager',
        );
        return true;
      }
      await _logManager.logError(
        'Failed to enable startup item: ${result.stderr}',
        'StartupManager',
      );
      return false;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to enable startup item: $e',
        'StartupManager',
      );
      return false;
    }
  }

  // Disable a startup item
  @override
  Future<bool> disableStartupItem(String itemId) async {
    await _logManager.logInfo(
      'Disabling startup item: $itemId',
      'StartupManager',
    );
    try {
      // Parse the itemId to get registry hive and value name
      final parts = itemId.split('\\');
      if (parts.length != 2) {
        await _logManager.logError(
          'Invalid itemId format: $itemId',
          'StartupManager',
        );
        return false;
      }
      final registryHive = parts[0];
      final valueName = parts[1];

      // Determine the full registry path based on the hive
      final registryPath =
          '$registryHive\\Software\\Microsoft\\Windows\\CurrentVersion\\Run';

      // 记录路径，便于后续启用时恢复
      _disabledPaths[itemId] = _itemPaths[itemId] ?? '';

      // Delete the startup item from registry
      final result = await CommandExecutor.run('reg', [
        'delete',
        registryPath,
        '/v',
        valueName,
        '/f',
      ], runInShell: false);
      if (result.exitCode == 0) {
        await _logManager.logInfo(
          'Startup item disabled: $itemId',
          'StartupManager',
        );
        return true;
      }
      await _logManager.logError(
        'Failed to disable startup item: ${result.stderr}',
        'StartupManager',
      );
      return false;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to disable startup item: $e',
        'StartupManager',
      );
      return false;
    }
  }

  // Delete a startup item
  Future<bool> deleteStartupItem(String itemId) async {
    // For consistency, use the same implementation as disableStartupItem
    return await disableStartupItem(itemId);
  }

  // Add a new startup item
  Future<bool> addStartupItem(sys_opt.StartupApp item) async {
    await _logManager.logInfo(
      'Adding startup item: ${item.name}',
      'StartupManager',
    );
    try {
      // Add startup item to registry
      final result = await CommandExecutor.run('reg', [
        'add',
        'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
        '/v',
        item.name,
        '/t',
        'REG_SZ',
        '/d',
        item.path,
        '/f',
      ], runInShell: false);
      if (result.exitCode == 0) {
        await _logManager.logInfo(
          'Startup item added: ${item.name}',
          'StartupManager',
        );
        return true;
      }
      await _logManager.logError(
        'Failed to add startup item: ${result.stderr}',
        'StartupManager',
      );
      return false;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to add startup item: $e',
        'StartupManager',
      );
      return false;
    }
  }

  // Get startup impact analysis
  Future<List<StartupImpactAnalysis>> getStartupImpactAnalysis() async {
    await _logManager.logInfo(
      'Getting startup impact analysis...',
      'StartupManager',
    );
    try {
      // Get startup items first
      final startupItems = await getStartupItems();
      final List<StartupImpactAnalysis> impactAnalysis = [];
      // Analyze each startup item
      for (final item in startupItems) {
        // Simple impact estimation based on file size
        // In a real application, this would use more sophisticated analysis
        final estimatedDelayMs = await _estimateStartupDelay(item);
        // Determine recommendation
        String recommendation = 'keep';
        if (estimatedDelayMs > 5000) {
          recommendation = 'disable';
        } else if (estimatedDelayMs > 2000) {
          recommendation = 'consider_disable';
        }
        impactAnalysis.add(
          StartupImpactAnalysis(
            itemId: item.id,
            name: item.name,
            estimatedDelayMs: estimatedDelayMs,
            recommendation: recommendation,
          ),
        );
      }
      return impactAnalysis;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to get startup impact analysis: $e',
        'StartupManager',
      );
      return [];
    }
  }

  // Estimate startup delay for an item
  Future<int> _estimateStartupDelay(sys_opt.StartupApp item) async {
    try {
      final file = File(item.path);
      if (file.existsSync()) {
        final fileStat = await file.stat();
        // Simple heuristic: 1ms per 1MB of file size
        return (fileStat.size / (1024 * 1024)).ceil();
      }
      return 0;
    } on Exception catch (_) {
      return 0;
    }
  }

  // Get startup time statistics
  Future<StartupTimeStats> getStartupTimeStats() async {
    await _logManager.logInfo(
      'Getting startup time statistics...',
      'StartupManager',
    );
    try {
      // Use Windows Event Log to get boot time information
      final result = await CommandExecutor.run('wevtutil', [
        'qe',
        'System',
        '/q:"*[System[(EventID=12)]]"',
        '/f:text',
        '/c:1',
      ], runInShell: false);
      if (result.exitCode == 0) {
        // Extract boot time from event log output
        // This is a simplified implementation
        // Get current startup items
        final startupItems = await getStartupItems();
        final List<StartupItemTiming> itemTimings = [];
        // Estimate timings for each startup item
        for (final item in startupItems) {
          final estimatedDelay = await _estimateStartupDelay(item);
          itemTimings.add(
            StartupItemTiming(
              itemId: item.id,
              name: item.name,
              startTime: const Duration(
                seconds: 5,
              ), // Estimated start time after boot
              endTime: Duration(
                seconds: 5 + (estimatedDelay ~/ 1000),
              ), // Estimated end time
              duration: Duration(milliseconds: estimatedDelay),
            ),
          );
        }
        return StartupTimeStats(
          totalStartupTime: const Duration(
            seconds: 45,
          ), // Estimated total startup time
          criticalPathTime: const Duration(
            seconds: 30,
          ), // Estimated critical path time
          items: itemTimings,
        );
      }
      // Fallback values if event log query fails
      return StartupTimeStats(
        totalStartupTime: const Duration(seconds: 30),
        criticalPathTime: const Duration(seconds: 20),
        items: [],
      );
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to get startup time statistics: $e',
        'StartupManager',
      );
      return StartupTimeStats(
        totalStartupTime: const Duration(seconds: 30),
        criticalPathTime: const Duration(seconds: 20),
        items: [],
      );
    }
  }

  // Close the startup manager
  Future<void> close() async {
    await _logManager.logInfo('Closing startup manager...', 'StartupManager');
    await _logManager.logInfo(
      'Startup manager closed successfully',
      'StartupManager',
    );
  }
}

// Startup impact analysis model
class StartupImpactAnalysis {
  // Startup item ID
  final String itemId;
  // Startup item name
  final String name;
  // Estimated startup delay in milliseconds
  final int estimatedDelayMs;
  // Recommendation
  final String recommendation;
  StartupImpactAnalysis({
    required this.itemId,
    required this.name,
    required this.estimatedDelayMs,
    required this.recommendation,
  });
}

// Startup time statistics model
class StartupTimeStats {
  // Total startup time
  final Duration totalStartupTime;
  // Critical path time
  final Duration criticalPathTime;
  // Startup items and their timings
  final List<StartupItemTiming> items;
  StartupTimeStats({
    required this.totalStartupTime,
    required this.criticalPathTime,
    required this.items,
  });
}

// Startup item timing model
class StartupItemTiming {
  // Startup item ID
  final String itemId;
  // Startup item name
  final String name;
  // Start time relative to boot
  final Duration startTime;
  // End time relative to boot
  final Duration endTime;
  // Duration
  final Duration duration;
  StartupItemTiming({
    required this.itemId,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.duration,
  });
}
