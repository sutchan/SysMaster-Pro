// lib/models/network_diagnostic_models.dart v1.6.3
// 网络诊断/测速/报告模型（从 network_monitor.dart 抽离）。
import 'package:sysmaster_pro/models/network_monitor_core.dart';

// Ping测试结果类型
class PingResult {
  final String host;
  final double successRate;
  final double avgLatency;
  final double maxLatency;
  final double minLatency;
  final int packetLoss;
  final int totalPackets;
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
  final double downloadSpeed;
  final double uploadSpeed;
  final double latency;
  final double jitter;
  final String serverName;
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

// 网络诊断问题类型
class DiagnosticIssue {
  final String id;
  final String description;
  final String severity;
  final String impact;
  final String fixMethod;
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

// 网络诊断结果类型
class NetworkDiagnosticResult {
  final String id;
  final DateTime diagnoseTime;
  final List<DiagnosticIssue> issues;
  final List<String> suggestions;
  final String overallStatus;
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

// 配置检查结果类型
class ConfigCheckResult {
  final DateTime checkTime;
  final String ipConfigStatus;
  final String dnsConfigStatus;
  final String gatewayConfigStatus;
  final List<String> issues;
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

// 网络诊断报告类型
class NetworkDiagnosticReport {
  final String id;
  final DateTime generateTime;
  final NetworkDiagnosticResult diagnosticResult;
  final ConfigCheckResult configCheckResult;
  final List<NetworkConnection> connections;
  final List<NetworkAdapter> adapters;
  final List<PortInfo> openPorts;
  final String summary;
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
