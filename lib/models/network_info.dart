// 文件名: network_info.dart
// 版本号: 1.0.6
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 网络监控相关的数据模型

/// 时间范围枚举
enum TimeRange {
  day,
  week,
  month,
}

/// 扫描类型枚举
enum ScanType {
  fast,
  full,
  custom,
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
  closed,
  timeWait,
  closeWait,
  other,
}

/// 适配器状态枚举
enum AdapterStatus {
  up,
  down,
  unknown,
}

/// 网络速度数据类
class NetworkSpeed {
  final double uploadSpeed; // 上传速度 (KB/s)
  final double downloadSpeed; // 下载速度 (KB/s)
  final int uploadBytes; // 上传字节数
  final int downloadBytes; // 下载字节数
  final DateTime timestamp; // 时间戳

  NetworkSpeed({
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.uploadBytes,
    required this.downloadBytes,
    required this.timestamp,
  });

  factory NetworkSpeed.fromJson(Map<String, dynamic> json) {
    return NetworkSpeed(
      uploadSpeed: json['uploadSpeed'] as double,
      downloadSpeed: json['downloadSpeed'] as double,
      uploadBytes: json['uploadBytes'] as int,
      downloadBytes: json['downloadBytes'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uploadSpeed': uploadSpeed,
      'downloadSpeed': downloadSpeed,
      'uploadBytes': uploadBytes,
      'downloadBytes': downloadBytes,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// 网络流量数据类
class NetworkTraffic {
  final int totalUpload; // 总上传流量 (KB)
  final int totalDownload; // 总下载流量 (KB)
  final int totalTraffic; // 总流量 (KB)
  final List<NetworkSpeed> historicalData; // 历史数据
  final TimeRange timeRange; // 时间范围

  NetworkTraffic({
    required this.totalUpload,
    required this.totalDownload,
    required this.totalTraffic,
    required this.historicalData,
    required this.timeRange,
  });

  factory NetworkTraffic.fromJson(Map<String, dynamic> json) {
    return NetworkTraffic(
      totalUpload: json['totalUpload'] as int,
      totalDownload: json['totalDownload'] as int,
      totalTraffic: json['totalTraffic'] as int,
      historicalData: (json['historicalData'] as List)
          .map((e) => NetworkSpeed.fromJson(e as Map<String, dynamic>))
          .toList(),
      timeRange: TimeRange.values[json['timeRange'] as int],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalUpload': totalUpload,
      'totalDownload': totalDownload,
      'totalTraffic': totalTraffic,
      'historicalData': historicalData.map((e) => e.toJson()).toList(),
      'timeRange': timeRange.index,
    };
  }
}

/// 网络连接数据类
class NetworkConnection {
  final int pid; // 进程ID
  final String processName; // 进程名称
  final NetworkProtocol protocol; // 协议
  final String localAddress; // 本地地址
  final int localPort; // 本地端口
  final String remoteAddress; // 远程地址
  final int remotePort; // 远程端口
  final ConnectionStatus status; // 状态
  final DateTime startTime; // 开始时间

  NetworkConnection({
    required this.pid,
    required this.processName,
    required this.protocol,
    required this.localAddress,
    required this.localPort,
    required this.remoteAddress,
    required this.remotePort,
    required this.status,
    required this.startTime,
  });

  factory NetworkConnection.fromJson(Map<String, dynamic> json) {
    return NetworkConnection(
      pid: json['pid'] as int,
      processName: json['processName'] as String,
      protocol: NetworkProtocol.values[json['protocol'] as int],
      localAddress: json['localAddress'] as String,
      localPort: json['localPort'] as int,
      remoteAddress: json['remoteAddress'] as String,
      remotePort: json['remotePort'] as int,
      status: ConnectionStatus.values[json['status'] as int],
      startTime: DateTime.parse(json['startTime'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pid': pid,
      'processName': processName,
      'protocol': protocol.index,
      'localAddress': localAddress,
      'localPort': localPort,
      'remoteAddress': remoteAddress,
      'remotePort': remotePort,
      'status': status.index,
      'startTime': startTime.toIso8601String(),
    };
  }
}

/// 网络适配器数据类
class NetworkAdapter {
  final String id; // 适配器ID
  final String name; // 适配器名称
  final String description; // 适配器描述
  final AdapterStatus status; // 状态
  final int speed; // 速度 (Mbps)
  final String macAddress; // MAC地址
  final List<String> ipAddresses; // IP地址列表
  final List<String> dnsServers; // DNS服务器列表
  final String gateway; // 网关
  final String subnetMask; // 子网掩码

  NetworkAdapter({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.speed,
    required this.macAddress,
    required this.ipAddresses,
    required this.dnsServers,
    required this.gateway,
    required this.subnetMask,
  });

  factory NetworkAdapter.fromJson(Map<String, dynamic> json) {
    return NetworkAdapter(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      status: AdapterStatus.values[json['status'] as int],
      speed: json['speed'] as int,
      macAddress: json['macAddress'] as String,
      ipAddresses: List<String>.from(json['ipAddresses'] as List),
      dnsServers: List<String>.from(json['dnsServers'] as List),
      gateway: json['gateway'] as String,
      subnetMask: json['subnetMask'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'status': status.index,
      'speed': speed,
      'macAddress': macAddress,
      'ipAddresses': ipAddresses,
      'dnsServers': dnsServers,
      'gateway': gateway,
      'subnetMask': subnetMask,
    };
  }
}

/// 端口信息数据类
class PortInfo {
  final String ipAddress; // IP地址
  final int port; // 端口号
  final NetworkProtocol protocol; // 协议
  final bool isOpen; // 是否开放
  final String service; // 服务名称
  final String description; // 服务描述

  PortInfo({
    required this.ipAddress,
    required this.port,
    required this.protocol,
    required this.isOpen,
    required this.service,
    required this.description,
  });

  factory PortInfo.fromJson(Map<String, dynamic> json) {
    return PortInfo(
      ipAddress: json['ipAddress'] as String,
      port: json['port'] as int,
      protocol: NetworkProtocol.values[json['protocol'] as int],
      isOpen: json['isOpen'] as bool,
      service: json['service'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ipAddress': ipAddress,
      'port': port,
      'protocol': protocol.index,
      'isOpen': isOpen,
      'service': service,
      'description': description,
    };
  }
}

/// 端口范围数据类
class PortRange {
  final int startPort; // 起始端口
  final int endPort; // 结束端口

  PortRange({
    required this.startPort,
    required this.endPort,
  });

  factory PortRange.fromJson(Map<String, dynamic> json) {
    return PortRange(
      startPort: json['startPort'] as int,
      endPort: json['endPort'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startPort': startPort,
      'endPort': endPort,
    };
  }
}

/// 端口占用数据类
class PortOccupancy {
  final int port; // 端口号
  final NetworkProtocol protocol; // 协议
  final int pid; // 进程ID
  final String processName; // 进程名称
  final String localAddress; // 本地地址
  final DateTime startTime; // 占用开始时间

  PortOccupancy({
    required this.port,
    required this.protocol,
    required this.pid,
    required this.processName,
    required this.localAddress,
    required this.startTime,
  });

  factory PortOccupancy.fromJson(Map<String, dynamic> json) {
    return PortOccupancy(
      port: json['port'] as int,
      protocol: NetworkProtocol.values[json['protocol'] as int],
      pid: json['pid'] as int,
      processName: json['processName'] as String,
      localAddress: json['localAddress'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'port': port,
      'protocol': protocol.index,
      'pid': pid,
      'processName': processName,
      'localAddress': localAddress,
      'startTime': startTime.toIso8601String(),
    };
  }
}

/// 端口转发规则数据类
class PortForwardingRule {
  final String id; // 规则ID
  final String name; // 规则名称
  final String description; // 规则描述
  final String externalIp; // 外部IP
  final int externalPort; // 外部端口
  final String internalIp; // 内部IP
  final int internalPort; // 内部端口
  final NetworkProtocol protocol; // 协议
  final bool enabled; // 是否启用
  final DateTime createdAt; // 创建时间
  final DateTime updatedAt; // 更新时间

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

  factory PortForwardingRule.fromJson(Map<String, dynamic> json) {
    return PortForwardingRule(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      externalIp: json['externalIp'] as String,
      externalPort: json['externalPort'] as int,
      internalIp: json['internalIp'] as String,
      internalPort: json['internalPort'] as int,
      protocol: NetworkProtocol.values[json['protocol'] as int],
      enabled: json['enabled'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'externalIp': externalIp,
      'externalPort': externalPort,
      'internalIp': internalIp,
      'internalPort': internalPort,
      'protocol': protocol.index,
      'enabled': enabled,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

/// Ping测试结果数据类
class PingResult {
  final String host; // 目标主机
  final int packetCount; // 发送包数
  final int receivedCount; // 接收包数
  final int lostCount; // 丢失包数
  final double lossRate; // 丢包率 (%)
  final double minLatency; // 最小延迟 (ms)
  final double maxLatency; // 最大延迟 (ms)
  final double avgLatency; // 平均延迟 (ms)
  final double jitter; // 抖动 (ms)
  final DateTime startTime; // 开始时间
  final DateTime endTime; // 结束时间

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

  factory PingResult.fromJson(Map<String, dynamic> json) {
    return PingResult(
      host: json['host'] as String,
      packetCount: json['packetCount'] as int,
      receivedCount: json['receivedCount'] as int,
      lostCount: json['lostCount'] as int,
      lossRate: json['lossRate'] as double,
      minLatency: json['minLatency'] as double,
      maxLatency: json['maxLatency'] as double,
      avgLatency: json['avgLatency'] as double,
      jitter: json['jitter'] as double,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'host': host,
      'packetCount': packetCount,
      'receivedCount': receivedCount,
      'lostCount': lostCount,
      'lossRate': lossRate,
      'minLatency': minLatency,
      'maxLatency': maxLatency,
      'avgLatency': avgLatency,
      'jitter': jitter,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
    };
  }
}

/// 速度测试结果数据类
class SpeedTestResult {
  final double downloadSpeed; // 下载速度 (Mbps)
  final double uploadSpeed; // 上传速度 (Mbps)
  final double latency; // 延迟 (ms)
  final double jitter; // 抖动 (ms)
  final String serverName; // 测试服务器名称
  final String serverLocation; // 测试服务器位置
  final DateTime startTime; // 开始时间
  final DateTime endTime; // 结束时间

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

  factory SpeedTestResult.fromJson(Map<String, dynamic> json) {
    return SpeedTestResult(
      downloadSpeed: json['downloadSpeed'] as double,
      uploadSpeed: json['uploadSpeed'] as double,
      latency: json['latency'] as double,
      jitter: json['jitter'] as double,
      serverName: json['serverName'] as String,
      serverLocation: json['serverLocation'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'downloadSpeed': downloadSpeed,
      'uploadSpeed': uploadSpeed,
      'latency': latency,
      'jitter': jitter,
      'serverName': serverName,
      'serverLocation': serverLocation,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
    };
  }
}

/// 诊断结果数据类
class DiagnosticResult {
  final bool isHealthy; // 是否健康
  final List<String> issues; // 问题列表
  final List<String> recommendations; // 建议列表
  final DateTime startTime; // 开始时间
  final DateTime endTime; // 结束时间

  DiagnosticResult({
    required this.isHealthy,
    required this.issues,
    required this.recommendations,
    required this.startTime,
    required this.endTime,
  });

  factory DiagnosticResult.fromJson(Map<String, dynamic> json) {
    return DiagnosticResult(
      isHealthy: json['isHealthy'] as bool,
      issues: List<String>.from(json['issues'] as List),
      recommendations: List<String>.from(json['recommendations'] as List),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isHealthy': isHealthy,
      'issues': issues,
      'recommendations': recommendations,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
    };
  }
}

/// 配置检查结果数据类
class ConfigCheckResult {
  final bool isIpConfigValid; // IP配置是否有效
  final bool isDnsConfigValid; // DNS配置是否有效
  final bool isGatewayValid; // 网关是否有效
  final List<String> issues; // 问题列表
  final List<String> recommendations; // 建议列表

  ConfigCheckResult({
    required this.isIpConfigValid,
    required this.isDnsConfigValid,
    required this.isGatewayValid,
    required this.issues,
    required this.recommendations,
  });

  factory ConfigCheckResult.fromJson(Map<String, dynamic> json) {
    return ConfigCheckResult(
      isIpConfigValid: json['isIpConfigValid'] as bool,
      isDnsConfigValid: json['isDnsConfigValid'] as bool,
      isGatewayValid: json['isGatewayValid'] as bool,
      issues: List<String>.from(json['issues'] as List),
      recommendations: List<String>.from(json['recommendations'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isIpConfigValid': isIpConfigValid,
      'isDnsConfigValid': isDnsConfigValid,
      'isGatewayValid': isGatewayValid,
      'issues': issues,
      'recommendations': recommendations,
    };
  }
}

/// 诊断报告数据类
class DiagnosticReport {
  final String reportId; // 报告ID
  final DateTime createdAt; // 创建时间
  final PingResult? pingResult; // Ping测试结果
  final SpeedTestResult? speedTestResult; // 速度测试结果
  final DiagnosticResult diagnosticResult; // 诊断结果
  final ConfigCheckResult configCheckResult; // 配置检查结果
  final String summary; // 报告摘要

  DiagnosticReport({
    required this.reportId,
    required this.createdAt,
    this.pingResult,
    this.speedTestResult,
    required this.diagnosticResult,
    required this.configCheckResult,
    required this.summary,
  });

  factory DiagnosticReport.fromJson(Map<String, dynamic> json) {
    return DiagnosticReport(
      reportId: json['reportId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      pingResult: json['pingResult'] != null
          ? PingResult.fromJson(json['pingResult'] as Map<String, dynamic>)
          : null,
      speedTestResult: json['speedTestResult'] != null
          ? SpeedTestResult.fromJson(json['speedTestResult'] as Map<String, dynamic>)
          : null,
      diagnosticResult: DiagnosticResult.fromJson(json['diagnosticResult'] as Map<String, dynamic>),
      configCheckResult: ConfigCheckResult.fromJson(json['configCheckResult'] as Map<String, dynamic>),
      summary: json['summary'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reportId': reportId,
      'createdAt': createdAt.toIso8601String(),
      'pingResult': pingResult?.toJson(),
      'speedTestResult': speedTestResult?.toJson(),
      'diagnosticResult': diagnosticResult.toJson(),
      'configCheckResult': configCheckResult.toJson(),
      'summary': summary,
    };
  }
}
