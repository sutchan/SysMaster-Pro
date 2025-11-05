// 平台工具基础类 - 用于非Web平台
import 'package:flutter/foundation.dart' show kIsWeb;

// 通用平台工具类
class PlatformUtils {
  // 获取用户代理信息
  static String getUserAgent() {
    // 非Web平台返回空字符串
    return '';
  }
  
  // 获取屏幕信息
  static Map<String, dynamic> getScreenInfo() {
    // 非Web平台返回null值
    return {'width': null, 'height': null};
  }
}