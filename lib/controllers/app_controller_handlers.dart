// lib/controllers/app_controller_handlers.dart v1.8.166
// 动作分片：各交互动作的真实执行逻辑（原 main.dart 的 _handleXxx 系列）。
// 所有 UI 提示改走基类 onMessage 通道；所有 setState 改 notifyListeners。
//
// 注：内存整理（trimMemory）见 app_controller_memory.dart；空闲触发编排
// （runIdleTriggeredTasks）见 app_controller_tasks.dart；进程管理（killProcess）
// 见 app_controller_process.dart——本分片只保留清理 / 启动项 / 优化 / 计划任务
// / 一键体检入口等纯交互动作。

import 'dart:async';

import '../models/system_models.dart';
import '../services/junk_clean_service.dart';
import 'app_controller.dart';

/// 交互动作行为（mixin）。
mixin AppControllerHandlers on AppControllerBase {
  /// 供 tasks_screen 开关调用：真实启停调度服务。
  void handleIdleTriggerChanged(bool enabled) {
    idleTriggerEnabled = enabled;
    if (enabled) {
      idleTrigger.start();
    } else {
      idleTrigger.stop();
    }
    addLog(LogLevel.info, '空闲感知', '${enabled ? '启用' : '停用'}智能空闲感知触发器'
        '（空闲 ${AppControllerBase.idleMinutes} 分钟且 CPU < '
        '${AppControllerBase.idleCpuLimitPercent.toStringAsFixed(0)}%）');
  }

  /// 计划任务开关（原 build 内联逻辑）。
  void toggleTask(String id, bool val) {
    final matches = tasks.where((t) => t.id == id);
    if (matches.isEmpty) return;
    for (final t in matches) {
      t.isEnabled = val;
    }
    notifyListeners();
    addLog(LogLevel.info, '计划任务', '${val ? '激活' : '暂停'} 定时维护任务');
  }

  /// 新增计划任务（原 build 内联逻辑）。
  void addTask(MaintenanceTask newTask) {
    tasks.add(newTask);
    notifyListeners();
    addLog(LogLevel.success, '计划任务', '添加新自动化维护计划: ${newTask.name}');
  }

  /// 清空审计日志（原 build 内联逻辑）。
  void clearLogs() {
    logs.clear();
    notifyListeners();
    onMessage?.call('已清空审计日志');
  }

  /// 真实清理：把选中分类下的垃圾文件**移入回收站**（T-16 收尾，落实 T-20 软删决策）。
  ///
  /// 旧实现只把内存态 `isCleaned` 置 true、**从不调用任何删除 API**，却全程
  /// 弹「正在清理 / 已释放空间」——把「界面上消失」谎报成「磁盘已腾出」。
  /// 现改为真实调用 `JunkCleanService.clean`（Shell.Application 回收站命名空间），
  /// 按返回的**真实释放量**累加累计看板，失败时不标记已清理并提示原因。
  Future<void> handleClean(List<String> selectedIds) async {
    final JunkCleanResult result = await JunkCleanService.clean(selectedIds);
    if (!isActive) return;
    if (result.ok) {
      // ⚠️ v1.8.166 修复「虚假成功」：只标记**真的有目录映射**的分类。
      // 原实现把所有选中分类一律置 isCleaned=true，而 c4（回收站残留）/
      // c5（应用日志）刻意没有映射、**从未被清理**——只要同批的 c1 成功，
      // 这两项就会在界面上显示成绿色「已清理」，把「没做」谎报成「做了」。
      // 这正是本项目「如实说明本身是假话」家族：文案改了，行为没改。
      final unsupported = selectedIds
          .where((id) => !JunkCleanService.isSupportedCategory(id))
          .toList();
      for (final cat in cleanCategories) {
        if (selectedIds.contains(cat.id) && !unsupported.contains(cat.id)) {
          cat.isCleaned = true;
        }
      }
      cumulativeDiskCleanedGB += result.freedGB;
      notifyListeners();
      if (unsupported.isNotEmpty) {
        addLog(
          LogLevel.warning,
          '磁盘清理',
          '以下分类无安全目录映射、未执行任何删除，仍显示为待清理：'
              '${unsupported.join("、")}',
        );
      }
    }
    addLog(
      result.ok ? LogLevel.success : LogLevel.warning,
      '磁盘清理',
      result.message,
    );
    onMessage?.call(
      result.ok
          ? '已将 ${result.fileCount} 个文件移入回收站，释放 ${result.freedGB.toStringAsFixed(2)} GB（可在回收站恢复）。'
          : result.message,
    );
  }

  /// 真实清理：把选中的大文件**移入回收站**（T-16 收尾）。失败时保留列表条目。
  Future<void> handleDeleteLargeFiles(List<String> paths) async {
    if (paths.isEmpty) return;
    final JunkCleanResult result = await JunkCleanService.moveFiles(paths);
    if (!isActive) return;
    if (result.ok) {
      largeFiles.removeWhere((file) => paths.contains(file.path));
      cumulativeDiskCleanedGB += result.freedGB;
      notifyListeners();
    }
    addLog(
      result.ok ? LogLevel.success : LogLevel.warning,
      '大文件清理',
      result.message,
    );
    onMessage?.call(
      result.ok
          ? '已将 ${result.fileCount} 个大文件移入回收站，释放 ${result.freedGB.toStringAsFixed(2)} GB（可在回收站恢复）。'
          : result.message,
    );
  }

  void handleToggleStartup(String id, bool enabled) {
    // firstWhere 无 orElse 时找不到会抛 StateError（id 来源不可控时直接崩 UI）。
    final matches = startupItems.where((s) => s.id == id);
    if (matches.isEmpty) {
      addLog(LogLevel.warning, '启动项管理', '未找到自启动项: $id');
      return;
    }
    for (final item in matches) {
      item.isEnabled = enabled;
    }
    notifyListeners();
    addLog(LogLevel.info, '启动项管理', '${enabled ? '启用' : '禁用'} 自启动项: ${matches.first.name}');
  }

  void handleToggleOptimization(String id, bool applied) {
    final matches = optimizations.where((o) => o.id == id);
    if (matches.isEmpty) {
      addLog(LogLevel.warning, '系统调优', '未找到优化策略: $id');
      return;
    }
    for (final item in matches) {
      item.isApplied = applied;
    }
    notifyListeners();
    addLog(LogLevel.success, '系统调优', '${applied ? '激活' : '还原'} 优化策略: ${matches.first.title}');
  }

  /// 「一键体检」弹窗完成回调：真正触发内存整理（v1.8.160 审查修复）。
  ///
  /// 旧回调**曾经只是文案**：弹窗把「2. 触发一次真实的内存工作集回收」列为
  /// 执行项、日志与 SnackBar 都断言「当前仅执行了真实的内存整理」，
  /// 而全程**从未调用 trimMemory** ⇒ 「如实说明」本身也成了一句假话。
  void quickOptimizeComplete() {
    unawaited(trimMemory());
  }
}
