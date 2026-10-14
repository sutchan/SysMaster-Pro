// lib/controllers/app_controller_data.dart v1.8.164
// 数据分片：种子数据初始化、审计日志、空闲感知触发器。
// 状态字段集中在基类 AppControllerBase（Dart mixin 只能访问 on 基类成员）。

import 'dart:async';

import '../models/system_models.dart';
import '../services/large_file_service.dart';
import '../services/startup_service.dart';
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
    // 大文件 / 启动项**刻意不使用** seed 数据（T-21 收尾：种子条目与本机无关，
    // 会误导用户误判本机磁盘 / 自启构成）——先置空，由下方真实采集填充。
    largeFiles = <LargeFileItem>[];
    startupItems = <StartupItem>[];
    // 进程列表**刻意不使用** seed.processes —— 见基类字段注释的安全说明。
    networkApps = seed.networkApps;
    // 连接列表**刻意不使用** seed.connections —— 见基类字段注释（取证表不可造假）。
    optimizations = seed.optimizations;
    logs = seed.logs;
    tasks = seed.tasks;
    // T-21 收尾：立即各采一次，避免首屏长时间显示空列表 / 未采集结论。
    unawaited(refreshStartupItems());
    unawaited(refreshLargeFiles());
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

  /// 真实枚举本机自启动项并写入状态（T-21 收尾）。
  ///
  /// 失败时**保留上一次的真实列表**（不清空），并把 [startupListOk] 置 false
  /// + 写入中文原因：清空会让用户误以为本机已无自启项，而静默保留旧数据
  /// 又会把「陈旧」伪装成「当前」。
  Future<void> refreshStartupItems() async {
    final StartupListResult result = await StartupListService.list();
    if (!isActive) return;
    startupListOk = result.ok;
    startupListMessage = result.message;
    if (result.ok) {
      startupItems = result.items;
    }
    notifyListeners();
    if (!result.ok) {
      addLog(LogLevel.warning, '启动项管理', result.message);
    }
  }

  /// 真实枚举本机 >1GB 大文件并写入状态（T-21 收尾）。
  ///
  /// 失败时**保留上一次的真实列表**（不清空）——理由与 [refreshStartupItems]
  /// 一致。
  Future<void> refreshLargeFiles() async {
    final LargeFileListResult result = await LargeFileListService.list();
    if (!isActive) return;
    largeFileListOk = result.ok;
    largeFileListMessage = result.message;
    if (result.ok) {
      largeFiles = result.items;
    }
    notifyListeners();
    if (!result.ok) {
      addLog(LogLevel.warning, '大文件透视', result.message);
    }
  }
}
