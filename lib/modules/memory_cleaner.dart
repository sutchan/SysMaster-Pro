/// 文件名: memory_cleaner.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-03

/// 作者: Sut

/// 描述: 内存清理模块，用于清理系统内存和管理清理历史

import 'dart:async' show TimeoutException;

import 'dart:io';

import '../models/performance_data.dart';

import '../modules/log_manager.dart';

/// Memory cleaner service class

class MemoryCleaner {

  // Singleton pattern implementation

  static final MemoryCleaner _instance = MemoryCleaner._internal();

  factory MemoryCleaner() => _instance;

  MemoryCleaner._internal();

  // Log manager instance

  final LogManager _logManager = LogManager();

  // Cleanup history

  final List<CleanupResult> _cleanupHistory = [];

  // Timeout duration for memory cleanup command

  static const Duration _cleanupTimeout = Duration(seconds: 10);

  /// Initialize the memory cleaner

  Future<void> initialize() async {

    await _logManager.logInfo(

        'Initializing memory cleaner...', 'MemoryCleaner');

    await _logManager.logInfo(

        'Memory cleaner initialized successfully', 'MemoryCleaner');

  }

  /// Clean up memory

  Future<CleanupResult> cleanMemory() async {

    await _logManager.logInfo('Starting memory cleanup...', 'MemoryCleaner');

    // Get current memory usage before cleanup

    final beforeStats = await getMemoryStats();

    try {

      // Execute memory cleanup command with timeout

      // Note: This is a simplified implementation for Windows

      // In a real application, you would use Windows API calls for more effective memory cleanup

      final process = await Process.start(

        'rundll32.exe',

        ['advapi32.dll,ProcessIdleTasks'],

        runInShell: true,

      );

      // Add timeout to prevent infinite waiting

      final exitCode = await process.exitCode.timeout(

        _cleanupTimeout,

        onTimeout: () {

          process.kill();

          throw TimeoutException('Memory cleanup command timed out', _cleanupTimeout);

        },

      );

      if (exitCode != 0) {

        throw Exception(

            'Memory cleanup command failed with exit code: $exitCode');

      }

      // Wait for cleanup to complete

      await Future.delayed(const Duration(seconds: 2));

      // Get memory usage after cleanup

      final afterStats = await getMemoryStats();

      // Calculate freed memory

      final freedMemory = beforeStats.usedPhysical - afterStats.usedPhysical;

      // Create cleanup result

      final result = CleanupResult(

        timestamp: DateTime.now(),

        beforeCleanup: beforeStats,

        afterCleanup: afterStats,

        freedMemory: freedMemory,

        success: true,

      );

      // Add to history

      _cleanupHistory.add(result);

      // Keep only last 100 results

      if (_cleanupHistory.length > 100) {

        _cleanupHistory.removeAt(0);

      }

      await _logManager.logInfo(

          'Memory cleanup completed successfully. Freed $freedMemory bytes',

          'MemoryCleaner');

      return result;

    } catch (e) {

      await _logManager.logError('Memory cleanup failed: $e', 'MemoryCleaner');

      // Create failed result

      final result = CleanupResult(

        timestamp: DateTime.now(),

        beforeCleanup: beforeStats,

        afterCleanup: beforeStats,

        freedMemory: 0,

        success: false,

        errorMessage: e.toString(),

      );

      // Add to history

      _cleanupHistory.add(result);

      return result;

    }

  }

  /// Get current memory statistics

  Future<MemoryPerformanceData> getMemoryStats() async {

    try {

      // Use Windows Management Instrumentation (WMI) to get memory stats

      final result = await Process.run(

        'wmic',

        [

          'OS',

          'get',

          'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',

          '/format:list'

        ],

        runInShell: true,

      );

      if (result.exitCode != 0) {

        throw Exception('Failed to get memory stats: ${result.stderr}');

      }

      // Parse output

      final output = result.stdout.toString();

      final lines = output.split('\n');

      final Map<String, String> stats = {};

      for (final line in lines) {

        final parts = line.split('=');

        if (parts.length == 2) {

          stats[parts[0].trim()] = parts[1].trim();

        }

      }

      // Convert to bytes (WMI returns KB)

      final totalPhysical =

          int.parse(stats['TotalVisibleMemorySize'] ?? '0') * 1024;

      final availablePhysical =

          int.parse(stats['FreePhysicalMemory'] ?? '0') * 1024;

      final usedPhysical = totalPhysical - availablePhysical;

      final totalVirtual =

          int.parse(stats['TotalVirtualMemorySize'] ?? '0') * 1024;

      final availableVirtual =

          int.parse(stats['FreeVirtualMemory'] ?? '0') * 1024;

      final usedVirtual = totalVirtual - availableVirtual;

      // Calculate usage percentage

      final usage =

          totalPhysical > 0 ? (usedPhysical / totalPhysical) * 100 : 0.0;

      return MemoryPerformanceData(

        totalPhysical: totalPhysical,

        usedPhysical: usedPhysical,

        availablePhysical: availablePhysical,

        totalVirtual: totalVirtual,

        usedVirtual: usedVirtual,

        availableVirtual: availableVirtual,

        usage: usage,

        timestamp: DateTime.now(),

      );

    } catch (e) {

      await _logManager.logError(

          'Failed to get memory stats: $e', 'MemoryCleaner');

      // Return default values on error

      return MemoryPerformanceData(

        totalPhysical: 0,

        usedPhysical: 0,

        availablePhysical: 0,

        totalVirtual: 0,

        usedVirtual: 0,

        availableVirtual: 0,

        usage: 0,

        timestamp: DateTime.now(),

      );

    }

  }

  /// Get memory cleanup history

  List<CleanupResult> getCleanupHistory() {

    return List.from(_cleanupHistory);

  }

  /// Clear cleanup history

  Future<void> clearHistory() async {

    _cleanupHistory.clear();

    await _logManager.logInfo('Cleanup history cleared', 'MemoryCleaner');

  }

  /// Get memory usage warning level

  MemoryWarningLevel getMemoryWarningLevel() {

    // This is a simplified implementation

    // In a real application, you would use more sophisticated algorithms

    return MemoryWarningLevel.normal;

  }

  /// Close the memory cleaner

  Future<void> close() async {

    await _logManager.logInfo('Closing memory cleaner...', 'MemoryCleaner');

    await _logManager.logInfo(

        'Memory cleaner closed successfully', 'MemoryCleaner');

  }

}

/// Memory cleanup result model

class CleanupResult {

  /// Cleanup timestamp

  final DateTime timestamp;

  /// Memory stats before cleanup

  final MemoryPerformanceData beforeCleanup;

  /// Memory stats after cleanup

  final MemoryPerformanceData afterCleanup;

  /// Amount of memory freed in bytes

  final int freedMemory;

  /// Whether cleanup was successful

  final bool success;

  /// Error message if cleanup failed

  final String? errorMessage;

  CleanupResult({

    required this.timestamp,

    required this.beforeCleanup,

    required this.afterCleanup,

    required this.freedMemory,

    required this.success,

    this.errorMessage,

  });

}

/// Memory warning level enumeration

enum MemoryWarningLevel {

  /// Normal memory usage

  normal,

  /// High memory usage

  high,

  /// Critical memory usage

  critical,

}
