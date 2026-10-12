// 网络连接表采集 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/network_connection_service.dart v1.8.159
//
// ## 为什么需要这个服务（T-21 续）
//
// 「活动网络端口与 TCP/UDP 连接」Tab 此前展示的全部是
// `lib/mock/seed_data.dart` 的 5 条种子数据，且**页面上没有任何标注**。
//
// 这比仪表盘的编造指标更危险，原因是**用途不同**：
// 连接表是用户排查「本机是否有可疑外联」时**唯一的取证依据**。用户看到
// `chrome.exe (10420) → 142.250.207.46:443 (Google)` 会合理相信「这是本机
// 实测到的外联」，并据此判断是否存在异常连接。编造的指标只是数字不好看，
// 编造的取证表会直接导致误判（漏掉真实外联）或误报（看到不存在的外联）。
//
// 与进程列表同理：**Web 桩必须返回 ok=false，绝不可返回种子连接**。
import '../models/network.dart';

export 'network_connection_service_web.dart'
    if (dart.library.io) 'network_connection_service_io.dart';

/// 一次连接枚举的结果报告。
class ConnectionListResult {
  /// 真实枚举到的连接。采集失败时为空列表。
  final List<NetworkConnection> connections;

  /// 是否采集成功。false 时 [message] 说明原因，UI **不得**把空列表
  /// 渲染成「本机无网络连接」。
  final bool ok;

  /// 中文结论，供界面提示与审计日志使用。
  final String message;

  const ConnectionListResult({
    required this.connections,
    required this.ok,
    required this.message,
  });
}

/// 采集失败时的统一结果（绝不用空列表冒充「没有连接」）。
const ConnectionListResult kConnectionListUnavailable = ConnectionListResult(
  connections: <NetworkConnection>[],
  ok: false,
  message: '连接列表尚未采集成功：当前展示的条目不是本机真实连接',
);

/// 把 Windows 返回的连接状态归一化为界面使用的常量。
///
/// ## 为什么必须归一化（本轮实跑抓出）
///
/// `Get-NetTCPConnection` 的 `State` 字段实际取值是 PascalCase 且无下划线：
/// 实跑本机得到 `Established`(42) / `Listen`(33) / `CloseWait`(1) / `TimeWait`。
/// 而 [NetworkConnection.state] 的既有约定（种子数据与界面判色）用的是
/// `ESTABLISHED` / `LISTENING` / `TIME_WAIT`。
///
/// 不做归一化的后果**不是崩溃而是静默错误**：界面对照 `ESTABLISHED` 判绿色、
/// 对照 `LISTENING` 判蓝色，两者都不命中 ⇒ **全部落到「其他」分支显示琥珀色**。
/// 于是「已建立的外联」被渲染成「需关注」，用户排查可疑连接时结论完全相反。
///
/// 纯函数 + 可枚举输入，便于单测穷举。
String normalizeConnectionState(String raw) {
  final String key = raw.trim().toLowerCase().replaceAll('_', '');
  switch (key) {
    case 'established':
      return 'ESTABLISHED';
    case 'listen':
    case 'listening':
      return 'LISTENING';
    case 'synsent':
      return 'SYN_SENT';
    case 'synreceived':
      return 'SYN_RECEIVED';
    case 'timewait':
      return 'TIME_WAIT';
    case 'closewait':
      return 'CLOSE_WAIT';
    case 'closing':
      return 'CLOSING';
    case 'bound':
      return 'BOUND';
    default:
      return raw.trim().toUpperCase();
  }
}

/// 连接条目排序权重：优先展示已建立与监听的连接。
///
/// 纯函数，便于单测验证「界面上最靠前的确实是活跃连接」。
int connectionSortRank(String state) {
  switch (state.toUpperCase()) {
    case 'ESTABLISHED':
      return 0;
    case 'LISTENING':
      return 1;
    case 'SYN_SENT':
    case 'SYN_RECEIVED':
      return 2;
    case 'TIME_WAIT':
      return 3;
    case 'CLOSE_WAIT':
      return 4;
    default:
      return 5;
  }
}