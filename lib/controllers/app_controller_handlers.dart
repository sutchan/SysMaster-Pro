// lib/controllers/app_controller_handlers.dart v1.8.162
// 动作分片：各交互动作的真实执行逻辑（原 main.dart 的 _handleXxx 系列）。
// 所有 UI 提示改走基类 onMessage 通道；所有 setState 改 notifyListeners。
//
// 注：内存整理（trimMemory）见 app_controller_memory.dart；空闲触发编排
// （runIdleTriggeredTasks）见 app_controller_tasks.dart；进程管理（killProcess）
// 见 app_controller_process.dart——本分片只保留清理 / 启动项 / 优化 / 计划任务
// / 一键体检入口等纯交互动作。

import 'dart:async';

import '../models/system_models.dart';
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

  void handleClean(List<String> selectedIds) {
    double cleanedMB = 0.0;
    for (var cat in cleanCategories) {
      if (selectedIds.contains(cat.id)) {
        cat.isCleaned = true;
        cleanedMB += cat.sizeMB;
      }
    }
    notifyListeners();
    // T-20：**不**累加 cumulativeDiskCleanedGB。真实删除未接入，
    // 累加种子数据会让「累计已清理」看板凭空增长（与已修的
    // junkCleanup 伪造 0.85 GB 属同一类缺陷）。
    addLog(LogLevel.warning, '磁盘清理', '已在列表中标记 ${selectedIds.length} 个分类为已清理'
        '（涉及 ${(cleanedMB / 1024.0).toStringAsFixed(2)} GB；真实删除能力尚未接入，磁盘空间未被释放）');
    onMessage?.call('已在列表中标记清理完成。真实文件删除尚未接入，磁盘空间未被释放。');
  }

  void handleDeleteLargeFiles(List<String> paths) {
    double listedGB = 0.0;
    largeFiles.removeWhere((file) {
      if (paths.contains(file.path)) {
        listedGB += file.sizeGB;
        return true;
      }
      return false;
    });
    notifyListeners();
    // 同 handleClean：未真实删除，不累加累计释放量。
    addLog(LogLevel.warning, '大文件清理', '已从列表中移除 ${paths.length} 个超大文件条目'
        '（涉及 ${listedGB.toStringAsFixed(2)} GB；真实删除能力尚未接入，磁盘上的文件未被删除）');
    onMessage?.call('已从列表移除 ${paths.length} 个条目。真实文件删除尚未接入。');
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
