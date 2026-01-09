// 鏂囦欢鍚? network_monitor.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-02
// 浣滆€? Sut
// 鎻忚堪: 缃戠粶鐩戞帶妯″潡鏁版嵁绫诲瀷锛屽寘鎷綉缁滈€熷害銆佹祦閲忋€佽繛鎺ャ€侀€傞厤鍣ㄧ瓑

// 鏃堕棿鑼冨洿鏋氫妇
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

// 缃戠粶閫熷害绫诲瀷
class NetworkSpeed {
  // 涓婁紶閫熷害 (瀛楄妭/绉?
  final double uploadSpeed;
  // 涓嬭浇閫熷害 (瀛楄妭/绉?
  final double downloadSpeed;
  // 鏃堕棿鎴?
  final DateTime timestamp;
  // 缃戠粶鎺ュ彛鍚嶇О
  final String interfaceName;

  NetworkSpeed({
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.timestamp,
    required this.interfaceName,
  });
}

// 缃戠粶娴侀噺绫诲瀷
class NetworkTraffic {
  // 鎬绘祦閲?(瀛楄妭)
  final int totalTraffic;
  // 涓婁紶娴侀噺 (瀛楄妭)
  final int uploadTraffic;
  // 涓嬭浇娴侀噺 (瀛楄妭)
  final int downloadTraffic;
  // 寮€濮嬫椂闂?
  final DateTime startTime;
  // 缁撴潫鏃堕棿
  final DateTime endTime;
  // 缃戠粶鎺ュ彛鍚嶇О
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

// 缃戠粶杩炴帴绫诲瀷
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
  // 鐘舵€?
  final String state;
  // 杩涚▼ID
  final int processId;
  // 杩涚▼鍚嶇О
  final String processName;
  // 杩炴帴鏃堕棿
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

// 缃戠粶閫傞厤鍣ㄤ俊鎭?
class NetworkAdapter {
  // 閫傞厤鍣↖D
  final String id;
  // 閫傞厤鍣ㄥ悕绉?
  final String name;
  // 鎻忚堪
  final String description;
  // MAC鍦板潃
  final String macAddress;
  // IP鍦板潃鍒楄〃
  final List<String> ipAddresses;
  // 瀛愮綉鎺╃爜鍒楄〃
  final List<String> subnetMasks;
  // 缃戝叧鍒楄〃
  final List<String> gateways;
  // DNS鏈嶅姟鍣?
  final List<String> dnsServers;
  // 鐘舵€?
  final bool isEnabled;
  // 杩炴帴鐘舵€?
  final String connectionState;
  // 閫熷害 (Mbps)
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

// 绔彛淇℃伅绫诲瀷
class PortInfo {
  // IP鍦板潃
  final String ipAddress;
  // 绔彛鍙?
  final int port;
  // 鐘舵€?(寮€鏀?鍏抽棴)
  final bool isOpen;
  // 鏈嶅姟鍚嶇О
  final String serviceName;
  // 鍗忚
  final String protocol;
  // 鍝嶅簲鏃堕棿 (ms)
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

// 绔彛鍗犵敤绫诲瀷
class PortOccupancy {
  // 绔彛鍙?
  final int port;
  // 鍗忚
  final String protocol;
  // 鏈湴鍦板潃
  final String localAddress;
  // 杩涚▼ID
  final int processId;
  // 杩涚▼鍚嶇О
  final String processName;
  // 鍗犵敤鏃堕棿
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

// 绔彛杞彂瑙勫垯绫诲瀷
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
  // 鍒涘缓鏃堕棿
  final DateTime createdAt;
  // 鎻忚堪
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

// Ping娴嬭瘯缁撴灉绫诲瀷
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
  // 鎬诲彂鍖呮暟
  final int totalPackets;
  // 娴嬭瘯鏃堕棿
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

// 閫熷害娴嬭瘯缁撴灉绫诲瀷
class SpeedTestResult {
  // 涓嬭浇閫熷害 (瀛楄妭/绉?
  final double downloadSpeed;
  // 涓婁紶閫熷害 (瀛楄妭/绉?
  final double uploadSpeed;
  // 寤惰繜 (ms)
  final double latency;
  // 鎶栧姩 (ms)
  final double jitter;
  // 娴嬭瘯鏈嶅姟鍣?
  final String serverName;
  // 娴嬭瘯鏃堕棿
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

// 缃戠粶璇婃柇缁撴灉绫诲瀷
class NetworkDiagnosticResult {
  // 璇婃柇ID
  final String id;
  // 璇婃柇鏃堕棿
  final DateTime diagnoseTime;
  // 闂鍒楄〃
  final List<DiagnosticIssue> issues;
  // 寤鸿
  final List<String> suggestions;
  // 鏁翠綋鐘舵€?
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

// 璇婃柇闂绫诲瀷
class DiagnosticIssue {
  // 闂ID
  final String id;
  // 闂鎻忚堪
  final String description;
  // 涓ラ噸绋嬪害
  final String severity;
  // 褰卞搷鑼冨洿
  final String impact;
  // 淇鏂规硶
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

// 閰嶇疆妫€鏌ョ粨鏋滅被鍨?
class ConfigCheckResult {
  // 妫€鏌ユ椂闂?
  final DateTime checkTime;
  // IP閰嶇疆鐘舵€?
  final String ipConfigStatus;
  // DNS閰嶇疆鐘舵€?
  final String dnsConfigStatus;
  // 缃戝叧閰嶇疆鐘舵€?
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

// 缃戠粶璇婃柇鎶ュ憡绫诲瀷
class NetworkDiagnosticReport {
  // 鎶ュ憡ID
  final String id;
  // 鐢熸垚鏃堕棿
  final DateTime generateTime;
  // 璇婃柇缁撴灉
  final NetworkDiagnosticResult diagnosticResult;
  // 閰嶇疆妫€鏌ョ粨鏋?
  final ConfigCheckResult configCheckResult;
  // 缃戠粶杩炴帴鍒楄〃
  final List<NetworkConnection> connections;
  // 缃戠粶閫傞厤鍣ㄥ垪琛?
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

