// part of performance_optimization_service.dart —— 性能数据采集 mixin（PowerShell fetchers）。
part of 'performance_optimization_service.dart';

/// 性能数据采集混入（CPU/内存/磁盘的原始 PowerShell 采集）。
///
/// 从 [PerformanceOptimizationStatsMixin] 抽离，避免单文件超过 200 行；
/// 通过 `on PerformanceOptimizationServiceBase` 访问库级私有 `_logManager`。
mixin PerformanceOptimizationFetchersMixin on PerformanceOptimizationServiceBase {
  // 获取CPU使用率
  @override
  Future<double> _getCpuUsage() async {
    try {
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Get-CimInstance -ClassName Win32_Processor | ForEach-Object { "LoadPercentage=$($_.LoadPercentage)"; "" }',
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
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
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to get CPU usage: $e',
        'PerformanceOptimizationService',
        st,
      );
    }
    return 0.0;
  }

  // 获取内存使用情况
  @override
  Future<PerfMemoryUsage> _getMemoryUsage() async {
    try {
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Get-CimInstance -ClassName Win32_OperatingSystem | ForEach-Object { "TotalVisibleMemorySize=$($_.TotalVisibleMemorySize)"; "FreePhysicalMemory=$($_.FreePhysicalMemory)"; "" }',
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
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

        // 转换为字节
        totalMemory *= 1024;
        freeMemory *= 1024;

        return PerfMemoryUsage(
          total: totalMemory,
          used: totalMemory - freeMemory,
          available: freeMemory,
        );
      }
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to get memory usage: $e',
        'PerformanceOptimizationService',
        st,
      );
    }

    return PerfMemoryUsage(total: 0, used: 0, available: 0);
  }

  // 获取磁盘使用情况
  @override
  Future<double> _getDiskUsage() async {
    try {
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          'Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID = \'C:\'" | ForEach-Object { "Size=\$(\$_.Size)"; "FreeSpace=\$(\$_.FreeSpace)" }',
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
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
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to get disk usage: $e',
        'PerformanceOptimizationService',
        st,
      );
    }

    return 0.0;
  }
}
