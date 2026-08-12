// lib/modules/system_info_queries.dart v1.6.3
// 系统信息各类数据的命令查询与解析函数（从 system_info_monitor.dart 抽离）。
import 'dart:async';
import '../models/system_info.dart';
import '../utils/command_executor.dart';
import 'system_info_parts.dart';

typedef _Log = Future<void> Function(String message, String location);

// 获取系统概览信息
Future<SystemOverview> fetchSystemOverview(LogManagerErrorSink logError) async {
  try {
    final osInfo = await fetchOsInfo(logError);
    final uptimeResult =
        await CommandExecutor.run('systeminfo', [], runInShell: false);
    final uptimeOutput = uptimeResult.stdout.toString();
    String uptime = '0h 0m';
    final uptimeRegex = RegExp(
        r'System Up Time:\s+([\d]+) Days,\s+([\d]+) Hours,\s+([\d]+) Minutes,\s+([\d]+) Seconds');
    final uptimeMatch = uptimeRegex.firstMatch(uptimeOutput);
    if (uptimeMatch != null) {
      final days = int.parse(uptimeMatch.group(1)!);
      final hours = int.parse(uptimeMatch.group(2)!);
      final minutes = int.parse(uptimeMatch.group(3)!);
      final totalHours = days * 24 + hours;
      uptime = '$totalHours h $minutes m';
    }
    final computerNameResult =
        await CommandExecutor.run('hostname', [], runInShell: false);
    final computerName = computerNameResult.stdout.toString().trim();
    final usernameResult = await CommandExecutor.run('whoami', [], runInShell: false);
    final username = usernameResult.stdout.toString().trim().split('\\').last;
    final batteryResult = await CommandExecutor.run(
        'wmic', ['path', 'Win32_Battery', 'get', 'DeviceID', '/format:list'],
        runInShell: false);
    final isLaptop = batteryResult.stdout.toString().contains('DeviceID');
    return SystemOverview(
      osName: osInfo.name,
      osVersion: osInfo.version,
      architecture: osInfo.architecture,
      uptime: uptime,
      computerName: computerName,
      currentUser: username,
      buildNumber: osInfo.buildNumber,
      isLaptop: isLaptop,
    );
  } catch (e, stackTrace) {
    await logError('Failed to get system overview: $e', 'SystemInfoMonitor');
    return SystemOverview(
      osName: 'Windows',
      osVersion: 'Unknown',
      architecture: 'x64',
      uptime: '0h 0m',
      computerName: 'Unknown',
      currentUser: 'Unknown',
      buildNumber: 'Unknown',
      isLaptop: false,
    );
  }
}

// 获取CPU信息
Future<CpuInfo> fetchCpuInfo(LogManagerErrorSink logError) async {
  try {
    final cpuResult = await CommandExecutor.run(
        'wmic',
        [
          'cpu',
          'get',
          'Name,Manufacturer,NumberOfCores,NumberOfLogicalProcessors,MaxClockSpeed,L2CacheSize',
          '/format:list'
        ],
        runInShell: false);
    final cpuOutput = cpuResult.stdout.toString();
    final cpuInfo = parseWmiList(cpuOutput);
    final cpuTemperature = await fetchCpuTemperature(logError);
    return CpuInfo(
      model: cpuInfo['Name'] ?? 'Unknown',
      manufacturer: cpuInfo['Manufacturer'] ?? 'Unknown',
      cores: int.tryParse(cpuInfo['NumberOfCores'] ?? '0') ?? 0,
      threads: int.tryParse(cpuInfo['NumberOfLogicalProcessors'] ?? '0') ?? 0,
      baseFrequency: (int.tryParse(cpuInfo['MaxClockSpeed'] ?? '0') ?? 0).toDouble(),
      maxFrequency: (int.tryParse(cpuInfo['MaxClockSpeed'] ?? '0') ?? 0).toDouble(),
      cacheSize: int.tryParse(cpuInfo['L2CacheSize'] ?? '0') ?? 0,
      temperature: cpuTemperature,
    );
  } catch (e, stackTrace) {
    await logError('Failed to get CPU info: $e', 'SystemInfoMonitor');
    return CpuInfo(
      model: 'Unknown',
      manufacturer: 'Unknown',
      cores: 0,
      threads: 0,
      baseFrequency: 0.0,
      maxFrequency: 0.0,
      cacheSize: 0,
      temperature: 0.0,
    );
  }
}

// 获取内存信息
Future<MemoryInfo> fetchMemoryInfo(LogManagerErrorSink logError) async {
  try {
    final memResult = await CommandExecutor.run(
        'wmic',
        [
          'OS',
          'get',
          'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',
          '/format:list'
        ],
        runInShell: false);
    final memInfo = parseWmiList(memResult.stdout.toString());
    final totalMemory = int.tryParse(memInfo['TotalVisibleMemorySize'] ?? '0') ?? 0 * 1024;
    final availableMemory = int.tryParse(memInfo['FreePhysicalMemory'] ?? '0') ?? 0 * 1024;
    final virtualMemoryTotal = int.tryParse(memInfo['TotalVirtualMemorySize'] ?? '0') ?? 0 * 1024;
    final virtualMemoryAvailable = int.tryParse(memInfo['FreeVirtualMemory'] ?? '0') ?? 0 * 1024;
    final memDeviceResult = await CommandExecutor.run(
        'wmic', ['memorychip', 'get', 'MemoryType,Speed', '/format:list'],
        runInShell: false);
    final memDeviceOutput = memDeviceResult.stdout.toString();
    final memDeviceInfo = <String, String>{};
    int modulesCount = 0;
    for (final line in memDeviceOutput.split('\n')) {
      final parts = line.split('=');
      if (parts.length == 2) {
        memDeviceInfo[parts[0].trim()] = parts[1].trim();
        if (parts[0].trim() == 'Speed') modulesCount++;
      }
    }
    final memoryType = getMemoryTypeString(int.tryParse(memDeviceInfo['MemoryType'] ?? '0') ?? 0);
    final frequency = int.tryParse(memDeviceInfo['Speed'] ?? '0') ?? 0;
    return MemoryInfo(
      totalMemory: totalMemory,
      availableMemory: availableMemory,
      memoryType: memoryType,
      frequency: frequency,
      modulesCount: modulesCount,
      virtualMemoryTotal: virtualMemoryTotal,
      virtualMemoryAvailable: virtualMemoryAvailable,
    );
  } catch (e, stackTrace) {
    await logError('Failed to get memory info: $e', 'SystemInfoMonitor');
    return MemoryInfo(
      totalMemory: 0,
      availableMemory: 0,
      memoryType: 'Unknown',
      frequency: 0,
      modulesCount: 0,
      virtualMemoryTotal: 0,
      virtualMemoryAvailable: 0,
    );
  }
}

// 获取磁盘信息列表
Future<List<SystemDiskInfo>> fetchDisksInfo(LogManagerErrorSink logError) async {
  try {
    final disks = <SystemDiskInfo>[];
    final logicalDiskResult = await CommandExecutor.run(
        'wmic',
        [
          'logicaldisk',
          'get',
          'DeviceID,VolumeName,FileSystem,Size,FreeSpace',
          '/format:list'
        ],
        runInShell: false);
    final logicalDiskOutput = logicalDiskResult.stdout.toString();
    final diskLines = logicalDiskOutput.split('\n');
    Map<String, String>? currentDisk;
    for (final line in diskLines) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentDisk != null && currentDisk.containsKey('DeviceID')) {
          final diskDriveResult = await CommandExecutor.run(
              'wmic',
              ['diskdrive', 'get', 'Model,Manufacturer,InterfaceType', '/format:list'],
              runInShell: false);
          final diskDriveOutput = diskDriveResult.stdout.toString();
          final diskDriveInfo = parseWmiList(diskDriveOutput);
          final driveLetter = currentDisk['DeviceID']!;
          final name = currentDisk['VolumeName'] ?? '';
          final fileSystem = currentDisk['FileSystem'] ?? '';
          final totalSize = int.tryParse(currentDisk['Size'] ?? '0') ?? 0;
          final freeSize = int.tryParse(currentDisk['FreeSpace'] ?? '0') ?? 0;
          final usedSize = totalSize - freeSize;
          if (totalSize > 0) {
            disks.add(SystemDiskInfo(
              driveLetter: driveLetter,
              name: name,
              fileSystem: fileSystem,
              totalSize: totalSize,
              usedSize: usedSize,
              freeSize: freeSize,
              model: diskDriveInfo['Model'] ?? 'Unknown',
              manufacturer: diskDriveInfo['Manufacturer'] ?? 'Unknown',
              interfaceType: diskDriveInfo['InterfaceType'] ?? 'Unknown',
            ));
          }
        }
        currentDisk = null;
      } else {
        currentDisk = <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentDisk[parts[0]] = parts[1];
      }
    }
    return disks;
  } catch (e, stackTrace) {
    await logError('获取磁盘信息失败: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取主板信息
Future<MotherboardInfo> fetchMotherboardInfo(LogManagerErrorSink logError) async {
  try {
    final boardResult = await CommandExecutor.run(
        'wmic',
        ['baseboard', 'get', 'Product,Manufacturer,SerialNumber', '/format:list'],
        runInShell: false);
    final boardInfo = parseWmiList(boardResult.stdout.toString());
    final biosResult = await CommandExecutor.run('wmic',
        ['bios', 'get', 'SMBIOSBIOSVersion,ReleaseDate', '/format:list'],
        runInShell: false);
    final biosInfo = parseWmiList(biosResult.stdout.toString());
    final motherboardTemperature = await getComponentTemperature('motherboard', logError);
    return MotherboardInfo(
      model: boardInfo['Product'] ?? 'Unknown',
      manufacturer: boardInfo['Manufacturer'] ?? 'Unknown',
      biosVersion: biosInfo['SMBIOSBIOSVersion'] ?? 'Unknown',
      biosDate: formatWmiDate(biosInfo['ReleaseDate'] ?? ''),
      chipset: 'Unknown',
      temperature: motherboardTemperature,
    );
  } catch (e, stackTrace) {
    await logError('Failed to get motherboard info: $e', 'SystemInfoMonitor');
    return MotherboardInfo(
      model: 'Unknown',
      manufacturer: 'Unknown',
      biosVersion: 'Unknown',
      biosDate: 'Unknown',
      chipset: 'Unknown',
      temperature: 0.0,
    );
  }
}

// 获取显卡信息列表
Future<List<GpuInfo>> fetchGpusInfo(LogManagerErrorSink logError) async {
  try {
    final gpus = <GpuInfo>[];
    final gpuResult = await CommandExecutor.run(
        'wmic',
        ['path', 'Win32_VideoController', 'get', 'Name,AdapterRAM,DriverVersion', '/format:list'],
        runInShell: false);
    final gpuOutput = gpuResult.stdout.toString();
    Map<String, String>? currentGpu;
    for (final line in gpuOutput.split('\n')) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentGpu != null && currentGpu.containsKey('Name')) {
          final model = currentGpu['Name']!;
          final memorySize = int.tryParse(currentGpu['AdapterRAM'] ?? '0') ?? 0;
          final driverVersion = currentGpu['DriverVersion'] ?? 'Unknown';
          final manufacturer = inferGpuManufacturer(model);
          final temperature = await getComponentTemperature('gpu', logError);
          gpus.add(GpuInfo(
            model: model,
            manufacturer: manufacturer,
            memorySize: memorySize,
            driverVersion: driverVersion,
            temperature: temperature,
            usage: 0.0,
          ));
        }
        currentGpu = null;
      } else {
        currentGpu ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentGpu[parts[0]] = parts[1];
      }
    }
    return gpus;
  } catch (e, stackTrace) {
    await logError('Failed to get GPUs info: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取网络适配器信息列表
Future<List<NetworkAdapter>> fetchNetworkAdapters(LogManagerErrorSink logError) async {
  try {
    final adapters = <NetworkAdapter>[];
    final adapterResult = await CommandExecutor.run(
        'wmic',
        ['nic', 'get', 'Name,Manufacturer,NetConnectionID,MACAddress,Speed', '/format:list'],
        runInShell: false);
    final adapterOutput = adapterResult.stdout.toString();
    Map<String, String>? currentAdapter;
    for (final line in adapterOutput.split('\n')) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentAdapter != null && currentAdapter.containsKey('Name')) {
          if (currentAdapter['Name']!.toLowerCase().contains('virtual') ||
              currentAdapter['Name']!.toLowerCase().contains('microsoft')) {
            continue;
          }
          final ipResult = await CommandExecutor.run('ipconfig', ['/all'], runInShell: false);
          final ipOutput = ipResult.stdout.toString();
          final ipAddress = getIpAddressForAdapter(ipOutput, currentAdapter['NetConnectionID'] ?? '');
          adapters.add(NetworkAdapter(
            name: currentAdapter['Name'] ?? 'Unknown',
            manufacturer: currentAdapter['Manufacturer'] ?? 'Unknown',
            interfaceType: 'Ethernet',
            ipAddress: ipAddress,
            macAddress: currentAdapter['MACAddress'] ?? 'Unknown',
            status: currentAdapter['NetConnectionStatus'] ?? 'Unknown',
            speed: int.tryParse(currentAdapter['Speed'] ?? '0') ?? 0,
            driverVersion: 'Unknown',
          ));
        }
        currentAdapter = null;
      } else {
        currentAdapter ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentAdapter[parts[0]] = parts[1];
      }
    }
    return adapters;
  } catch (e, stackTrace) {
    await logError('Failed to get network adapters: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取操作系统信息
Future<OsInfo> fetchOsInfo(LogManagerErrorSink logError) async {
  try {
    final osResult = await CommandExecutor.run(
        'wmic',
        [
          'os',
          'get',
          'Caption,Version,BuildNumber,OSArchitecture,InstallDate,ProductID,SerialNumber',
          '/format:list'
        ],
        runInShell: false);
    final osInfo = parseWmiList(osResult.stdout.toString());
    return OsInfo(
      name: osInfo['Caption'] ?? 'Windows',
      version: osInfo['Version'] ?? 'Unknown',
      buildNumber: osInfo['BuildNumber'] ?? 'Unknown',
      architecture: osInfo['OSArchitecture'] ?? 'x64',
      installDate: formatWmiDate(osInfo['InstallDate'] ?? ''),
      productId: osInfo['ProductID'] ?? 'Unknown',
      serialNumber: osInfo['SerialNumber'] ?? 'Unknown',
    );
  } catch (e, stackTrace) {
    await logError('Failed to get OS info: $e', 'SystemInfoMonitor');
    return OsInfo(
      name: 'Windows',
      version: 'Unknown',
      buildNumber: 'Unknown',
      architecture: 'x64',
      installDate: 'Unknown',
      productId: 'Unknown',
      serialNumber: 'Unknown',
    );
  }
}

// 获取已安装程序列表
Future<List<InstalledProgram>> fetchInstalledPrograms(LogManagerErrorSink logError) async {
  try {
    final programs = <InstalledProgram>[];
    final programResult = await CommandExecutor.run(
        'wmic',
        ['product', 'get', 'Name,Version,Vendor,InstallDate,InstallLocation', '/format:list'],
        runInShell: false);
    final programOutput = programResult.stdout.toString();
    Map<String, String>? currentProgram;
    for (final line in programOutput.split('\n')) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentProgram != null && currentProgram.containsKey('Name')) {
          programs.add(InstalledProgram(
            name: currentProgram['Name'] ?? 'Unknown',
            version: currentProgram['Version'] ?? 'Unknown',
            publisher: currentProgram['Vendor'] ?? 'Unknown',
            installDate: formatWmiDate(currentProgram['InstallDate'] ?? ''),
            installLocation: currentProgram['InstallLocation'] ?? 'Unknown',
            size: 0,
            uninstallString: 'Unknown',
          ));
        }
        currentProgram = null;
      } else {
        currentProgram ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentProgram[parts[0]] = parts[1];
      }
    }
    return programs;
  } catch (e, stackTrace) {
    await logError('Failed to get installed programs: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取系统服务列表
Future<List<SystemService>> fetchSystemServices(LogManagerErrorSink logError) async {
  try {
    final services = <SystemService>[];
    final serviceResult = await CommandExecutor.run(
        'wmic',
        ['service', 'get', 'Name,DisplayName,Description,State,StartMode,PathName', '/format:list'],
        runInShell: false);
    final serviceOutput = serviceResult.stdout.toString();
    Map<String, String>? currentService;
    for (final line in serviceOutput.split('\n')) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentService != null && currentService.containsKey('Name')) {
          services.add(SystemService(
            name: currentService['Name'] ?? 'Unknown',
            displayName: currentService['DisplayName'] ?? 'Unknown',
            description: currentService['Description'] ?? 'Unknown',
            status: currentService['State'] ?? 'Unknown',
            startType: currentService['StartMode'] ?? 'Unknown',
            pathName: currentService['PathName'] ?? 'Unknown',
            serviceType: 'Unknown',
          ));
        }
        currentService = null;
      } else {
        currentService ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentService[parts[0]] = parts[1];
      }
    }
    return services;
  } catch (e, stackTrace) {
    await logError('Failed to get system services: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取CPU使用率
Future<double> fetchCpuUsage(LogManagerErrorSink logError) async {
  try {
    final result = await CommandExecutor.run(
        'wmic', ['cpu', 'get', 'LoadPercentage', '/format:list'],
        runInShell: false);
    final output = result.stdout.toString();
    for (final line in output.split('\n')) {
      if (line.startsWith('LoadPercentage')) {
        final parts = line.split('=');
        if (parts.length == 2) return double.tryParse(parts[1].trim()) ?? 0.0;
      }
    }
    return 0.0;
  } catch (e, stackTrace) {
    await logError('Failed to get CPU usage: $e', 'SystemInfoMonitor');
    return 0.0;
  }
}

// 获取内存使用率
Future<double> fetchMemoryUsage(LogManagerErrorSink logError) async {
  try {
    final result = await CommandExecutor.run(
        'wmic',
        ['OS', 'get', 'TotalVisibleMemorySize,FreePhysicalMemory', '/format:list'],
        runInShell: false);
    final output = result.stdout.toString();
    final memInfo = <String, int>{};
    for (final line in output.split('\n')) {
      final parts = line.split('=');
      if (parts.length == 2) memInfo[parts[0].trim()] = (int.tryParse(parts[1].trim()) ?? 0);
    }
    final totalMemory = (memInfo['TotalVisibleMemorySize'] ?? 0);
    final freeMemory = (memInfo['FreePhysicalMemory'] ?? 0);
    if (totalMemory > 0) {
      final usedMemory = totalMemory - freeMemory;
      return (usedMemory / totalMemory) * 100;
    }
    return 0.0;
  } catch (e, stackTrace) {
    await logError('Failed to get memory usage: $e', 'SystemInfoMonitor');
    return 0.0;
  }
}

// 获取磁盘使用率
Future<Map<String, double>> fetchDiskUsage(LogManagerErrorSink logError) async {
  try {
    final diskUsage = <String, double>{};
    final result = await CommandExecutor.run('wmic',
        ['logicaldisk', 'get', 'DeviceID,Size,FreeSpace', '/format:csv'],
        runInShell: false);
    final output = result.stdout.toString();
    final lines = output.split('\n');
    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      final parts = line.split(',');
      if (parts.length >= 4) {
        final deviceId = parts[1].trim();
        final totalSize = int.tryParse(parts[2].trim()) ?? 0;
        final freeSize = int.tryParse(parts[3].trim()) ?? 0;
        if (deviceId.isEmpty || deviceId == 'DeviceID') continue;
        if (totalSize > 0) {
          final usedSize = totalSize - freeSize;
          diskUsage[deviceId] = ((usedSize / totalSize) * 100).clamp(0, 100).toDouble();
        }
      }
    }
    return diskUsage;
  } catch (e, stackTrace) {
    await logError('Failed to get disk usage: $e', 'SystemInfoMonitor');
    return {};
  }
}

// 获取网络速度（简化实现）
Future<NetworkSpeed> fetchNetworkSpeed(LogManagerErrorSink logError) async {
  try {
    return NetworkSpeed(uploadSpeed: 0, downloadSpeed: 0, uploadTotal: 0, downloadTotal: 0);
  } catch (e, stackTrace) {
    await logError('Failed to get network speed: $e', 'SystemInfoMonitor');
    return NetworkSpeed(uploadSpeed: 0, downloadSpeed: 0, uploadTotal: 0, downloadTotal: 0);
  }
}

// 获取CPU温度
Future<double> fetchCpuTemperature(LogManagerErrorSink logError) async {
  try {
    final tempResult = await CommandExecutor.run(
        'wmic',
        ['path', 'Win32_TemperatureProbe', 'get', 'CurrentReading', '/format:list'],
        runInShell: false);
    final tempOutput = tempResult.stdout.toString();
    for (final line in tempOutput.split('\n')) {
      if (line.startsWith('CurrentReading')) {
        final temp = int.tryParse(line.split('=')[1].trim()) ?? 0;
        return temp / 10.0;
      }
    }
    final acpiResult = await CommandExecutor.run(
        'wmic',
        ['path', 'MSAcpi_ThermalZoneTemperature', 'get', 'CurrentTemperature', '/format:list'],
        runInShell: false);
    final acpiOutput = acpiResult.stdout.toString();
    for (final line in acpiOutput.split('\n')) {
      if (line.startsWith('CurrentTemperature')) {
        final temp = int.tryParse(line.split('=')[1].trim()) ?? 0;
        return temp / 10.0 - 273.15;
      }
    }
    return 0.0;
  } catch (e, stackTrace) {
    await logError('Failed to get CPU temperature: $e', 'SystemInfoMonitor');
    return 0.0;
  }
}
