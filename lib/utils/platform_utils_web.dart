// 平台工具类 - 只用于Web平台
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

// Web平台工具类实现
class PlatformUtils {
  // 获取用户代理信息
  static String getUserAgent() {
    try {
      return html.window.navigator.userAgent;
    } catch (_) {
      return '';
    }
  }
  
  // 获取屏幕信息
  static Map<String, dynamic> getScreenInfo() {
    try {
      final screen = html.window.screen;
      return {'width': screen?.width, 'height': screen?.height};
    } catch (_) {
      return {'width': null, 'height': null};
    }
  }
}