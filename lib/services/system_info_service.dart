// 鏂囦欢鍚? system_info_service.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 18:37
// 浣滆€? Sut
// 鎻忚堪: 绯荤粺淇℃伅鏈嶅姟锛岀敤浜庤幏鍙栫郴缁熷熀纭€淇℃伅銆侀厤缃俊鎭拰绯荤粺鍋ュ悍鐘舵€?
import 'dart:io';
import '../models/disk_info.dart';

// 绯荤粺淇℃伅鏈嶅姟锛岀敤浜庤幏鍙栫郴缁熺浉鍏充俊鎭?
// 瀹炵幇浜嗗崟渚嬫ā寮忥紝鎻愪緵绯荤粺淇℃伅鐨勮幏鍙栨柟娉?
class SystemInfoService {
  static final SystemInfoService _instance = SystemInfoService._internal();
  // 宸ュ巶鏋勯€犲嚱鏁帮紝杩斿洖鍗曚緥瀹炰緥
  factory SystemInfoService() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  SystemInfoService._internal();

  // 鑾峰彇绯荤粺姒傝淇℃伅
  // 鍖呮嫭鎿嶄綔绯荤粺鍚嶇О銆佺増鏈俊鎭拰杩愯鏃堕棿
  Future<Map<String, dynamic>> getSystemOverview() async {
    try {
      // 鑾峰彇鎿嶄綔绯荤粺鍩烘湰淇℃伅
      final result = await Process.run('wmic',
          ['os', 'get', 'Caption,Version,OSArchitecture', '/format:list']);
      final output = result.stdout.toString();
      final osInfo = <String, String>{};
      for (final line in output.split('\n')) {
        final parts = line.split('=');
        if (parts.length == 2) {
          osInfo[parts[0].trim()] = parts[1].trim();
        }
      }
      // 鑾峰彇绯荤粺杩愯鏃堕棿
      final uptime = await getUptime();
      final uptimeStr = '${uptime.inHours}h ${uptime.inMinutes % 60}m';
      return {
        'osName': osInfo['Caption'] ?? 'Windows',
        'osVersion': osInfo['Version'] ?? 'Unknown',
        'architecture': osInfo['OSArchitecture'] ?? 'x64',
        'uptime': uptimeStr,
      };
    } catch (e) {
      // 鍙戠敓閿欒鏃惰繑鍥為粯璁ゅ€?
      return {
        'osName': 'Windows',
        'osVersion': 'Unknown',
        'architecture': 'x64',
        'uptime': '0h 0m',
      };
    }
  }

  // 鑾峰彇纾佺洏淇℃伅鍒楄〃
  // 杩斿洖鎵€鏈夐€昏緫纾佺洏鐨勮缁嗕俊鎭紝鍖呮嫭瀹归噺銆佷娇鐢ㄦ儏鍐?
  Future<List<DiskInfo>> getDisks() async {
    try {
      final disks = <DiskInfo>[];
      // 鑾峰彇閫昏緫纾佺洏淇℃伅
      final result = await Process.run('wmic', [
        'logicaldisk',
        'get',
        'DeviceID,FileSystem,Size,FreeSpace',
        '/format:list'
      ]);
      final output = result.stdout.toString();
      final diskLines = output.split('\n');
      Map<String, String>? currentDisk = null;
      for (final line in diskLines) {
        final trimmedLine = line.trim();
        if (trimmedLine.isEmpty) {
          if (currentDisk != null && currentDisk.containsKey('DeviceID')) {
            // 澶勭悊褰撳墠纾佺洏淇℃伅
            final driveLetter = currentDisk['DeviceID']!;
            final fileSystem = currentDisk['FileSystem'] ?? '';
            // 瑙ｆ瀽纾佺洏澶у皬淇℃伅
            final totalSizeStr = currentDisk['Size'] ?? '0';
            final freeSpaceStr = currentDisk['FreeSpace'] ?? '0';
            final totalSize = int.tryParse(totalSizeStr) ?? 0;
            final freeSize = int.tryParse(freeSpaceStr) ?? 0;
            final usedSize = totalSize - freeSize;
            if (totalSize > 0) {
              disks.add(DiskInfo(
                driveLetter: driveLetter,
                name: '',
                fileSystem: fileSystem,
                totalSize: totalSize,
                usedSize: usedSize,
                freeSize: freeSize,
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
      // 鍙戠敓閿欒鏃惰繑鍥炵┖鍒楄〃
      return [];
    }
  }

  // 鑾峰彇绯荤粺鍋ュ悍鐘舵€?
  // 鍖呮嫭CPU娓╁害銆侀鎵囬€熷害鍜岀數姹犵姸鎬?
  Future<Map<String, dynamic>> getSystemHealth() async {
    try {
      // 鑾峰彇鐢垫睜淇℃伅
      final batteryResult = await Process.run('wmic', [
        'path',
        'Win32_Battery',
        'get',
        'BatteryStatus,EstimatedChargeRemaining',
        '/format:list'
      ]);
      final batteryOutput = batteryResult.stdout.toString();
      final batteryInfo = <String, String>{};
      for (final line in batteryOutput.split('\n')) {
        final parts = line.split('=');
        if (parts.length == 2) {
          batteryInfo[parts[0].trim()] = parts[1].trim();
        }
      }
      final batteryLevel =
          int.tryParse(batteryInfo['EstimatedChargeRemaining'] ?? '0') ?? 0;
      final batteryStatus =
          batteryInfo['BatteryStatus'] == '2' ? 'charging' : 'discharging';

      // 鑾峰彇CPU娓╁害
      double cpuTemperature = 0.0;
      try {
        // 灏濊瘯浣跨敤Win32_TemperatureProbe鑾峰彇CPU娓╁害
        final tempResult = await Process.run('wmic', [
          'path',
          'Win32_TemperatureProbe',
          'get',
          'CurrentReading',
          '/format:list'
        ]);
        final tempOutput = tempResult.stdout.toString();
        for (final line in tempOutput.split('\n')) {
          if (line.startsWith('CurrentReading')) {
            final tempStr = line.split('=')[1].trim();
            final temp = int.tryParse(tempStr) ?? 0;
            // Win32_TemperatureProbe杩斿洖鐨勬俯搴﹀崟浣嶆槸0.1鎽勬皬搴︼紝闇€瑕佽浆鎹负鎽勬皬搴?
            cpuTemperature = temp / 10.0;
            break;
          }
        }

        // 濡傛灉浣跨敤Win32_TemperatureProbe鑾峰彇澶辫触锛屽皾璇曚娇鐢∕SAcpi_ThermalZoneTemperature
        if (cpuTemperature == 0.0) {
          final acpiResult = await Process.run('wmic', [
            'path',
            'MSAcpi_ThermalZoneTemperature',
            'get',
            'CurrentTemperature',
            '/format:list'
          ]);
          final acpiOutput = acpiResult.stdout.toString();
          for (final line in acpiOutput.split('\n')) {
            if (line.startsWith('CurrentTemperature')) {
              final tempStr = line.split('=')[1].trim();
              final temp = int.tryParse(tempStr) ?? 0;
              // MSAcpi_ThermalZoneTemperature杩斿洖鐨勬俯搴﹀崟浣嶆槸0.1寮€灏旀枃锛岄渶瑕佽浆鎹负鎽勬皬搴?
              cpuTemperature = temp / 10.0 - 273.15;
              break;
            }
          }
        }
      } catch (e) {
        // 濡傛灉鑾峰彇娓╁害閿欒锛屼娇鐢ㄩ粯璁ゅ€?
        cpuTemperature = 0.0;
      }

      // 鑾峰彇椋庢墖閫熷害
      int fanSpeed = 0;
      try {
        final fanResult = await Process.run('wmic',
            ['path', 'Win32_Fan', 'get', 'CurrentSpeed', '/format:list']);
        final fanOutput = fanResult.stdout.toString();
        for (final line in fanOutput.split('\n')) {
          if (line.startsWith('CurrentSpeed')) {
            final fanStr = line.split('=')[1].trim();
            fanSpeed = int.tryParse(fanStr) ?? 0;
            break;
          }
        }
      } catch (e) {
        // 濡傛灉鑾峰彇椋庢墖閫熷害閿欒锛屼娇鐢ㄩ粯璁ゅ€?
        fanSpeed = 0;
      }

      // 鍒ゆ柇CPU娓╁害鐘舵€?
      String cpuTemperatureStatus = 'normal';
      if (cpuTemperature > 70) {
        cpuTemperatureStatus = 'high';
      } else if (cpuTemperature > 50) {
        cpuTemperatureStatus = 'warning';
      }

      // 鍒ゆ柇椋庢墖閫熷害鐘舵€?
      String fanSpeedStatus = 'normal';
      if (fanSpeed > 3000) {
        fanSpeedStatus = 'high';
      } else if (fanSpeed > 1500) {
        fanSpeedStatus = 'warning';
      }

      return {
        'cpuTemperature': cpuTemperature,
        'cpuTemperatureStatus': cpuTemperatureStatus,
        'fanSpeed': fanSpeed,
        'fanSpeedStatus': fanSpeedStatus,
        'batteryStatus': batteryStatus,
        'batteryLevel': batteryLevel,
      };
    } catch (e) {
      // 鍙戠敓閿欒鏃惰繑鍥為粯璁ゅ€?
      return {
        'cpuTemperature': 0.0,
        'cpuTemperatureStatus': 'normal',
        'fanSpeed': 0,
        'fanSpeedStatus': 'normal',
        'batteryStatus': 'discharging',
        'batteryLevel': 0,
      };
    }
  }

  // 鑾峰彇绯荤粺鍚姩鏃堕棿
  // 杩斿洖绯荤粺鏈€鍚庝竴娆″惎鍔ㄧ殑鏃堕棿
  Future<DateTime> getBootTime() async {
    try {
      final result = await Process.run(
          'wmic', ['os', 'get', 'LastBootUpTime', '/format:list']);
      final output = result.stdout.toString();
      final bootTimeStr = output.split('=')[1].trim().substring(0, 14);
      final bootTime = DateTime.parse(
          '${bootTimeStr.substring(0, 4)}-${bootTimeStr.substring(4, 6)}-${bootTimeStr.substring(6, 8)} ${bootTimeStr.substring(8, 10)}:${bootTimeStr.substring(10, 12)}:${bootTimeStr.substring(12, 14)}');
      return bootTime;
    } catch (e) {
      // 鍙戠敓閿欒鏃惰繑鍥炲綋鍓嶆椂闂?
      return DateTime.now();
    }
  }

  // 鑾峰彇绯荤粺杩愯鏃堕棿
  // 杩斿洖绯荤粺浠庡惎鍔ㄥ埌鐜板湪鐨勮繍琛屾椂闀?
  Future<Duration> getUptime() async {
    try {
      final bootTime = await getBootTime();
      return DateTime.now().difference(bootTime);
    } catch (e) {
      // 鍙戠敓閿欒鏃惰繑鍥為浂鏃堕暱
      return Duration.zero;
    }
  }
}

