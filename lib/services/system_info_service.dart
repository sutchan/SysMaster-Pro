/ 文件鍚? system_info_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-02
// 作者? Sut
// 描述: 系统信息服务锛岀敤浜庤幏鍙栫郴缁熷熀鏈俊鎭€佺鐩樹俊鎭拰系统鍋ュ悍状态
import 'dart:io';
import '../models/disk_info.dart';
// 系统信息服务锛岀敤浜庤幏鍙栫郴缁熺浉鍏充俊鎭?
// 实现浜嗗崟渚嬫ā寮忥紝鎻愪緵系统信息鐨勮幏鍙栨柟娉?
class SystemInfoService {
  static final SystemInfoService _instance = SystemInfoService._internal();
  // 宸ュ巶鏋勯€犲嚱鏁帮紝返回鍗曚緥实例
  factory SystemInfoService() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  SystemInfoService._internal();
  // 鑾峰彇系统姒傝信息
  // 鍖呮嫭鎿嶄綔系统鍚嶇О銆佺増鏈€佹灦鏋勫拰杩愯时间
  Future<Map<String, dynamic>> getSystemOverview() async {
    try {
      // 鑾峰彇鎿嶄綔系统鍩烘湰信息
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
      // 鑾峰彇系统杩愯时间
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
  // 鑾峰彇磁盘信息鍒楄〃
  // 返回鎵€鏈夐€昏緫磁盘鐨勮缁嗕俊鎭紝鍖呮嫭瀹归噺銆佷娇鐢ㄦ儏鍐电瓑
  Future<List<DiskInfo>> getDisks() async {
    try {
      final disks = <DiskInfo>[];
      // 鑾峰彇閫昏緫磁盘信息
      final result = await Process.run('wmic', [
        'logicaldisk',
        'get',
        'DeviceID,FileSystem,Size,FreeSpace',
        '/format:list'
      ]);
      final output = result.stdout.toString();
      final diskLines = output.split('\n');
      Map<String, String>? currentDisk;
      for (final line in diskLines) {
        final trimmedLine = line.trim();
        if (trimmedLine.isEmpty) {
          if (currentDisk != null && currentDisk.containsKey('DeviceID')) {
            // 处理褰撳墠磁盘信息
            final driveLetter = currentDisk['DeviceID']!;
            final fileSystem = currentDisk['FileSystem'] ?? '';
            // 瑙ｆ瀽磁盘瀹归噺信息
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
          currentDisk ??= <String, String>{};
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
  // 鑾峰彇系统鍋ュ悍状态
  // 鍖呮嫭CPU娓╁害銆侀鎵囬€熷害鍜岀數姹犵姸鎬?
  Future<Map<String, dynamic>> getSystemHealth() async {
    try {
      // 鑾峰彇鐢垫睜信息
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
            // Win32_TemperatureProbe返回鐨勬俯搴﹀崟浣嶆槸0.1鎽勬皬搴︼紝闇€瑕佽浆鎹负鎽勬皬搴?
            cpuTemperature = temp / 10.0;
            break;
          }
        }
        // 濡傛灉浣跨敤Win32_TemperatureProbe鑾峰彇错误锛屽皾璇曚娇鐢∕SAcpi_ThermalZoneTemperature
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
              // MSAcpi_ThermalZoneTemperature返回鐨勬俯搴﹀崟浣嶆槸0.1寮€灏旀枃锛岄渶瑕佽浆鎹负鎽勬皬搴?
              cpuTemperature = temp / 10.0 - 273.15;
              break;
            }
          }
        }
      } catch (e) {
        // 濡傛灉鑾峰彇娓╁害错误锛屼娇鐢ㄩ粯璁ゅ€?
        cpuTemperature = 0.0;
      }
      // 鑾峰彇椋庢墖速度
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
        // 濡傛灉鑾峰彇椋庢墖速度错误锛屼娇鐢ㄩ粯璁ゅ€?
        fanSpeed = 0;
      }
      // 鍒ゆ柇CPU娓╁害状态
      String cpuTemperatureStatus = 'normal';
      if (cpuTemperature > 70) {
        cpuTemperatureStatus = 'high';
      } else if (cpuTemperature > 50) {
        cpuTemperatureStatus = 'warning';
      }
      // 鍒ゆ柇椋庢墖速度状态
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
  // 鑾峰彇系统启动时间
  // 返回系统鏈€鍚庝竴娆″惎鍔ㄧ殑时间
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
  // 鑾峰彇系统杩愯时间
  // 返回系统浠庡惎鍔ㄥ埌鐜板湪鐨勮繍琛屾椂闀?
  Future<Duration> getUptime() async {
    try {
      final bootTime = await getBootTime();
      return DateTime.now().difference(bootTime);
    } catch (e) {
      // 鍙戠敓閿欒鏃惰繑鍥?鏃堕暱
      return Duration.zero;
    }
  }
}
