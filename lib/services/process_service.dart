// 进程列表采集 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/process_service.dart v1.8.161
//
// ## 为什么需要这个服务（T-21 续）
//
// 进程页此前展示的全部是 `lib/mock/seed_data.dart` 的 9 条种子数据，
// 而真实 Windows 上通常有 200+ 个进程。危害不只是「数字是假的」：
//
// 1. **「强制结束进程」会杀掉无关进程**。列表里的 PID 是编造的
//    （如 10420/8422/9110），而 [_MainShellState._handleKillProcess] 对
//    列表里的 PID 真实调用 `Process.killPid`。用户点「结束 Google Chrome」，
//    实际被杀的是**本机恰好占用该 PID 的无关进程**——可能是杀毒软件、
//    虚拟机、数据库。这是从「演示数据」升级为「真实破坏」的路径。
// 2. **系统核心白名单形同虚设**。`ProcessItem.isSystemCore` 由种子数据给定，
//    真实进程里绝大多数条目都是 `false`，于是 `csrss` / `lsass` / `winlogon`
//    这些一旦结束就会蓝屏的进程**完全不受保护**。
//
// ## 白名单必须按「进程名」判定，不能沿用种子数据
//
// 这是本服务最关键的安全约束：白名单是**代码里的常量集合**，
// 与采集到的任何数据无关。若白名单来自数据，则数据可被伪造 → 保护可被绕过。
// 详见 [kSystemCoreProcessNames]。
import '../models/process.dart';

export 'process_service_web.dart'
    if (dart.library.io) 'process_service_io.dart';

// export 只向**消费方**暴露名字，不会把名字引入本文件自身作用域；
// 而 [queryProcessName] 需要直接调用平台实现，故必须再 import 一次。
import 'process_service_web.dart'
    if (dart.library.io) 'process_service_io.dart';

/// 一次进程枚举的结果报告。
class ProcessListResult {
  /// 真实枚举到的进程（已按内存降序）。采集失败时为空列表。
  final List<ProcessItem> processes;

  /// 是否采集成功。false 时 [message] 说明原因，UI 不得把空列表
  /// 渲染成「本机没有进程」。
  final bool ok;

  /// 中文结论，用于写入审计日志与界面提示。
  final String message;

  const ProcessListResult({
    required this.processes,
    required this.ok,
    required this.message,
  });
}

/// 采集失败时的统一结果（绝不用空列表冒充「没有进程」）。
const ProcessListResult kProcessListUnavailable = ProcessListResult(
  processes: <ProcessItem>[],
  ok: false,
  message: '进程列表尚未采集成功：当前展示的条目不是本机真实进程',
);

/// **系统核心进程名白名单**（小写、不含 `.exe`）。
///
/// ## 这是一道安全边界，不是显示开关
///
/// 名单内的进程一旦被结束会导致桌面崩溃、蓝屏或会话无法登录，
/// 因此 [ProcessItem.isSystemCore] 必须**只**由本集合推导。
///
/// ⚠️ 反面教训：若 `isSystemCore` 沿用采集数据或种子数据，则任何
/// 未在名单内的真实系统进程（`csrss`、`lsass`、`winlogon`…）都会
/// 被判为「可结束」，白名单等于不存在。
const Set<String> kSystemCoreProcessNames = <String>{
  // 内核与会话关键
  'system', 'registry', 'idle', 'memcompression', 'secure system',
  'smss', 'csrss', 'wininit', 'winlogon', 'services', 'lsass',
  'lsm', 'svchost', 'fontdrvhost', 'dwm', 'winlogon.exe',
  // 会话与桌面外壳
  'explorer', 'taskhostw', 'runtimebroker', 'sihost', 'ctfmon',
  'wudfhost', 'dllhost', 'conhost',
  // 反恶意软件与安全组件（结束会导致系统立即告警/重启）
  'msmpeng', 'nissrv', 'mbamservice', 'mbamtray', 'avp',
  'avgui', 'avgnt', 'bdagent', 'vsserv', 'ccsvchst',
  // 宿主自身（结束会直接杀掉本应用）
  'sysmaster-pro', 'sysmaster_pro', 'sysmasterpro',
};

/// 名称是否属于受保护的系统核心进程。
///
/// 判定同时接受 `lsass` 与 `lsass.exe` 两种写法，并统一小写，
/// 避免因扩展名差异让保护失效。
bool isSystemCoreProcessName(String rawName) {
  final String name = rawName.trim().toLowerCase();
  if (name.isEmpty) return false;
  if (kSystemCoreProcessNames.contains(name)) return true;
  final int dot = name.lastIndexOf('.');
  if (dot > 0 && kSystemCoreProcessNames.contains(name.substring(0, dot))) {
    return true;
  }
  return false;
}

/// 由进程名推导风险等级：核心进程恒为 [RiskLevel.systemCore]，
/// 其余一律为 [RiskLevel.unknown]。
///
/// ## 为什么非核心进程是「未评估」而不是「安全」（v1.8.160 修正）
///
/// 本函数此前对非核心进程返回 [RiskLevel.safe]，界面渲染成绿色
/// **「安全受信」**徽标。理由是「不在内核白名单里」，但这只是
/// **未发现其属于内核关键进程**，与「该进程安全」完全是两件事：
/// 任何第三方程序（包括恶意软件）都不在白名单里，却都会被盖上
/// 「安全受信」的绿章。
///
/// 「宁可少说，不可乱说」在本项目已反复验证：凭进程名猜「高风险」
/// 与凭种子数据编造是同一类缺陷。同一条纪律的另一半是：
/// **没有评估依据时也不能反向断言为安全**——对一个安全工具而言，
/// 把「没评估」说成「安全」比说成「高风险」危害更大，因为用户正是
/// 依据这个徽标决定是否放行一个程序。
///
/// ⇒ 真实进程一律 [RiskLevel.unknown]，界面渲染为中性色「未评估」。
RiskLevel riskOfProcessName(String rawName) {
  return isSystemCoreProcessName(rawName)
      ? RiskLevel.systemCore
      : RiskLevel.unknown;
}

/// 实时查询**单个** PID 当前对应的进程名。
///
/// ## 为什么需要「实时」查询而不只是信任列表
///
/// 进程列表每 10 秒刷新一次，而「强制结束」发生在任意时刻。目标进程若在
/// 刷新后退出，其 PID 会被Windows 回收并很快分配给别的进程；此时列表中
/// 的条目仍写着**旧进程名**，而 `Process.killPid(pid)` 杀的是**当前占用
/// 该 PID 的进程**。用户点「结束 Chrome」，实际被杀的是刚复用到该 PID 的
/// 无关进程。
///
/// ⇒ 这是「种子 PID + 真实 killPid」缺陷的**时间维度版本**：那次是
/// 「数据来源错误」，这次是「数据过期」。终止前必须复核当前归属。
///
/// 返回 null 表示「该 PID 当前不存在或无法查询」，调用方**必须**拒绝执行。
///
/// 实现由平台条件导出的 [ProcessListService.queryProcessName] 提供。
Future<String?> queryProcessName(int pid) {
  if (pid <= 0) return Future<String?>.value();
  return ProcessListService.queryProcessName(pid);
}
