// 系统概览/软件/网络/健康等模型（从 system_info.dart 抽离）。
// 此处的 SystemNetworkAdapter/SystemNetworkSpeed 为 system_info 域定义，与 network 监控域模型同名类不同（已重命名以消除跨文件重名）。

import 'package:sysmaster_pro/utils/value_equality.dart';

// 系统概览信息
class SystemOverview with ValueEquality {
  final String osName;
  final String osVersion;
  final String architecture;
  final String uptime;
  final String computerName;
  final String currentUser;
  final String buildNumber;
  final bool isLaptop;

  SystemOverview({
    required this.osName,
    required this.osVersion,
    required this.architecture,
    required this.uptime,
    required this.computerName,
    required this.currentUser,
    required this.buildNumber,
    required this.isLaptop,
  });

  @override
  List<Object?> get props => [
    osName,
    osVersion,
    architecture,
    uptime,
    computerName,
    currentUser,
    buildNumber,
    isLaptop,
  ];

  @override
  String toString() {
    return 'SystemOverview{osName: $osName, osVersion: $osVersion, architecture: $architecture, uptime: $uptime}';
  }
}

// 网络适配器信息（system_info 域）
class SystemNetworkAdapter with ValueEquality {
  final String name;
  final String manufacturer;
  final String interfaceType;
  final String ipAddress;
  final String macAddress;
  final String status;
  final int speed;
  final String driverVersion;

  SystemNetworkAdapter({
    required this.name,
    required this.manufacturer,
    required this.interfaceType,
    required this.ipAddress,
    required this.macAddress,
    required this.status,
    required this.speed,
    required this.driverVersion,
  });

  @override
  List<Object?> get props => [
    name,
    manufacturer,
    interfaceType,
    ipAddress,
    macAddress,
    status,
    speed,
    driverVersion,
  ];

  @override
  String toString() {
    return 'SystemNetworkAdapter{name: $name, ipAddress: $ipAddress, macAddress: $macAddress, status: $status}';
  }
}

// 操作系统信息
class OsInfo with ValueEquality {
  final String name;
  final String version;
  final String buildNumber;
  final String architecture;
  final String installDate;
  final String productId;
  final String serialNumber;

  OsInfo({
    required this.name,
    required this.version,
    required this.buildNumber,
    required this.architecture,
    required this.installDate,
    required this.productId,
    required this.serialNumber,
  });

  @override
  List<Object?> get props => [
    name,
    version,
    buildNumber,
    architecture,
    installDate,
    productId,
    serialNumber,
  ];

  @override
  String toString() {
    return 'OsInfo{name: $name, version: $version, buildNumber: $buildNumber, architecture: $architecture}';
  }
}

// 已安装程序信息
class InstalledProgram with ValueEquality {
  final String name;
  final String version;
  final String publisher;
  final String installDate;
  final String installLocation;
  final int size;
  final String uninstallString;

  InstalledProgram({
    required this.name,
    required this.version,
    required this.publisher,
    required this.installDate,
    required this.installLocation,
    required this.size,
    required this.uninstallString,
  });

  @override
  List<Object?> get props => [
    name,
    version,
    publisher,
    installDate,
    installLocation,
    size,
    uninstallString,
  ];

  @override
  String toString() {
    return 'InstalledProgram{name: $name, version: $version, publisher: $publisher}';
  }
}

// 系统服务信息
class SystemService with ValueEquality {
  final String name;
  final String displayName;
  final String description;
  final String status;
  final String startType;
  final String pathName;
  final String serviceType;

  SystemService({
    required this.name,
    required this.displayName,
    required this.description,
    required this.status,
    required this.startType,
    required this.pathName,
    required this.serviceType,
  });

  @override
  List<Object?> get props => [
    name,
    displayName,
    description,
    status,
    startType,
    pathName,
    serviceType,
  ];

  @override
  String toString() {
    return 'SystemService{name: $name, displayName: $displayName, status: $status, startType: $startType}';
  }
}

// 系统监控数据
class SystemMonitorData with ValueEquality {
  final double cpuUsage;
  final double memoryUsage;
  final Map<String, double> diskUsage;
  final SystemNetworkSpeed networkSpeed;
  final double cpuTemperature;
  final DateTime timestamp;

  SystemMonitorData({
    required this.cpuUsage,
    required this.memoryUsage,
    required this.diskUsage,
    required this.networkSpeed,
    required this.cpuTemperature,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    cpuUsage,
    memoryUsage,
    diskUsage,
    networkSpeed,
    cpuTemperature,
    timestamp,
  ];

  @override
  String toString() {
    return 'SystemMonitorData{cpuUsage: $cpuUsage, memoryUsage: $memoryUsage, networkSpeed: $networkSpeed, timestamp: $timestamp}';
  }
}

// 网络速度信息（system_info 域）
class SystemNetworkSpeed with ValueEquality {
  final int uploadSpeed;
  final int downloadSpeed;
  final int uploadTotal;
  final int downloadTotal;

  SystemNetworkSpeed({
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.uploadTotal,
    required this.downloadTotal,
  });

  @override
  List<Object?> get props => [
    uploadSpeed,
    downloadSpeed,
    uploadTotal,
    downloadTotal,
  ];

  @override
  String toString() {
    return 'SystemNetworkSpeed{uploadSpeed: $uploadSpeed, downloadSpeed: $downloadSpeed}';
  }
}

// 系统健康状态
class SystemHealthStatus with ValueEquality {
  final String cpuStatus;
  final String memoryStatus;
  final String diskStatus;
  final String networkStatus;
  final String overallStatus;
  final int performanceScore;
  final List<String> healthSuggestions;

  SystemHealthStatus({
    required this.cpuStatus,
    required this.memoryStatus,
    required this.diskStatus,
    required this.networkStatus,
    required this.overallStatus,
    required this.performanceScore,
    required this.healthSuggestions,
  });

  @override
  List<Object?> get props => [
    cpuStatus,
    memoryStatus,
    diskStatus,
    networkStatus,
    overallStatus,
    performanceScore,
    healthSuggestions,
  ];

  @override
  String toString() {
    return 'SystemHealthStatus{overallStatus: $overallStatus, performanceScore: $performanceScore}';
  }
}
