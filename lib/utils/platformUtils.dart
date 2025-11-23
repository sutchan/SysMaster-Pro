/// 文件名: platformUtils.dart
/// 
/// 版本: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: 平台工具类，提供跨平台功能支持

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../modules/logManager.dart' as log;

/// 平台工具类
/// 
/// 提供跨平台功能支持，包括用户代理和屏幕信息获取
class PlatformUtils {
  /// 获取用户代理字符串
  /// 
  /// 返回当前平台的用户代理字符串
  /// Web平台返回浏览器用户代理，其他平台返回相应的标识信息
  static String getUserAgent() {
    try {
      if (kIsWeb) {
        // Web平台实现示例
        // 在实际实现中，可以使用dart:html或universal_html包获取用户代理
        return 'Web Browser';
      } else if (Platform.isWindows) {
        return 'Windows Application';
      } else if (Platform.isMacOS) {
        return 'macOS Application';
      } else if (Platform.isLinux) {
        return 'Linux Application';
      } else if (Platform.isAndroid) {
        return 'Android Application';
      } else if (Platform.isIOS) {
        return 'iOS Application';
      } else {
        return 'Unknown Platform';
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting user agent: $e',
        'PlatformUtils'
      );
      return 'Error getting user agent';
    }
  }
  
  /// 获取屏幕信息
  /// 
  /// 返回包含屏幕宽度、高度和像素密度等信息的Map
  /// Web平台返回浏览器视口信息，其他平台返回相应的屏幕信息
  static Map<String, dynamic> getScreenInfo() {
    try {
      if (kIsWeb) {
        // Web平台实现示例
        // 在实际实现中，可以使用dart:html或universal_html包获取屏幕信息
        return {
          'width': null,
          'height': null,
          'pixelRatio': null,
          'platform': 'Web'
        };
      } else {
        // 桌面和移动平台实现示例
        // 在实际实现中，可以使用flutter/services或其他平台特定API获取屏幕信息
        return {
          'width': null,
          'height': null,
          'pixelRatio': null,
          'platform': Platform.operatingSystem
        };
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting screen info: $e',
        'PlatformUtils'
      );
      return {
        'width': null,
        'height': null,
        'pixelRatio': null,
        'platform': 'Error'
      };
    }
  }
  
  /// 检查是否为Windows平台
  /// 
  /// 返回当前平台是否为Windows
  static bool isWindows() {
    try {
      return Platform.isWindows;
    } catch (e) {
      log.LogManager.logError(
        'Error checking platform: $e',
        'PlatformUtils'
      );
      return false;
    }
  }
}