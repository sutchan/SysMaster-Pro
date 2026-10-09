// 进程列表采集 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/process_service.dart v1.8.158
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
  'wudfhost', 'dllhost', 'conhost', 'wininit',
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
/// 其余一律为 [RiskLevel.safe]。
///
/// **刻意不输出 warning / high**：真实进程的风险取决于签名、发布者、
/// 网络行为等本服务**尚未采集**的维度。凭进程名猜测「高风险」与
/// 凭种子数据编造是同一类缺陷——宁可少说，不可乱说。
RiskLevel riskOfProcessName(String rawName) {
  return isSystemCoreProcessName(rawName) ? RiskLevel.systemCore : RiskLevel.safe;
}
