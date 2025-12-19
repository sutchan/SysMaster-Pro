// 文件�?system_info_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-02
// 作�? Sut
// 描述: 系统信息服务锛岀敤浜庤幏鍙栫郴缁熷熀鏈俊鎭佺鐩樹俊鎭拰系统鍋悍状�?
import 'dart:io';
import '../models/disk_info.dart';
// 系统信息服务锛岀敤浜庤幏鍙栫郴缁熺浉鍏充俊鎭
// 实现浜嗗崟渚嬫寮�? 鎻愪緵系统信息鐨勮幏鍙栨柟娉
class SystemInfoService {
  static final SystemInfoService _instance = SystemInfoService._internal();
  // 宸巶鏋勯犲嚱鏁帮, 返回鍗曚緥实�?
  factory SystemInfoService() {
    return _instance;
  }
  // 绉佹湁鏋勯犲嚱鏁
  SystemInfoService._internal();
  // 鑾峰彇系统概览信�?
  // 鍖呮嫭操作系统鍚嶇銆佺増鏈佹灦鏋勫拰杩愯时间
  Future<Map<String, dynamic>> getSystemOverview() async {
    try {
      // 鑾峰彇操作系统鍩烘湰信息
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
      // 鑾峰彇系统杩愯时�?
      final uptime = await getUptime();
      final uptimeStr = '${uptime.inHours}h ${uptime.inMinutes % 60}m';
      return {
        'osName': osInfo['Caption'] ?? 'Windows',
        'osVersion': osInfo['Version'] ?? 'Unknown',
        'architecture': osInfo['OSArchitecture'] ?? 'x64',
        'uptime': uptimeStr,
      };
    } catch (e) {
      // 发生閿欒鏃惰繑鍥為粯�?
      return {
        'osName': 'Windows',
        'osVersion': 'Unknown',
        'architecture': 'x64',
        'uptime': '0h 0m',
      };
    }
  }
  // 鑾峰彇磁盘信息鍒�?
  // 返回鎵鏈夐昏緫磁盘鐨勮缁嗕俊�? 鍖呮嫭瀹归噺銆佷娇鐢儏鍐电�?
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
      Map<String, String>? currentDisk = null;
      for (final line in diskLines) {
        final trimmedLine = line.trim();
        if (trimmedLine.isEmpty) {
          if (currentDisk != null && currentDisk.containsKey('DeviceID')) {
            // 处理当前磁盘信息
            final driveLetter = currentDisk['DeviceID']!;
            final fileSystem = currentDisk['FileSystem'] ?? '';
            // 解析磁盘大小信息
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
      // 发生閿欒鏃惰繑鍥炵鍒�?
      return [];
    }
  }
  // 鑾峰彇系统鍋悍状�?
  // 鍖呮嫭CPU娓害銆侀鎵囬熷害鍜岀數姹犵状�?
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
      // 鑾峰彇CPU娓害
      double cpuTemperature = 0.0;
      try {
        // 灏濊瘯使用Win32_TemperatureProbe鑾峰彇CPU娓害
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
            // Win32_TemperatureProbe返回鐨勬俯搴崟浣嶆槸0.1鎽勬皬搴, 闇瑕佽浆鎹负鎽勬皬搴
            cpuTemperature = temp / 10.0;
            break;
          }
        }
        // 濡傛灉使用Win32_TemperatureProbe鑾峰彇错误锛屽皾璇曚娇鐢SAcpi_ThermalZoneTemperature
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
              // MSAcpi_ThermalZoneTemperature返回鐨勬俯搴崟浣嶆槸0.1寮灏旀枃锛岄渶瑕佽浆鎹负鎽勬皬�?
              cpuTemperature = temp / 10.0 - 273.15;
              break;
            }
          }
        }
      } catch (e) {
        // 濡傛灉鑾峰彇娓害错误锛屼娇鐢粯璁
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
        // 濡傛灉鑾峰彇椋庢墖速度错误锛屼娇鐢粯璁
        fanSpeed = 0;
      }
      // 鍒柇CPU娓害状�?
      String cpuTemperatureStatus = 'normal';
      if (cpuTemperature > 70) {
        cpuTemperatureStatus = 'high';
      } else if (cpuTemperature > 50) {
        cpuTemperatureStatus = 'warning';
      }
      // 鍒柇椋庢墖速度状�?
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
      // 发生閿欒鏃惰繑鍥為粯�?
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
  // 鑾峰彇系统启动时�?
  // 返回系统鏈鍚庝竴娆惎鍔殑时间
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
      // 发生閿欒鏃惰繑鍥炲綋鍓嶆椂闂
      return DateTime.now();
    }
  }
  // 鑾峰彇系统杩愯时�?
  // 返回系统浠庡惎鍔埌鐜板湪鐨勮繍琛屾椂闀
  Future<Duration> getUptime() async {
    try {
      final bootTime = await getBootTime();
      return DateTime.now().difference(bootTime);
    } catch (e) {
      // 发生閿欒鏃惰繑鍥鏃堕�?
      return Duration.zero;
    }
  }
}
