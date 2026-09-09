// part of startup_manager.dart —— 启动项变更操作 mixin。
part of 'startup_manager.dart';

/// 变更操作混入（启用/禁用/删除/新增启动项）。
mixin StartupManagerActionMixin on StartupManagerBase {
  /// 启用启动项（将此前禁用的项写回注册表 Run 键）。
  @override
  Future<bool> enableStartupItem(String itemId) async {
    await _logManager.logInfo(
      'Enabling startup item: $itemId',
      'StartupManager',
    );
    try {
      // 解析 itemId（格式：hive\name）
      final parts = itemId.split('\\');
      if (parts.length != 2) {
        await _logManager.logError(
          'Invalid itemId format: $itemId',
          'StartupManager',
        );
        return false;
      }
      final registryHive = parts[0];
      final valueName = parts[1];

      // 优先从禁用缓存取路径，否则从已加载索引取
      final path = _disabledPaths[itemId] ?? _itemPaths[itemId];
      if (path == null || path.isEmpty) {
        await _logManager.logError(
          'Unknown startup item path: $itemId',
          'StartupManager',
        );
        return false;
      }

      final registryPath =
          '$registryHive\\Software\\Microsoft\\Windows\\CurrentVersion\\Run';
      final result = await CommandExecutor.run('reg', [
        'add',
        registryPath,
        '/v',
        valueName,
        '/t',
        'REG_SZ',
        '/d',
        path,
        '/f',
      ], runInShell: false);
      if (result.exitCode == 0) {
        _itemPaths[itemId] = path;
        _disabledPaths.remove(itemId);
        await _logManager.logInfo(
          'Startup item enabled: $itemId',
          'StartupManager',
        );
        return true;
      }
      await _logManager.logError(
        'Failed to enable startup item: ${result.stderr}',
        'StartupManager',
      );
      return false;
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to enable startup item: $e',
        'StartupManager',
      );
      return false;
    }
  }

  /// 禁用启动项。
  @override
  Future<bool> disableStartupItem(String itemId) async {
    await _logManager.logInfo(
      'Disabling startup item: $itemId',
      'StartupManager',
    );
    try {
      // 解析 itemId 获取注册表 hive 与值名
      final parts = itemId.split('\\');
      if (parts.length != 2) {
        await _logManager.logError(
          'Invalid itemId format: $itemId',
          'StartupManager',
        );
        return false;
      }
      final registryHive = parts[0];
      final valueName = parts[1];

      final registryPath =
          '$registryHive\\Software\\Microsoft\\Windows\\CurrentVersion\\Run';

      // 记录路径，便于后续启用时恢复
      _disabledPaths[itemId] = _itemPaths[itemId] ?? '';

      // 从注册表删除启动项
      final result = await CommandExecutor.run('reg', [
        'delete',
        registryPath,
        '/v',
        valueName,
        '/f',
      ], runInShell: false);
      if (result.exitCode == 0) {
        await _logManager.logInfo(
          'Startup item disabled: $itemId',
          'StartupManager',
        );
        return true;
      }
      await _logManager.logError(
        'Failed to disable startup item: ${result.stderr}',
        'StartupManager',
      );
      return false;
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to disable startup item: $e',
        'StartupManager',
      );
      return false;
    }
  }

  /// 删除启动项（与禁用使用同一实现）。
  Future<bool> deleteStartupItem(String itemId) async {
    return await disableStartupItem(itemId);
  }

  /// 新增启动项。
  Future<bool> addStartupItem(sys_opt.StartupApp item) async {
    await _logManager.logInfo(
      'Adding startup item: ${item.name}',
      'StartupManager',
    );
    try {
      final result = await CommandExecutor.run('reg', [
        'add',
        'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
        '/v',
        item.name,
        '/t',
        'REG_SZ',
        '/d',
        item.path,
        '/f',
      ], runInShell: false);
      if (result.exitCode == 0) {
        await _logManager.logInfo(
          'Startup item added: ${item.name}',
          'StartupManager',
        );
        return true;
      }
      await _logManager.logError(
        'Failed to add startup item: ${result.stderr}',
        'StartupManager',
      );
      return false;
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to add startup item: $e',
        'StartupManager',
      );
      return false;
    }
  }
}