// 系统信息监控模块

// 文件版本: 1.0.13

// 更新日期: 2025-12-18

// 作者: Sut

// 功能: 实时监控和展示Windows系统的详细信息

import 'dart:async';

import 'dart:io';

import '../models/system_info.dart';

import '../modules/log_manager.dart';



// 系统信息监控服务类

// 实现了单例模式，提供系统信息的获取和监控功能

class SystemInfoMonitor {

  static final SystemInfoMonitor _instance = SystemInfoMonitor._internal();

  final LogManager _logManager = LogManager();

  // 工厂构造函数，返回单例实例

  factory SystemInfoMonitor() {

    return _instance;

  }

  // 私有构造函数

  SystemInfoMonitor._internal();

  // 监控定时器

  Timer? _monitorTimer;

  static const int _defaultMonitorInterval = 1000;

  int _monitorInterval = _defaultMonitorInterval;

  // 监控数据流

  final StreamController<SystemMonitorData> _monitorDataStream =

      StreamController<SystemMonitorData>.broadcast();

  // 初始化系统信息监控

  Future<void> initialize(

      {int monitorInterval = _defaultMonitorInterval}) async {

    await _logManager.logInfo(

        'Initializing system info monitor...', 'SystemInfoMonitor');

    _monitorInterval = monitorInterval;

    // 开始监控

    _startMonitoring();

    await _logManager.logInfo(

        'System info monitor initialized successfully', 'SystemInfoMonitor');

  }



  // 开始监控系统信息

  void _startMonitoring() {

    _monitorTimer?.cancel();

    _monitorTimer =

        Timer.periodic(Duration(milliseconds: _monitorInterval), (timer) {

      _updateMonitorData();

    });

    // 初始更新

    _updateMonitorData();

  }



  // 更新监控数据

  Future<void> _updateMonitorData() async {

    try {

      // 获取各项监控数据

      final cpuUsage = await getCpuUsage();

      final memoryUsage = await getMemoryUsage();

      final diskUsage = await getDiskUsage();

      final networkSpeed = await getNetworkSpeed();

      final cpuTemperature = await getCpuTemperature();

      // 创建监控数据对象

      final monitorData = SystemMonitorData(

        cpuUsage: cpuUsage,

        memoryUsage: memoryUsage,

        diskUsage: diskUsage,

        networkSpeed: networkSpeed,

        cpuTemperature: cpuTemperature,

        timestamp: DateTime.now(),

      );

      // 发送监控数据

      _monitorDataStream.add(monitorData);

    } catch (e) {

      await _logManager.logError(

          'Failed to update monitor data: $e', 'SystemInfoMonitor');

    }

  }



  // 获取系统概览信息

  Future<SystemOverview> getSystemOverview() async {

    try {

      // 获取操作系统信息

      final osInfo = await getOsInfo();

      // 获取系统运行时间

      final uptimeResult =

          await Process.run('systeminfo', [], runInShell: true);

      final uptimeOutput = uptimeResult.stdout.toString();

      String uptime = '0h 0m';

      final uptimeRegex = RegExp(

          r'System Up Time:\s+(\d+) Days,\s+(\d+) Hours,\s+(\d+) Minutes,\s+(\d+) Seconds');

      final uptimeMatch = uptimeRegex.firstMatch(uptimeOutput);

      if (uptimeMatch != null) {

        final days = int.parse(uptimeMatch.group(1)!);

        final hours = int.parse(uptimeMatch.group(2)!);

        final minutes = int.parse(uptimeMatch.group(3)!);

        final totalHours = days * 24 + hours;

        uptime = '$totalHours h $minutes m';

      }

      // 获取计算机名

      final computerNameResult =

          await Process.run('hostname', [], runInShell: true);

      final computerName = computerNameResult.stdout.toString().trim();

      // 获取当前用户

      final usernameResult = await Process.run('whoami', [], runInShell: true);

      final username = usernameResult.stdout.toString().trim().split('\\').last;

      // 检查是否为笔记本电脑

      final batteryResult = await Process.run(

          'wmic', ['path', 'Win32_Battery', 'get', 'DeviceID', '/format:list'],

          runInShell: true);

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

    } catch (e) {

      await _logManager.logError(

          'Failed to get system overview: $e', 'SystemInfoMonitor');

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

  Future<CpuInfo> getCpuInfo() async {

    try {

      // 获取CPU基本信息

      final cpuResult = await Process.run(

          'wmic',

          [

            'cpu',

            'get',

            'Name,Manufacturer,NumberOfCores,NumberOfLogicalProcessors,MaxClockSpeed,L2CacheSize',

            '/format:list'

          ],

          runInShell: true);

      final cpuOutput = cpuResult.stdout.toString();

      final cpuInfo = <String, String>{};

      for (final line in cpuOutput.split('\n')) {

        final parts = line.split('=');

        if (parts.length == 2) {

          cpuInfo[parts[0].trim()] = parts[1].trim();

        }

      }

      // 获取CPU温度

      final cpuTemperature = await getCpuTemperature();

      return CpuInfo(

        model: cpuInfo['Name'] ?? 'Unknown',

        manufacturer: cpuInfo['Manufacturer'] ?? 'Unknown',

        cores: int.tryParse(cpuInfo['NumberOfCores'] ?? '0') ?? 0,

        threads: int.tryParse(cpuInfo['NumberOfLogicalProcessors'] ?? '0') ?? 0,

        baseFrequency:

            (int.tryParse(cpuInfo['MaxClockSpeed'] ?? '0') ?? 0).toDouble(),

        maxFrequency:

            (int.tryParse(cpuInfo['MaxClockSpeed'] ?? '0') ?? 0).toDouble(),

        cacheSize: int.tryParse(cpuInfo['L2CacheSize'] ?? '0') ?? 0,

        temperature: cpuTemperature,

      );

    } catch (e) {

      await _logManager.logError(

          'Failed to get CPU info: $e', 'SystemInfoMonitor');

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

  Future<MemoryInfo> getMemoryInfo() async {

    try {

      // 获取内存信息

      final memResult = await Process.run(

          'wmic',

          [

            'OS',

            'get',

            'TotalVisibleMemorySize,FreePhysicalMemory,TotalVirtualMemorySize,FreeVirtualMemory',

            '/format:list'

          ],

          runInShell: true);

      final memOutput = memResult.stdout.toString();

      final memInfo = <String, String>{};

      for (final line in memOutput.split('\n')) {

        final parts = line.split('=');

        if (parts.length == 2) {

          memInfo[parts[0].trim()] = parts[1].trim();

        }

      }

      // 转换为字节单位

      final totalMemory =

          int.tryParse(memInfo['TotalVisibleMemorySize'] ?? '0') ?? 0 * 1024;

      final availableMemory =

          int.tryParse(memInfo['FreePhysicalMemory'] ?? '0') ?? 0 * 1024;

      final virtualMemoryTotal =

          int.tryParse(memInfo['TotalVirtualMemorySize'] ?? '0') ?? 0 * 1024;

      final virtualMemoryAvailable =

          int.tryParse(memInfo['FreeVirtualMemory'] ?? '0') ?? 0 * 1024;

      // 获取内存类型和频率

      final memDeviceResult = await Process.run(

          'wmic', ['memorychip', 'get', 'MemoryType,Speed', '/format:list'],

          runInShell: true);

      final memDeviceOutput = memDeviceResult.stdout.toString();

      final memDeviceInfo = <String, String>{};

      int modulesCount = 0;

      for (final line in memDeviceOutput.split('\n')) {

        final parts = line.split('=');

        if (parts.length == 2) {

          memDeviceInfo[parts[0].trim()] = parts[1].trim();

          if (parts[0].trim() == 'Speed') {

            modulesCount++;

          }

        }

      }

      final memoryType = _getMemoryTypeString(

          int.tryParse(memDeviceInfo['MemoryType'] ?? '0') ?? 0);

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

    } catch (e) {

      await _logManager.logError(

          'Failed to get memory info: $e', 'SystemInfoMonitor');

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

  Future<List<SystemDiskInfo>> getDisksInfo() async {

    try {

      final disks = <SystemDiskInfo>[];

      // 获取逻辑磁盘信息

      final logicalDiskResult = await Process.run(

          'wmic',

          [

            'logicaldisk',

            'get',

            'DeviceID,VolumeName,FileSystem,Size,FreeSpace',

            '/format:list'

          ],

          runInShell: true);

      final logicalDiskOutput = logicalDiskResult.stdout.toString();

      // 解析逻辑磁盘信息

      final diskLines = logicalDiskOutput.split('\n');

      Map<String, String>? currentDisk;

      for (final line in diskLines) {

        final trimmedLine = line.trim();

        if (trimmedLine.isEmpty) {

          if (currentDisk != null && currentDisk.containsKey('DeviceID')) {

            // 获取物理磁盘信息

            final diskDriveResult = await Process.run(

                'wmic',

                [

                  'diskdrive',

                  'get',

                  'Model,Manufacturer,InterfaceType',

                  '/format:list'

                ],

                runInShell: true);

            final diskDriveOutput = diskDriveResult.stdout.toString();

            final diskDriveInfo = <String, String>{};

            for (final driveLine in diskDriveOutput.split('\n')) {

              final driveParts = driveLine.split('=');

              if (driveParts.length == 2) {

                diskDriveInfo[driveParts[0].trim()] = driveParts[1].trim();

              }

            }

            // 处理当前磁盘信息

            final driveLetter = currentDisk['DeviceID']!;

            final name = currentDisk['VolumeName'] ?? '';

            final fileSystem = currentDisk['FileSystem'] ?? '';

            // 解析磁盘容量信息

            final totalSizeStr = currentDisk['Size'] ?? '0';

            final freeSpaceStr = currentDisk['FreeSpace'] ?? '0';

            final totalSize = int.tryParse(totalSizeStr) ?? 0;

            final freeSize = int.tryParse(freeSpaceStr) ?? 0;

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

          if (parts.length == 2) {

            currentDisk[parts[0]] = parts[1];

          }

        }

      }

      return disks;

    } catch (e) {

      await _logManager.logError('获取磁盘信息失败: $e', 'SystemInfoMonitor');

      return [];

    }

  }



  // 获取主板信息

  Future<MotherboardInfo> getMotherboardInfo() async {

    try {

      // 获取主板信息

      final boardResult = await Process.run(

          'wmic',

          [

            'baseboard',

            'get',

            'Product,Manufacturer,SerialNumber',

            '/format:list'

          ],

          runInShell: true);

      final boardOutput = boardResult.stdout.toString();

      final boardInfo = <String, String>{};

      for (final line in boardOutput.split('\n')) {

        final parts = line.split('=');

        if (parts.length == 2) {

          boardInfo[parts[0].trim()] = parts[1].trim();

        }

      }

      // 获取BIOS信息

      final biosResult = await Process.run('wmic',

          ['bios', 'get', 'SMBIOSBIOSVersion,ReleaseDate', '/format:list'],

          runInShell: true);

      final biosOutput = biosResult.stdout.toString();

      final biosInfo = <String, String>{};

      for (final line in biosOutput.split('\n')) {

        final parts = line.split('=');

        if (parts.length == 2) {

          biosInfo[parts[0].trim()] = parts[1].trim();

        }

      }

      // 获取主板温度（如果可用）

      final motherboardTemperature =

          await _getComponentTemperature('motherboard');

      return MotherboardInfo(

        model: boardInfo['Product'] ?? 'Unknown',

        manufacturer: boardInfo['Manufacturer'] ?? 'Unknown',

        biosVersion: biosInfo['SMBIOSBIOSVersion'] ?? 'Unknown',

        biosDate: biosInfo['ReleaseDate'] ?? 'Unknown',

        chipset: 'Unknown', // 需要外部命令获取

        temperature: motherboardTemperature,

      );

    } catch (e) {

      await _logManager.logError(

          'Failed to get motherboard info: $e', 'SystemInfoMonitor');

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

  Future<List<GpuInfo>> getGpusInfo() async {

    try {

      final gpus = <GpuInfo>[];

      // 获取显卡信息

      final gpuResult = await Process.run(

          'wmic',

          [

            'path',

            'Win32_VideoController',

            'get',

            'Name,AdapterRAM,DriverVersion',

            '/format:list'

          ],

          runInShell: true);

      final gpuOutput = gpuResult.stdout.toString();

      Map<String, String>? currentGpu = null;

      for (final line in gpuOutput.split('\n')) {

        final trimmedLine = line.trim();

        if (trimmedLine.isEmpty) {

          if (currentGpu != null && currentGpu.containsKey('Name')) {

            // 处理当前显卡信息

            final model = currentGpu['Name']!;

            final memorySize =

                int.tryParse(currentGpu['AdapterRAM'] ?? '0') ?? 0;

            final driverVersion = currentGpu['DriverVersion'] ?? 'Unknown';

            // 解析厂商

            String manufacturer = 'Unknown';

            if (model.toLowerCase().contains('nvidia')) {

              manufacturer = 'NVIDIA';

            } else if (model.toLowerCase().contains('amd')) {

              manufacturer = 'AMD';

            } else if (model.toLowerCase().contains('intel')) {

              manufacturer = 'Intel';

            }

            // 获取显卡温度（如果可用）

            final temperature = await _getComponentTemperature('gpu');

            gpus.add(GpuInfo(

              model: model,

              manufacturer: manufacturer,

              memorySize: memorySize,

              driverVersion: driverVersion,

              temperature: temperature,

              usage: 0.0, // 需要外部命令获取

            ));

          }

          currentGpu = null;

        } else {

          if (currentGpu == null) {

            currentGpu = <String, String>{};

          }

          final parts = trimmedLine.split('=');

          if (parts.length == 2) {

            currentGpu[parts[0]] = parts[1];

          }

        }

      }

      return gpus;

    } catch (e) {

      await _logManager.logError(

          'Failed to get GPUs info: $e', 'SystemInfoMonitor');

      return [];

    }

  }



  // 获取网络适配器信息列表

  Future<List<NetworkAdapter>> getNetworkAdapters() async {

    try {

      final adapters = <NetworkAdapter>[];

      // 获取网络适配器信息

      final adapterResult = await Process.run(

          'wmic',

          [

            'nic',

            'get',

            'Name,Manufacturer,NetConnectionID,MACAddress,Speed',

            '/format:list'

          ],

          runInShell: true);

      final adapterOutput = adapterResult.stdout.toString();

      Map<String, String>? currentAdapter = null;

      for (final line in adapterOutput.split('\n')) {

        final trimmedLine = line.trim();

        if (trimmedLine.isEmpty) {

          if (currentAdapter != null && currentAdapter.containsKey('Name')) {

            // 跳过虚拟适配器

            if (currentAdapter['Name']!.toLowerCase().contains('virtual') ||

                currentAdapter['Name']!.toLowerCase().contains('microsoft')) {

              continue;

            }

            // 获取IP地址

            final ipResult =

                await Process.run('ipconfig', ['/all'], runInShell: true);

            final ipOutput = ipResult.stdout.toString();

            final ipAddress = _getIpAddressForAdapter(

                ipOutput, currentAdapter['NetConnectionID'] ?? '');

            // 处理当前适配器信息

            adapters.add(NetworkAdapter(

              name: currentAdapter['Name'] ?? 'Unknown',

              manufacturer: currentAdapter['Manufacturer'] ?? 'Unknown',

              interfaceType: 'Ethernet', // 需要外部命令获取

              ipAddress: ipAddress,

              macAddress: currentAdapter['MACAddress'] ?? 'Unknown',

              status: currentAdapter['NetConnectionStatus'] ?? 'Unknown',

              speed: int.tryParse(currentAdapter['Speed'] ?? '0') ?? 0,

              driverVersion: 'Unknown', // 需要外部命令获取

            ));

          }

          currentAdapter = null;

        } else {

          if (currentAdapter == null) {

            currentAdapter = <String, String>{};

          }

          final parts = trimmedLine.split('=');

          if (parts.length == 2) {

            currentAdapter[parts[0]] = parts[1];

          }

        }

      }

      return adapters;

    } catch (e) {

      await _logManager.logError(

          'Failed to get network adapters: $e', 'SystemInfoMonitor');

      return [];

    }

  }



  // 获取操作系统信息

  Future<OsInfo> getOsInfo() async {

    try {

      // 获取操作系统信息

      final osResult = await Process.run(

          'wmic',

          [

            'os',

            'get',

            'Caption,Version,BuildNumber,OSArchitecture,InstallDate,ProductID,SerialNumber',

            '/format:list'

          ],

          runInShell: true);

      final osOutput = osResult.stdout.toString();

      final osInfo = <String, String>{};

      for (final line in osOutput.split('\n')) {

        final parts = line.split('=');

        if (parts.length == 2) {

          osInfo[parts[0].trim()] = parts[1].trim();

        }

      }

      return OsInfo(

        name: osInfo['Caption'] ?? 'Windows',

        version: osInfo['Version'] ?? 'Unknown',

        buildNumber: osInfo['BuildNumber'] ?? 'Unknown',

        architecture: osInfo['OSArchitecture'] ?? 'x64',

        installDate: _formatWmiDate(osInfo['InstallDate'] ?? ''),

        productId: osInfo['ProductID'] ?? 'Unknown',

        serialNumber: osInfo['SerialNumber'] ?? 'Unknown',

      );

    } catch (e) {

      await _logManager.logError(

          'Failed to get OS info: $e', 'SystemInfoMonitor');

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

  Future<List<InstalledProgram>> getInstalledPrograms() async {

    try {

      final programs = <InstalledProgram>[];

      // 获取已安装程序信息

      final programResult = await Process.run(

          'wmic',

          [

            'product',

            'get',

            'Name,Version,Vendor,InstallDate,InstallLocation',

            '/format:list'

          ],

          runInShell: true);

      final programOutput = programResult.stdout.toString();

      Map<String, String>? currentProgram = null;

      for (final line in programOutput.split('\n')) {

        final trimmedLine = line.trim();

        if (trimmedLine.isEmpty) {

          if (currentProgram != null && currentProgram.containsKey('Name')) {

            // 处理当前程序信息

            programs.add(InstalledProgram(

              name: currentProgram['Name'] ?? 'Unknown',

              version: currentProgram['Version'] ?? 'Unknown',

              publisher: currentProgram['Vendor'] ?? 'Unknown',

              installDate: _formatWmiDate(currentProgram['InstallDate'] ?? ''),

              installLocation: currentProgram['InstallLocation'] ?? 'Unknown',

              size: 0, // 需要外部命令获取

              uninstallString: 'Unknown', // 需要外部命令获取

            ));

          }

          currentProgram = null;

        } else {

          if (currentProgram == null) {

            currentProgram = <String, String>{};

          }

          final parts = trimmedLine.split('=');

          if (parts.length == 2) {

            currentProgram[parts[0]] = parts[1];

          }

        }

      }

      return programs;

    } catch (e) {

      await _logManager.logError(

          'Failed to get installed programs: $e', 'SystemInfoMonitor');

      return [];

    }

  }



  // 获取系统服务列表

  Future<List<SystemService>> getSystemServices() async {

    try {

      final services = <SystemService>[];

      // 获取系统服务信息

      final serviceResult = await Process.run(

          'wmic',

          [

            'service',

            'get',

            'Name,DisplayName,Description,State,StartMode,PathName',

            '/format:list'

          ],

          runInShell: true);

      final serviceOutput = serviceResult.stdout.toString();

      Map<String, String>? currentService = null;

      for (final line in serviceOutput.split('\n')) {

        final trimmedLine = line.trim();

        if (trimmedLine.isEmpty) {

          if (currentService != null && currentService.containsKey('Name')) {

            // 处理当前服务信息

            services.add(SystemService(

              name: currentService['Name'] ?? 'Unknown',

              displayName: currentService['DisplayName'] ?? 'Unknown',

              description: currentService['Description'] ?? 'Unknown',

              status: currentService['State'] ?? 'Unknown',

              startType: currentService['StartMode'] ?? 'Unknown',

              pathName: currentService['PathName'] ?? 'Unknown',

              serviceType: 'Unknown', // 需要外部命令获取

            ));

          }

          currentService = null;

        } else {

          if (currentService == null) {

            currentService = <String, String>{};

          }

          final parts = trimmedLine.split('=');

          if (parts.length == 2) {

            currentService[parts[0]] = parts[1];

          }

        }

      }

      return services;

    } catch (e) {

      await _logManager.logError(

          'Failed to get system services: $e', 'SystemInfoMonitor');

      return [];

    }

  }



  // 获取CPU使用率

  Future<double> getCpuUsage() async {

    try {

      // 使用wmic获取CPU使用率

      final result = await Process.run(

          'wmic', ['cpu', 'get', 'LoadPercentage', '/format:list'],

          runInShell: true);

      final output = result.stdout.toString();

      for (final line in output.split('\n')) {

        if (line.startsWith('LoadPercentage')) {

          final parts = line.split('=');

          if (parts.length == 2) {

            return double.tryParse(parts[1].trim()) ?? 0.0;

          }

        }

      }

      return 0.0;

    } catch (e) {

      await _logManager.logError(

          'Failed to get CPU usage: $e', 'SystemInfoMonitor');

      return 0.0;

    }

  }



  // 获取内存使用率

  Future<double> getMemoryUsage() async {

    try {

      // 使用wmic获取内存使用率

      final result = await Process.run(

          'wmic',

          [

            'OS',

            'get',

            'TotalVisibleMemorySize,FreePhysicalMemory',

            '/format:list'

          ],

          runInShell: true);

      final output = result.stdout.toString();

      final memInfo = <String, int>{};

      for (final line in output.split('\n')) {

        final parts = line.split('=');

        if (parts.length == 2) {

          memInfo[parts[0].trim()] = (int.tryParse(parts[1].trim()) ?? 0);

        }

      }

      final totalMemory = (memInfo['TotalVisibleMemorySize'] ?? 0);

      final freeMemory = (memInfo['FreePhysicalMemory'] ?? 0);

      if (totalMemory > 0) {

        final usedMemory = totalMemory - freeMemory;

        return (usedMemory / totalMemory) * 100;

      }

      return 0.0;

    } catch (e) {

      await _logManager.logError(

          'Failed to get memory usage: $e', 'SystemInfoMonitor');

      return 0.0;

    }

  }



  // 获取磁盘使用率

  Future<Map<String, double>> getDiskUsage() async {

    try {

      final diskUsage = <String, double>{};

      // 获取逻辑磁盘列表

      final result = await Process.run('wmic',

          ['logicaldisk', 'get', 'DeviceID,Size,FreeSpace', '/format:list'],

          runInShell: true);

      final output = result.stdout.toString();

      String currentDrive = '';

      int totalSize = 0;

      int freeSize = 0;

      for (final line in output.split('\n')) {

        final parts = line.split('=');

        if (parts.length == 2) {

          final key = parts[0].trim();

          final value = parts[1].trim();

          if (key == 'DeviceID') {

            currentDrive = value;

          } else if (key == 'Size') {

            totalSize = (int.tryParse(value) ?? 0);

          } else if (key == 'FreeSpace') {

            freeSize = (int.tryParse(value) ?? 0);

            if (totalSize > 0) {

              final usedSize = totalSize - freeSize;

              final usage = (usedSize / totalSize) * 100;

              diskUsage[currentDrive] = usage;

            }

          }

        }

      }

      return diskUsage;

    } catch (e) {

      await _logManager.logError(

          'Failed to get disk usage: $e', 'SystemInfoMonitor');

      return {};

    }

  }



  // 获取网络速度

  Future<NetworkSpeed> getNetworkSpeed() async {

    try {

      // 这里使用简化实现，实际应用中需要更复杂的算法计算网络速度

      return NetworkSpeed(

        uploadSpeed: 0,

        downloadSpeed: 0,

        uploadTotal: 0,

        downloadTotal: 0,

      );

    } catch (e) {

      await _logManager.logError(

          'Failed to get network speed: $e', 'SystemInfoMonitor');

      return NetworkSpeed(

        uploadSpeed: 0,

        downloadSpeed: 0,

        uploadTotal: 0,

        downloadTotal: 0,

      );

    }

  }



  // 获取CPU温度

  Future<double> getCpuTemperature() async {

    try {

      // 尝试使用Win32_TemperatureProbe获取CPU温度

      final tempResult = await Process.run(

          'wmic',

          [

            'path',

            'Win32_TemperatureProbe',

            'get',

            'CurrentReading',

            '/format:list'

          ],

          runInShell: true);

      final tempOutput = tempResult.stdout.toString();

      for (final line in tempOutput.split('\n')) {

        if (line.startsWith('CurrentReading')) {

          final tempStr = line.split('=')[1].trim();

          final temp = int.tryParse(tempStr) ?? 0;

          // Win32_TemperatureProbe返回的温度单位是0.1摄氏度，需要转换为摄氏度

          return temp / 10.0;

        }

      }

      // 如果使用Win32_TemperatureProbe获取失败，尝试使用MSAcpi_ThermalZoneTemperature

      final acpiResult = await Process.run(

          'wmic',

          [

            'path',

            'MSAcpi_ThermalZoneTemperature',

            'get',

            'CurrentTemperature',

            '/format:list'

          ],

          runInShell: true);

      final acpiOutput = acpiResult.stdout.toString();

      for (final line in acpiOutput.split('\n')) {

        if (line.startsWith('CurrentTemperature')) {

          final tempStr = line.split('=')[1].trim();

          final temp = int.tryParse(tempStr) ?? 0;

          // MSAcpi_ThermalZoneTemperature返回的温度单位是0.1开尔文，需要转换为摄氏度

          return temp / 10.0 - 273.15;

        }

      }

      return 0.0;

    } catch (e) {

      await _logManager.logError(

          'Failed to get CPU temperature: $e', 'SystemInfoMonitor');

      return 0.0;

    }

  }



  // 获取系统健康状态

  Future<SystemHealthStatus> getSystemHealthStatus() async {

    try {

      // 获取各项健康指标

      final cpuUsage = await getCpuUsage();

      final memoryUsage = await getMemoryUsage();

      final diskUsage = await getDiskUsage();

      final cpuTemperature = await getCpuTemperature();

      // 评估各项状态

      final cpuStatus = _evaluateCpuStatus(cpuUsage, cpuTemperature);

      final memoryStatus = _evaluateMemoryStatus(memoryUsage);

      final diskStatus = _evaluateDiskStatus(diskUsage);

      const networkStatus = 'normal'; // 需要外部评估

      // 计算整体健康评分

      final performanceScore = _calculatePerformanceScore(

          cpuUsage, memoryUsage, diskUsage, cpuTemperature);

      // 生成健康建议

      final healthSuggestions =

          _generateHealthSuggestions(cpuStatus, memoryStatus, diskStatus);

      // 确定整体状态

      final overallStatus = _determineOverallStatus(

          [cpuStatus, memoryStatus, diskStatus, networkStatus]);

      return SystemHealthStatus(

        cpuStatus: cpuStatus,

        memoryStatus: memoryStatus,

        diskStatus: diskStatus,

        networkStatus: networkStatus,

        overallStatus: overallStatus,

        performanceScore: performanceScore,

        healthSuggestions: healthSuggestions,

      );

    } catch (e) {

      await _logManager.logError(

          'Failed to get system health status: $e', 'SystemInfoMonitor');

      return SystemHealthStatus(

        cpuStatus: 'normal',

        memoryStatus: 'normal',

        diskStatus: 'normal',

        networkStatus: 'normal',

        overallStatus: 'normal',

        performanceScore: 100,

        healthSuggestions: [],

      );

    }

  }



  // 获取组件温度
  Future<double> _getComponentTemperature(String component) async {
    try {
      switch (component.toLowerCase()) {
        case 'cpu':
          // 直接调用已实现的CPU温度获取方法
          return await getCpuTemperature();
        case 'gpu':
          // 尝试获取GPU温度
          try {
            // 使用nvidia-smi命令获取NVIDIA GPU温度
            final gpuResult = await Process.run(
                'nvidia-smi', ['--query-gpu=temperature.gpu', '--format=csv,noheader,nounits'],
                runInShell: true);
            if (gpuResult.exitCode == 0) {
              final tempStr = gpuResult.stdout.toString().trim();
              return double.tryParse(tempStr) ?? 0.0;
            }
          } catch (e) {
            // 忽略nvidia-smi命令错误
          }
          return 0.0;
        case 'motherboard':
          // 尝试获取主板温度
          try {
            // 使用wmic获取主板温度
            final moboResult = await Process.run(
                'wmic',
                [
                  'path',
                  'Win32_TemperatureProbe',
                  'where',
                  'DeviceID like "%MB%" or DeviceID like "%Motherboard%"',
                  'get',
                  'CurrentReading',
                  '/format:list'
                ],
                runInShell: true);
            final moboOutput = moboResult.stdout.toString();
            for (final line in moboOutput.split('\n')) {
              if (line.startsWith('CurrentReading')) {
                final tempStr = line.split('=')[1].trim();
                final temp = int.tryParse(tempStr) ?? 0;
                return temp / 10.0;
              }
            }
          } catch (e) {
            // 忽略错误
          }
          return 0.0;
        case 'hdd':
          // 尝试获取硬盘温度
          try {
            // 使用wmic获取硬盘温度（简化实现）
            await Process.run(
                'wmic',
                [
                  'path',
                  'Win32_DiskDrive',
                  'get',
                  'DeviceID,Model,Status',
                  '/format:list'
                ],
                runInShell: true);
            // 这里只是示例，实际需要更复杂的实现
          } catch (e) {
            // 忽略错误
          }
          return 0.0;
        default:
          return 0.0;
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get $component temperature: $e', 'SystemInfoMonitor');
      return 0.0;
    }
  }



  // 根据内存类型代码获取内存类型字符串

  String _getMemoryTypeString(int memoryType) {

    final memoryTypeMap = {

      0: 'Unknown',

      1: 'Other',

      2: 'DRAM',

      3: 'Synchronous DRAM',

      4: 'Cache DRAM',

      5: 'EDO',

      6: 'EDRAM',

      7: 'VRAM',

      8: 'SRAM',

      9: 'RAM',

      10: 'ROM',

      11: 'Flash',

      12: 'EEPROM',

      13: 'FEPROM',

      14: 'EPROM',

      15: 'CDRAM',

      16: '3DRAM',

      17: 'SDRAM',

      18: 'SGRAM',

      19: 'RDRAM',

      20: 'DDR',

      21: 'DDR2',

      22: 'DDR2 FB-DIMM',

      24: 'DDR3',

      26: 'DDR4',

      27: 'LPDDR',

      28: 'LPDDR2',

      29: 'LPDDR3',

      30: 'LPDDR4',

    };

    return memoryTypeMap[memoryType] ?? 'Unknown';

  }



  // 从ipconfig输出中获取适配器的IP地址

  String _getIpAddressForAdapter(String ipOutput, String adapterName) {

    if (adapterName.isEmpty) return 'Unknown';

    final lines = ipOutput.split('\n');

    bool foundAdapter = false;

    for (final line in lines) {

      if (line.contains(adapterName)) {

        foundAdapter = true;

      } else if (foundAdapter && line.trim().startsWith('IPv4 Address')) {

        final parts = line.split(':');

        if (parts.length > 1) {

          return parts[1].trim().split('(')[0].trim();

        }

      } else if (foundAdapter && line.trim().startsWith('Ethernet adapter') ||

          line.trim().startsWith('Wireless LAN adapter')) {

        break;

      }

    }

    return 'Unknown';

  }



  // 格式化WMI日期

  String _formatWmiDate(String wmiDate) {

    if (wmiDate.isEmpty || wmiDate.length < 8) return 'Unknown';

    final year = wmiDate.substring(0, 4);

    final month = wmiDate.substring(4, 6);

    final day = wmiDate.substring(6, 8);

    return '$year-$month-$day';

  }



  // 评估CPU状态

  String _evaluateCpuStatus(double usage, double temperature) {

    if (usage > 90 || temperature > 80) {

      return 'high';

    } else if (usage > 70 || temperature > 65) {

      return 'warning';

    } else {

      return 'normal';

    }

  }



  // 评估内存状态

  String _evaluateMemoryStatus(double usage) {

    if (usage > 90) {

      return 'high';

    } else if (usage > 70) {

      return 'warning';

    } else {

      return 'normal';

    }

  }



  // 评估磁盘状态

  String _evaluateDiskStatus(Map<String, double> diskUsage) {

    for (final usage in diskUsage.values) {

      if (usage > 90) {

        return 'high';

      } else if (usage > 70) {

        return 'warning';

      }

    }

    return 'normal';

  }



  // 计算性能评分

  int _calculatePerformanceScore(double cpuUsage, double memoryUsage,

      Map<String, double> diskUsage, double cpuTemperature) {

    // 计算各项评分

    final cpuScore = 100 - cpuUsage;

    final memoryScore = 100 - memoryUsage;

    // 计算磁盘评分

    double diskScore = 100.0;

    for (final usage in diskUsage.values) {

      final driveScore = 100 - usage;

      if (driveScore < diskScore) {

        diskScore = driveScore;

      }

    }

    // 计算温度评分

    double temperatureScore = 100.0;

    if (cpuTemperature > 80) {

      temperatureScore = 0.0;

    } else if (cpuTemperature > 65) {

      temperatureScore = 100 - ((cpuTemperature - 65) / 15) * 100;

    }

    // 计算综合评分

    final totalScore =

        (cpuScore + memoryScore + diskScore + temperatureScore) / 4;

    return totalScore.round();

  }



  // 生成健康建议

  List<String> _generateHealthSuggestions(

      String cpuStatus, String memoryStatus, String diskStatus) {

    final suggestions = <String>[];

    if (cpuStatus == 'high') {

      suggestions.add('CPU使用率过高，建议关闭不需要的程序或考虑升级CPU');

    } else if (cpuStatus == 'warning') {

      suggestions.add('CPU使用率较高，建议关闭不需要的程序');

    }

    if (memoryStatus == 'high') {

      suggestions.add('内存使用率过高，建议关闭不需要的程序或考虑增加内存');

    } else if (memoryStatus == 'warning') {

      suggestions.add('内存使用率较高，建议关闭不需要的程序');

    }

    if (diskStatus == 'high') {

      suggestions.add('磁盘空间不足，建议清理垃圾或考虑更换更大的磁盘');

    } else if (diskStatus == 'warning') {

      suggestions.add('磁盘空间不足，建议清理垃圾');

    }

    return suggestions;

  }



  // 确定整体状态

  String _determineOverallStatus(List<String> statuses) {

    if (statuses.contains('high')) {

      return 'high';

    } else if (statuses.contains('warning')) {

      return 'warning';

    } else {

      return 'normal';

    }

  }



  // 获取监控数据流

  Stream<SystemMonitorData> get monitorDataStream => _monitorDataStream.stream;

  // 设置监控间隔

  Future<void> setMonitorInterval(int milliseconds) async {

    _monitorInterval = milliseconds;

    _startMonitoring();

    await _logManager.logInfo(

        'Monitor interval set to $milliseconds ms', 'SystemInfoMonitor');

  }



  // 停止监控

  Future<void> stopMonitoring() async {

    _monitorTimer?.cancel();

    _monitorTimer = null;

    await _logManager.logInfo(

        'System info monitoring stopped', 'SystemInfoMonitor');

  }



  // 关闭系统信息监控

  Future<void> close() async {

    await _logManager.logInfo(

        'Closing system info monitor...', 'SystemInfoMonitor');

    // 停止监控

    _monitorTimer?.cancel();

    // 关闭数据流

    await _monitorDataStream.close();

    await _logManager.logInfo(

        'System info monitor closed successfully', 'SystemInfoMonitor');

  }

}

