// Web平台工具类
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class PlatformUtils {
  // Get user agent information
  static String getUserAgent() {
    try {
      return html.window.navigator.userAgent;
    } catch (_) {
      return '';
    }
  }
  
  // Get screen information for web platform
  static Map<String, dynamic> getScreenInfo() {
    try {
      final screen = html.window.screen;
      return {'width': screen?.width, 'height': screen?.height};
    } catch (_) {
      return {'width': null, 'height': null};
    }
  }
}