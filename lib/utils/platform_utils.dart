/// 文件名: platform_utils.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-29
/// 作者: Sut
/// 描述: 平台工具类，提供平台检测和相关功能

import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform, defaultTargetPlatform;

/// 平台工具类，提供平台检测和相关功能
class PlatformUtils {
  /// 私有构造函数，防止实例化
  PlatformUtils._();

  /// 检查是否为Windows平台
  ///
  /// 返回值：如果是Windows平台返回true，否则返回false
  static bool isWindows() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.windows;
  }

  /// 检查是否为macOS平台
  ///
  /// 返回值：如果是macOS平台返回true，否则返回false
  static bool isMacOS() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.macOS;
  }

  /// 检查是否为Linux平台
  ///
  /// 返回值：如果是Linux平台返回true，否则返回false
  static bool isLinux() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.linux;
  }

  /// 检查是否为Android平台
  ///
  /// 返回值：如果是Android平台返回true，否则返回false
  static bool isAndroid() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android;
  }

  /// 检查是否为iOS平台
  ///
  /// 返回值：如果是iOS平台返回true，否则返回false
  static bool isIOS() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// 检查是否为Web平台
  ///
  /// 返回值：如果是Web平台返回true，否则返回false
  static bool isWeb() {
    return kIsWeb;
  }

  /// 检查是否为桌面平台
  ///
  /// 返回值：如果是桌面平台（Windows、macOS、Linux）返回true，否则返回false
  static bool isDesktop() {
    if (kIsWeb) return false;
    return isWindows() || isMacOS() || isLinux();
  }

  /// 检查是否为移动平台
  ///
  /// 返回值：如果是移动平台（Android、iOS）返回true，否则返回false
  static bool isMobile() {
    if (kIsWeb) return false;
    return isAndroid() || isIOS();
  }

  /// 获取当前平台名称
  ///
  /// 返回值：当前平台的名称字符串
  static String getPlatformName() {
    if (isWeb()) return 'Web';
    if (isWindows()) return 'Windows';
    if (isMacOS()) return 'macOS';
    if (isLinux()) return 'Linux';
    if (isAndroid()) return 'Android';
    if (isIOS()) return 'iOS';
    return 'Unknown';
  }
}