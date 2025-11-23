/// 文件名: systemUtils.dart
/// 
/// 版本: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: 系统工具类，提供平台信息、格式化和安全解析等通用功能

import 'dart:io';
import 'dart:convert';
import '../modules/logManager.dart' as log;

/// 系统工具类
/// 
/// 提供平台信息、格式化和安全解析等通用功能
class SystemUtils {
  /// 获取平台信息
  /// 
  /// 返回当前运行平台的名称，如Windows、macOS、Linux等
  static String getPlatformInfo() {
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isLinux) return 'Linux';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    return 'Unknown';
  }

  /// 检查当前平台是否为桌面平台
  /// 
  /// 返回true表示当前平台是桌面平台（Windows、macOS或Linux）
  /// 返回false表示当前平台是移动平台（Android或iOS）
  static bool isDesktopPlatform() {
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }

  /// 获取系统架构信息
  /// 
  /// 返回当前操作系统的版本信息
  static String getSystemArchitecture() {
    return Platform.operatingSystemVersion;
  }

  /// 安全地解码JSON字符串
  /// 
  /// [jsonString] 要解码的JSON字符串
  /// 
  /// 返回解码后的Map对象，解码失败返回null
  static Map<String, dynamic>? safeJsonDecode(String jsonString) {
    try {
      return jsonDecode(jsonString);
    } catch (e) {
      log.LogManager.logError(
        'Error decoding JSON: $e',
        'SystemUtils'
      );
      return null;
    }
  }

  /// 格式化文件大小为人类可读格式
  /// 
  /// [bytes] 文件大小（字节）
  /// 
  /// 返回格式化后的文件大小字符串，如"1.5 MB"
  static String formatFileSize(int bytes) {
    if (bytes < 0) return '0 B';
    if (bytes == 0) return '0 B';

    const List<String> units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int unitIndex = 0;
    double size = bytes.toDouble();

    // 循环计算合适的单位，直到找到合适的单位或达到最大单位
    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }

    return '${size.toStringAsFixed(2)} ${units[unitIndex]}';
  }

  /// 格式化持续时间为人类可读格式
  /// 
  /// [milliseconds] 持续时间（毫秒）
  /// 
  /// 返回格式化后的时间字符串，如"1.5 s"或"2.3 m"
  static String formatDuration(int milliseconds) {
    if (milliseconds < 0) return '0 ms';
    if (milliseconds < 1000) return '$milliseconds ms';
    
    final seconds = milliseconds / 1000; // 将毫秒转换为秒
    if (seconds < 60) return '${seconds.toStringAsFixed(1)} s';
    
    final minutes = seconds / 60; // 将秒转换为分钟
    if (minutes < 60) return '${minutes.toStringAsFixed(1)} m';
    
    final hours = minutes / 60; // 将分钟转换为小时
    return '${hours.toStringAsFixed(1)} h';
  }

  /// 安全地解析整数值，可提供默认值
  /// 
  /// [value] 要解析的字符串
  /// [defaultValue] 解析失败时的默认值
  /// 
  /// 返回解析后的整数值，解析失败返回默认值
  static int? safeParseInt(String? value, {int? defaultValue}) {
    if (value == null || value.trim().isEmpty) return defaultValue;
    try {
      return int.parse(value.trim());
    } catch (e) {
      log.LogManager.logError(
        'Error parsing integer: $e',
        'SystemUtils'
      );
      return defaultValue;
    }
  }

  /// 安全地解析双精度浮点数值，可提供默认值
  /// 
  /// [value] 要解析的字符串
  /// [defaultValue] 解析失败时的默认值
  /// 
  /// 返回解析后的双精度浮点数值，解析失败返回默认值
  static double? safeParseDouble(String? value, {double? defaultValue}) {
    if (value == null || value.trim().isEmpty) return defaultValue;
    try {
      return double.parse(value.trim());
    } catch (e) {
      log.LogManager.logError(
        'Error parsing double: $e',
        'SystemUtils'
      );
      return defaultValue;
    }
  }
}

