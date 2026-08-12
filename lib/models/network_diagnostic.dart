// lib/models/network_diagnostic.dart v1.6.1
// 端口占用/转发与网络诊断相关模型（从 network_info.dart 抽离）。
import 'network_basic.dart';

// 端口占用信息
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

// 端口转发规则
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

// Ping测试结果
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

// 速度测试结果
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

// 诊断结果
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

// 配置检查结果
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

// 诊断报告
class DiagnosticReport {
  final String reportId;
  final DateTime createdAt;
  final PingResult pingResult;
  final SpeedTestResult speedTestResult;
  final DiagnosticResult diagnosticResult;
  final ConfigCheckResult configCheckResult;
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
