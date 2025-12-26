// 文件名: network_info.dart
// 版本: 1.0.8
// 更新日期: 2025-12-03
// 作者: Sut
// 描述: 网络信息相关数据模型，包括网络速度、流量、连接、适配器等

// 网络速度信息
class NetworkSpeed {
  // 下载速度（字节/秒）
  final int downloadSpeed;
  // 上传速度（字节/秒）
  final int uploadSpeed;
  // 时间戳
  final DateTime timestamp;

  NetworkSpeed({
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.timestamp,
  });
}

// 网络流量信息
class NetworkTraffic {
  // 总下载量（字节）
  final int totalDownload;
  // 总上传量（字节）
  final int totalUpload;
  // 时间戳
  final DateTime timestamp;

  NetworkTraffic({
    required this.totalDownload,
    required this.totalUpload,
    required this.timestamp,
  });
}

// 网络连接信息
class NetworkConnection {
  // 连接ID
  final String id;
  // 本地IP地址
  final String localIp;
  // 远程IP地址
  final String remoteIp;
  // 本地端口
  final int localPort;
  // 远程端口
  final int remotePort;
  // 网络协议
  final NetworkProtocol protocol;
  // 进程名称
  final String processName;
  // 进程ID
  final int processId;
  // 连接状态
  final ConnectionStatus status;
  // 连接开始时间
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

// 网络适配器信息
class NetworkAdapter {
  // 适配器ID
  final String id;
  // 适配器名称
  final String name;
  // 适配器描述
  final String description;
  // MAC地址
  final String macAddress;
  // IP地址列表
  final List<String> ipAddresses;
  // 子网掩码
  final String subnetMask;
  // 默认网关
  final String defaultGateway;
  // DNS服务器列表
  final List<String> dnsServers;
  // 适配器状态
  final AdapterStatus status;
  // 连接速度（Mbps）
  final int speed;
  // 是否为无线连接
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

// 时间范围枚举
enum TimeRange {
  lastMinute, // 最近1分钟
  last5Minutes, // 最近5分钟
  last15Minutes, // 最近15分钟
  lastHour, // 最近1小时
  lastDay, // 最近1天
}

// 网络协议枚举
enum NetworkProtocol {
  tcp, // TCP协议
  udp, // UDP协议
  icmp, // ICMP协议
  other, // 其他协议
}

// 连接状态枚举
enum ConnectionStatus {
  established, // 已建立
  listening, // 监听中
  timeWait, // 等待超时
  closeWait, // 关闭等待
  closed, // 已关闭
}

// 适配器状态枚举
enum AdapterStatus {
  enabled, // 已启用
  disabled, // 已禁用
  disconnected, // 已断开
}

// 端口信息
class PortInfo {
  // IP地址
  final String ipAddress;
  // 端口号
  final int port;
  // 网络协议
  final NetworkProtocol protocol;
  // 是否开放
  final bool isOpen;
  // 服务名称
  final String service;
  // 端口描述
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

// 端口范围
class PortRange {
  // 起始端口
  final int startPort;
  // 结束端口
  final int endPort;

  PortRange({
    required this.startPort,
    required this.endPort,
  });
}

// 扫描类型枚举
enum ScanType {
  fast, // 快速扫描
  full, // 全面扫描
  custom, // 自定义扫描
}

// 端口占用信息
class PortOccupancy {
  // 端口号
  final int port;
  // 网络协议
  final NetworkProtocol protocol;
  // 进程ID
  final int pid;
  // 进程名称
  final String processName;
  // 本地地址
  final String localAddress;
  // 占用开始时间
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
  // 规则ID
  final String id;
  // 规则名称
  final String name;
  // 规则描述
  final String description;
  // 外部IP地址
  final String externalIp;
  // 外部端口
  final int externalPort;
  // 内部IP地址
  final String internalIp;
  // 内部端口
  final int internalPort;
  // 网络协议
  final NetworkProtocol protocol;
  // 是否启用
  final bool enabled;
  // 创建时间
  final DateTime createdAt;
  // 更新时间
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
  // 目标主机
  final String host;
  // 发送数据包数量
  final int packetCount;
  // 接收数据包数量
  final int receivedCount;
  // 丢失数据包数量
  final int lostCount;
  // 丢包率（百分比）
  final double lossRate;
  // 最小延迟（毫秒）
  final double minLatency;
  // 最大延迟（毫秒）
  final double maxLatency;
  // 平均延迟（毫秒）
  final double avgLatency;
  // 抖动（毫秒）
  final double jitter;
  // 测试开始时间
  final DateTime startTime;
  // 测试结束时间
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
  // 下载速度（Mbps）
  final double downloadSpeed;
  // 上传速度（Mbps）
  final double uploadSpeed;
  // 延迟（毫秒）
  final double latency;
  // 抖动（毫秒）
  final double jitter;
  // 服务器名称
  final String serverName;
  // 服务器位置
  final String serverLocation;
  // 测试开始时间
  final DateTime startTime;
  // 测试结束时间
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
  // 是否健康
  final bool isHealthy;
  // 发现的问题列表
  final List<String> issues;
  // 建议列表
  final List<String> recommendations;
  // 诊断开始时间
  final DateTime startTime;
  // 诊断结束时间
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
  // IP配置是否有效
  final bool isIpConfigValid;
  // DNS配置是否有效
  final bool isDnsConfigValid;
  // 网关配置是否有效
  final bool isGatewayValid;
  // 发现的问题列表
  final List<String> issues;
  // 建议列表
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
  // 报告ID
  final String reportId;
  // 报告生成时间
  final DateTime createdAt;
  // Ping测试结果
  final PingResult pingResult;
  // 速度测试结果
  final SpeedTestResult speedTestResult;
  // 诊断结果
  final DiagnosticResult diagnosticResult;
  // 配置检查结果
  final ConfigCheckResult configCheckResult;
  // 报告摘要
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
