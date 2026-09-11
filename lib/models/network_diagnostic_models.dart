// 网络诊断/测速/报告模型（从 network_monitor.dart 抽离）。
import 'package:sysmaster_pro/models/network_monitor_core.dart';
import 'package:sysmaster_pro/utils/value_equality.dart';

// Ping测试结果类型
class PingResult with ValueEquality {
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

  @override
  List<Object?> get props => [
    host,
    successRate,
    avgLatency,
    maxLatency,
    minLatency,
    packetLoss,
    totalPackets,
    testTime,
  ];
}

// 速度测试结果类型
class SpeedTestResult with ValueEquality {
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

  @override
  List<Object?> get props => [
    downloadSpeed,
    uploadSpeed,
    latency,
    jitter,
    serverName,
    testTime,
  ];
}

// 网络诊断问题类型
class DiagnosticIssue with ValueEquality {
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

  @override
  List<Object?> get props => [
    id,
    description,
    severity,
    impact,
    fixMethod,
    canAutoFix,
  ];
}

// 网络诊断结果类型
class NetworkDiagnosticResult with ValueEquality {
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

  @override
  List<Object?> get props => [
    id,
    diagnoseTime,
    issues,
    suggestions,
    overallStatus,
    duration,
  ];
}

// 配置检查结果类型
class ConfigCheckResult with ValueEquality {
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

  @override
  List<Object?> get props => [
    checkTime,
    ipConfigStatus,
    dnsConfigStatus,
    gatewayConfigStatus,
    issues,
    suggestions,
  ];
}

// 网络诊断报告类型
class NetworkDiagnosticReport with ValueEquality {
  final String id;
  final DateTime generateTime;
  final NetworkDiagnosticResult diagnosticResult;
  final ConfigCheckResult configCheckResult;
  final List<NetworkConnection> connections;
  final List<MonitorNetworkAdapter> adapters;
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

  @override
  List<Object?> get props => [
    id,
    generateTime,
    diagnosticResult,
    configCheckResult,
    connections,
    adapters,
    openPorts,
    summary,
    recommendations,
  ];
}
