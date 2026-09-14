// part of startup_manager.dart —— 启动项查询与分析 mixin。
part of 'startup_manager.dart';

/// 查询与分析混入（列表采集、影响分析、开机时间统计）。
mixin StartupManagerQueryMixin on StartupManagerBase {
  /// 获取所有启动项。
  @override
  Future<List<sys_opt.StartupApp>> getStartupItems() async {
    await _logManager.logInfo('Getting startup items...', 'StartupManager');
    final List<sys_opt.StartupApp> startupItems = [];
    try {
      // 从多个注册表位置获取启动项
      // 1. HKCU Run 键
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
      // 2. HKLM Run 键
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
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get startup items: $e',
        'StartupManager',
      );
      return [];
    }
  }

  /// 从注册表输出解析启动项。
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
          // 跳过空名称或路径
          if (name.isEmpty || path.isEmpty) continue;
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

  /// 获取启动项影响分析。
  Future<List<StartupImpactAnalysis>> getStartupImpactAnalysis() async {
    await _logManager.logInfo(
      'Getting startup impact analysis...',
      'StartupManager',
    );
    try {
      final startupItems = await getStartupItems();
      final List<StartupImpactAnalysis> impactAnalysis = [];
      for (final item in startupItems) {
        // 基于文件大小的简单影响估算；真实场景会使用更复杂的分析。
        final estimatedDelayMs = await _estimateStartupDelay(item);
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
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get startup impact analysis: $e',
        'StartupManager',
      );
      return [];
    }
  }

  /// 估算启动项的开机延迟。
  Future<int> _estimateStartupDelay(sys_opt.StartupApp item) async {
    try {
      final file = File(item.path);
      if (file.existsSync()) {
        final fileStat = await file.stat();
        // 简单启发式：文件大小每 1MB 约折合 1ms。
        return (fileStat.size / (1024 * 1024)).ceil();
      }
      return 0;
    } on Object catch (_) {
      return 0;
    }
  }

  /// 获取启动时间统计。
  ///
  /// 总启动耗时与关键路径耗时来自真实事件日志
  /// （Microsoft-Windows-Diagnostics-Performance/Operational，EventID=100），
  /// 解析失败时为 0；各启动项耗时基于注册表真实启动项列表的估算延迟。
  Future<StartupTimeStats> getStartupTimeStats() async {
    await _logManager.logInfo(
      'Getting startup time statistics...',
      'StartupManager',
    );
    try {
      final startupItems = await getStartupItems();
      final itemTimings = <StartupItemTiming>[];
      var cursor = Duration.zero;
      for (final item in startupItems) {
        final estimatedDelay = await _estimateStartupDelay(item);
        final duration = Duration(milliseconds: estimatedDelay);
        itemTimings.add(
          StartupItemTiming(
            itemId: item.id,
            name: item.name,
            startTime: cursor,
            endTime: cursor + duration,
            duration: duration,
          ),
        );
        cursor += duration;
      }
      final boot = await _getLastBootDuration();
      return StartupTimeStats(
        totalStartupTime: boot?.bootTime ?? Duration.zero,
        criticalPathTime: boot?.mainPathBootTime ?? Duration.zero,
        items: itemTimings,
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get startup time statistics: $e',
        'StartupManager',
      );
      return StartupTimeStats(
        totalStartupTime: Duration.zero,
        criticalPathTime: Duration.zero,
        items: [],
      );
    }
  }

  /// 通过 Windows 事件日志获取上次真实启动耗时。
  ///
  /// 查询 [Microsoft-Windows-Diagnostics-Performance/Operational] 中
  /// EventID=100（系统启动完成）的最近一条记录，解析 [BootTime] 与
  /// [MainPathBootTime]（毫秒）。非 Windows 或查询失败返回 null。
  Future<BootDurationResult?> _getLastBootDuration() async {
    if (!Platform.isWindows) return null;
    try {
      final result = await CommandExecutor.run('wevtutil', [
        'qe',
        'Microsoft-Windows-Diagnostics-Performance/Operational',
        '/q:"*[System[(EventID=100)]]"',
        '/f:text',
        '/c:1',
      ], runInShell: false);
      if (result.exitCode != 0) return null;
      return parseBootDuration(result.stdout.toString());
    } on Object catch (e) {
      await _logManager.logError(
        '获取上次启动耗时失败: $e',
        'StartupManager',
      );
      return null;
    }
  }
}