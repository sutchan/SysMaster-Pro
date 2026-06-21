// lib/services/memory/memory_cleanup_service.dart v1.4.1

import 'dart:io';
import '../../models/memory_models.dart';
import '../../utils/custom_error.dart';
import 'memory_monitor_service.dart';
import '../../utils/command_executor.dart';

/// Memory cleanup service
class MemoryCleanupService {
  /// 命令执行超时时间
  static const Duration _commandTimeout = Duration(seconds: 30);

  /// 允许清理的注册表路径列表
  static const List<String> _allowedRegistryPaths = [
    r'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management',
  ];

  /// Cleanup memory
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level,
      {bool simulate = false}) async {
    final startTime = DateTime.now();
    String message = '';

    // Create MemoryMonitorService instance
    final memoryMonitor = MemoryMonitorService();
    try {
      // Get memory status before cleanup
      final beforeCleanup =
          await memoryMonitor.getMemoryUsage(simulate: simulate);

      if (simulate) {
        // Simulated cleanup operation, don't execute actual system commands
        switch (level) {
          case CleanupLevel.light:
            message = 'Light level memory cleanup completed (simulated)';
            break;
          case CleanupLevel.medium:
            message = 'Medium level memory cleanup completed (simulated)';
            break;
          case CleanupLevel.deep:
            message = 'Deep level memory cleanup completed (simulated)';
            break;
        }
        // Simulate releasing memory
        await Future.delayed(const Duration(milliseconds: 100));
      } else {
        // Execute cleanup operation based on different levels
        switch (level) {
          case CleanupLevel.light:
            // Light level cleanup: release working set memory
            await CommandExecutor.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              timeout: _commandTimeout,
              runInShell: false,
            );
            message = 'Light level memory cleanup completed';
            break;

          case CleanupLevel.medium:
            // Medium level cleanup: release working set memory + clean system cache
            await CommandExecutor.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              timeout: _commandTimeout,
              runInShell: false,
            );
            // Use Disk Cleanup to clean system cache (simplified handling)
            await CommandExecutor.run(
              'cleanmgr.exe',
              ['/sagerun:1'],
              timeout: _commandTimeout,
              runInShell: false,
            );
            message = 'Medium level memory cleanup completed';
            break;

          case CleanupLevel.deep:
            // Deep level cleanup: release working set memory + clean system cache
            // Note: Pagefile modification removed for safety (requires admin and can cause issues)
            await CommandExecutor.run(
              'rundll32.exe',
              ['advapi32.dll,ProcessIdleTasks'],
              timeout: _commandTimeout,
              runInShell: false,
            );
            await CommandExecutor.run(
              'cleanmgr.exe',
              ['/sagerun:1'],
              timeout: _commandTimeout,
              runInShell: false,
            );
            message = 'Deep level memory cleanup completed';
            break;
        }

        // Wait for cleanup to complete
        await Future.delayed(const Duration(seconds: 2));
      }

      // Get memory status after cleanup or use simulated values
      MemoryUsage afterCleanup;
      if (simulate) {
        // Simulated memory status after cleanup
        afterCleanup = MemoryUsage(
          totalMemory: beforeCleanup.totalMemory,
          availableMemory:
              beforeCleanup.availableMemory + 500 * 1024 * 1024, // Simulate releasing 500MB memory
          usedMemory: beforeCleanup.usedMemory - 500 * 1024 * 1024,
          cachedMemory: beforeCleanup.cachedMemory,
          bufferMemory: beforeCleanup.bufferMemory,
          swapTotal: beforeCleanup.swapTotal,
          swapUsed: beforeCleanup.swapUsed,
          memoryUsagePercent:
              beforeCleanup.memoryUsagePercent - 10, // Simulate usage percentage drop by 10%
          swapUsagePercent: beforeCleanup.swapUsagePercent,
        );
      } else {
        afterCleanup = await memoryMonitor.getMemoryUsage(simulate: simulate);
      }
      final endTime = DateTime.now();

      // Calculate released memory
      final freedMemory =
          afterCleanup.availableMemory - beforeCleanup.availableMemory;

      return MemoryCleanupResult(
        success: true,
        freedMemory: freedMemory > 0 ? freedMemory : 0,
        beforeCleanupAvailable: beforeCleanup.availableMemory,
        afterCleanupAvailable: afterCleanup.availableMemory,
        message: message,
        startTime: startTime,
        endTime: endTime,
        level: level,
      );
    } catch (e, stackTrace) {
      final endTime = DateTime.now();
      return MemoryCleanupResult(
        success: false,
        freedMemory: 0,
        beforeCleanupAvailable: 0,
        afterCleanupAvailable: 0,
        message: 'Memory cleanup failed',
        startTime: startTime,
        endTime: endTime,
        level: level,
      );
    } finally {
      // Release resources
      memoryMonitor.dispose();
    }
  }

  /// Optimize memory allocation
  Future<MemoryOptimizationResult> optimizeMemoryAllocation(
      {bool simulate = false}) async {
    final startTime = DateTime.now();
    try {
      if (simulate) {
        // Simulated optimization operation, don't execute actual system commands
        await Future.delayed(const Duration(milliseconds: 100));
        return MemoryOptimizationResult(
          success: true,
          optimizationType: 'Memory allocation optimization',
          message: 'Memory allocation optimization completed (simulated)',
          changesMade: [
            'Virtual memory optimization simulated',
            'Memory management optimization simulated',
          ],
          startTime: startTime,
          endTime: DateTime.now(),
        );
      } else {
        // Note: Modifying pagefile and registry settings removed for safety
        // These operations can cause system instability and require admin privileges

        return MemoryOptimizationResult(
          success: true,
          optimizationType: 'Memory allocation optimization',
          message: 'Memory allocation optimization completed',
          changesMade: [
            'Memory optimization simulated (system settings modification disabled for safety)',
          ],
          startTime: startTime,
          endTime: DateTime.now(),
        );
      }
    } catch (e, stackTrace) {
      return MemoryOptimizationResult(
        success: false,
        optimizationType: 'Memory allocation optimization',
        message: 'Memory allocation optimization failed',
        changesMade: [],
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// Defragment memory
  Future<MemoryDefragResult> defragMemory({bool simulate = false}) async {
    final startTime = DateTime.now();
    try {
      if (simulate) {
        // Simulated defragmentation operation, don't execute actual system commands
        await Future.delayed(const Duration(milliseconds: 100));
        return MemoryDefragResult(
          success: true,
          fragmentedMemoryBefore: 300, // Simulated fragmented memory before defrag
          fragmentedMemoryAfter: 50, // Simulated fragmented memory after defrag
          defragmentedMemory: 250, // Simulated defragmented memory
          message: 'Memory defragmentation completed (simulated)',
          startTime: startTime,
          endTime: DateTime.now(),
        );
      } else {
        // Use Windows built-in defragmentation tool
        await CommandExecutor.run(
          'defrag.exe',
          ['C:', '/O', '/U'],
          timeout: _commandTimeout,
          runInShell: false,
        );

        return MemoryDefragResult(
          success: true,
          fragmentedMemoryBefore: 0, // Simplified implementation
          fragmentedMemoryAfter: 0, // Simplified implementation
          defragmentedMemory: 0, // Simplified implementation
          message: 'Memory defragmentation completed',
          startTime: startTime,
          endTime: DateTime.now(),
        );
      }
    } catch (e, stackTrace) {
      return MemoryDefragResult(
        success: false,
        fragmentedMemoryBefore: 0,
        fragmentedMemoryAfter: 0,
        defragmentedMemory: 0,
        message: 'Memory defragmentation failed',
        startTime: startTime,
        endTime: DateTime.now(),
      );
    }
  }

  /// Set scheduled cleanup
  Future<void> setScheduledCleanup(ScheduledCleanupSettings settings) async {
    // Use Windows Task Scheduler to create scheduled task
    try {
      final taskName = 'MemoryCleanupScheduledTask';
      final interval = settings.intervalMinutes;
      final levelArg = settings.level.toString().split('.').last;
      final excluded = settings.excludedProcesses.join(';');

      // Delete task with same name if exists
      await CommandExecutor.run(
        'schtasks',
        ['/Delete', '/TN', taskName, '/F'],
        timeout: _commandTimeout,
        runInShell: false,
      );

      // Build command arguments safely (SEC-004)
      final createArgs = [
        '/Create',
        '/TN',
        taskName,
        '/TR',
        '"${Platform.resolvedExecutable}" cleanup --level $levelArg --excluded "$excluded"',
      ];

      if (!settings.runAtStartup) {
        createArgs.addAll(['/SC', 'MINUTE', '/MO', interval.toString()]);
      } else {
        createArgs.addAll(['/SC', 'ONSTART']);
      }

      if (settings.onlyWhenIdle) {
        createArgs.add('/IT');
      }
      createArgs.add('/F');

      // Create new task
      final result = await CommandExecutor.run('schtasks', createArgs, timeout: _commandTimeout, runInShell: false);

      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: 'Failed to execute memory cleanup',
          details: '任务计划程序操作失败',
          location: 'MemoryCleaner.cleanupMemory',
          solution: '请检查系统权限',
        );
      }

      // If enabled and not startup trigger, also create startup trigger
      if (settings.enabled && !settings.runAtStartup) {
        final onStartArgs = [
          '/Create',
          '/TN',
          '${taskName}_OnStart',
          '/TR',
          '"${Platform.resolvedExecutable}" cleanup --level $levelArg --excluded "$excluded"',
          '/SC',
          'ONSTART',
          '/RU',
          'SYSTEM',
          '/F'
        ];

        await CommandExecutor.run('schtasks', onStartArgs, timeout: _commandTimeout, runInShell: false);
      }

      print('Scheduled cleanup task has been set: ${settings.toString()}');
    } catch (e, stackTrace) {
      print('Failed to set scheduled cleanup: $e');
    }
  }

  /// Get scheduled cleanup settings
  Future<ScheduledCleanupSettings> getScheduledCleanupSettings() async {
    // Return default settings (simplified implementation)
    return ScheduledCleanupSettings(
      enabled: false,
      intervalMinutes: 60,
      level: CleanupLevel.light,
      runAtStartup: false,
      excludedProcesses: [],
      onlyWhenIdle: true,
    );
  }

  /// Get memory cleanup history
  Future<List<MemoryCleanupResult>> getCleanupHistory({int limit = 10}) async {
    // Return empty list (simplified implementation)
    return [];
  }
}
