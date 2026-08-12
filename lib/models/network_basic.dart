// lib/models/network_basic.dart v1.6.3
// 基础网络信息模型与枚举（从 network_info.dart 抽离）。
// 注意：本文件的 NetworkAdapter/NetworkSpeed 与 system_info_system.dart 中同名类
// 定义不同，分属不同模块域，请勿合并。

// 网络速度信息
class NetworkSpeed {
  final int downloadSpeed;
  final int uploadSpeed;
  final DateTime timestamp;

  NetworkSpeed({required this.downloadSpeed, required this.uploadSpeed, required this.timestamp});
}

// 网络流量信息
class NetworkTraffic {
  final int totalDownload;
  final int totalUpload;
  final DateTime timestamp;

  NetworkTraffic({required this.totalDownload, required this.totalUpload, required this.timestamp});
}

// 网络连接信息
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

// 网络适配器信息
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

// 时间范围枚举
enum TimeRange {
  lastMinute,
  last5Minutes,
  last15Minutes,
  lastHour,
  lastDay,
}

// 网络协议枚举
enum NetworkProtocol {
  tcp,
  udp,
  icmp,
  other,
}

// 连接状态枚举
enum ConnectionStatus {
  established,
  listening,
  timeWait,
  closeWait,
  closed,
}

// 适配器状态枚举
enum AdapterStatus {
  enabled,
  disabled,
  disconnected,
}

// 端口信息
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

// 端口范围
class PortRange {
  final int startPort;
  final int endPort;

  PortRange({required this.startPort, required this.endPort});
}

// 扫描类型枚举
enum ScanType {
  fast,
  full,
  custom,
}
