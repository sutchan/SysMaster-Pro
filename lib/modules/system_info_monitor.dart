import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/utils/system_monitor_util.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

/// 绯荤粺淇℃伅绫伙紝瀛樺偍鎿嶄綔绯荤粺鐩稿叧淇℃伅
class SystemInfo {
  final String osName;            // 鎿嶄綔绯荤粺鍚嶇О
  final String osVersion;         // 鎿嶄綔绯荤粺鐗堟湰
  final String architecture;      // 绯荤粺鏋舵瀯
  final int systemUptime;         // 绯荤粺杩愯鏃堕棿(绉?
  final String hostname;          // 涓绘満鍚?  final String browserInfo;       // 娴忚鍣ㄤ俊鎭?Web骞冲彴)
  SystemInfo({
    required this.osName,
    required this.osVersion,
    required this.architecture,
    this.systemUptime = 0,
    this.hostname = '',
    this.browserInfo = '',
  });

  /// 杞崲涓篗ap
  Map<String, dynamic> toMap() {
    return {
      'osName': osName,
      'osVersion': osVersion,
      'architecture': architecture,
      'systemUptime': systemUptime,
      'hostname': hostname,
      'browserInfo': browserInfo,
    };
  }

  @override
  String toString() {
    return 'SystemInfo{osName: $osName, osVersion: $osVersion, architecture: $architecture, systemUptime: $systemUptime}';
  }
}

/// 纭欢淇℃伅绫伙紝瀛樺偍璁＄畻鏈虹‖浠剁浉鍏充俊鎭?class HardwareInfo {
  final String cpuModel;           // CPU鍨嬪彿
  final int cpuCores;              // CPU鏍稿績鏁?  final int totalMemory;           // 鎬诲唴瀛?MB)
  final int availableMemory;       // 鍙敤鍐呭瓨(MB)
  final List<DiskInfo> disks;      // 纾佺洏淇℃伅鍒楄〃
  final List<NetworkInterfaceInfo> networkInterfaces; // 缃戠粶鎺ュ彛淇℃伅
  final String gpuInfo;            // GPU淇℃伅
  final String motherboard;        // 涓绘澘淇℃伅

  HardwareInfo({
    required this.cpuModel,
    required this.cpuCores,
    required this.totalMemory,
    required this.availableMemory,
    required this.disks,
    required this.networkInterfaces,
    this.gpuInfo = '',
    this.motherboard = '',
  });

  /// 杞崲涓篗ap
  Map<String, dynamic> toMap() {
    return {
      'cpuModel': cpuModel,
      'cpuCores': cpuCores,
      'totalMemory': totalMemory,
      'availableMemory': availableMemory,
      'disks': disks.map((disk) => disk.toMap()).toList(),
      'networkInterfaces': networkInterfaces.map((interface) => interface.toMap()).toList(),
      'gpuInfo': gpuInfo,
      'motherboard': motherboard,
    };
  }

  @override
  String toString() {
    return 'HardwareInfo{cpuModel: $cpuModel, cpuCores: $cpuCores, totalMemory: $totalMemory MB}';
  }
}

/// 纾佺洏淇℃伅绫?class DiskInfo {
  final String name;            // 纾佺洏鍚嶇О
  final String mountPoint;      // 鎸傝浇鐐?  final String fileSystem;      // 鏂囦欢绯荤粺绫诲瀷
  final int totalSpace;         // 鎬荤┖闂?MB)
  final int freeSpace;          // 鍙敤绌洪棿(MB)
  DiskInfo({
    required this.name,
    required this.mountPoint,
    required this.fileSystem,
    required this.totalSpace,
    required this.freeSpace,
  });

  /// 杞崲涓篗ap
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mountPoint': mountPoint,
      'fileSystem': fileSystem,
      'totalSpace': totalSpace,
      'freeSpace': freeSpace,
    };
  }
}

/// 缃戠粶鎺ュ彛淇℃伅绫?class NetworkInterfaceInfo {
  final String name;            // 鎺ュ彛鍚嶇О
  final String macAddress;      // MAC鍦板潃
  final List<String> ipAddresses; // IP鍦板潃鍒楄〃
  final bool isUp;              // 鎺ュ彛鏄惁鍚敤

  NetworkInterfaceInfo({
    required this.name,
    required this.macAddress,
    required this.ipAddresses,
    required this.isUp,
  });

  /// 杞崲涓篗ap
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'macAddress': macAddress,
      'ipAddresses': ipAddresses,
      'isUp': isUp,
    };
  }
}

/// 绯荤粺淇℃伅鐩戞帶鍣ㄧ被锛屽疄鐜板绯荤粺鐜鍜岀姸鎬佷俊鎭殑鐩戞帶
class SystemInfoMonitor {
  static final SystemInfoMonitor _instance = SystemInfoMonitor._internal();
  factory SystemInfoMonitor() => _instance;

  bool _isInitialized = false;
  final Map<String, dynamic> _state = {};

  SystemInfoMonitor._internal();

  /// 鍒濆鍖栫郴缁熶俊鎭洃鎺у櫒
  Future<void> initialize() async {
    try {
      _isInitialized = true;
      LogManager.logInfo('绯荤粺淇℃伅鐩戞帶鍣ㄥ垵濮嬪寲', 'SystemInfoMonitor');
    } catch (e) {
      LogManager.logError('鍒濆鍖栫郴缁熶俊鎭洃鎺у櫒閿欒: $e', 'SystemInfoMonitor');
      _isInitialized = false;
    }
  }

  /// 鑾峰彇绯荤粺淇℃伅
  Future<SystemInfo> getSystemInfo() async {
    try {
      if (!_isInitialized) {
        await initialize();
      }

      final systemInfoMap = await SystemMonitorUtil.getSystemInfo();
      final osName = systemInfoMap['os'] ?? (kIsWeb ? 'Web娴忚鍣? : io.Platform.operatingSystem);
      final osVersion = systemInfoMap['version'] ?? io.Platform.operatingSystemVersion;
      final architecture = _getArchitecture();
      final systemUptime = await _getSystemUptime();
      final hostname = await _getHostname();
      final browserInfo = kIsWeb ? (systemInfoMap['browser'] ?? '') : '';

      return SystemInfo(
        osName: osName,
        osVersion: osVersion,
        architecture: architecture,
        systemUptime: systemUptime,
        hostname: hostname,
        browserInfo: browserInfo,
      );
    } catch (e) {
      LogManager.logError('鑾峰彇绯荤粺淇℃伅閿欒: $e', 'SystemInfoMonitor');
      // 杩斿洖榛樿鍊间互閬垮厤搴旂敤宕╂簝
      return SystemInfo(
        osName: kIsWeb ? 'Web娴忚鍣? : io.Platform.operatingSystem,
        osVersion: io.Platform.operatingSystemVersion,
        architecture: _getArchitecture(),
      );
    }
  }

  /// 鑾峰彇纭欢淇℃伅
  Future<HardwareInfo> getHardwareInfo() async {
    try {
      if (!_isInitialized) {
        await initialize();
      }

      final cpuModel = await _getCpuModel();
      final cpuCores = await _getCpuCores();
      final memoryInfo = await _getMemoryInfo();
      final disks = await _getDisksInfo();
      final networkInterfaces = await _getNetworkInterfaces();
      final gpuInfo = await _getGpuInfo();
      final motherboard = await _getMotherboardInfo();

      return HardwareInfo(
        cpuModel: cpuModel,
        cpuCores: cpuCores,
        totalMemory: memoryInfo['total'] ?? 0,
        availableMemory: memoryInfo['available'] ?? 0,
        disks: disks,
        networkInterfaces: networkInterfaces,
        gpuInfo: gpuInfo,
        motherboard: motherboard,
      );
    } catch (e) {
      LogManager.logError('鑾峰彇纭欢淇℃伅閿欒: $e', 'SystemInfoMonitor');
      // 杩斿洖榛樿鍊间互閬垮厤搴旂敤宕╂簝
      return HardwareInfo(
        cpuModel: '鏈煡澶勭悊鍣?,
        cpuCores: 1,
        totalMemory: 0,
        availableMemory: 0,
        disks: [],
        networkInterfaces: [],
      );
    }
  }

  /// 鐩戞帶绯荤粺鐘舵€佸彉鍖?  Stream<Map<String, dynamic>> monitorSystemStateChanges({int intervalSeconds = 1}) {
    return Stream.periodic(Duration(seconds: intervalSeconds), (_) async {
      try {
        final systemInfo = await getSystemInfo();
        final hardwareInfo = await getHardwareInfo();
        final cpuUsage = await SystemMonitorUtil.getCpuUsage();
        final memoryInfo = await _getMemoryInfo();

        return {
          'timestamp': DateTime.now(),
          'systemInfo': systemInfo.toMap(),
          'hardwareInfo': hardwareInfo.toMap(),
          'cpuUsage': cpuUsage,
          'memoryUsage': memoryInfo,
        };
      } catch (e) {
        LogManager.logError('鐩戞帶绯荤粺鐘舵€佸彉鍖栧け璐? $e', 'SystemInfoMonitor');
        return {'error': e.toString(), 'timestamp': DateTime.now()};
      }
    }).asyncExpand((event) => Stream.fromFuture(event));
  }

  /// 娓呯悊璧勬簮
  void dispose() {
    _isInitialized = false;
    LogManager.logInfo('绯荤粺淇℃伅鐩戞帶鍣ㄥ凡娓呯悊', 'SystemInfoMonitor');
  }

  // 绉佹湁杈呭姪鏂规硶

  String _getArchitecture() {
    if (kIsWeb) return 'Web';
    try {
      if (io.Platform.isWindows || io.Platform.isLinux || io.Platform.isMacOS) {
        final String arch = io.Platform.operatingSystem;
        return arch.contains('64') ? 'x86_64' : 'x86';
      }
      return 'Unknown';
    } catch (e) {
      return 'Unknown';
    }
  }

  Future<int> _getSystemUptime() async {
    try {
      if (kIsWeb) return 0;

      if (io.Platform.isWindows) {
        // 浣跨敤鏇寸畝鍗曠殑PowerShell鍛戒护锛岄伩鍏嶅鏉傜殑鍙橀噺寮曠敤
        final result = await io.Process.run('powershell', [
          '-Command',
          '((Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime).TotalSeconds'
        ]);
        if (result.exitCode == 0) {
          final uptimeStr = result.stdout.toString().trim();
          final uptime = double.tryParse(uptimeStr);
          if (uptime != null) return uptime.toInt();
        }
      } else if (io.Platform.isLinux) {
        final result = await io.Process.run('cat', ['/proc/uptime']);
        if (result.exitCode == 0) {
          final uptimeStr = result.stdout.toString().split(' ')[0];
          final uptime = double.tryParse(uptimeStr);
          if (uptime != null) return uptime.toInt();
        }
      } else if (io.Platform.isMacOS) {
        final result = await io.Process.run('sysctl', ['-n', 'kern.boottime']);
        if (result.exitCode == 0) {
          final match = RegExp(r'sec = (\d+)').firstMatch(result.stdout.toString());
          if (match != null) {
            final bootTime = int.tryParse(match.group(1)!);
            if (bootTime != null) {
              return DateTime.now().millisecondsSinceEpoch ~/ 1000 - bootTime;
            }
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('鑾峰彇绯荤粺杩愯鏃堕棿閿欒: $e', 'SystemInfoMonitor');
    }
    return 0;
  }

  Future<String> _getHostname() async {
    try {
      if (kIsWeb) return 'localhost';

      if (io.Platform.isWindows) {
        final result = await io.Process.run('hostname', []);
        if (result.exitCode == 0) return result.stdout.toString().trim();
      } else if (io.Platform.isLinux || io.Platform.isMacOS) {
        final result = await io.Process.run('hostname', []);
        if (result.exitCode == 0) return result.stdout.toString().trim();
      }
    } catch (e) {
      LogManager.logWarning('鑾峰彇涓绘満鍚嶅け璐? $e', 'SystemInfoMonitor');
    }
    return 'localhost';
  }

  Future<String> _getCpuModel() async {
    try {
      if (kIsWeb) return 'Web娴忚鍣?;

      if (io.Platform.isWindows) {
        final result = await io.Process.run('wmic', ['cpu', 'get', 'Name', '/format:list']);
        if (result.exitCode == 0) {
          final match = RegExp(r'Name=(.+)').firstMatch(result.stdout.toString());
          if (match != null) return match.group(1)!.trim();
        }
      } else if (io.Platform.isLinux) {
        final result = await io.Process.run('cat', ['/proc/cpuinfo']);
        if (result.exitCode == 0) {
          final match = RegExp(r'model name\s*:\s*(.+)').firstMatch(result.stdout.toString());
          if (match != null) return match.group(1)!.trim();
        }
      } else if (io.Platform.isMacOS) {
        final result = await io.Process.run('sysctl', ['-n', 'machdep.cpu.brand_string']);
        if (result.exitCode == 0) return result.stdout.toString().trim();
      }
    } catch (e) {
      LogManager.logWarning('鑾峰彇CPU鍨嬪彿閿欒: $e', 'SystemInfoMonitor');
    }
    return '鏈煡澶勭悊鍣?;
  }

  Future<int> _getCpuCores() async {
    try {
      if (kIsWeb) return 1;

      if (io.Platform.isWindows) {
        final result = await io.Process.run('wmic', ['cpu', 'get', 'NumberOfCores', '/format:list']);
        if (result.exitCode == 0) {
          final match = RegExp(r'NumberOfCores=(\d+)').firstMatch(result.stdout.toString());
          if (match != null) return int.parse(match.group(1)!);
        }
      } else if (io.Platform.isLinux) {
        final result = await io.Process.run('nproc', []);
        if (result.exitCode == 0) {
          return int.parse(result.stdout.toString().trim());
        }
      } else if (io.Platform.isMacOS) {
        final result = await io.Process.run('sysctl', ['-n', 'hw.ncpu']);
        if (result.exitCode == 0) return int.parse(result.stdout.toString().trim());
      }
    } catch (e) {
      LogManager.logWarning('鑾峰彇CPU鏍稿績鏁伴敊璇? $e', 'SystemInfoMonitor');
    }
    return 1;
  }

  Future<Map<String, int>> _getMemoryInfo() async {
    try {
      if (kIsWeb) return {'total': 0, 'available': 0};

      if (io.Platform.isWindows) {
        final result = await io.Process.run('powershell', [
          '-Command',
          '\$mem = Get-CimInstance Win32_OperatingSystem; Write-Output (\$mem.TotalVisibleMemorySize / 1024), (\$mem.FreePhysicalMemory / 1024)'
        ]);
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().trim().split('\n');
          if (lines.length >= 2) {
            final total = int.tryParse(lines[0].trim()) ?? 0;
            final available = int.tryParse(lines[1].trim()) ?? 0;
            return {'total': total, 'available': available};
          }
        }
      } else if (io.Platform.isLinux) {
        final result = await io.Process.run('cat', ['/proc/meminfo']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final totalMatch = RegExp(r'MemTotal:\s+(\d+)').firstMatch(output);
          final availableMatch = RegExp(r'MemAvailable:\s+(\d+)').firstMatch(output);
          if (totalMatch != null && availableMatch != null) {
            final total = int.parse(totalMatch.group(1)!) ~/ 1024;
            final available = int.parse(availableMatch.group(1)!) ~/ 1024;
            return {'total': total, 'available': available};
          }
        }
      } else if (io.Platform.isMacOS) {
        final result = await io.Process.run('sysctl', ['-n', 'hw.memsize']);
        if (result.exitCode == 0) {
          final total = int.parse(result.stdout.toString().trim()) ~/ (1024 * 1024);
          // macOS鑾峰彇鍙敤鍐呭瓨姣旇緝澶嶆潅锛岃繖閲岃繑鍥炰竴涓及绠楀€?          return {'total': total, 'available': total ~/ 2};
        }
      }
    } catch (e) {
      LogManager.logWarning('鑾峰彇鍐呭瓨淇℃伅閿欒: $e', 'SystemInfoMonitor');
    }
    return {'total': 0, 'available': 0};
  }

  Future<List<DiskInfo>> _getDisksInfo() async {
    final disks = <DiskInfo>[];
    try {
      if (kIsWeb) return disks;

      if (io.Platform.isWindows) {
        final result = await io.Process.run('wmic', ['logicaldisk', 'get', 'DeviceID,VolumeName,Size,FreeSpace,FileSystem', '/format:list']);
        if (result.exitCode == 0) {
          final sections = result.stdout.toString().trim().split('\r\n\r\n');
          for (final section in sections) {
            if (section.isEmpty) continue;

            final deviceIdMatch = RegExp(r'DeviceID=(\w:)').firstMatch(section);
            final volumeNameMatch = RegExp(r'VolumeName=(.+)').firstMatch(section);
            final sizeMatch = RegExp(r'Size=(\d+)').firstMatch(section);
            final freeSpaceMatch = RegExp(r'FreeSpace=(\d+)').firstMatch(section);
            final fileSystemMatch = RegExp(r'FileSystem=(.+)').firstMatch(section);

            if (deviceIdMatch != null) {
              final mountPoint = deviceIdMatch.group(1)!;
              final name = volumeNameMatch?.group(1)?.trim() ?? mountPoint;
              final size = sizeMatch != null ? (int.parse(sizeMatch.group(1)!) ~/ (1024 * 1024)) : 0;
              final freeSpace = freeSpaceMatch != null ? (int.parse(freeSpaceMatch.group(1)!) ~/ (1024 * 1024)) : 0;
              final fileSystem = fileSystemMatch?.group(1)?.trim() ?? 'Unknown';

              disks.add(DiskInfo(
                name: name,
                mountPoint: mountPoint,
                fileSystem: fileSystem,
                totalSpace: size,
                freeSpace: freeSpace,
              ));
            }
          }
        }
      } else if (io.Platform.isLinux) {
        final result = await io.Process.run('df', ['-h']);
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().trim().split('\n');
          // 璺宠繃鏍囬琛?          for (int i = 1; i < lines.length; i++) {
            final parts = lines[i].trim().split(RegExp(r'\s+'));
            if (parts.length >= 6) {
              final mountPoint = parts[5];
              // 璺宠繃绯荤粺鐗规畩鍒嗗尯
              if (!mountPoint.startsWith('/proc') && !mountPoint.startsWith('/sys')) {
                disks.add(DiskInfo(
                  name: parts[0],
                  mountPoint: mountPoint,
                  fileSystem: parts[1],
                  totalSpace: 0,                  freeSpace: 0,
                ));
              }
            }
          }
        }
      } else if (io.Platform.isMacOS) {
        final result = await io.Process.run('df', ['-h']);
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().trim().split('\n');
          // 璺宠繃鏍囬琛?          for (int i = 1; i < lines.length; i++) {
            final parts = lines[i].trim().split(RegExp(r'\s+'));
            if (parts.length >= 6) {
              disks.add(DiskInfo(
                name: parts[0],
                mountPoint: parts[5],
                fileSystem: parts[1],
                totalSpace: 0,
                freeSpace: 0,
              ));
            }
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('鑾峰彇纾佺洏淇℃伅閿欒: $e', 'SystemInfoMonitor');
    }
    return disks;
  }

  Future<List<NetworkInterfaceInfo>> _getNetworkInterfaces() async {
    final interfaces = <NetworkInterfaceInfo>[];
    try {
      if (kIsWeb) return interfaces;

      if (io.Platform.isWindows) {
        final result = await io.Process.run('ipconfig', ['/all']);
        if (result.exitCode == 0) {
          // 绠€鍖栧疄鐜帮紝瀹為檯瑙ｆ瀽闇€瑕佹洿澶嶆潅鐨勯€昏緫
          final output = result.stdout.toString();
          final adapterMatches = RegExp(r'((?:Ethernet adapter|Wireless LAN adapter).+?)\r\n').allMatches(output);
          for (final match in adapterMatches) {
            interfaces.add(NetworkInterfaceInfo(
              name: match.group(1)?.trim() ?? 'Unknown',
              macAddress: 'Unknown',
              ipAddresses: ['Unknown'],
              isUp: true,
            ));
          }
        }
      } else if (io.Platform.isLinux || io.Platform.isMacOS) {
        final result = await io.Process.run('ifconfig', []);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final interfaceMatches = RegExp(r'([a-zA-Z0-9]+):').allMatches(output);
          for (final match in interfaceMatches) {
            interfaces.add(NetworkInterfaceInfo(
              name: match.group(1)?.trim() ?? 'Unknown',
              macAddress: 'Unknown',
              ipAddresses: ['Unknown'],
              isUp: true,
            ));
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('鑾峰彇缃戠粶鎺ュ彛淇℃伅閿欒: $e', 'SystemInfoMonitor');
    }
    return interfaces;
  }

  Future<String> _getGpuInfo() async {
    try {
      if (kIsWeb) return 'Web娴忚鍣?;

      if (io.Platform.isWindows) {
        final result = await io.Process.run('powershell', [
          '-Command',
          '(Get-CimInstance Win32_VideoController).Name | Select-Object -First 1'
        ]);
        if (result.exitCode == 0) {
          final output = result.stdout.toString().trim();
          if (output.isNotEmpty) {
            return output;
          }
        }
      } else if (io.Platform.isMacOS) {
        final result = await io.Process.run('/usr/sbin/system_profiler', ['SPDisplaysDataType']);
        if (result.exitCode == 0) {
          final match = RegExp(r'Chipset Model:\s*(.+)').firstMatch(result.stdout.toString());
          if (match != null) return match.group(1)!.trim();
        }
      } else if (io.Platform.isLinux) {
        // 瀵逛簬Linux锛屾垜浠渶瑕佹墽琛屼袱娆″懡浠わ細棣栧厛鑾峰彇GPU璁惧ID锛岀劧鍚庤幏鍙栬缁嗕俊鎭?        final deviceIdResult = await io.Process.run('/bin/sh', [
          '-c', 'lspci | grep -i vga | cut -d" " -f 1'
        ]);
        if (deviceIdResult.exitCode == 0 && deviceIdResult.stdout.toString().trim().isNotEmpty) {
          final deviceId = deviceIdResult.stdout.toString().trim();
          final result = await io.Process.run('lspci', ['-v', '-s', deviceId]);
          if (result.exitCode == 0) {
            final match = RegExp(r'VGA compatible controller:\s*(.+)').firstMatch(result.stdout.toString());
            if (match != null) {
              return match.group(1)?.trim() ?? '鏈煡GPU';
            }
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('鑾峰彇GPU淇℃伅閿欒: $e', 'SystemInfoMonitor');
    }

    return '鏈煡GPU';
  }

  Future<String> _getMotherboardInfo() async {
    try {
      if (kIsWeb) return 'Web娴忚鍣?;

      if (io.Platform.isWindows) {
        final result = await io.Process.run('wmic', ['baseboard', 'get', 'Product,Manufacturer', '/format:list']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final manufacturerMatch = RegExp(r'Manufacturer=(.+)').firstMatch(output);
          final productMatch = RegExp(r'Product=(.+)').firstMatch(output);

          final manufacturer = manufacturerMatch?.group(1)?.trim() ?? '';
          final product = productMatch?.group(1)?.trim() ?? '';

          return '$manufacturer $product'.trim();
        }
      } else if (io.Platform.isLinux) {
        final result = await io.Process.run('dmidecode', ['-t', 'baseboard']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final manufacturerMatch = RegExp(r'Manufacturer:\s*(.+)').firstMatch(output);
          final productMatch = RegExp(r'Product Name:\s*(.+)').firstMatch(output);

          final manufacturer = manufacturerMatch?.group(1)?.trim() ?? '';
          final product = productMatch?.group(1)?.trim() ?? '';

          return '$manufacturer $product'.trim();
        }
      }
    } catch (e) {
      LogManager.logWarning('鑾峰彇涓绘澘淇℃伅閿欒: $e', 'SystemInfoMonitor');
    }
    return '鏈煡涓绘澘';
  }
}\n\n
