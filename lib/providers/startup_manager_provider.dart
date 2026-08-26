// lib/providers/startup_manager_provider.dart v1.8.50
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/models/system_optimization.dart' as sys_opt;
import 'package:sysmaster_pro/modules/startup_manager.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/async_state.dart';
import 'package:sysmaster_pro/utils/startup_messages.dart';

// 启动项管理提供器（代码审查改进，对照 docs/code_review/standard.md）：
// - §1 依赖注入：StartupManagerPort 通过构造函数注入，默认取单例，便于测试。
// - §5 状态：AsyncState 封装加载/错误，派生 startupApps/isLoading/errorMessage，UI 无需改动。
// - §9 安全：错误不暴露原始异常（SEC-009），统一用 StartupMessages；日志经 LogManager 内部脱敏。
class StartupManagerProvider extends ChangeNotifier {
  StartupManagerProvider({StartupManagerPort? manager, LogManager? logManager})
    : _manager = manager ?? StartupManager(),
      _logManager = logManager ?? LogManager();

  final StartupManagerPort _manager;
  final LogManager _logManager;

  AsyncState<List<sys_opt.StartupApp>> _loadState =
      const AsyncState<List<sys_opt.StartupApp>>.initial();
  String? _mutationError;

  List<sys_opt.StartupApp> get startupApps => _loadState.data ?? [];
  bool get isLoading => _loadState.isLoading;
  // 不暴露原始异常：错误态或变更失败态返回集中文案，缺失时为空串（UI 用 isEmpty 判断）。
  String get errorMessage => _loadState.errorMessage ?? _mutationError ?? '';

  Future<void> loadStartupApps() async {
    _loadState = const AsyncState.loading();
    _mutationError = null;
    notifyListeners();
    try {
      final items = await _manager.getStartupItems();
      _loadState = AsyncState.data(items);
    } on Exception catch (e, st) {
      _loadState = const AsyncState.error(StartupMessages.loadStartupFailed);
      // 日志层（LogManager.logError）内部按 SEC-009 脱敏，不记录原始异常细节。
      _logManager.logError(
        'loadStartupApps failed',
        'StartupManagerProvider',
        st,
      );
    } finally {
      notifyListeners();
    }
  }

  Future<bool> toggleStartupItem(String itemId, bool enabled) async {
    final success = enabled
        ? await _manager.enableStartupItem(itemId)
        : await _manager.disableStartupItem(itemId);
    if (success) {
      await loadStartupApps();
    } else {
      // 切换失败：保留已加载列表，仅以集中文案提示，不暴露底层错误。
      _mutationError = StartupMessages.toggleStartupFailed;
      notifyListeners();
    }
    return success;
  }
}
