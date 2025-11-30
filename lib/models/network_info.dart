/// 文件: network_info.dart
/// 版本: 1.0.8
/// 更新日期: 2025-12-01
/// 描述: 网络信息相关模型定义
/// 作者: Sut

/// 网络速度模型
class NetworkSpeed {
  final int downloadSpeed;
  final int uploadSpeed;
  final DateTime timestamp;

  NetworkSpeed({
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.timestamp,
  });
}

/// 网络流量模型
class NetworkTraffic {
  final int totalDownload;
  final int totalUpload;
  final DateTime timestamp;

  NetworkTraffic({
    required this.totalDownload,
    required this.totalUpload,
    required this.timestamp,
  });
}

/// 网络连接模型
class NetworkConnection {
  final String id;
  final String localIp;
  final String remoteIp;
  final int localPort;
  final int remotePort;
  final NetworkProtocol protocol;
  final String processName;
  final int processId;
  final ConnectionStatus status;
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

/// 网络适配器模型
class NetworkAdapter {
  final String id;
  final String name;
  final String description;
  final String macAddress;
  final List<String> ipAddresses;
  final String subnetMask;
  final String defaultGateway;
  final List<String> dnsServers;
  final AdapterStatus status;
  final int speed;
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

/// 时间范围枚举
enum TimeRange {
  lastMinute,
  last5Minutes,
  last15Minutes,
  lastHour,
  lastDay,
}

/// 网络协议枚举
enum NetworkProtocol {
  tcp,
  udp,
  icmp,
  other,
}

/// 连接状态枚举
enum ConnectionStatus {
  established,
  listening,
  timeWait,
  closeWait,
  closed,
}

/// 适配器状态枚举
enum AdapterStatus {
  enabled,
  disabled,
  disconnected,
}

/// 端口信息模型
class PortInfo {
  final String ipAddress;
  final int port;
  final NetworkProtocol protocol;
  final bool isOpen;
  final String service;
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

/// 端口范围模型
class PortRange {
  final int startPort;
  final int endPort;

  PortRange({
    required this.startPort,
    required this.endPort,
  });
}

/// 扫描类型枚举
enum ScanType {
  fast,
  full,
  custom,
}

/// 端口占用信息模型
class PortOccupancy {
  final int port;
  final NetworkProtocol protocol;
  final int pid;
  final String processName;
  final String localAddress;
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

/// 端口转发规则模型
class PortForwardingRule {
  final String id;
  final String name;
  final String description;
  final String externalIp;
  final int externalPort;
  final String internalIp;
  final int internalPort;
  final NetworkProtocol protocol;
  final bool enabled;
  final DateTime createdAt;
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

/// Ping 测试结果模型
class PingResult {
  final String host;
  final int packetCount;
  final int receivedCount;
  final int lostCount;
  final double lossRate;
  final double minLatency;
  final double maxLatency;
  final double avgLatency;
  final double jitter;
  final DateTime startTime;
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

/// 速度测试结果模型
class SpeedTestResult {
  final double downloadSpeed;
  final double uploadSpeed;
  final double latency;
  final double jitter;
  final String serverName;
  final String serverLocation;
  final DateTime startTime;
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

/// 网络诊断结果模型
class DiagnosticResult {
  final bool isHealthy;
  final List<String> issues;
  final List<String> recommendations;
  final DateTime startTime;
  final DateTime endTime;

  DiagnosticResult({
    required this.isHealthy,
    required this.issues,
    required this.recommendations,
    required this.startTime,
    required this.endTime,
  });
}

/// 网络配置检查结果模型
class ConfigCheckResult {
  final bool isIpConfigValid;
  final bool isDnsConfigValid;
  final bool isGatewayValid;
  final List<String> issues;
  final List<String> recommendations;

  ConfigCheckResult({
    required this.isIpConfigValid,
    required this.isDnsConfigValid,
    required this.isGatewayValid,
    required this.issues,
    required this.recommendations,
  });
}

/// 网络诊断报告模型
class DiagnosticReport {
  final String reportId;
  final DateTime createdAt;
  final PingResult? pingResult;
  final SpeedTestResult? speedTestResult;
  final DiagnosticResult diagnosticResult;
  final ConfigCheckResult configCheckResult;
  final String summary;

  DiagnosticReport({
    required this.reportId,
    required this.createdAt,
    this.pingResult,
    this.speedTestResult,
    required this.diagnosticResult,
    required this.configCheckResult,
    required this.summary,
  });
}