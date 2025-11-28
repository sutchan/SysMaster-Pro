// 文件名: startup_manager_provider.dart
// 版本号: 1.0.6
// 更新日期: 2024-01-15
// 作者: Sut
// 描述: 启动项管理提供者，提供启动项的加载、管理和操作


import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/models/startup_app.dart';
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
      // 获取注册表启动项
      apps.addAll(await _getRegistryStartupApps());

      // 获取启动文件夹启动项
      apps.addAll(await _getStartupFolderApps());
    }

    return apps;
  }

  /// 获取注册表启动项
  Future<List<StartupApp>> _getRegistryStartupApps() async {
    // 实现Windows注册表获取逻辑
    // 实际实现需要使用平台特定代码，例如使用 win32_registry
    return [];
  }

  /// 获取启动文件夹启动项
  Future<List<StartupApp>> _getStartupFolderApps() async {
    // 实现启动文件夹获取逻辑
    // 实际实现需要使用平台特定代码
    return [];
  }

  /// 设置启动项状态
  Future<void> _setStartupAppStatus(StartupApp app, bool isEnabled) async {
    // 实现启动项状态设置逻辑
    // 实际实现需要使用平台特定代码
    await Future.delayed(const Duration(milliseconds: 300));

    log.LogManager.logInfo('切换启动项状态: ${app.name}: ${isEnabled ? "启用" : "禁用"}',
        'StartupManagerProvider');
  }
}