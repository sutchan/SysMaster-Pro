// 系统信息·监控数据组：性能监控数据/网速/健康状态模型。
part of 'system_info_system.dart';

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

  /// 检测是否成功可用。采集失败时置 false，UI 据此展示「检测不可用」而非假满分。
  final bool isAvailable;

  SystemHealthStatus({
    required this.cpuStatus,
    required this.memoryStatus,
    required this.diskStatus,
    required this.networkStatus,
    required this.overallStatus,
    required this.performanceScore,
    required this.healthSuggestions,
    this.isAvailable = true,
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
    isAvailable,
  ];

  @override
  String toString() {
    return 'SystemHealthStatus{overallStatus: $overallStatus, performanceScore: $performanceScore}';
  }
}
