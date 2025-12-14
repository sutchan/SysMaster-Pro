/ network_monitor.dart
// 版本: 1.0.8
// 更新日期: 2025-12-02
// 作者? Sut
// 描述: 网络监控模块数据类型
// 时间鑼冨洿鏋氫妇
enum TimeRange {
  // 浠婂ぉ
  today,
  // 鏈懆
  thisWeek,
  // 鏈湀
  thisMonth,
}
// 鎵弿绫诲瀷鏋氫妇
enum ScanType {
  // 蹇€熸壂鎻?
  fast,
  // 鍏ㄩ潰鎵弿
  full,
  // 鑷畾涔夋壂鎻?
  custom,
}
// 网络速度类型
class NetworkSpeed {
  // 上传速度 (瀛楄妭/绉?
  final double uploadSpeed;
  // 下载速度 (瀛楄妭/绉?
  final double downloadSpeed;
  // 时间鎴?
  final DateTime timestamp;
  // 网络鎺ュ彛鍚嶇О
  final String interfaceName;
  NetworkSpeed({
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.timestamp,
    required this.interfaceName,
  });
}
// 网络娴侀噺类型
class NetworkTraffic {
  // 鎬绘祦閲?(瀛楄妭)
  final int totalTraffic;
  // 上传娴侀噺 (瀛楄妭)
  final int uploadTraffic;
  // 下载娴侀噺 (瀛楄妭)
  final int downloadTraffic;
  // 寮€濮嬫椂闂?
  final DateTime startTime;
  // 缁撴潫时间
  final DateTime endTime;
  // 网络鎺ュ彛鍚嶇О
  final String interfaceName;
  NetworkTraffic({
    required this.totalTraffic,
    required this.uploadTraffic,
    required this.downloadTraffic,
    required this.startTime,
    required this.endTime,
    required this.interfaceName,
  });
}
// 网络杩炴帴类型
class NetworkConnection {
  // 杩炴帴ID
  final String id;
  // 鍗忚绫诲瀷
  final String protocol;
  // 鏈湴鍦板潃
  final String localAddress;
  // 鏈湴绔彛
  final int localPort;
  // 杩滅▼鍦板潃
  final String remoteAddress;
  // 杩滅▼绔彛
  final int remotePort;
  // 状态
  final String state;
  // 进程ID
  final int processId;
  // 进程鍚嶇О
  final String processName;
  // 杩炴帴时间
  final DateTime connectTime;
  // 鎺ユ敹瀛楄妭鏁?
  final int bytesReceived;
  // 鍙戦€佸瓧鑺傛暟
  final int bytesSent;
  NetworkConnection({
    required this.id,
    required this.protocol,
    required this.localAddress,
    required this.localPort,
    required this.remoteAddress,
    required this.remotePort,
    required this.state,
    required this.processId,
    required this.processName,
    required this.connectTime,
    required this.bytesReceived,
    required this.bytesSent,
  });
}
// 网络閫傞厤鍣ㄦā鍨?
class NetworkAdapter {
  // 閫傞厤鍣↖D
  final String id;
  // 閫傞厤鍣ㄥ悕绉?
  final String name;
  // 描述
  final String description;
  // MAC鍦板潃
  final String macAddress;
  // IP鍦板潃鍒楄〃
  final List<String> ipAddresses;
  // 瀛愮綉鎺╃爜鍒楄〃
  final List<String> subnetMasks;
  // 榛樿缃戝叧
  final List<String> gateways;
  // DNS服务器
  final List<String> dnsServers;
  // 状态
  final bool isEnabled;
  // 杩炴帴状态
  final String connectionState;
  // 速度 (Mbps)
  final int speed;
  // 绫诲瀷
  final String type;
  NetworkAdapter({
    required this.id,
    required this.name,
    required this.description,
    required this.macAddress,
    required this.ipAddresses,
    required this.subnetMasks,
    required this.gateways,
    required this.dnsServers,
    required this.isEnabled,
    required this.connectionState,
    required this.speed,
    required this.type,
  });
}
// 绔彛信息类型
class PortInfo {
  // IP鍦板潃
  final String ipAddress;
  // 绔彛鍙?
  final int port;
  // 状态(寮€鏀?鍏抽棴)
  final bool isOpen;
  // 服务鍚嶇О
  final String serviceName;
  // 鍗忚
  final String protocol;
  // 鍝嶅簲时间 (ms)
  final int responseTime;
  PortInfo({
    required this.ipAddress,
    required this.port,
    required this.isOpen,
    required this.serviceName,
    required this.protocol,
    required this.responseTime,
  });
}
// 绔彛鍗犵敤类型
class PortOccupancy {
  // 绔彛鍙?
  final int port;
  // 鍗忚
  final String protocol;
  // 鏈湴鍦板潃
  final String localAddress;
  // 进程ID
  final int processId;
  // 进程鍚嶇О
  final String processName;
  // 鍗犵敤时间
  final DateTime occupyTime;
  PortOccupancy({
    required this.port,
    required this.protocol,
    required this.localAddress,
    required this.processId,
    required this.processName,
    required this.occupyTime,
  });
}
// 绔彛杞彂瑙勫垯类型
class PortForwardingRule {
  // 瑙勫垯ID
  final String id;
  // 鍚嶇О
  final String name;
  // 鍗忚
  final String protocol;
  // 澶栭儴绔彛
  final int externalPort;
  // 鍐呴儴IP
  final String internalIp;
  // 鍐呴儴绔彛
  final int internalPort;
  // 鏄惁鍚敤
  final bool isEnabled;
  // 创建时间
  final DateTime createdAt;
  // 描述
  final String description;
  PortForwardingRule({
    required this.id,
    required this.name,
    required this.protocol,
    required this.externalPort,
    required this.internalIp,
    required this.internalPort,
    required this.isEnabled,
    required this.createdAt,
    required this.description,
  });
}
// Ping测试结果类型
class PingResult {
  // 鐩爣涓绘満
  final String host;
  // 鎴愬姛鐜?(%)
  final double successRate;
  // 骞冲潎寤惰繜 (ms)
  final double avgLatency;
  // 鏈€澶у欢杩?(ms)
  final double maxLatency;
  // 鏈€灏忓欢杩?(ms)
  final double minLatency;
  // 涓㈠寘鏁?
  final int packetLoss;
  // 鎬诲寘鏁?
  final int totalPackets;
  // 测试时间
  final DateTime testTime;
  PingResult({
    required this.host,
    required this.successRate,
    required this.avgLatency,
    required this.maxLatency,
    required this.minLatency,
    required this.packetLoss,
    required this.totalPackets,
    required this.testTime,
  });
}
// 速度测试结果类型
class SpeedTestResult {
  // 下载速度 (瀛楄妭/绉?
  final double downloadSpeed;
  // 上传速度 (瀛楄妭/绉?
  final double uploadSpeed;
  // 寤惰繜 (ms)
  final double latency;
  // 鎶栧姩 (ms)
  final double jitter;
  // 测试服务器
  final String serverName;
  // 测试时间
  final DateTime testTime;
  SpeedTestResult({
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.latency,
    required this.jitter,
    required this.serverName,
    required this.testTime,
  });
}
// 网络璇婃柇结果类型
class NetworkDiagnosticResult {
  // 璇婃柇ID
  final String id;
  // 璇婃柇时间
  final DateTime diagnoseTime;
  // 闂鍒楄〃
  final List<DiagnosticIssue> issues;
  // 淇寤鸿
  final List<String> suggestions;
  // 鏁翠綋状态
  final String overallStatus;
  // 璇婃柇鑰楁椂 (ms)
  final int duration;
  NetworkDiagnosticResult({
    required this.id,
    required this.diagnoseTime,
    required this.issues,
    required this.suggestions,
    required this.overallStatus,
    required this.duration,
  });
}
// 璇婃柇闂类型
class DiagnosticIssue {
  // 闂ID
  final String id;
  // 闂描述
  final String description;
  // 涓ラ噸绋嬪害
  final String severity;
  // 褰卞搷鑼冨洿
  final String impact;
  // 淇方法
  final String fixMethod;
  // 鏄惁鍙嚜鍔ㄤ慨澶?
  final bool canAutoFix;
  DiagnosticIssue({
    required this.id,
    required this.description,
    required this.severity,
    required this.impact,
    required this.fixMethod,
    required this.canAutoFix,
  });
}
// 閰嶇疆妫€鏌ョ粨鏋滄ā鍨?
class ConfigCheckResult {
  // 妫€鏌ユ椂闂?
  final DateTime checkTime;
  // IP閰嶇疆状态
  final String ipConfigStatus;
  // DNS閰嶇疆状态
  final String dnsConfigStatus;
  // 缃戝叧閰嶇疆状态
  final String gatewayConfigStatus;
  // 闂鍒楄〃
  final List<String> issues;
  // 寤鸿鍒楄〃
  final List<String> suggestions;
  ConfigCheckResult({
    required this.checkTime,
    required this.ipConfigStatus,
    required this.dnsConfigStatus,
    required this.gatewayConfigStatus,
    required this.issues,
    required this.suggestions,
  });
}
// 网络璇婃柇鎶ュ憡类型
class NetworkDiagnosticReport {
  // 鎶ュ憡ID
  final String id;
  // 鐢熸垚时间
  final DateTime generateTime;
  // 璇婃柇结果
  final NetworkDiagnosticResult diagnosticResult;
  // 閰嶇疆妫€鏌ョ粨鏋?
  final ConfigCheckResult configCheckResult;
  // 网络杩炴帴鍒楄〃
  final List<NetworkConnection> connections;
  // 网络閫傞厤鍣ㄥ垪琛?
  final List<NetworkAdapter> adapters;
  // 寮€鏀剧鍙ｅ垪琛?
  final List<PortInfo> openPorts;
  // 鎶ュ憡鎽樿
  final String summary;
  // 寤鸿鍒楄〃
  final List<String> recommendations;
  NetworkDiagnosticReport({
    required this.id,
    required this.generateTime,
    required this.diagnosticResult,
    required this.configCheckResult,
    required this.connections,
    required this.adapters,
    required this.openPorts,
    required this.summary,
    required this.recommendations,
  });
}
