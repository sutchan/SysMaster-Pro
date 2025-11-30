/// ? platform_utils.dart
/// ? 1.0.6
/// : 2025-11-29
/// ? Sut
/// ? 

import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform, defaultTargetPlatform;

/// 
class PlatformUtils {
  /// ?  PlatformUtils._();

  /// Windows?  ///
  /// ndowstruelse
  static bool isWindows() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.windows;
  }

  /// macOS?  ///
  /// cOStruelse
  static bool isMacOS() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.macOS;
  }

  /// Linux?  ///
  /// nuxtruelse
  static bool isLinux() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.linux;
  }

  /// Android?  ///
  /// droidtruelse
  static bool isAndroid() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android;
  }

  /// iOS?  ///
  /// Struelse
  static bool isIOS() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Web?  ///
  /// btruelse
  static bool isWeb() {
    return kIsWeb;
  }

  /// 
  ///
  /// WindowsacOSinuxuelse
  static bool isDesktop() {
    if (kIsWeb) return false;
    return isWindows() || isMacOS() || isLinux();
  }

  /// 
  ///
  /// ndroidOSuelse
  static bool isMobile() {
    if (kIsWeb) return false;
    return isAndroid() || isIOS();
  }

  /// ?  ///
  /// ?  static String getPlatformName() {
    if (isWeb()) return 'Web';
    if (isWindows()) return 'Windows';
    if (isMacOS()) return 'macOS';
    if (isLinux()) return 'Linux';
    if (isAndroid()) return 'Android';
    if (isIOS()) return 'iOS';
    return 'Unknown';
  }
}

