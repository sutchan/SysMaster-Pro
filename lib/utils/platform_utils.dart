/// 鏂囦欢鍚? platform_utils.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-11-29
/// 浣滆€? Sut
/// 鎻忚堪: 骞冲彴宸ュ叿绫伙紝鎻愪緵骞冲彴妫€娴嬪拰鐩稿叧鍔熻兘

import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform, defaultTargetPlatform;

/// 骞冲彴宸ュ叿绫伙紝鎻愪緵骞冲彴妫€娴嬪拰鐩稿叧鍔熻兘
class PlatformUtils {
  /// 绉佹湁鏋勯€犲嚱鏁帮紝闃叉瀹炰緥鍖?  PlatformUtils._();

  /// 妫€鏌ユ槸鍚︿负Windows骞冲彴
  ///
  /// 杩斿洖鍊硷細濡傛灉鏄疻indows骞冲彴杩斿洖true锛屽惁鍒欒繑鍥瀎alse
  static bool isWindows() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.windows;
  }

  /// 妫€鏌ユ槸鍚︿负macOS骞冲彴
  ///
  /// 杩斿洖鍊硷細濡傛灉鏄痬acOS骞冲彴杩斿洖true锛屽惁鍒欒繑鍥瀎alse
  static bool isMacOS() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.macOS;
  }

  /// 妫€鏌ユ槸鍚︿负Linux骞冲彴
  ///
  /// 杩斿洖鍊硷細濡傛灉鏄疞inux骞冲彴杩斿洖true锛屽惁鍒欒繑鍥瀎alse
  static bool isLinux() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.linux;
  }

  /// 妫€鏌ユ槸鍚︿负Android骞冲彴
  ///
  /// 杩斿洖鍊硷細濡傛灉鏄疉ndroid骞冲彴杩斿洖true锛屽惁鍒欒繑鍥瀎alse
  static bool isAndroid() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android;
  }

  /// 妫€鏌ユ槸鍚︿负iOS骞冲彴
  ///
  /// 杩斿洖鍊硷細濡傛灉鏄痠OS骞冲彴杩斿洖true锛屽惁鍒欒繑鍥瀎alse
  static bool isIOS() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// 妫€鏌ユ槸鍚︿负Web骞冲彴
  ///
  /// 杩斿洖鍊硷細濡傛灉鏄疻eb骞冲彴杩斿洖true锛屽惁鍒欒繑鍥瀎alse
  static bool isWeb() {
    return kIsWeb;
  }

  /// 妫€鏌ユ槸鍚︿负妗岄潰骞冲彴
  ///
  /// 杩斿洖鍊硷細濡傛灉鏄闈㈠钩鍙帮紙Windows銆乵acOS銆丩inux锛夎繑鍥瀟rue锛屽惁鍒欒繑鍥瀎alse
  static bool isDesktop() {
    if (kIsWeb) return false;
    return isWindows() || isMacOS() || isLinux();
  }

  /// 妫€鏌ユ槸鍚︿负绉诲姩骞冲彴
  ///
  /// 杩斿洖鍊硷細濡傛灉鏄Щ鍔ㄥ钩鍙帮紙Android銆乮OS锛夎繑鍥瀟rue锛屽惁鍒欒繑鍥瀎alse
  static bool isMobile() {
    if (kIsWeb) return false;
    return isAndroid() || isIOS();
  }

  /// 鑾峰彇褰撳墠骞冲彴鍚嶇О
  ///
  /// 杩斿洖鍊硷細褰撳墠骞冲彴鐨勫悕绉板瓧绗︿覆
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
