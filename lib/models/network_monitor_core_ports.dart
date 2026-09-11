// 网络监控·端口模型组：端口信息/占用/转发规则。
part of 'network_monitor_core.dart';

class PortInfo with ValueEquality {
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

  @override
  List<Object?> get props => [
    ipAddress,
    port,
    isOpen,
    serviceName,
    protocol,
    responseTime,
  ];
}

// 端口占用类型
class PortOccupancy with ValueEquality {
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

  @override
  List<Object?> get props => [
    port,
    protocol,
    localAddress,
    processId,
    processName,
    occupyTime,
  ];
}

// 端口转发规则类型
class PortForwardingRule with ValueEquality {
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

  @override
  List<Object?> get props => [
    id,
    name,
    protocol,
    externalPort,
    internalIp,
    internalPort,
    isEnabled,
    createdAt,
    description,
  ];
}
