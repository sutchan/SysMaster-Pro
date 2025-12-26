// 文件名: network_monitor.dart
// 版本: 1.0.8
// 更新日期: 2025-12-02
// 作者: Sut
// 描述: 网络监控模块数据类型，包括网络速度、流量、连接、适配器等

// 时间范围枚举
enum TimeRange {
  // 今天
  today,
  // 本周
  thisWeek,
  // 本月
  thisMonth,
}

// 扫描类型枚举
enum ScanType {
  // 快速扫描
  fast,
  // 全面扫描
  full,
  // 自定义扫描
  custom,
}

// 网络速度类型
class NetworkSpeed {
  // 上传速度 (字节/秒)
  final double uploadSpeed;
  // 下载速度 (字节/秒)
  final double downloadSpeed;
  // 时间戳
  final DateTime timestamp;
  // 网络接口名称
  final String interfaceName;

  NetworkSpeed({
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.timestamp,
    required this.interfaceName,
  });
}

// 网络流量类型
class NetworkTraffic {
  // 总流量 (字节)
  final int totalTraffic;
  // 上传流量 (字节)
  final int uploadTraffic;
  // 下载流量 (字节)
  final int downloadTraffic;
  // 开始时间
  final DateTime startTime;
  // 结束时间
  final DateTime endTime;
  // 网络接口名称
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

// 网络连接类型
class NetworkConnection {
  // 连接ID
  final String id;
  // 协议类型
  final String protocol;
  // 本地地址
  final String localAddress;
  // 本地端口
  final int localPort;
  // 远程地址
  final String remoteAddress;
  // 远程端口
  final int remotePort;
  // 状态
  final String state;
  // 进程ID
  final int processId;
  // 进程名称
  final String processName;
  // 连接时间
  final DateTime connectTime;
  // 接收字节数
  final int bytesReceived;
  // 发送字节数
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

// 网络适配器信息
class NetworkAdapter {
  // 适配器ID
  final String id;
  // 适配器名称
  final String name;
  // 描述
  final String description;
  // MAC地址
  final String macAddress;
  // IP地址列表
  final List<String> ipAddresses;
  // 子网掩码列表
  final List<String> subnetMasks;
  // 网关列表
  final List<String> gateways;
  // DNS服务器
  final List<String> dnsServers;
  // 状态
  final bool isEnabled;
  // 连接状态
  final String connectionState;
  // 速度 (Mbps)
  final int speed;
  // 类型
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

// 端口信息类型
class PortInfo {
  // IP地址
  final String ipAddress;
  // 端口号
  final int port;
  // 状态 (开放/关闭)
  final bool isOpen;
  // 服务名称
  final String serviceName;
  // 协议
  final String protocol;
  // 响应时间 (ms)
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

// 端口占用类型
class PortOccupancy {
  // 端口号
  final int port;
  // 协议
  final String protocol;
  // 本地地址
  final String localAddress;
  // 进程ID
  final int processId;
  // 进程名称
  final String processName;
  // 占用时间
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

// 端口转发规则类型
class PortForwardingRule {
  // 规则ID
  final String id;
  // 名称
  final String name;
  // 协议
  final String protocol;
  // 外部端口
  final int externalPort;
  // 内部IP
  final String internalIp;
  // 内部端口
  final int internalPort;
  // 是否启用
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
  // 目标主机
  final String host;
  // 成功率 (%)
  final double successRate;
  // 平均延迟 (ms)
  final double avgLatency;
  // 最大延迟 (ms)
  final double maxLatency;
  // 最小延迟 (ms)
  final double minLatency;
  // 丢包数
  final int packetLoss;
  // 总发包数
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
  // 下载速度 (字节/秒)
  final double downloadSpeed;
  // 上传速度 (字节/秒)
  final double uploadSpeed;
  // 延迟 (ms)
  final double latency;
  // 抖动 (ms)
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

// 网络诊断结果类型
class NetworkDiagnosticResult {
  // 诊断ID
  final String id;
  // 诊断时间
  final DateTime diagnoseTime;
  // 问题列表
  final List<DiagnosticIssue> issues;
  // 建议
  final List<String> suggestions;
  // 整体状态
  final String overallStatus;
  // 诊断耗时 (ms)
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

// 诊断问题类型
class DiagnosticIssue {
  // 问题ID
  final String id;
  // 问题描述
  final String description;
  // 严重程度
  final String severity;
  // 影响范围
  final String impact;
  // 修复方法
  final String fixMethod;
  // 是否可自动修复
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

// 配置检查结果类型
class ConfigCheckResult {
  // 检查时间
  final DateTime checkTime;
  // IP配置状态
  final String ipConfigStatus;
  // DNS配置状态
  final String dnsConfigStatus;
  // 网关配置状态
  final String gatewayConfigStatus;
  // 问题列表
  final List<String> issues;
  // 建议列表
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
  // 报告ID
  final String id;
  // 生成时间
  final DateTime generateTime;
  // 诊断结果
  final NetworkDiagnosticResult diagnosticResult;
  // 配置检查结果
  final ConfigCheckResult configCheckResult;
  // 网络连接列表
  final List<NetworkConnection> connections;
  // 网络适配器列表
  final List<NetworkAdapter> adapters;
  // 开放端口列表
  final List<PortInfo> openPorts;
  // 报告摘要
  final String summary;
  // 建议列表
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
