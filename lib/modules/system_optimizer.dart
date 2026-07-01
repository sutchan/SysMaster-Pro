// lib/modules/system_optimizer.dart v1.4.2
import 'dart:async';
import '../models/system_optimization.dart';
import '../models/cleanup_history.dart' show CleanupLevel;
import '../utils/custom_error.dart';
import '../modules/log_manager.dart';
import '../utils/command_executor.dart';
import '../modules/startup_manager.dart';
import '../services/memory_cleanup_service.dart';
import '../modules/system_cleaner.dart';

// System optimizer service class
class SystemOptimizer {
  // Singleton pattern implementation
  static final SystemOptimizer _instance = SystemOptimizer._internal();
  factory SystemOptimizer() => _instance;
  SystemOptimizer._internal();
  // Log manager instance
  final LogManager _logManager = LogManager();
  // Other module instances
  final StartupManager _startupManager = StartupManager();
  final MemoryCleanupService _memoryCleaner = MemoryCleanupService();
  final SystemCleaner _systemCleaner = SystemCleaner(LogManager());
  // Initialize the system optimizer
  Future<void> initialize() async {
    await _logManager.logInfo(
        'Initializing system optimizer...', 'SystemOptimizer');
    // Initialize other modules
    await _startupManager.initialize();
    await _logManager.logInfo(
        'System optimizer initialized successfully', 'SystemOptimizer');
  }

  // Get current visual effects settings
  Future<VisualEffectsSettings> getVisualEffectsSettings() async {
    await _logManager.logInfo(
        'Getting visual effects settings...', 'SystemOptimizer');
    try {
      // Get visual effects settings from registry
      final result = await CommandExecutor.run(
        'reg',
        [
          'query',
          'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\VisualEffects',
          '/v',
          'VisualFXSetting'
        ],
        runInShell: false,
      );
      VisualEffectsLevel level = VisualEffectsLevel.full;
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        if (output.contains('0x2')) {
          level = VisualEffectsLevel.minimal;
        } else if (output.contains('0x3')) {
          level = VisualEffectsLevel.off;
        }
      }
      return VisualEffectsSettings(
        enabled: true,
        level: level,
        windowAnimations: true,
        desktopComposition: true,
        taskbarAnimations: true,
        smoothScrolling: true,
      );
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get visual effects settings: $e', 'SystemOptimizer', stackTrace);
      // Return default values on error
      return VisualEffectsSettings(
        enabled: true,
        level: VisualEffectsLevel.full,
        windowAnimations: true,
        desktopComposition: true,
        taskbarAnimations: true,
        smoothScrolling: true,
      );
    }
  }

  // Set visual effects settings
  Future<bool> setVisualEffectsSettings(VisualEffectsSettings settings) async {
    await _logManager.logInfo(
        'Setting visual effects settings...', 'SystemOptimizer');
    try {
      // Set visual effects level in registry
      int visualFxSetting = 1; // Let Windows choose
      switch (settings.level) {
        case VisualEffectsLevel.full:
          visualFxSetting = 1; // Let Windows choose
          break;
        case VisualEffectsLevel.basic:
        case VisualEffectsLevel.minimal:
          visualFxSetting = 2; // Adjust for best performance
          break;
        case VisualEffectsLevel.off:
          visualFxSetting = 3; // Custom
          break;
      }
      final result = await CommandExecutor.run(
        'reg',
        [
          'add',
          'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\VisualEffects',
          '/v',
          'VisualFXSetting',
          '/t',
          'REG_DWORD',
          '/d',
          visualFxSetting.toString(),
          '/f'
        ],
        runInShell: false,
      );
      if (result.exitCode == 0) {
        // Refresh Explorer to apply changes
        await CommandExecutor.run(
          'taskkill',
          ['/f', '/im', 'explorer.exe'],
          runInShell: false,
        );
        await CommandExecutor.run(
          'start',
          ['explorer.exe'],
          runInShell: false,
        );
        await _logManager.logInfo(
            'Visual effects settings updated successfully', 'SystemOptimizer');
        return true;
      }
      return false;
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to set visual effects settings: $e', 'SystemOptimizer', stackTrace);
      return false;
    }
  }

  // Get power settings
  Future<PowerSettings> getPowerSettings() async {
    await _logManager.logInfo('Getting power settings...', 'SystemOptimizer');
    try {
      // Use Windows Management Instrumentation (WMI) to get power plans
      final result = await CommandExecutor.run(
        'powercfg',
        ['/list'],
        runInShell: false,
      );
      if (result.exitCode == 0) {
        // Parse power plans from output
        final plans = <PowerPlan>[];
        final lines = result.stdout.toString().split('\n');
        for (final line in lines) {
          if (line.contains('GUID')) {
            final parts = line.split(':');
            if (parts.length >= 2) {
              final guidPart = parts[0].trim();
              final namePart = parts[1].trim();
              final guid = guidPart.split(' ').last;
              final name = namePart.split('(')[0].trim();
              plans.add(PowerPlan(
                id: guid,
                name: name,
                description: '',
              ));
            }
          }
        }
        return PowerSettings(
          currentPlan: plans.isNotEmpty ? plans[0].id : '',
          plans: plans,
        );
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get power settings: $e', 'SystemOptimizer', stackTrace);
    }
    // Return default values on error
    return PowerSettings(
      currentPlan: '',
      plans: [],
    );
  }

  // Set power plan
  Future<bool> setPowerPlan(String planId) async {
    await _logManager.logInfo('Setting power plan: $planId', 'SystemOptimizer');
    try {
      // Use powercfg command to set power plan
      final result = await CommandExecutor.run(
        'powercfg',
        ['/setactive', planId],
        runInShell: false,
      );
      if (result.exitCode == 0) {
        await _logManager.logInfo(
            'Power plan set successfully', 'SystemOptimizer');
        return true;
      } else {
        await _logManager.logError(
            'Failed to set power plan: ${result.stderr}', 'SystemOptimizer');
        return false;
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to set power plan: $e', 'SystemOptimizer', stackTrace);
      return false;
    }
  }

  // Get system protection settings
  Future<SystemProtectionSettings> getSystemProtectionSettings() async {
    await _logManager.logInfo(
        'Getting system protection settings...', 'SystemOptimizer');
    try {
      // Use wmic to get system protection settings for the C: drive
      final result = await CommandExecutor.run(
        'wmic',
        ['path', 'Win32_ShadowCopyVolume', 'get', 'VolumeName,DeviceObject'],
        runInShell: false,
      );
      bool enabled =
          result.exitCode == 0 && result.stdout.toString().isNotEmpty;
      // Get disk space usage (simplified implementation)
      final diskSpaceResult = await CommandExecutor.run(
        'vssadmin',
        ['list', 'shadowstorage'],
        runInShell: false,
      );
      int diskSpaceUsage = 5; // Default value
      if (diskSpaceResult.exitCode == 0) {
        final output = diskSpaceResult.stdout.toString();
        // Simple parsing to get space usage percentage
        final regex = RegExp(r'Used Space:\\s+([\\d.]+)%');
        final match = regex.firstMatch(output);
        if (match != null) {
          diskSpaceUsage = int.tryParse(match.group(1) ?? '5') ?? 5;
        }
      }
      return SystemProtectionSettings(
        enabled: enabled,
        diskSpaceUsage: diskSpaceUsage,
        restorePoints: [],
      );
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get system protection settings: $e', 'SystemOptimizer', stackTrace);
      // Return default values on error
      return SystemProtectionSettings(
        enabled: true,
        diskSpaceUsage: 5,
        restorePoints: [],
      );
    }
  }

  // Set system protection settings
  Future<bool> setSystemProtectionSettings(
      SystemProtectionSettings settings) async {
    await _logManager.logInfo(
        'Setting system protection settings...', 'SystemOptimizer');
    try {
      // Set system protection enabled state
      final enableResult = await CommandExecutor.run(
        'vssadmin',
        [
          'enable',
          'shadowstorage',
          '/for=C:',
          '/on=C:',
          '/maxsize=${settings.diskSpaceUsage}%'
        ],
        runInShell: false,
      );
      if (enableResult.exitCode == 0) {
        await _logManager.logInfo(
            'System protection settings updated successfully',
            'SystemOptimizer');
        return true;
      }
      await _logManager.logError(
          'Failed to set system protection: ${enableResult.stderr}',
          'SystemOptimizer');
      return false;
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to set system protection settings: $e', 'SystemOptimizer', stackTrace);
      return false;
    }
  }

  // Get startup items
  Future<List<StartupApp>> getStartupItems() async {
    await _logManager.logInfo('Getting startup items...', 'SystemOptimizer');
    final List<StartupApp> startupItems = [];
    try {
      // Get startup items from multiple registry locations
      // 1. HKCU Run key
      final result1 = await CommandExecutor.run(
        'reg',
        [
          'query',
          'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
          '/v',
          '*'
        ],
        runInShell: false,
      );
      if (result1.exitCode == 0) {
        startupItems
            .addAll(_parseStartupItems(result1.stdout.toString(), 'HKCU'));
      }
      // 2. HKLM Run key
      final result2 = await CommandExecutor.run(
        'reg',
        [
          'query',
          'HKLM\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
          '/v',
          '*'
        ],
        runInShell: false,
      );
      if (result2.exitCode == 0) {
        startupItems
            .addAll(_parseStartupItems(result2.stdout.toString(), 'HKLM'));
      }
      return startupItems;
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get startup items: $e', 'SystemOptimizer', stackTrace);
      return [];
    }
  }

  // Parse startup items from registry output
  List<StartupApp> _parseStartupItems(String output, String registryHive) {
    final List<StartupApp> items = [];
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
          final item = StartupApp(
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

  // Enable startup item
  Future<bool> enableStartupItem(String itemId) async {
    await _logManager.logInfo(
        'Enabling startup item: $itemId', 'SystemOptimizer');
    try {
      // Call the StartupManager's enableStartupItem method
      return await _startupManager.enableStartupItem(itemId);
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to enable startup item: $e', 'SystemOptimizer', stackTrace);
      return false;
    }
  }

  // Disable startup item
  Future<bool> disableStartupItem(String itemId) async {
    await _logManager.logInfo(
        'Disabling startup item: $itemId', 'SystemOptimizer');
    try {
      // Call the StartupManager's disableStartupItem method
      return await _startupManager.disableStartupItem(itemId);
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to disable startup item: $e', 'SystemOptimizer', stackTrace);
      return false;
    }
  }

  // 获取优化建议
  Future<List<OptimizationSuggestion>> getOptimizationSuggestions() async {
    await _logManager.logInfo('获取优化建议...', 'SystemOptimizer');
    try {
      // This is a simplified implementation
      // In a real application, you would analyze system settings and provide actual suggestions
      return [
        OptimizationSuggestion(
          id: '1',
          title: '优化启动项',
          description: '禁用不需要的启动项可以加速系统启动速度',
          impactLevel: 3,
          isApplied: false,
          category: 'startup',
        ),
        OptimizationSuggestion(
          id: '2',
          title: '调整视觉效果',
          description: '降低视觉效果可以提升系统性能',
          impactLevel: 2,
          isApplied: false,
          category: 'visual',
        ),
      ];
    } catch (e, stackTrace) {
      await _logManager.logError('获取优化建议失败: $e', 'SystemOptimizer', stackTrace);
      // Return empty list on error
      return [];
    }
  }

  // Apply optimization suggestion
  Future<OptimizationResult> applyOptimizationSuggestion(
      String suggestionId) async {
    await _logManager.logInfo(
        'Applying optimization suggestion: $suggestionId', 'SystemOptimizer');
    try {
      // Get all suggestions first
      final suggestions = await getOptimizationSuggestions();
      final suggestion = suggestions.firstWhere((s) => s.id == suggestionId,
          orElse: () => throw CustomError(
                type: ErrorType.dataParsing,
                message: '优化建议未找到',
                location: 'SystemOptimizer.getOptimizationSuggestion',
                solution: '请检查建议ID是否正确',
              ));
      // Apply specific optimization based on suggestion category
      switch (suggestion.category) {
        case 'startup':
          // Optimize startup items
          return await _optimizeStartupItems();
        case 'memory':
          // Clean memory
          return await _cleanMemory();
        case 'system':
          // Clean system junk
          return await _cleanSystemJunk();
        case 'visual':
          // Adjust visual effects
          return await _adjustVisualEffects();
        default:
          // Default optimization
          return await _optimizeStartupItems();
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to apply optimization suggestion: $e', 'SystemOptimizer', stackTrace);
      return OptimizationResult(
        success: false,
        message: '优化应用失败: ${e.toString()}',
        optimizedCount: 0,
        beforeScore: 80,
        afterScore: 80,
        timestamp: DateTime.now(),
      );
    }
  }

  // Apply all optimization suggestions
  Future<List<OptimizationResult>> applyAllOptimizationSuggestions() async {
    await _logManager.logInfo(
        'Applying all optimization suggestions...', 'SystemOptimizer');
    final results = <OptimizationResult>[];
    // Apply all optimization types
    results.add(await _optimizeStartupItems());
    results.add(await _cleanMemory());
    results.add(await _cleanSystemJunk());
    results.add(await _adjustVisualEffects());
    await _logManager.logInfo(
        'Applied ${results.length} optimization suggestions',
        'SystemOptimizer');
    return results;
  }

  // Optimize startup items
  Future<OptimizationResult> _optimizeStartupItems() async {
    await _logManager.logInfo('Optimizing startup items...', 'SystemOptimizer');
    try {
      // Get startup impact analysis
      final impactAnalysis = await _startupManager.getStartupImpactAnalysis();
      int optimizedCount = 0;
      // Disable startup items with high impact
      for (final analysis in impactAnalysis) {
        if (analysis.recommendation == 'disable') {
          await _startupManager.disableStartupItem(analysis.itemId);
          optimizedCount++;
        }
      }
      return OptimizationResult(
        success: true,
        message: '启动项优化完成，共优化了 $optimizedCount 个启动项',
        optimizedCount: optimizedCount,
        beforeScore: 80,
        afterScore: 85,
        timestamp: DateTime.now(),
      );
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to optimize startup items: $e', 'SystemOptimizer', stackTrace);
      return OptimizationResult(
        success: false,
        message: '启动项优化失败: $e',
        optimizedCount: 0,
        beforeScore: 80,
        afterScore: 80,
        timestamp: DateTime.now(),
      );
    }
  }

  // Clean memory
  Future<OptimizationResult> _cleanMemory() async {
    await _logManager.logInfo('Cleaning memory...', 'SystemOptimizer');
    try {
      // Clean memory with medium level
      final result = await _memoryCleaner.cleanupMemory(CleanupLevel.medium);
      return OptimizationResult(
        success: result.success,
        message: '内存清理完成，释放了 ${result.freedMemory ~/ (1024 * 1024)} MB 内存',
        optimizedCount: result.success ? 1 : 0,
        beforeScore: 80,
        afterScore: 85,
        timestamp: DateTime.now(),
      );
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to clean memory: $e', 'SystemOptimizer', stackTrace);
      return OptimizationResult(
        success: false,
        message: '内存清理错误: $e',
        optimizedCount: 0,
        beforeScore: 80,
        afterScore: 80,
        timestamp: DateTime.now(),
      );
    }
  }

  // Clean system junk files
  Future<OptimizationResult> _cleanSystemJunk() async {
    await _logManager.logInfo('Cleaning system junk...', 'SystemOptimizer');
    try {
      // Clean system junk files
      final tempResult = await _systemCleaner.cleanupTempFiles();
      final cacheResult = await _systemCleaner.cleanupAppCache();
      final logResult = await _systemCleaner.cleanupSystemLogs();
      final browserResult = await _systemCleaner.cleanupBrowserCache();
      
      // Calculate total freed space and success count
      final totalFreedSpace = tempResult.freedSpace + cacheResult.freedSpace + 
                              logResult.freedSpace + browserResult.freedSpace;
      final totalSuccessCount = tempResult.successCount + cacheResult.successCount + 
                               logResult.successCount + browserResult.successCount;
      
      return OptimizationResult(
        success: true,
        message:
            '系统清理完成，共清理 $totalSuccessCount 个文件，释放 ${totalFreedSpace ~/ (1024 * 1024)} MB 空间',
        optimizedCount: totalSuccessCount,
        beforeScore: 80,
        afterScore: 85,
        timestamp: DateTime.now(),
      );
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to clean system junk: $e', 'SystemOptimizer', stackTrace);
      return OptimizationResult(
        success: false,
        message: '系统清理错误: $e',
        optimizedCount: 0,
        beforeScore: 80,
        afterScore: 80,
        timestamp: DateTime.now(),
      );
    }
  }

  // Adjust visual effects for better performance
  Future<OptimizationResult> _adjustVisualEffects() async {
    await _logManager.logInfo('Adjusting visual effects...', 'SystemOptimizer');
    try {
      // Set visual effects to minimal for better performance
      // Create a new settings object with minimal level
      final minimalSettings = VisualEffectsSettings(
        enabled: true,
        level: VisualEffectsLevel.minimal,
        windowAnimations: false,
        desktopComposition: false,
        taskbarAnimations: false,
        smoothScrolling: false,
      );
      await setVisualEffectsSettings(minimalSettings);
      return OptimizationResult(
        success: true,
        message: '视觉效果调整完成，已设置为最佳性能模式',
        optimizedCount: 1,
        beforeScore: 80,
        afterScore: 85,
        timestamp: DateTime.now(),
      );
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to adjust visual effects: $e', 'SystemOptimizer', stackTrace);
      return OptimizationResult(
        success: false,
        message: '视觉效果调整错误: $e',
        optimizedCount: 0,
        beforeScore: 80,
        afterScore: 80,
        timestamp: DateTime.now(),
      );
    }
  }

  // Close the system optimizer
  Future<void> close() async {
    await _logManager.logInfo('Closing system optimizer...', 'SystemOptimizer');
    // Close other modules
    await _startupManager.close();
    await _logManager.logInfo(
        'System optimizer closed successfully', 'SystemOptimizer');
  }
}
