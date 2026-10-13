// lib/controllers/app_controller_data.dart v1.8.162
// 数据分片：种子数据初始化、审计日志、空闲感知触发器。
// 状态字段集中在基类 AppControllerBase（Dart mixin 只能访问 on 基类成员）。

import '../models/system_models.dart';
import '../utils/format.dart';
import '../mock/seed_data.dart';
import 'app_controller.dart';

/// 数据初始化与日志行为（mixin）。
mixin AppControllerData on AppControllerBase {
  /// 上次空闲触发的展示文本。
  String get lastIdleTriggerText => lastIdleTriggerAt == null
      ? '尚未触发过空闲维护'
      : '上次空闲触发: ${formatTimestamp(lastIdleTriggerAt!)}';

  /// 种子数据初始化（原 _initData）。
  @override
  void initData() {
    final seed = buildSeedData();
    cleanCategories = seed.cleanCategories;
    largeFiles = seed.largeFiles;
    // 进程列表**刻意不使用** seed.processes —— 见基类字段注释的安全说明。
    startupItems = seed.startupItems;
    networkApps = seed.networkApps;
    // 连接列表**刻意不使用** seed.connections —— 见基类字段注释（取证表不可造假）。
    optimizations = seed.optimizations;
    logs = seed.logs;
    tasks = seed.tasks;
  }

  /// 写审计日志（原 _addLog）。
  ///
  /// 异步链路（PowerShell 执行 / 空闲触发）返回时组件可能已卸载，
  /// 此时 notifyListeners 会触发 ChangeNotifier 的 disposed 断言，
  /// 故统一经 isActive 收尾。
  @override
  void addLog(LogLevel level, String module, String message) {
    if (!isActive) return;
    logs.insert(
      0,
      LogRecord(
        id: 'l_${DateTime.now().millisecondsSinceEpoch}',
        timestamp: DateTime.now(),
        level: level,
        module: module,
        message: message,
      ),
    );
    notifyListeners();
  }

  @override
  void notifyUserActivity() => idleTrigger.notifyUserActivity();

  @override
  void selectIndex(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  /// 启动空闲触发器（Shell 在 initState 调用）。
  @override
  void startIdleTrigger() => idleTrigger.start();

  /// 释放：停采样、停空闲触发器。Shell 在 dispose 中调用。
  @override
  void dispose() {
    isActive = false;
    stopMetricsSampling();
    idleTrigger.dispose();
    super.dispose();
  }
}
