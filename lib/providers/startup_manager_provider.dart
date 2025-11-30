/// 文件名: startup_manager_provider.dart
/// 版本号: 1.0.6
/// 更新日期: 2025-11-29
/// 作者: Sut
/// 描述: 启动项管理提供者，提供启动项的加载、管理和操作

import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/models/startup_app.dart';
import 'package:sysmaster_pro/services/startup_manager_service.dart';
import 'package:sysmaster_pro/utils/platform_utils.dart' as platform_utils;
import 'package:sysmaster_pro/modules/log_manager.dart' as log;

/// 启动项管理状态
class StartupManagerState {
  /// 启动项列表
  final List<StartupApp> startupApps;

  /// 是否正在加载
  final bool isLoading;

  /// 错误信息
  final String? error;

  /// 是否已初始化
  final bool isInitialized;

  /// 构造函数
  const StartupManagerState({
    this.startupApps = const [],
    this.isLoading = false,
    this.error,
    this.isInitialized = false,
  });

  /// 创建状态副本
  StartupManagerState copyWith({
    List<StartupApp>? startupApps,
    bool? isLoading,
    String? error,
    bool? isInitialized,
  }) {
    return StartupManagerState(
      startupApps: startupApps ?? this.startupApps,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

/// 启动项管理提供者
class StartupManagerProvider extends ChangeNotifier {
  StartupManagerState _state = const StartupManagerState();
  final StartupManagerService _startupManagerService = StartupManagerService();

  /// 获取当前状态
  StartupManagerState get state => _state;

  /// 加载启动项列表
  Future<void> loadStartupApps() async {
    _updateState(_state.copyWith(isLoading: true, error: null));

    try {
      final List<StartupApp> apps = await _getStartupApps();
      _updateState(_state.copyWith(
        startupApps: apps,
        isLoading: false,
        isInitialized: true,
      ));
    } catch (e) {
      _updateState(_state.copyWith(
        isLoading: false,
        error: '加载启动项失败: $e',
      ));
    }
  }

  /// 切换启动项状态
  Future<void> toggleStartupApp(StartupApp app, bool isEnabled) async {
    try {
      await _setStartupAppStatus(app, isEnabled);

      // 更新本地状态
      final updatedApps = _state.startupApps.map((a) {
        return a.name == app.name && a.executable == app.executable
            ? a.copyWith(isEnabled: isEnabled)
            : a;
      }).toList();

      _updateState(_state.copyWith(startupApps: updatedApps));
    } catch (e) {
      _updateState(_state.copyWith(error: '操作失败: $e'));
      rethrow;
    }
  }

  /// 禁用所有非系统启动项
  Future<void> disableAllNonSystemApps() async {
    final nonSystemApps = _state.startupApps.where((app) {
      final pathLower = app.executable.toLowerCase();
      return !pathLower.contains('windows\\system32') &&
          !pathLower.contains('program files\\windowsapps') &&
          !pathLower.contains('microsoft');
    }).toList();

    for (final app in nonSystemApps) {
      try {
        await toggleStartupApp(app, false);
      } catch (e) {
        // 记录错误但继续处理其他应用
        log.LogManager.logWarning(
            '禁用应用失败: ${app.name}: $e', 'StartupManagerProvider');
      }
    }
  }

  /// 删除启动项
  Future<void> deleteStartupApp(StartupApp app) async {
    try {
      // 调用服务层删除启动项
      await _startupManagerService.deleteStartupApp(app);

      // 更新本地状态，移除删除的启动项
      final updatedApps = _state.startupApps.where((a) {
        return a.name != app.name || a.executable != app.executable;
      }).toList();

      _updateState(_state.copyWith(startupApps: updatedApps));
      
      log.LogManager.logInfo('删除启动项: ${app.name}', 'StartupManagerProvider');
    } catch (e) {
      _updateState(_state.copyWith(error: '删除失败: $e'));
      log.LogManager.logError('删除启动项失败: ${app.name}: $e', 'StartupManagerProvider');
      rethrow;
    }
  }

  /// 添加启动项
  Future<void> addStartupApp(StartupApp app) async {
    try {
      // 调用服务层添加启动项
      final success = await _startupManagerService.addStartupApp(app);
      if (success) {
        // 刷新启动项列表
        await refresh();
        log.LogManager.logInfo('添加启动项: ${app.name}', 'StartupManagerProvider');
      } else {
        throw Exception('添加启动项失败');
      }
    } catch (e) {
      _updateState(_state.copyWith(error: '添加失败: $e'));
      log.LogManager.logError('添加启动项失败: ${app.name}: $e', 'StartupManagerProvider');
      rethrow;
    }
  }

  /// 编辑启动项
  Future<void> editStartupApp(StartupApp app) async {
    try {
      // 调用服务层编辑启动项
      final success = await _startupManagerService.editStartupApp(app);
      if (success) {
        // 刷新启动项列表
        await refresh();
        log.LogManager.logInfo('编辑启动项: ${app.name}', 'StartupManagerProvider');
      } else {
        throw Exception('编辑启动项失败');
      }
    } catch (e) {
      _updateState(_state.copyWith(error: '编辑失败: $e'));
      log.LogManager.logError('编辑启动项失败: ${app.name}: $e', 'StartupManagerProvider');
      rethrow;
    }
  }

  /// 备份启动项
  Future<Map<String, dynamic>> backupStartupItems(List<StartupApp> items) async {
    try {
      // 调用服务层备份启动项
      final backupData = await _startupManagerService.backupStartupItems(items);
      log.LogManager.logInfo('备份启动项成功，共 ${items.length} 项', 'StartupManagerProvider');
      return backupData;
    } catch (e) {
      _updateState(_state.copyWith(error: '备份失败: $e'));
      log.LogManager.logError('备份启动项失败: $e', 'StartupManagerProvider');
      rethrow;
    }
  }

  /// 恢复启动项
  Future<void> restoreStartupItems(Map<String, dynamic> backupData) async {
    try {
      // 调用服务层恢复启动项
      final success = await _startupManagerService.restoreStartupItems(backupData);
      if (success) {
        // 刷新启动项列表
        await refresh();
        log.LogManager.logInfo('恢复启动项成功', 'StartupManagerProvider');
      } else {
        throw Exception('恢复启动项失败');
      }
    } catch (e) {
      _updateState(_state.copyWith(error: '恢复失败: $e'));
      log.LogManager.logError('恢复启动项失败: $e', 'StartupManagerProvider');
      rethrow;
    }
  }

  /// 刷新启动项列表
  Future<void> refresh() async {
    await loadStartupApps();
  }

  /// 清除错误信息
  void clearError() {
    if (_state.error != null) {
      _updateState(_state.copyWith(error: null));
    }
  }

  /// 更新状态
  void _updateState(StartupManagerState newState) {
    _state = newState;
    notifyListeners();
  }

  /// 获取系统启动项
  Future<List<StartupApp>> _getStartupApps() async {
    final List<StartupApp> apps = [];

    if (platform_utils.PlatformUtils.isWindows()) {
      // 使用StartupManagerService获取所有启动项
      apps.addAll(await _startupManagerService.getAllStartupApps());
    }

    return apps;
  }

  /// 设置启动项状态
  Future<void> _setStartupAppStatus(StartupApp app, bool isEnabled) async {
    try {
      if (isEnabled) {
        await _startupManagerService.enableStartupApp(app);
      } else {
        await _startupManagerService.disableStartupApp(app);
      }
      
      log.LogManager.logInfo('切换启动项状态: ${app.name}: ${isEnabled ? "启用" : "禁用"}',
          'StartupManagerProvider');
    } catch (e) {
      log.LogManager.logError('切换启动项状态失败: ${app.name}: $e',
          'StartupManagerProvider');
      rethrow;
    }
  }
}