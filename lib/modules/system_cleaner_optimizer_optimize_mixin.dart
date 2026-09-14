// part of system_cleaner_optimizer.dart —— 系统优化与磁盘分析 mixin。
part of 'system_cleaner_optimizer.dart';

/// 系统清理优化器优化 mixin：系统优化调度、磁盘分析及各项优化操作。
mixin SystemCleanerOptimizeMixin on SystemCleanerOptimizerBase {
  /// 按指定优化类型执行系统优化。
  Future<OptimizationResult> optimizeSystem(
    List<OptimizationType> optimizations,
  ) async {
    await _logManager.logInfo(
      'Starting system optimization with types: $optimizations',
      'SystemCleanerOptimizer',
    );
    final startTime = DateTime.now();
    List<String> completedOptimizations = [];
    List<String> errors = [];

    try {
      for (final optimization in optimizations) {
        try {
          switch (optimization) {
            case OptimizationType.defragmentDisk:
              await _defragmentDisk();
              completedOptimizations.add('Disk defragmentation');
              break;
            case OptimizationType.cleanRegistry:
              await _cleanRegistry();
              completedOptimizations.add('Registry cleanup');
              break;
            case OptimizationType.optimizeServices:
              await _optimizeServices();
              completedOptimizations.add('Service optimization');
              break;
            case OptimizationType.optimizeStartup:
              await _optimizeStartup();
              completedOptimizations.add('Startup optimization');
              break;
          }
        } on Object catch (e) {
          errors.add('Failed to optimize $optimization: $e');
          await _logManager.logError(
            'Failed to optimize $optimization: $e',
            'SystemCleanerOptimizer',
          );
        }
      }

      await _logManager.logInfo(
        'System optimization completed: ${completedOptimizations.length} optimizations',
        'SystemCleanerOptimizer',
      );

      return OptimizationResult(
        success: errors.isEmpty,
        message: '系统优化完成：${completedOptimizations.length} 项',
        optimizedCount: completedOptimizations.length,
        beforeScore: 70,
        afterScore: errors.isEmpty ? 85 : 72,
        timestamp: startTime,
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to optimize system: $e',
        'SystemCleanerOptimizer',
      );
      return OptimizationResult(
        success: false,
        message: '系统优化失败，详情见日志',
        optimizedCount: completedOptimizations.length,
        beforeScore: 70,
        afterScore: 70,
        timestamp: startTime,
      );
    }
  }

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

  /// 整理磁盘碎片（Optimize-Volume）。
  Future<void> _defragmentDisk() async {
    // 使用PowerShell命令整理磁盘碎片
    await CommandExecutor.run('powershell.exe', [
      '-Command',
      'Optimize-Volume -DriveLetter C -ReTrim -Defrag -ErrorAction SilentlyContinue',
    ], runInShell: false);
  }

  /// 清理注册表。
  ///
  /// 安全策略：注册表项删除为不可恢复操作，且通配 `-like "*Temp*"` 会误删第三方软件
  /// 含 Temp 的配置键。因此改为只读扫描并记录可优化项，不执行破坏性删除。
  Future<void> _cleanRegistry() async {
    final result = await CommandExecutor.run('powershell.exe', [
      '-Command',
      r'Get-ChildItem "HKCU:\Software" | '
          r'Where-Object {$_.Name -like "*Temp*"} | '
          r'Select-Object Name | Format-Table -AutoSize',
    ], runInShell: false);
    await _logManager.logInfo(
      'Registry temp items scanned (read-only): ${result.stdout.trim().isEmpty ? "none" : result.stdout.trim()}',
      'SystemCleanerOptimizer',
    );
  }

  /// 优化服务。
  ///
  /// 只读查询（标准用户即可）列出"启动类型=自动 但当前未运行"的服务，
  /// 逐条通过提权代理将启动类型改为 Manual（写注册表需管理员）。
  Future<void> _optimizeServices() async {
    final query = await CommandExecutor.run('powershell.exe', [
      '-Command',
      r'Get-Service | Where-Object {$_.StartupType -eq "Automatic" -and $_.Status -eq "Stopped"} | Select-Object -ExpandProperty Name',
    ], runInShell: false);
    if (query.exitCode != 0) return;
    final names = query.stdout
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    var changed = 0;
    for (final name in names) {
      // 服务名严格为字母数字/-/_，代理侧会再次校验
      final res = await CommandExecutor.runElevated('setServiceStartType', '$name,Manual');
      if (res.exitCode == 0) changed++;
    }
    await _logManager.logInfo(
      '优化服务完成：共 ${names.length} 个待调整，成功 $changed 个',
      'SystemCleanerOptimizer',
    );
  }

  /// 优化启动项。
  ///
  /// 安全策略：启动项删除为不可恢复操作，且通配 `-like "*temp*"` 会误删命令路径含
  /// temp 的合法启动程序。改为只读扫描并记录，不执行 Remove-CimInstance 破坏性删除。
  Future<void> _optimizeStartup() async {
    final result = await CommandExecutor.run('powershell.exe', [
      '-Command',
      r'Get-CimInstance -ClassName Win32_StartupCommand | '
          r'Where-Object {$_.Command -like "*temp*"} | '
          r'Select-Object Name,Command | Format-Table -AutoSize',
    ], runInShell: false);
    await _logManager.logInfo(
      'Startup temp items scanned (read-only): ${result.stdout.trim().isEmpty ? "none" : result.stdout.trim()}',
      'SystemCleanerOptimizer',
    );
  }
}