// lib/controllers/app_controller_handlers.dart v1.8.162
// 动作分片：各交互动作的真实执行逻辑（原 main.dart 的 _handleXxx 系列）。
// 所有 UI 提示改走基类 onMessage 通道；所有 setState 改 notifyListeners。

import 'dart:async';
import 'dart:io';

import '../models/system_models.dart';
import '../services/maintenance_executor.dart';
import '../services/memory_trim.dart';
import '../services/process_service.dart';
import '../utils/format.dart';
import 'app_controller.dart';

/// 交互动作行为（mixin）。
mixin AppControllerHandlers on AppControllerBase {
  /// 内存整理是否正在执行（重入守卫，见 [trimMemory]）。
  bool trimInFlight = false;

  /// 空闲感知触发：真实调用维护执行器执行各已启用计划，并写入审计日志。
  @override
  Future<void> runIdleTriggeredTasks(String reason) async {
    if (!isActive) return;
    final stamp = DateTime.now();
    final timeText = formatTimestamp(stamp);
    final triggered = tasks.where((t) => t.isEnabled).toList();
    if (triggered.isEmpty) {
      lastIdleTriggerAt = stamp;
      notifyListeners();
      addLog(LogLevel.info, '空闲感知', '空闲条件满足（$reason），但无已启用的维护计划，未执行任何任务');
      return;
    }
    // 真实执行各维护动作（无头执行器；内存整理为真实实现，其余仍为模拟）。
    final executor = MaintenanceExecutor();
    final results = <MaintenanceTask, MaintenanceResult>{};
    for (final t in triggered) {
      results[t] = await executor.run(t.action);
      // 逐个 await 之间组件可能已被卸载（PowerShell 最长 25s）。
      if (!isActive) return;
    }
    lastIdleTriggerAt = stamp;
    for (final t in triggered) {
      final res = results[t]!;
      // 按动作类型累加累计释放量（内存整理入 RAM 计数，其余入磁盘计数）。
      if (res.freedGB > 0) {
        if (t.action == MaintenanceAction.memoryTrim) {
          cumulativeRamReclaimedGB += res.freedGB;
        } else {
          cumulativeDiskCleanedGB += res.freedGB;
        }
      }
      t.lastRun = '$timeText (空闲触发)';
    }
    notifyListeners();
    for (final t in triggered) {
      final res = results[t]!;
      addLog(
        res.ok ? LogLevel.success : LogLevel.warning,
        '空闲维护',
        '${t.name}：${res.detail}',
      );
    }
    addLog(
      LogLevel.success,
      '空闲感知',
      '智能空闲感知触发（$reason），已静默执行 ${triggered.length} 项维护计划',
    );
  }

  /// 供 tasks_screen 开关调用：真实启停调度服务。
  void handleIdleTriggerChanged(bool enabled) {
    idleTriggerEnabled = enabled;
    if (enabled) {
      idleTrigger.start();
    } else {
      idleTrigger.stop();
    }
    addLog(LogLevel.info, '空闲感知', '${enabled ? '启用' : '停用'}智能空闲感知触发器'
        '（空闲 $idleMinutes 分钟且 CPU < ${idleCpuLimitPercent.toStringAsFixed(0)}%）');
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

  /// T-20：真实结束进程。
  ///
  /// 旧实现只从内存列表移除条目、**从不调用任何终止 API**，而 UI 却无条件
  /// 弹出「已终止进程」——把「界面上消失」谎报成「系统里已结束」。现改为
  /// 真实调用 `Process.killPid`（Windows 上即 TerminateProcess），并按返回的
  /// 中文结论如实上报；失败时**保留列表条目**并提示原因。
  Future<String> killProcess(int pid) async {
    final List<ProcessItem> matches =
        processes.where((p) => p.pid == pid).toList();
    if (matches.isEmpty) {
      final String msg = processListOk
          ? '未能结束进程：当前列表中不存在 PID $pid（列表每 10 秒刷新，'
              '该进程可能已自行退出）'
          : '未能结束进程：进程列表尚未成功采集，无法确认 PID $pid '
              '对应的进程身份，为避免误杀无关进程已拒绝执行';
      addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }
    final ProcessItem target = matches.first;

    // 双保险：即便调用方绕过 UI 直接调用，核心进程也不允许被结束。
    //
    // `isSystemCore` 由 [ProcessListService] 按**进程名白名单**在采集时判定，
    // 不依赖任何外部输入，因此攻击者无法通过伪造数据绕过本保护。
    if (target.isSystemCore) {
      const String msg = '未能结束进程：该进程属系统核心白名单，已受保护';
      addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }

    // **PID 复用竞态**（严重·安全）防护。
    //
    // 「列表为空时拒绝执行」只防住了「完全没采到」，没防住「采到了但已经
    // 过期」：列表每 10 秒刷新一次，而用户点击发生在任意时刻。若目标进程
    // 在刷新后退出，其 PID 会被 Windows 回收并很快分配给另一个进程，
    // 此时列表条目仍写着旧进程名，而 `Process.killPid(pid)` 杀的是
    // **当前占用该 PID 的进程** ⇒ 终止前必须复核 PID 当前归属。
    final String? liveName = await ProcessListService.queryProcessName(pid);
    if (!isActive) return '未能结束进程：界面已关闭';
    if (liveName == null) {
      final String msg = '未能结束进程 PID $pid：复核时该进程已不存在'
          '（可能已自行退出），为避免误杀已取消操作';
      addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }
    if (liveName.toLowerCase() != target.name.toLowerCase()) {
      final String msg = '未能结束进程：PID $pid 在列表刷新后已被复用'
          '（列表记录为 ${target.name}，当前实际为 $liveName），'
          '为避免误杀无关进程已取消操作';
      addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }
    // 复核通过后按**当前**进程名重新判定白名单：即便攻击者用同名/改名
    // 手段让列表条目显示为普通程序，实际跑的是核心进程，也必须拦下。
    if (isSystemCoreProcessName(liveName)) {
      final String msg = '未能结束进程：复核发现 PID $pid 的当前进程名'
          '（$liveName）属系统核心白名单，已受保护';
      addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }

    // dart:io 的进程终止 API 是 **`Process.killPid(int pid)`**（返回 bool），
    // 不存在 `Process.kill(pid, mode: ProcessKillMode.immediate)`：
    // `ProcessKillMode` 这个类型在**任何 Dart SDK 版本中都不存在**。
    // killPid 在进程已消失 / 无权限时返回 false（部分版本会抛
    // [ProcessException]），因此必须 try/catch，不能假定不抛。
    final bool killed;
    try {
      killed = Process.killPid(pid);
    } on Object catch (e) {
      final String msg = '未能结束进程 ${target.name} (PID: $pid)：$e';
      addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }
    if (!killed) {
      final String msg = '未能结束进程 ${target.name} (PID: $pid)，'
          '通常因权限不足或该进程为受保护进程';
      addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }

    if (!isActive) {
      return '已结束进程 ${target.name} (PID: $pid)';
    }
    processes.removeWhere((p) => p.pid == pid);
    notifyListeners();
    final String msg = '已结束进程 ${target.name} (PID: $pid)';
    addLog(LogLevel.warning, '进程管理', '$msg，已回收其占用的 ${target.memoryMB.toStringAsFixed(0)} MB 内存');
    return msg;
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

  /// 手动触发内存整理（T-16：真实调用 kernel32!EmptyWorkingSet 回收工作集）。
  ///
  /// 失败时**不修改**任何内存指标与累计值，仅按 warning 记录原因并提示用户，
  /// 避免把失败伪装成"释放了 2.4 GB"。
  Future<void> trimMemory() async {
    // 重入守卫：PowerShell 整理最长阻塞 25s，期间重复按快捷键/点按钮会并发
    // 拉起多个 powershell 进程，白白抢占 CPU 并让统计口径互相干扰。
    if (trimInFlight) return;
    trimInFlight = true;
    final MemoryTrimResult result;
    try {
      result = await MemoryTrimService.trim();
    } finally {
      trimInFlight = false;
    }
    if (!isActive) return;
    if (result.ok) {
      final double reclaimed = result.freedGB;
      final double? prevRamUsed = metric.ramUsedGB;
      cumulativeRamReclaimedGB += reclaimed;
      metric = SystemMetric(
        cpuPercent: metric.cpuPercent,
        cpuTemp: metric.cpuTemp,
        cpuFreqGHz: metric.cpuFreqGHz,
        cpuCoreUsages: metric.cpuCoreUsages,
        // 仅在已有实测内存值时才做扣减；未测得则保持 null。
        ramUsedGB: prevRamUsed == null
            ? null
            : (prevRamUsed - reclaimed).clamp(0.0, double.infinity).toDouble(),
        // T-21：原写死 32.0 / 12.0 / 512.0，与本机实际容量无关，
        // 整理内存时还会把正确采样到的容量**覆盖回假常量**。现一律沿用实测值。
        ramTotalGB: metric.ramTotalGB,
        gpuPercent: metric.gpuPercent,
        gpuTemp: metric.gpuTemp,
        vramUsedGB: metric.vramUsedGB,
        vramTotalGB: metric.vramTotalGB,
        diskUsedGB: metric.diskUsedGB,
        diskTotalGB: metric.diskTotalGB,
        netDownloadMBs: metric.netDownloadMBs,
        netUploadMBs: metric.netUploadMBs,
        pingMs: metric.pingMs,
        // T-21：原为 `min(100, healthScore + 4)`——每次整理内存凭空
        // 加 4 分，**没有任何评分依据**。现交由下一次真实采样按
        // 「CPU 占用 50% + 内存占用 50%」口径重算。
        healthScore: metric.healthScore,
      );
      notifyListeners();
    }
    addLog(
      result.ok ? LogLevel.success : LogLevel.warning,
      '内存整理',
      // ⚠️ 本方法现也被「一键体检」（Shell 的 quickOptimizeComplete）复用。
      // 该入口的语义是「全面优化」，但除内存整理外**没有任何其他优化项
      // 接入真实实现**。若只报「内存整理完成」，经此入口进来时用户会
      // 误以为「一键优化」已完成全部项目。故明确标注未接入的范围。
      result.ok
          ? '${result.message}（注：除内存工作集回收外，本工具尚未接入'
              '其他优化项的真实实现，「一键体检」不代表已完成全面优化）'
          : result.message,
    );
    onMessage?.call(
      result.ok
          ? '内存深度整理完成，释放 ${result.freedGB.toStringAsFixed(2)} GB 物理内存。'
          : '内存整理失败：${result.message}',
    );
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
