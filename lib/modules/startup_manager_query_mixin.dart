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
}