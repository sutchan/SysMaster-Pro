// 进程列表采集 · Web 平台桩
// path: lib/services/process_service_web.dart v1.8.158
//
// Web 平台无 dart:io，无法调用 PowerShell 枚举本机进程。
//
// ⚠️ **不得在此返回任何演示进程**（更不可返回 `buildSeedData().processes`）：
// 进程列表是**唯一带破坏性操作入口**的页面——「强制结束进程」会对列表中的
// PID 真实调用 `Process.killPid`。若桩实现返回种子 PID，用户点一下就会
// 杀掉本机恰好占用该 PID 的无关进程。故 Web 端一律返回 `ok=false`。
import '../models/process.dart';
import 'process_service.dart';

class ProcessListService {
  /// 实时查询单个 PID 的进程名。Web 平台**恒返回 null**。
  ///
  /// null 的语义是「无法确认身份」，调用方据此**拒绝执行**终止操作——
  /// 这正是需要的行为：查不到就不能杀。
  static Future<String?> queryProcessName(int pid) async {
    return null;
  }

  static Future<ProcessListResult> list() async {
    return const ProcessListResult(
      processes: <ProcessItem>[],
      ok: false,
      message: 'Web 平台不支持枚举本机进程（无任何真实进程数据，'
          '且不会提供可被结束的目标 PID）',
    );
  }
}
