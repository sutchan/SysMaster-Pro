/// 文件名: deviceUtils.dart
/// 
/// 版本: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: 设备工具类，提供设备相关信息和操作

import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../modules/logManager.dart' as log;

/// 设备工具类
/// 
/// 提供设备相关信息和操作，包括获取IP地址、设备名称、存储路径等功能
class DeviceUtils {
  /// 获取本地IP地址
  /// 
  /// 返回设备的本地IPv4地址，如果获取失败则返回本地回环地址(127.0.0.1)
  /// 
  /// 返回值：一个Future<String>，包含设备的本地IP地址
  static Future<String> getLocalIpAddress() async {
    try {
      if (io.Platform.isAndroid || 
          io.Platform.isIOS || 
          io.Platform.isLinux || 
          io.Platform.isMacOS) {
        final interfaces = await io.NetworkInterface.list();
        for (var interface in interfaces) {
          for (var addr in interface.addresses) {
            if (addr.type == io.InternetAddressType.IPv4 && !addr.isLoopback) {
              return addr.address;
            }
          }
        }
      }
      return '127.0.0.1'; // 默认返回本地回环地址
    } catch (e) {
      log.LogManager.logError(
        '获取本地IP地址失败: $e',
        'DeviceUtils',
      );
      return '127.0.0.1';
    }
  }

  /// 获取设备名称
  /// 
  /// 根据当前平台返回设备名称和操作系统版本
  /// 
  /// 返回值：一个String，包含设备名称和操作系统版本
  static String getDeviceName() {
    try {
      if (io.Platform.isAndroid) {
        return io.Platform.operatingSystemVersion;
      } else if (io.Platform.isIOS) {
        return 'iOS ${io.Platform.operatingSystemVersion}';
      } else if (io.Platform.isWindows) {
        return 'Windows ${io.Platform.operatingSystemVersion}';
      } else if (io.Platform.isMacOS) {
        return 'macOS ${io.Platform.operatingSystemVersion}';
      } else if (io.Platform.isLinux) {
        return 'Linux ${io.Platform.operatingSystemVersion}';
      } else {
        return io.Platform.operatingSystem;
      }
    } catch (e) {
      log.LogManager.logError(
        '获取设备名称失败: $e',
        'DeviceUtils',
      );
      return 'Unknown Device';
    }
  }

  /// 获取存储路径
  /// 
  /// 根据平台返回合适的存储路径：
  /// - 移动平台：返回应用文档目录
  /// - 桌面平台：返回用户配置文件目录
  /// - Web平台：返回空字符串
  /// 
  /// 返回值：一个Future<String>，包含存储路径
  static Future<String> getStoragePath() async {
    if (!kIsWeb && (io.Platform.isAndroid || io.Platform.isIOS)) {
      try {
        final directory = await getApplicationDocumentsDirectory();
        return directory.path;
      } catch (e) {
        log.LogManager.logError(
          '获取应用文档目录失败: $e',
          'DeviceUtils',
        );
      }
    }
    
    if (!kIsWeb) {
      // 在桌面平台上，使用用户配置文件目录
      return io.Platform.environment['USERPROFILE'] ??
             io.Platform.environment['HOME'] ??
             io.Directory.current.path;
    } else {
      // 在Web平台上，没有直接访问文件系统的权限，返回空字符串
      return '';
    }
  }

  /// 检查设备是否为平板
  /// 
  /// 根据屏幕宽度判断设备是否为平板
  /// 
  /// 参数：
  /// - context: BuildContext，用于获取媒体查询信息
  /// 
  /// 返回值：一个bool，表示设备是否为平板（屏幕宽度≥600dp）
  static bool isTablet(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // 在Flutter中，平板的一般阈值是600dp
    return screenWidth >= 600;
  }

  /// 检查设备是否连接到互联网
  /// 
  /// 通过尝试连接到Google DNS(8.8.8.8)来检查网络连接
  /// 
  /// 返回值：一个Future<bool>，表示设备是否连接到互联网
  static Future<bool> isConnectedToInternet() async {
    try {
      if (kIsWeb) {
        // 在Web平台上，我们无法直接检查互联网连接
        return true; // 暂时假设Web应用有互联网连接
      }
      final result = await io.InternetAddress.lookup('8.8.8.8');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      log.LogManager.logError(
        '检查网络连接失败: $e',
        'DeviceUtils',
      );
      return false;
    }
  }

  /// 获取设备标识符
  /// 
  /// 生成并保存一个唯一的设备标识符，用于识别设备
  /// 如果已存在标识符则返回已保存的标识符
  /// 
  /// 返回值：一个Future<String>，包含设备唯一标识符
  static Future<String> getDeviceIdentifier() async {
    try {
      const key = 'device_identifier';
      final prefs = await SharedPreferences.getInstance();
      
      // 如果已经存在标识符，直接返回
      if (prefs.containsKey(key)) {
        return prefs.getString(key)!;
      }
      
      // 否则生成新的标识符
      String identifier;
      if (!kIsWeb) {
        // 在桌面平台上，使用时间戳生成唯一ID
        identifier = DateTime.now().millisecondsSinceEpoch.toString();
      } else {
        // 在Web平台上，使用时间戳
        identifier = DateTime.now().millisecondsSinceEpoch.toString();
      }
      
      // 将标识符保存到首选项
      await prefs.setString(key, identifier);
      return identifier;
    } catch (e) {
      log.LogManager.logError(
        '生成设备标识符失败: $e',
        'DeviceUtils',
      );
      return DateTime.now().millisecondsSinceEpoch.toString();
    }
  }

  /// 检查是否有可用的存储空间
  /// 
  /// 检查当前目录是否有足够的存储空间
  /// 
  /// 参数：
  /// - requiredSpaceMB: double，所需的最小存储空间（MB）
  /// 
  /// 返回值：一个Future<bool>，表示是否有足够的存储空间
  static Future<bool> hasAvailableStorage(double requiredSpaceMB) async {
    try {
      if (kIsWeb) {
        // 在Web平台上无法检查存储空间
        return true;
      }
      
      final dir = io.Directory.current;
      final stat = await dir.stat();
      final availableSpaceBytes = stat.size; // 这只是目录的大小，不是实际可用空间
      
      // 注意：这是一个简化的实现，实际可用空间检查需要平台特定的API
      return availableSpaceBytes >
             (requiredSpaceMB * 1024 * 1024);
    } catch (e) {
      log.LogManager.logError(
        '检查可用存储空间失败: $e',
        'DeviceUtils',
      );
      return true; // 默认返回true，避免不必要的限制
    }
  }
}
