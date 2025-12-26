// 文件名: system_info_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-02
// 作者: Sut
// 描述: 系统信息服务，用于获取系统基础信息、配置信息和系统健康状态
import 'dart:io';
import '../models/disk_info.dart';

// 系统信息服务，用于获取系统相关信息
// 实现了单例模式，提供系统信息的获取方法
class SystemInfoService {
  static final SystemInfoService _instance = SystemInfoService._internal();
  // 工厂构造函数，返回单例实例
  factory SystemInfoService() {
    return _instance;
  }
  // 私有构造函数
  SystemInfoService._internal();

  // 获取系统概览信息
  // 包括操作系统名称、版本信息和运行时间
  Future<Map<String, dynamic>> getSystemOverview() async {
    try {
      // 获取操作系统基本信息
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
      // 获取系统运行时间
      final uptime = await getUptime();
      final uptimeStr = '${uptime.inHours}h ${uptime.inMinutes % 60}m';
      return {
        'osName': osInfo['Caption'] ?? 'Windows',
        'osVersion': osInfo['Version'] ?? 'Unknown',
        'architecture': osInfo['OSArchitecture'] ?? 'x64',
        'uptime': uptimeStr,
      };
    } catch (e) {
      // 发生错误时返回默认值
      return {
        'osName': 'Windows',
        'osVersion': 'Unknown',
        'architecture': 'x64',
        'uptime': '0h 0m',
      };
    }
  }

  // 获取磁盘信息列表
  // 返回所有逻辑磁盘的详细信息，包括容量、使用情况
  Future<List<DiskInfo>> getDisks() async {
    try {
      final disks = <DiskInfo>[];
      // 获取逻辑磁盘信息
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
      // 发生错误时返回空列表
      return [];
    }
  }

  // 获取系统健康状态
  // 包括CPU温度、风扇速度和电池状态
  Future<Map<String, dynamic>> getSystemHealth() async {
    try {
      // 获取电池信息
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

      // 获取CPU温度
      double cpuTemperature = 0.0;
      try {
        // 尝试使用Win32_TemperatureProbe获取CPU温度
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
            // Win32_TemperatureProbe返回的温度单位是0.1摄氏度，需要转换为摄氏度
            cpuTemperature = temp / 10.0;
            break;
          }
        }

        // 如果使用Win32_TemperatureProbe获取失败，尝试使用MSAcpi_ThermalZoneTemperature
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
              // MSAcpi_ThermalZoneTemperature返回的温度单位是0.1开尔文，需要转换为摄氏度
              cpuTemperature = temp / 10.0 - 273.15;
              break;
            }
          }
        }
      } catch (e) {
        // 如果获取温度错误，使用默认值
        cpuTemperature = 0.0;
      }

      // 获取风扇速度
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
        // 如果获取风扇速度错误，使用默认值
        fanSpeed = 0;
      }

      // 判断CPU温度状态
      String cpuTemperatureStatus = 'normal';
      if (cpuTemperature > 70) {
        cpuTemperatureStatus = 'high';
      } else if (cpuTemperature > 50) {
        cpuTemperatureStatus = 'warning';
      }

      // 判断风扇速度状态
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
      // 发生错误时返回默认值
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

  // 获取系统启动时间
  // 返回系统最后一次启动的时间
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
      // 发生错误时返回当前时间
      return DateTime.now();
    }
  }

  // 获取系统运行时间
  // 返回系统从启动到现在的运行时长
  Future<Duration> getUptime() async {
    try {
      final bootTime = await getBootTime();
      return DateTime.now().difference(bootTime);
    } catch (e) {
      // 发生错误时返回零时长
      return Duration.zero;
    }
  }
}
