// 文件名: platform_utils.dart
// 版本号: 1.0.0
// 更新日期: 2024-01-15
// 作者: Sut
// 描述: 平台工具类，提供平台检测和相关功能

import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform, defaultTargetPlatform;

/// 平台工具类
class PlatformUtils {
  /// 私有构造函数，防止实例化
  PlatformUtils._();

  /// 检查是否为Windows平台
  static bool isWindows() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.windows;
  }

  /// 检查是否为macOS平台
  static bool isMacOS() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.macOS;
  }

  /// 检查是否为Linux平台
  static bool isLinux() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.linux;
  }

  /// 检查是否为Android平台
  static bool isAndroid() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android;
  }

  /// 检查是否为iOS平台
  static bool isIOS() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// 检查是否为Web平台
  static bool isWeb() {
    return kIsWeb;
  }

  /// 检查是否为桌面平台
  static bool isDesktop() {
    if (kIsWeb) return false;
    return isWindows() || isMacOS() || isLinux();
  }

  /// 检查是否为移动平台
  static bool isMobile() {
    if (kIsWeb) return false;
    return isAndroid() || isIOS();
  }

  /// 获取当前平台名称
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