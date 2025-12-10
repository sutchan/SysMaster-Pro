/// 文件名: platform_utils.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-03

/// 作者: Sut

/// 描述: Platform utility class for detecting platform type and properties

import 'package:flutter/foundation.dart'

    show kIsWeb, TargetPlatform, defaultTargetPlatform;

/// Platform utility class for detecting platform type and properties

class PlatformUtils {

  /// Private constructor to prevent instantiation

  PlatformUtils._();

  /// Check if the current platform is Windows

  static bool isWindows() {

    if (kIsWeb) return false;

    return defaultTargetPlatform == TargetPlatform.windows;

  }

  /// Check if the current platform is macOS

  static bool isMacOS() {

    if (kIsWeb) return false;

    return defaultTargetPlatform == TargetPlatform.macOS;

  }

  /// Check if the current platform is Linux

  static bool isLinux() {

    if (kIsWeb) return false;

    return defaultTargetPlatform == TargetPlatform.linux;

  }

  /// Check if the current platform is Android

  static bool isAndroid() {

    if (kIsWeb) return false;

    return defaultTargetPlatform == TargetPlatform.android;

  }

  /// Check if the current platform is iOS

  static bool isIOS() {

    if (kIsWeb) return false;

    return defaultTargetPlatform == TargetPlatform.iOS;

  }

  /// Check if the current platform is Web

  static bool isWeb() {

    return kIsWeb;

  }

  /// Check if the current platform is a desktop platform (Windows, macOS, Linux)

  static bool isDesktop() {

    if (kIsWeb) return false;

    return isWindows() || isMacOS() || isLinux();

  }

  /// Check if the current platform is a mobile platform (Android, iOS)

  static bool isMobile() {

    if (kIsWeb) return false;

    return isAndroid() || isIOS();

  }

  /// Get the current platform name as a string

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
