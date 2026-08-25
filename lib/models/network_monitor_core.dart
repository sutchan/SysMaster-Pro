// lib/models/network_monitor_core.dart v1.6.3
// 网络监控基础枚举与模型（从 network_monitor.dart 抽离）。
// 注意：本文件 NetworkSpeed/NetworkConnection/NetworkAdapter 与 system_info_system.dart
// 中同名类定义不同，分属不同模块域（前者为 network 监控域，后者为 system_info 域）。
enum TimeRange {
  today,
  thisWeek,
  thisMonth,
}

enum ScanType {
  fast,
  full,
  custom,
}

// 网络速度类型
class NetworkSpeed {
  final double uploadSpeed;
  final double downloadSpeed;
  final DateTime timestamp;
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
  final int totalTraffic;
  final int uploadTraffic;
  final int downloadTraffic;
  final DateTime startTime;
  final DateTime endTime;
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
  final String id;
  final String protocol;
  final String localAddress;
  final int localPort;
  final String remoteAddress;
  final int remotePort;
  final String state;
  final int processId;
  final String processName;
  final DateTime connectTime;
  final int bytesReceived;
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
  final String id;
  final String name;
  final String description;
  final String macAddress;
  final List<String> ipAddresses;
  final List<String> subnetMasks;
  final List<String> gateways;
  final List<String> dnsServers;
  final bool isEnabled;
  final String connectionState;
  final int speed;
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
  final String ipAddress;
  final int port;
  final bool isOpen;
  final String serviceName;
  final String protocol;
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
  final int port;
  final String protocol;
  final String localAddress;
  final int processId;
  final String processName;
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
  final String id;
  final String name;
  final String protocol;
  final int externalPort;
  final String internalIp;
  final int internalPort;
  final bool isEnabled;
  final DateTime createdAt;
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
