// part of system_cleaner_optimizer.dart —— 磁盘使用分析 mixin。
part of 'system_cleaner_optimizer.dart';

/// 系统清理优化器磁盘分析 mixin：C 盘容量采集与失败占位。
mixin SystemCleanerDiskMixin on SystemCleanerOptimizerBase {
  /// 分析 C 盘使用情况。
  ///
  /// 实现说明：
  /// - `Get-WmiObject` 在 PowerShell 7+ 已移除，改用 `Get-CimInstance`（Win10/11 均可用），
  ///   与 `services/file/c_drive_cleaner_scan_mixin.dart#getCDriveUsage` 保持一致；
  /// - 采用「键值行」输出而非 JSON，避免为本 part 文件引入 `dart:convert` 依赖；
  /// - 任一环节失败均记录日志并返回全零结果，由调用方决定是否提示用户。
  Future<DiskUsage> analyzeDiskUsage() async {
    await _logManager.logInfo(
      'Starting disk usage analysis',
      'SystemCleanerOptimizer',
    );
    try {
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          'Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID = \'C:\'" | '
              'ForEach-Object { "Size=\$(\$_.Size)"; "FreeSpace=\$(\$_.FreeSpace)" }',
        ],
        runInShell: false,
      );

      if (result.exitCode == 0) {
        int totalSize = 0;
        int freeSpace = 0;

        for (final line in result.stdout.split('\n')) {
          final trimmed = line.trim();
          if (trimmed.startsWith('Size=')) {
            totalSize = int.tryParse(trimmed.substring(5).trim()) ?? 0;
          } else if (trimmed.startsWith('FreeSpace=')) {
            freeSpace = int.tryParse(trimmed.substring(10).trim()) ?? 0;
          }
        }

        await _logManager.logInfo(
          'Disk usage analysis completed',
          'SystemCleanerOptimizer',
        );
        return DiskUsage(
          driveLetter: 'C:',
          totalSize: totalSize,
          usedSize: totalSize - freeSpace,
          freeSize: freeSpace,
        );
      } else {
        await _logManager.logError(
          'Failed to analyze disk usage: ${result.stderr}',
          'SystemCleanerOptimizer',
        );
        return _emptyDiskUsage();
      }
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to analyze disk usage: $e',
        'SystemCleanerOptimizer',
      );
      return _emptyDiskUsage();
    }
  }

  /// 查询失败时的空结果占位。
  DiskUsage _emptyDiskUsage() => DiskUsage(
    driveLetter: 'C:',
    totalSize: 0,
    usedSize: 0,
    freeSize: 0,
  );
}
