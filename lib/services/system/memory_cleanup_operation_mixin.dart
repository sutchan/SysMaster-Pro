// part of memory_cleanup_service.dart —— 内存优化与碎片整理 mixin。
part of 'memory_cleanup_service.dart';

/// 内存优化操作混入（分页文件优化与磁盘碎片整理）。
mixin MemoryCleanupOperationMixin {
  Future<MemoryOptimizationResult> optimizeMemoryAllocation() async {
    try {
      await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Set-CimInstance -ClassName Win32_ComputerSystem -Property @{AutomaticManagedPagefile=$true}',
        ],
        timeout: _commandTimeout,
        runInShell: false,
      );
      await LogManager().logInfo(
        'Memory allocation optimization completed',
        'MemoryCleanupService',
      );
      return MemoryOptimizationResult(
        success: true,
        message: 'Memory allocation optimization completed',
      );
    } on Object catch (e, st) {
      await LogManager().logError(
        'optimizeMemoryAllocation failed',
        'MemoryCleanupService',
        st,
      );
      return MemoryOptimizationResult(
        success: false,
        message: 'Memory allocation optimization failed',
      );
    }
  }

  Future<MemoryDefragResult> defragMemory() async {
    try {
      await CommandExecutor.run(
        'defrag.exe',
        ['C:', '/O'],
        timeout: const Duration(minutes: 5),
        runInShell: false,
      );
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
        'Memory defragmentation completed',
        'MemoryCleanupService',
      );
      return MemoryDefragResult(
        success: true,
        message: 'Memory defragmentation completed',
      );
    } on Object catch (e, st) {
      await LogManager().logError(
        'defragMemory failed',
        'MemoryCleanupService',
        st,
      );
      return MemoryDefragResult(
        success: false,
        message: 'Memory defragmentation failed',
      );
    }
  }
}