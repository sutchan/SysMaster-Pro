// 绯荤粺淇℃伅鐩戞帶妯″潡
// 鏂囦欢鐗堟湰: 1.0.15
// 鏇存柊鏃ユ湡: 2025-12-28 18:45
// 浣滆€? Sut
// 鍔熻兘: 瀹炴椂鐩戞帶鍜屽睍绀篧indows绯荤粺鐨勮缁嗕俊鎭?
import 'dart:async';
import 'dart:io';
import '../models/system_info.dart';
import '../modules/log_manager.dart';

// 绯荤粺淇℃伅鐩戞帶鏈嶅姟绫?
// 瀹炵幇浜嗗崟渚嬫ā寮忥紝鎻愪緵绯荤粺淇℃伅鐨勮幏鍙栧拰鐩戞帶鍔熻兘
class SystemInfoMonitor {
  static final SystemInfoMonitor _instance = SystemInfoMonitor._internal();
  final LogManager _logManager = LogManager();
  // 宸ュ巶鏋勯€犲嚱鏁帮紝杩斿洖鍗曚緥瀹炰緥
  factory SystemInfoMonitor() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  SystemInfoMonitor._internal();
  // 鐩戞帶瀹氭椂鍣?
  Timer? _monitorTimer;
  static const int _defaultMonitorInterval = 1000;
  int _monitorInterval = _defaultMonitorInterval;
  // 鐩戞帶鏁版嵁娴?
  final StreamController<SystemMonitorData> _monitorDataStream =
      StreamController<SystemMonitorData>.broadcast();
  // 鍏抽棴鐘舵€佹爣蹇?
  bool _isClosed = false;
  // 鍒濆鍖栫郴缁熶俊鎭洃鎺?
  Future<void> initialize(
      {int monitorInterval = _defaultMonitorInterval}) async {
    await _logManager.logInfo(
        'Initializing system info monitor...', 'SystemInfoMonitor');
    _monitorInterval = monitorInterval;
    // 寮€濮嬬洃鎺?
    _startMonitoring();
    await _logManager.logInfo(
        'System info monitor initialized successfully', 'SystemInfoMonitor');
  }

  // 寮€濮嬬洃鎺х郴缁熶俊鎭?
  void _startMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer =
        Timer.periodic(Duration(milliseconds: _monitorInterval), (timer) {
      _updateMonitorData();
    });
    // 鍒濆鏇存柊
    _updateMonitorData();
  }

  // 鏇存柊鐩戞帶鏁版嵁
  Future<void> _updateMonitorData() async {
    if (_isClosed) return;
    try {
      // 鑾峰彇鍚勯」鐩戞帶鏁版嵁
      final cpuUsage = await getCpuUsage();
      final memoryUsage = await getMemoryUsage();
      final diskUsage = await getDiskUsage();
      final networkSpeed = await getNetworkSpeed();
      final cpuTemperature = await getCpuTemperature();
      // 鍒涘缓鐩戞帶鏁版嵁瀵硅薄
      final monitorData = SystemMonitorData(
        cpuUsage: cpuUsage,
        memoryUsage: memoryUsage,
        diskUsage: diskUsage,
        networkSpeed: networkSpeed,
        cpuTemperature: cpuTemperature,
        timestamp: DateTime.now(),
      );
      // 鍙戦€佺洃鎺ф暟鎹?
      _monitorDataStream.add(monitorData);
    } catch (e) {
      await _logManager.logError(
          'Failed to update monitor data: $e', 'SystemInfoMonitor');
    }
  }

  // 鑾峰彇绯荤粺姒傝淇℃伅
  Future<SystemOverview> getSystemOverview() async {
    try {
      // 鑾峰彇鎿嶄綔绯荤粺淇℃伅
      final osInfo = await getOsInfo();
      // 鑾峰彇绯荤粺杩愯鏃堕棿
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
      // 鑾峰彇璁＄畻鏈哄悕
      final computerNameResult =
          await Process.run('hostname', [], runInShell: true);
      final computerName = computerNameResult.stdout.toString().trim();
      // 鑾峰彇褰撳墠鐢ㄦ埛
      final usernameResult = await Process.run('whoami', [], runInShell: true);
      final username = usernameResult.stdout.toString().trim().split('\\').last;
      // 妫€鏌ユ槸鍚︿负绗旇鏈數鑴?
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

  // 鑾峰彇CPU淇℃伅
  Future<CpuInfo> getCpuInfo() async {
    try {
      // 鑾峰彇CPU鍩烘湰淇℃伅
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
      // 鑾峰彇CPU娓╁害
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

  // 鑾峰彇鍐呭瓨淇℃伅
  Future<MemoryInfo> getMemoryInfo() async {
    try {
      // 鑾峰彇鍐呭瓨淇℃伅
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
      // 杞崲涓哄瓧鑺傚崟浣?
      final totalMemory =
          int.tryParse(memInfo['TotalVisibleMemorySize'] ?? '0') ?? 0 * 1024;
      final availableMemory =
          int.tryParse(memInfo['FreePhysicalMemory'] ?? '0') ?? 0 * 1024;
      final virtualMemoryTotal =
          int.tryParse(memInfo['TotalVirtualMemorySize'] ?? '0') ?? 0 * 1024;
      final virtualMemoryAvailable =
          int.tryParse(memInfo['FreeVirtualMemory'] ?? '0') ?? 0 * 1024;
      // 鑾峰彇鍐呭瓨绫诲瀷鍜岄鐜?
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

  // 鑾峰彇纾佺洏淇℃伅鍒楄〃
  Future<List<SystemDiskInfo>> getDisksInfo() async {
    try {
      final disks = <SystemDiskInfo>[];
      // 鑾峰彇閫昏緫纾佺洏淇℃伅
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
      // 瑙ｆ瀽閫昏緫纾佺洏淇℃伅
      final diskLines = logicalDiskOutput.split('\n');
      Map<String, String>? currentDisk;
      for (final line in diskLines) {
        final trimmedLine = line.trim();
        if (trimmedLine.isEmpty) {
          if (currentDisk != null && currentDisk.containsKey('DeviceID')) {
            // 鑾峰彇鐗╃悊纾佺洏淇℃伅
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
            // 澶勭悊褰撳墠纾佺洏淇℃伅
            final driveLetter = currentDisk['DeviceID']!;
            final name = currentDisk['VolumeName'] ?? '';
            final fileSystem = currentDisk['FileSystem'] ?? '';
            // 瑙ｆ瀽纾佺洏瀹归噺淇℃伅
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
      await _logManager.logError('鑾峰彇纾佺洏淇℃伅澶辫触: $e', 'SystemInfoMonitor');
      return [];
    }
  }

  // 鑾峰彇涓绘澘淇℃伅
  Future<MotherboardInfo> getMotherboardInfo() async {
    try {
      // 鑾峰彇涓绘澘淇℃伅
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
      // 鑾峰彇BIOS淇℃伅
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
      // 鑾峰彇涓绘澘娓╁害锛堝鏋滃彲鐢級
      final motherboardTemperature =
          await _getComponentTemperature('motherboard');
      return MotherboardInfo(
        model: boardInfo['Product'] ?? 'Unknown',
        manufacturer: boardInfo['Manufacturer'] ?? 'Unknown',
        biosVersion: biosInfo['SMBIOSBIOSVersion'] ?? 'Unknown',
        biosDate: biosInfo['ReleaseDate'] ?? 'Unknown',
        chipset: 'Unknown', // 闇€瑕佸閮ㄥ懡浠よ幏鍙?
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

  // 鑾峰彇鏄惧崱淇℃伅鍒楄〃
  Future<List<GpuInfo>> getGpusInfo() async {
    try {
      final gpus = <GpuInfo>[];
      // 鑾峰彇鏄惧崱淇℃伅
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
            // 澶勭悊褰撳墠鏄惧崱淇℃伅
            final model = currentGpu['Name']!;
            final memorySize =
                int.tryParse(currentGpu['AdapterRAM'] ?? '0') ?? 0;
            final driverVersion = currentGpu['DriverVersion'] ?? 'Unknown';
            // 瑙ｆ瀽鍘傚晢
            String manufacturer = 'Unknown';
            if (model.toLowerCase().contains('nvidia')) {
              manufacturer = 'NVIDIA';
            } else if (model.toLowerCase().contains('amd')) {
              manufacturer = 'AMD';
            } else if (model.toLowerCase().contains('intel')) {
              manufacturer = 'Intel';
            }
            // 鑾峰彇鏄惧崱娓╁害锛堝鏋滃彲鐢級
            final temperature = await _getComponentTemperature('gpu');
            gpus.add(GpuInfo(
              model: model,
              manufacturer: manufacturer,
              memorySize: memorySize,
              driverVersion: driverVersion,
              temperature: temperature,
              usage: 0.0, // 闇€瑕佸閮ㄥ懡浠よ幏鍙?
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

  // 鑾峰彇缃戠粶閫傞厤鍣ㄤ俊鎭垪琛?
  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      final adapters = <NetworkAdapter>[];
      // 鑾峰彇缃戠粶閫傞厤鍣ㄤ俊鎭?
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
            // 璺宠繃铏氭嫙閫傞厤鍣?
            if (currentAdapter['Name']!.toLowerCase().contains('virtual') ||
                currentAdapter['Name']!.toLowerCase().contains('microsoft')) {
              continue;
            }
            // 鑾峰彇IP鍦板潃
            final ipResult =
                await Process.run('ipconfig', ['/all'], runInShell: true);
            final ipOutput = ipResult.stdout.toString();
            final ipAddress = _getIpAddressForAdapter(
                ipOutput, currentAdapter['NetConnectionID'] ?? '');
            // 澶勭悊褰撳墠閫傞厤鍣ㄤ俊鎭?
            adapters.add(NetworkAdapter(
              name: currentAdapter['Name'] ?? 'Unknown',
              manufacturer: currentAdapter['Manufacturer'] ?? 'Unknown',
              interfaceType: 'Ethernet', // 闇€瑕佸閮ㄥ懡浠よ幏鍙?
              ipAddress: ipAddress,
              macAddress: currentAdapter['MACAddress'] ?? 'Unknown',
              status: currentAdapter['NetConnectionStatus'] ?? 'Unknown',
              speed: int.tryParse(currentAdapter['Speed'] ?? '0') ?? 0,
              driverVersion: 'Unknown', // 闇€瑕佸閮ㄥ懡浠よ幏鍙?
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

  // 鑾峰彇鎿嶄綔绯荤粺淇℃伅
  Future<OsInfo> getOsInfo() async {
    try {
      // 鑾峰彇鎿嶄綔绯荤粺淇℃伅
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

  // 鑾峰彇宸插畨瑁呯▼搴忓垪琛?
  Future<List<InstalledProgram>> getInstalledPrograms() async {
    try {
      final programs = <InstalledProgram>[];
      // 鑾峰彇宸插畨瑁呯▼搴忎俊鎭?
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
            // 澶勭悊褰撳墠绋嬪簭淇℃伅
            programs.add(InstalledProgram(
              name: currentProgram['Name'] ?? 'Unknown',
              version: currentProgram['Version'] ?? 'Unknown',
              publisher: currentProgram['Vendor'] ?? 'Unknown',
              installDate: _formatWmiDate(currentProgram['InstallDate'] ?? ''),
              installLocation: currentProgram['InstallLocation'] ?? 'Unknown',
              size: 0, // 闇€瑕佸閮ㄥ懡浠よ幏鍙?
              uninstallString: 'Unknown', // 闇€瑕佸閮ㄥ懡浠よ幏鍙?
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

  // 鑾峰彇绯荤粺鏈嶅姟鍒楄〃
  Future<List<SystemService>> getSystemServices() async {
    try {
      final services = <SystemService>[];
      // 鑾峰彇绯荤粺鏈嶅姟淇℃伅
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
            // 澶勭悊褰撳墠鏈嶅姟淇℃伅
            services.add(SystemService(
              name: currentService['Name'] ?? 'Unknown',
              displayName: currentService['DisplayName'] ?? 'Unknown',
              description: currentService['Description'] ?? 'Unknown',
              status: currentService['State'] ?? 'Unknown',
              startType: currentService['StartMode'] ?? 'Unknown',
              pathName: currentService['PathName'] ?? 'Unknown',
              serviceType: 'Unknown', // 闇€瑕佸閮ㄥ懡浠よ幏鍙?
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

  // 鑾峰彇CPU浣跨敤鐜?
  Future<double> getCpuUsage() async {
    try {
      // 浣跨敤wmic鑾峰彇CPU浣跨敤鐜?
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

  // 鑾峰彇鍐呭瓨浣跨敤鐜?
  Future<double> getMemoryUsage() async {
    try {
      // 浣跨敤wmic鑾峰彇鍐呭瓨浣跨敤鐜?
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

  // 鑾峰彇纾佺洏浣跨敤鐜?
  Future<Map<String, double>> getDiskUsage() async {
    try {
      final diskUsage = <String, double>{};
      final result = await Process.run('wmic',
          ['logicaldisk', 'get', 'DeviceID,Size,FreeSpace', '/format:csv'],
          runInShell: true);
      final output = result.stdout.toString();
      final lines = output.split('\n');
      for (int i = 1; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final parts = line.split(',');
        if (parts.length >= 4) {
          final deviceId = parts[1].trim();
          final totalSizeStr = parts[2].trim();
          final freeSizeStr = parts[3].trim();
          if (deviceId.isEmpty || deviceId == 'DeviceID') continue;
          final totalSize = int.tryParse(totalSizeStr) ?? 0;
          final freeSize = int.tryParse(freeSizeStr) ?? 0;
          if (totalSize > 0) {
            final usedSize = totalSize - freeSize;
            final usage = (usedSize / totalSize) * 100;
            diskUsage[deviceId] = usage.clamp(0, 100).toDouble();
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

  // 鑾峰彇缃戠粶閫熷害
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      // 杩欓噷浣跨敤绠€鍖栧疄鐜帮紝瀹為檯搴旂敤涓渶瑕佹洿澶嶆潅鐨勭畻娉曡绠楃綉缁滈€熷害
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

  // 鑾峰彇CPU娓╁害
  Future<double> getCpuTemperature() async {
    try {
      // 灏濊瘯浣跨敤Win32_TemperatureProbe鑾峰彇CPU娓╁害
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
          // Win32_TemperatureProbe杩斿洖鐨勬俯搴﹀崟浣嶆槸0.1鎽勬皬搴︼紝闇€瑕佽浆鎹负鎽勬皬搴?
          return temp / 10.0;
        }
      }
      // 濡傛灉浣跨敤Win32_TemperatureProbe鑾峰彇澶辫触锛屽皾璇曚娇鐢∕SAcpi_ThermalZoneTemperature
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
          // MSAcpi_ThermalZoneTemperature杩斿洖鐨勬俯搴﹀崟浣嶆槸0.1寮€灏旀枃锛岄渶瑕佽浆鎹负鎽勬皬搴?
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

  // 鑾峰彇绯荤粺鍋ュ悍鐘舵€?
  Future<SystemHealthStatus> getSystemHealthStatus() async {
    try {
      // 鑾峰彇鍚勯」鍋ュ悍鎸囨爣
      final cpuUsage = await getCpuUsage();
      final memoryUsage = await getMemoryUsage();
      final diskUsage = await getDiskUsage();
      final cpuTemperature = await getCpuTemperature();
      // 璇勪及鍚勯」鐘舵€?
      final cpuStatus = _evaluateCpuStatus(cpuUsage, cpuTemperature);
      final memoryStatus = _evaluateMemoryStatus(memoryUsage);
      final diskStatus = _evaluateDiskStatus(diskUsage);
      const networkStatus = 'normal'; // 闇€瑕佸閮ㄨ瘎浼?
      // 璁＄畻鏁翠綋鍋ュ悍璇勫垎
      final performanceScore = _calculatePerformanceScore(
          cpuUsage, memoryUsage, diskUsage, cpuTemperature);
      // 鐢熸垚鍋ュ悍寤鸿
      final healthSuggestions =
          _generateHealthSuggestions(cpuStatus, memoryStatus, diskStatus);
      // 纭畾鏁翠綋鐘舵€?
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

  // 鑾峰彇缁勪欢娓╁害
  Future<double> _getComponentTemperature(String component) async {
    try {
      switch (component.toLowerCase()) {
        case 'cpu':
          // 鐩存帴璋冪敤宸插疄鐜扮殑CPU娓╁害鑾峰彇鏂规硶
          return await getCpuTemperature();
        case 'gpu':
          // 灏濊瘯鑾峰彇GPU娓╁害
          try {
            // 浣跨敤nvidia-smi鍛戒护鑾峰彇NVIDIA GPU娓╁害
            final gpuResult = await Process.run(
                'nvidia-smi', ['--query-gpu=temperature.gpu', '--format=csv,noheader,nounits'],
                runInShell: true);
            if (gpuResult.exitCode == 0) {
              final tempStr = gpuResult.stdout.toString().trim();
              return double.tryParse(tempStr) ?? 0.0;
            }
          } catch (e) {
            // 蹇界暐nvidia-smi鍛戒护閿欒
          }
          return 0.0;
        case 'motherboard':
          // 灏濊瘯鑾峰彇涓绘澘娓╁害
          try {
            // 浣跨敤wmic鑾峰彇涓绘澘娓╁害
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
            // 蹇界暐閿欒
          }
          return 0.0;
        case 'hdd':
          // 灏濊瘯鑾峰彇纭洏娓╁害
          try {
            // 浣跨敤wmic鑾峰彇纭洏娓╁害锛堢畝鍖栧疄鐜帮級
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
            // 杩欓噷鍙槸绀轰緥锛屽疄闄呴渶瑕佹洿澶嶆潅鐨勫疄鐜?
          } catch (e) {
            // 蹇界暐閿欒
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

  // 鏍规嵁鍐呭瓨绫诲瀷浠ｇ爜鑾峰彇鍐呭瓨绫诲瀷瀛楃涓?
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

  // 浠巌pconfig杈撳嚭涓幏鍙栭€傞厤鍣ㄧ殑IP鍦板潃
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

  // 鏍煎紡鍖朩MI鏃ユ湡
  String _formatWmiDate(String wmiDate) {
    if (wmiDate.isEmpty || wmiDate.length < 8) return 'Unknown';
    final year = wmiDate.substring(0, 4);
    final month = wmiDate.substring(4, 6);
    final day = wmiDate.substring(6, 8);
    return '$year-$month-$day';
  }

  // 璇勪及CPU鐘舵€?
  String _evaluateCpuStatus(double usage, double temperature) {
    if (usage > 90 || temperature > 80) {
      return 'high';
    } else if (usage > 70 || temperature > 65) {
      return 'warning';
    } else {
      return 'normal';
    }
  }

  // 璇勪及鍐呭瓨鐘舵€?
  String _evaluateMemoryStatus(double usage) {
    if (usage > 90) {
      return 'high';
    } else if (usage > 70) {
      return 'warning';
    } else {
      return 'normal';
    }
  }

  // 璇勪及纾佺洏鐘舵€?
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

  // 璁＄畻鎬ц兘璇勫垎
  int _calculatePerformanceScore(double cpuUsage, double memoryUsage,
      Map<String, double> diskUsage, double cpuTemperature) {
    // 璁＄畻鍚勯」璇勫垎
    final cpuScore = 100 - cpuUsage;
    final memoryScore = 100 - memoryUsage;
    // 璁＄畻纾佺洏璇勫垎
    double diskScore = 100.0;
    for (final usage in diskUsage.values) {
      final driveScore = 100 - usage;
      if (driveScore < diskScore) {
        diskScore = driveScore;
      }
    }
    // 璁＄畻娓╁害璇勫垎
    double temperatureScore = 100.0;
    if (cpuTemperature > 80) {
      temperatureScore = 0.0;
    } else if (cpuTemperature > 65) {
      temperatureScore = 100 - ((cpuTemperature - 65) / 15) * 100;
    }
    // 璁＄畻缁煎悎璇勫垎
    final totalScore =
        (cpuScore + memoryScore + diskScore + temperatureScore) / 4;
    return totalScore.round();
  }

  // 鐢熸垚鍋ュ悍寤鸿
  List<String> _generateHealthSuggestions(
      String cpuStatus, String memoryStatus, String diskStatus) {
    final suggestions = <String>[];
    if (cpuStatus == 'high') {
      suggestions.add('CPU浣跨敤鐜囪繃楂橈紝寤鸿鍏抽棴涓嶉渶瑕佺殑绋嬪簭鎴栬€冭檻鍗囩骇CPU');
    } else if (cpuStatus == 'warning') {
      suggestions.add('CPU浣跨敤鐜囪緝楂橈紝寤鸿鍏抽棴涓嶉渶瑕佺殑绋嬪簭');
    }
    if (memoryStatus == 'high') {
      suggestions.add('鍐呭瓨浣跨敤鐜囪繃楂橈紝寤鸿鍏抽棴涓嶉渶瑕佺殑绋嬪簭鎴栬€冭檻澧炲姞鍐呭瓨');
    } else if (memoryStatus == 'warning') {
      suggestions.add('鍐呭瓨浣跨敤鐜囪緝楂橈紝寤鸿鍏抽棴涓嶉渶瑕佺殑绋嬪簭');
    }
    if (diskStatus == 'high') {
      suggestions.add('纾佺洏绌洪棿涓嶈冻锛屽缓璁竻鐞嗗瀮鍦炬垨鑰冭檻鏇存崲鏇村ぇ鐨勭鐩?);
    } else if (diskStatus == 'warning') {
      suggestions.add('纾佺洏绌洪棿涓嶈冻锛屽缓璁竻鐞嗗瀮鍦?);
    }
    return suggestions;
  }

  // 纭畾鏁翠綋鐘舵€?
  String _determineOverallStatus(List<String> statuses) {
    if (statuses.contains('high')) {
      return 'high';
    } else if (statuses.contains('warning')) {
      return 'warning';
    } else {
      return 'normal';
    }
  }

  // 鑾峰彇鐩戞帶鏁版嵁娴?
  Stream<SystemMonitorData> get monitorDataStream => _monitorDataStream.stream;
  // 璁剧疆鐩戞帶闂撮殧
  Future<void> setMonitorInterval(int milliseconds) async {
    _monitorInterval = milliseconds;
    _startMonitoring();
    await _logManager.logInfo(
        'Monitor interval set to $milliseconds ms', 'SystemInfoMonitor');
  }

  // 鍋滄鐩戞帶
  Future<void> stopMonitoring() async {
    _monitorTimer?.cancel();
    _monitorTimer = null;
    await _logManager.logInfo(
        'System info monitoring stopped', 'SystemInfoMonitor');
  }

  // 鍏抽棴绯荤粺淇℃伅鐩戞帶
  Future<void> close() async {
    _isClosed = true;
    await _logManager.logInfo(
        'Closing system info monitor...', 'SystemInfoMonitor');
    // 鍋滄鐩戞帶
    _monitorTimer?.cancel();
    // 鍏抽棴鏁版嵁娴?
    await _monitorDataStream.close();
    await _logManager.logInfo(
        'System info monitor closed successfully', 'SystemInfoMonitor');
  }
}

