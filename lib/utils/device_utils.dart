import 'dart:io';
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../modules/log_manager.dart' as log;

/// 设备工具类，提供系统信息获取和设备相关功能
class DeviceUtils {
  /// 获取计算机名称
  static Future<String?> getComputerName() async {
    try {
      if (Platform.isWindows) {
        final result = await Process.run('hostname', []);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      } else if (Platform.isLinux || Platform.isMacOS) {
        final result = await Process.run('hostname', []);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      }
    } catch (e) {
      log.LogManager.logError('获取计算机名称失败: $e', 'DeviceUtils');
    }
    return null;
  }

  /// 获取操作系统版本
  static Future<String?> getOsVersion() async {
    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取Windows版本信息
        final result = await Process.run(
          'powershell',
          ['(Get-CimInstance Win32_OperatingSystem).Caption + " " + (Get-CimInstance Win32_OperatingSystem).Version'],
        );
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      } else if (Platform.isLinux) {
        final result = await Process.run('cat', ['/etc/os-release']);
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          String? name, version;
          for (var line in lines) {
            if (line.startsWith('PRETTY_NAME=')) {
              name = line.split('=')[1].replaceAll('"', '');
            } else if (line.startsWith('VERSION_ID=')) {
              version = line.split('=')[1].replaceAll('"', '');
            }
          }
          return name ?? version ?? 'Linux';
        }
      } else if (Platform.isMacOS) {
        final result = await Process.run('sw_vers', ['-productName', '-productVersion']);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim().replaceAll('\n', ' ');
        }
      }
      // 返回Dart提供的基本信息
      return '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
    } catch (e) {
      log.LogManager.logError('获取操作系统版本失败: $e', 'DeviceUtils');
    }
    return null;
  }

  /// 获取CPU信息
  static Future<String?> getCpuInfo() async {
    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取CPU信息
        final result = await Process.run(
          'powershell',
          ['(Get-CimInstance Win32_Processor).Name'],
        );
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      } else if (Platform.isLinux) {
        final result = await Process.run('cat', ['/proc/cpuinfo']);
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          for (var line in lines) {
            if (line.startsWith('model name')) {
              return line.split(':')[1].trim();
            }
          }
        }
      } else if (Platform.isMacOS) {
        final result = await Process.run('sysctl', ['-n', 'machdep.cpu.brand_string']);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      }
    } catch (e) {
      log.LogManager.logError('获取CPU信息失败: $e', 'DeviceUtils');
    }
    return null;
  }

  /// 获取总内存大小（字节）
  static Future<int?> getTotalMemory() async {
    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取内存信息
        final result = await Process.run(
          'powershell',
          ['(Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory'],
        );
        if (result.exitCode == 0) {
          return int.tryParse(result.stdout.toString().trim());
        }
      } else if (Platform.isLinux) {
        final result = await Process.run('cat', ['/proc/meminfo']);
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          for (var line in lines) {
            if (line.startsWith('MemTotal:')) {
              final memTotal = int.tryParse(line.split(':')[1].trim().split(' ')[0]);
              return memTotal != null ? memTotal * 1024 : null; // 转换为字节
            }
          }
        }
      } else if (Platform.isMacOS) {
        final result = await Process.run('sysctl', ['-n', 'hw.memsize']);
        if (result.exitCode == 0) {
          return int.tryParse(result.stdout.toString().trim());
        }
      }
    } catch (e) {
      log.LogManager.logError('获取总内存失败: $e', 'DeviceUtils');
    }
    return null;
  }

  /// 获取本地IP地址
  static Future<String?> getLocalIpAddress() async {
    try {
      final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
      for (var interface in interfaces) {
        // 跳过回环接口和无效接口
        if (interface.name == 'lo' || interface.addresses.isEmpty) continue;
        
        for (var address in interface.addresses) {
          // 返回第一个有效的IPv4地址
          if (address.type == InternetAddressType.IPv4) {
            return address.address;
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取本地IP地址失败: $e', 'DeviceUtils');
    }
    return null;
  }

  /// 获取设备存储路径
  static Future<String> getStoragePath() async {
    if (Platform.isAndroid || Platform.isIOS) {
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    } else {
      // 桌面平台使用用户目录
      return Platform.environment['USERPROFILE'] ?? 
             Platform.environment['HOME'] ?? 
             Directory.current.path;
    }
  }

  /// 检查设备是否为平板
  static bool isTablet(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth >= 600; // 600dp是Flutter Material Design的平板阈值
  }

  /// 检查是否连接到互联网
  static Future<bool> isConnectedToInternet() async {
    try {
      final result = await InternetAddress.lookup('8.8.8.8');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// 获取设备唯一标识符
  static Future<String> getDeviceIdentifier() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'device_identifier';
      
      // 检查是否已经有存储的标识符
      if (prefs.containsKey(key)) {
        return prefs.getString(key)!;
      }
      
      // 生成新的唯一标识符
      String identifier;
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        // 桌面平台使用机器信息生成标识符
        final cpuInfo = await getCpuInfo() ?? '';
        final memoryInfo = await getTotalMemory() ?? 0;
        identifier = '$cpuInfo-$memoryInfo-${DateTime.now().millisecondsSinceEpoch}';
      } else {
        // 移动平台使用时间戳和随机数
        identifier = DateTime.now().millisecondsSinceEpoch.toString() + 
                    (1000000 + Random().nextInt(9000000)).toString();
      }
      
      // 存储标识符
      await prefs.setString(key, identifier);
      return identifier;
    } catch (e) {
      log.LogManager.logError('获取设备标识符失败: $e', 'DeviceUtils');
      return DateTime.now().millisecondsSinceEpoch.toString();
    }
  }
}
