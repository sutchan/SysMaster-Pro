// lib/models/system_info_system.dart v1.6.1
// 系统概览/软件/网络/健康等模型（从 system_info.dart 抽离）。
// 此处的 NetworkAdapter/NetworkSpeed 为 system_info 域定义，与 network_info.dart 同名类不同。

// 系统概览信息
class SystemOverview {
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
  String toString() {
    return 'SystemOverview{osName: $osName, osVersion: $osVersion, architecture: $architecture, uptime: $uptime}';
  }
}

// 网络适配器信息（system_info 域）
class NetworkAdapter {
  final String name;
  final String manufacturer;
  final String interfaceType;
  final String ipAddress;
  final String macAddress;
  final String status;
  final int speed;
  final String driverVersion;

  NetworkAdapter({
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
  String toString() {
    return 'NetworkAdapter{name: $name, ipAddress: $ipAddress, macAddress: $macAddress, status: $status}';
  }
}

// 操作系统信息
class OsInfo {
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
  String toString() {
    return 'OsInfo{name: $name, version: $version, buildNumber: $buildNumber, architecture: $architecture}';
  }
}

// 已安装程序信息
class InstalledProgram {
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
  String toString() {
    return 'InstalledProgram{name: $name, version: $version, publisher: $publisher}';
  }
}

// 系统服务信息
class SystemService {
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
  String toString() {
    return 'SystemService{name: $name, displayName: $displayName, status: $status, startType: $startType}';
  }
}

// 系统监控数据
class SystemMonitorData {
  final double cpuUsage;
  final double memoryUsage;
  final Map<String, double> diskUsage;
  final NetworkSpeed networkSpeed;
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
  String toString() {
    return 'SystemMonitorData{cpuUsage: $cpuUsage, memoryUsage: $memoryUsage, networkSpeed: $networkSpeed, timestamp: $timestamp}';
  }
}

// 网络速度信息（system_info 域）
class NetworkSpeed {
  final int uploadSpeed;
  final int downloadSpeed;
  final int uploadTotal;
  final int downloadTotal;

  NetworkSpeed({
    required this.uploadSpeed,
    required this.downloadSpeed,
    required this.uploadTotal,
    required this.downloadTotal,
  });

  @override
  String toString() {
    return 'NetworkSpeed{uploadSpeed: $uploadSpeed, downloadSpeed: $downloadSpeed}';
  }
}

// 系统健康状态
class SystemHealthStatus {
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
  String toString() {
    return 'SystemHealthStatus{overallStatus: $overallStatus, performanceScore: $performanceScore}';
  }
}
