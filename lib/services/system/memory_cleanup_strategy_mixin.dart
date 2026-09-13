// part of memory_cleanup_service.dart —— 内存清理策略 mixin。
part of 'memory_cleanup_service.dart';

/// 内存清理策略混入（清理编排与各等级清理命令）。
mixin MemoryCleanupStrategyMixin {
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level) async {
    try {
      final startTime = DateTime.now();
      final monitorService = MemoryMonitorService();
      final beforeUsage = await monitorService.getMemoryUsage();
      if (level == CleanupLevel.light) {
        await _quickCleanup();
      } else if (level == CleanupLevel.medium) {
        await _mediumCleanup();
      } else {
        await _deepCleanup();
      }
      await Future<void>.delayed(const Duration(seconds: 2));
      final afterUsage = await monitorService.getMemoryUsage();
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
      final history = CleanupHistory(
        id: _generateId(),
        timestamp: DateTime.now(),
        type: CleanupType.memory,
        level: level,
        success: true,
        freedSpace: freedMemory > 0 ? freedMemory : 0,
        duration: endTime.difference(startTime),
        details: 'Memory cleanup completed',
      );
      await CleanupHistoryService().saveHistory(history);
      return result;
    } on Object catch (e, st) {
      await LogManager().logError(
        'cleanupMemory failed',
        'MemoryCleanupService',
        st,
      );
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

  String _generateId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNumber = random.nextInt(10000);
    return '${timestamp}_$randomNumber';
  }

  Future<void> _quickCleanup() async {
    try {
      await CommandExecutor.run(
        'ipconfig',
        ['/flushdns'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await CommandExecutor.run(
        'rundll32.exe',
        ['advapi32.dll,ProcessIdleTasks'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await LogManager().logInfo(
        'Quick memory cleanup completed',
        'MemoryCleanupService',
      );
    } on Object catch (e, st) {
      await LogManager().logError(
        'quickCleanup failed',
        'MemoryCleanupService',
        st,
      );
    }
  }

  Future<void> _mediumCleanup() async {
    try {
      await _quickCleanup();
      await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Invoke-CimMethod -ClassName Win32_OperatingSystem -MethodName FreeSpace',
        ],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await LogManager().logInfo(
        'Medium memory cleanup completed',
        'MemoryCleanupService',
      );
    } on Object catch (e, st) {
      await LogManager().logError(
        'mediumCleanup failed',
        'MemoryCleanupService',
        st,
      );
    }
  }

  // 深度清理：避免直接修改 pagefile 或注册表以防止破坏系统配置
  Future<void> _deepCleanup() async {
    try {
      await _quickCleanup();
      await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Invoke-CimMethod -ClassName Win32_OperatingSystem -MethodName FreeSpace',
        ],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await CommandExecutor.run(
        'rundll32.exe',
        ['advapi32.dll,ProcessIdleTasks'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await LogManager().logInfo(
        'Deep memory cleanup completed',
        'MemoryCleanupService',
      );
    } on Object catch (e, st) {
      await LogManager().logError(
        'deepCleanup failed',
        'MemoryCleanupService',
        st,
      );
    }
  }
}