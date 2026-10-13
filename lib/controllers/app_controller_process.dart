// lib/controllers/app_controller_process.dart v1.8.162
// 进程管理分片（T-20）：真实结束进程。
// 实现从原 AppControllerHandlers 迁移而来，按 T-23 分片设计归位。

import 'dart:io';

import '../models/system_models.dart';
import '../services/process_service.dart';
import 'app_controller.dart';

/// 进程管理行为（mixin）。
mixin AppControllerProcess on AppControllerBase {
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
}
