// 鏂囦欢鍚? system_info.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-02
// 浣滆€? Sut
// 鎻忚堪: 绯荤粺淇℃伅鐩稿叧鐨勬暟鎹ā鍨嬶紝瀹氫箟绯荤粺淇℃伅鐩稿叧鐨勬暟鎹粨鏋?

// 绯荤粺姒傝淇℃伅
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

// CPU淇℃伅
class CpuInfo {
  final String model;
  final String manufacturer;
  final int cores;
  final int threads;
  final double baseFrequency;
  final double maxFrequency;
  final int cacheSize;
  final double temperature;

  CpuInfo({
    required this.model,
    required this.manufacturer,
    required this.cores,
    required this.threads,
    required this.baseFrequency,
    required this.maxFrequency,
    required this.cacheSize,
    required this.temperature,
  });

  @override
  String toString() {
    return 'CpuInfo{model: $model, cores: $cores, threads: $threads, baseFrequency: $baseFrequency}';
  }
}

// 鍐呭瓨淇℃伅
class MemoryInfo {
  final int totalMemory;
  final int availableMemory;
  final String memoryType;
  final int frequency;
  final int modulesCount;
  final int virtualMemoryTotal;
  final int virtualMemoryAvailable;

  MemoryInfo({
    required this.totalMemory,
    required this.availableMemory,
    required this.memoryType,
    required this.frequency,
    required this.modulesCount,
    required this.virtualMemoryTotal,
    required this.virtualMemoryAvailable,
  });

  @override
  String toString() {
    return 'MemoryInfo{totalMemory: $totalMemory, availableMemory: $availableMemory, frequency: $frequency}';
  }
}

// 绯荤粺纾佺洏淇℃伅
class SystemDiskInfo {
  final String driveLetter;
  final String name;
  final String fileSystem;
  final int totalSize;
  final int usedSize;
  final int freeSize;
  final String model;
  final String manufacturer;
  final String interfaceType;

  SystemDiskInfo({
    required this.driveLetter,
    required this.name,
    required this.fileSystem,
    required this.totalSize,
    required this.usedSize,
    required this.freeSize,
    required this.model,
    required this.manufacturer,
    required this.interfaceType,
  });

  @override
  String toString() {
    return 'SystemDiskInfo{driveLetter: $driveLetter, name: $name, totalSize: $totalSize, freeSize: $freeSize}';
  }
}

// 涓绘澘淇℃伅
class MotherboardInfo {
  final String model;
  final String manufacturer;
  final String biosVersion;
  final String biosDate;
  final String chipset;
  final double temperature;

  MotherboardInfo({
    required this.model,
    required this.manufacturer,
    required this.biosVersion,
    required this.biosDate,
    required this.chipset,
    required this.temperature,
  });

  @override
  String toString() {
    return 'MotherboardInfo{model: $model, manufacturer: $manufacturer, biosVersion: $biosVersion}';
  }
}

// 鏄惧崱淇℃伅
class GpuInfo {
  final String model;
  final String manufacturer;
  final int memorySize;
  final String driverVersion;
  final double temperature;
  final double usage;

  GpuInfo({
    required this.model,
    required this.manufacturer,
    required this.memorySize,
    required this.driverVersion,
    required this.temperature,
    required this.usage,
  });

  @override
  String toString() {
    return 'GpuInfo{model: $model, manufacturer: $manufacturer, memorySize: $memorySize}';
  }
}

// 缃戠粶閫傞厤鍣ㄤ俊鎭?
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

// 鎿嶄綔绯荤粺淇℃伅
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

// 宸插畨瑁呯▼搴忎俊鎭?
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

// 绯荤粺鏈嶅姟淇℃伅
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

// 绯荤粺鐩戞帶鏁版嵁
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

// 缃戠粶閫熷害淇℃伅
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

// 娓╁害淇℃伅
class TemperatureInfo {
  final double cpuTemperature;
  final double gpuTemperature;
  final double motherboardTemperature;
  final double hddTemperature;

  TemperatureInfo({
    required this.cpuTemperature,
    required this.gpuTemperature,
    required this.motherboardTemperature,
    required this.hddTemperature,
  });

  @override
  String toString() {
    return 'TemperatureInfo{cpuTemperature: $cpuTemperature, gpuTemperature: $gpuTemperature, motherboardTemperature: $motherboardTemperature}';
  }
}

// 绯荤粺鍋ュ悍鐘舵€?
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

