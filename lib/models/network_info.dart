// 鏂囦欢鍚? network_info.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-03
// 浣滆€? Sut
// 鎻忚堪: 缃戠粶淇℃伅鐩稿叧鏁版嵁妯″瀷锛屽寘鎷綉缁滈€熷害銆佹祦閲忋€佽繛鎺ャ€侀€傞厤鍣ㄧ瓑

// 缃戠粶閫熷害淇℃伅
class NetworkSpeed {
  // 涓嬭浇閫熷害锛堝瓧鑺?绉掞級
  final int downloadSpeed;
  // 涓婁紶閫熷害锛堝瓧鑺?绉掞級
  final int uploadSpeed;
  // 鏃堕棿鎴?
  final DateTime timestamp;

  NetworkSpeed({
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.timestamp,
  });
}

// 缃戠粶娴侀噺淇℃伅
class NetworkTraffic {
  // 鎬讳笅杞介噺锛堝瓧鑺傦級
  final int totalDownload;
  // 鎬讳笂浼犻噺锛堝瓧鑺傦級
  final int totalUpload;
  // 鏃堕棿鎴?
  final DateTime timestamp;

  NetworkTraffic({
    required this.totalDownload,
    required this.totalUpload,
    required this.timestamp,
  });
}

// 缃戠粶杩炴帴淇℃伅
class NetworkConnection {
  // 杩炴帴ID
  final String id;
  // 鏈湴IP鍦板潃
  final String localIp;
  // 杩滅▼IP鍦板潃
  final String remoteIp;
  // 鏈湴绔彛
  final int localPort;
  // 杩滅▼绔彛
  final int remotePort;
  // 缃戠粶鍗忚
  final NetworkProtocol protocol;
  // 杩涚▼鍚嶇О
  final String processName;
  // 杩涚▼ID
  final int processId;
  // 杩炴帴鐘舵€?
  final ConnectionStatus status;
  // 杩炴帴寮€濮嬫椂闂?
  final DateTime startTime;

  NetworkConnection({
    required this.id,
    required this.localIp,
    required this.remoteIp,
    required this.localPort,
    required this.remotePort,
    required this.protocol,
    required this.processName,
    required this.processId,
    required this.status,
    required this.startTime,
  });
}

// 缃戠粶閫傞厤鍣ㄤ俊鎭?
class NetworkAdapter {
  // 閫傞厤鍣↖D
  final String id;
  // 閫傞厤鍣ㄥ悕绉?
  final String name;
  // 閫傞厤鍣ㄦ弿杩?
  final String description;
  // MAC鍦板潃
  final String macAddress;
  // IP鍦板潃鍒楄〃
  final List<String> ipAddresses;
  // 瀛愮綉鎺╃爜
  final String subnetMask;
  // 榛樿缃戝叧
  final String defaultGateway;
  // DNS鏈嶅姟鍣ㄥ垪琛?
  final List<String> dnsServers;
  // 閫傞厤鍣ㄧ姸鎬?
  final AdapterStatus status;
  // 杩炴帴閫熷害锛圡bps锛?
  final int speed;
  // 鏄惁涓烘棤绾胯繛鎺?
  final bool isWireless;

  NetworkAdapter({
    required this.id,
    required this.name,
    required this.description,
    required this.macAddress,
    required this.ipAddresses,
    required this.subnetMask,
    required this.defaultGateway,
    required this.dnsServers,
    required this.status,
    required this.speed,
    required this.isWireless,
  });
}

// 鏃堕棿鑼冨洿鏋氫妇
enum TimeRange {
  lastMinute, // 鏈€杩?鍒嗛挓
  last5Minutes, // 鏈€杩?鍒嗛挓
  last15Minutes, // 鏈€杩?5鍒嗛挓
  lastHour, // 鏈€杩?灏忔椂
  lastDay, // 鏈€杩?澶?
}

// 缃戠粶鍗忚鏋氫妇
enum NetworkProtocol {
  tcp, // TCP鍗忚
  udp, // UDP鍗忚
  icmp, // ICMP鍗忚
  other, // 鍏朵粬鍗忚
}

// 杩炴帴鐘舵€佹灇涓?
enum ConnectionStatus {
  established, // 宸插缓绔?
  listening, // 鐩戝惉涓?
  timeWait, // 绛夊緟瓒呮椂
  closeWait, // 鍏抽棴绛夊緟
  closed, // 宸插叧闂?
}

// 閫傞厤鍣ㄧ姸鎬佹灇涓?
enum AdapterStatus {
  enabled, // 宸插惎鐢?
  disabled, // 宸茬鐢?
  disconnected, // 宸叉柇寮€
}

// 绔彛淇℃伅
class PortInfo {
  // IP鍦板潃
  final String ipAddress;
  // 绔彛鍙?
  final int port;
  // 缃戠粶鍗忚
  final NetworkProtocol protocol;
  // 鏄惁寮€鏀?
  final bool isOpen;
  // 鏈嶅姟鍚嶇О
  final String service;
  // 绔彛鎻忚堪
  final String description;

  PortInfo({
    required this.ipAddress,
    required this.port,
    required this.protocol,
    required this.isOpen,
    required this.service,
    required this.description,
  });
}

// 绔彛鑼冨洿
class PortRange {
  // 璧峰绔彛
  final int startPort;
  // 缁撴潫绔彛
  final int endPort;

  PortRange({
    required this.startPort,
    required this.endPort,
  });
}

// 鎵弿绫诲瀷鏋氫妇
enum ScanType {
  fast, // 蹇€熸壂鎻?
  full, // 鍏ㄩ潰鎵弿
  custom, // 鑷畾涔夋壂鎻?
}

// 绔彛鍗犵敤淇℃伅
class PortOccupancy {
  // 绔彛鍙?
  final int port;
  // 缃戠粶鍗忚
  final NetworkProtocol protocol;
  // 杩涚▼ID
  final int pid;
  // 杩涚▼鍚嶇О
  final String processName;
  // 鏈湴鍦板潃
  final String localAddress;
  // 鍗犵敤寮€濮嬫椂闂?
  final DateTime startTime;

  PortOccupancy({
    required this.port,
    required this.protocol,
    required this.pid,
    required this.processName,
    required this.localAddress,
    required this.startTime,
  });
}

// 绔彛杞彂瑙勫垯
class PortForwardingRule {
  // 瑙勫垯ID
  final String id;
  // 瑙勫垯鍚嶇О
  final String name;
  // 瑙勫垯鎻忚堪
  final String description;
  // 澶栭儴IP鍦板潃
  final String externalIp;
  // 澶栭儴绔彛
  final int externalPort;
  // 鍐呴儴IP鍦板潃
  final String internalIp;
  // 鍐呴儴绔彛
  final int internalPort;
  // 缃戠粶鍗忚
  final NetworkProtocol protocol;
  // 鏄惁鍚敤
  final bool enabled;
  // 鍒涘缓鏃堕棿
  final DateTime createdAt;
  // 鏇存柊鏃堕棿
  final DateTime updatedAt;

  PortForwardingRule({
    required this.id,
    required this.name,
    required this.description,
    required this.externalIp,
    required this.externalPort,
    required this.internalIp,
    required this.internalPort,
    required this.protocol,
    required this.enabled,
    required this.createdAt,
    required this.updatedAt,
  });
}

// Ping娴嬭瘯缁撴灉
class PingResult {
  // 鐩爣涓绘満
  final String host;
  // 鍙戦€佹暟鎹寘鏁伴噺
  final int packetCount;
  // 鎺ユ敹鏁版嵁鍖呮暟閲?
  final int receivedCount;
  // 涓㈠け鏁版嵁鍖呮暟閲?
  final int lostCount;
  // 涓㈠寘鐜囷紙鐧惧垎姣旓級
  final double lossRate;
  // 鏈€灏忓欢杩燂紙姣锛?
  final double minLatency;
  // 鏈€澶у欢杩燂紙姣锛?
  final double maxLatency;
  // 骞冲潎寤惰繜锛堟绉掞級
  final double avgLatency;
  // 鎶栧姩锛堟绉掞級
  final double jitter;
  // 娴嬭瘯寮€濮嬫椂闂?
  final DateTime startTime;
  // 娴嬭瘯缁撴潫鏃堕棿
  final DateTime endTime;

  PingResult({
    required this.host,
    required this.packetCount,
    required this.receivedCount,
    required this.lostCount,
    required this.lossRate,
    required this.minLatency,
    required this.maxLatency,
    required this.avgLatency,
    required this.jitter,
    required this.startTime,
    required this.endTime,
  });
}

// 閫熷害娴嬭瘯缁撴灉
class SpeedTestResult {
  // 涓嬭浇閫熷害锛圡bps锛?
  final double downloadSpeed;
  // 涓婁紶閫熷害锛圡bps锛?
  final double uploadSpeed;
  // 寤惰繜锛堟绉掞級
  final double latency;
  // 鎶栧姩锛堟绉掞級
  final double jitter;
  // 鏈嶅姟鍣ㄥ悕绉?
  final String serverName;
  // 鏈嶅姟鍣ㄤ綅缃?
  final String serverLocation;
  // 娴嬭瘯寮€濮嬫椂闂?
  final DateTime startTime;
  // 娴嬭瘯缁撴潫鏃堕棿
  final DateTime endTime;

  SpeedTestResult({
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.latency,
    required this.jitter,
    required this.serverName,
    required this.serverLocation,
    required this.startTime,
    required this.endTime,
  });
}

// 璇婃柇缁撴灉
class DiagnosticResult {
  // 鏄惁鍋ュ悍
  final bool isHealthy;
  // 鍙戠幇鐨勯棶棰樺垪琛?
  final List<String> issues;
  // 寤鸿鍒楄〃
  final List<String> recommendations;
  // 璇婃柇寮€濮嬫椂闂?
  final DateTime startTime;
  // 璇婃柇缁撴潫鏃堕棿
  final DateTime endTime;

  DiagnosticResult({
    required this.isHealthy,
    required this.issues,
    required this.recommendations,
    required this.startTime,
    required this.endTime,
  });
}

// 閰嶇疆妫€鏌ョ粨鏋?
class ConfigCheckResult {
  // IP閰嶇疆鏄惁鏈夋晥
  final bool isIpConfigValid;
  // DNS閰嶇疆鏄惁鏈夋晥
  final bool isDnsConfigValid;
  // 缃戝叧閰嶇疆鏄惁鏈夋晥
  final bool isGatewayValid;
  // 鍙戠幇鐨勯棶棰樺垪琛?
  final List<String> issues;
  // 寤鸿鍒楄〃
  final List<String> recommendations;

  ConfigCheckResult({
    required this.isIpConfigValid,
    required this.isDnsConfigValid,
    required this.isGatewayValid,
    required this.issues,
    required this.recommendations,
  });
}

// 璇婃柇鎶ュ憡
class DiagnosticReport {
  // 鎶ュ憡ID
  final String reportId;
  // 鎶ュ憡鐢熸垚鏃堕棿
  final DateTime createdAt;
  // Ping娴嬭瘯缁撴灉
  final PingResult pingResult;
  // 閫熷害娴嬭瘯缁撴灉
  final SpeedTestResult speedTestResult;
  // 璇婃柇缁撴灉
  final DiagnosticResult diagnosticResult;
  // 閰嶇疆妫€鏌ョ粨鏋?
  final ConfigCheckResult configCheckResult;
  // 鎶ュ憡鎽樿
  final String summary;

  DiagnosticReport({
    required this.reportId,
    required this.createdAt,
    required this.pingResult,
    required this.speedTestResult,
    required this.diagnosticResult,
    required this.configCheckResult,
    required this.summary,
  });
}

