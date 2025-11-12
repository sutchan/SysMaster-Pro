// 骞冲彴瀹搞儱鍙跨猾?- 娴犲懐鏁ゆ禍宥筫b骞冲彴
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

// Web骞冲彴瀹搞儱鍙跨猾璇茬杽閻?class PlatformUtils {
  // 閼惧嘲褰囬悽銊﹀煕娴狅絿鎮婃穱鈩冧紖
  static String getUserAgent() {
    try {
      return html.window.navigator.userAgent;
    } catch (_) {
      return '';
    }
  }
  
  // 閼惧嘲褰囩仦蹇撶娣団剝浼?  static Map<String, dynamic> getScreenInfo() {
    try {
      final screen = html.window.screen;
      return {'width': screen?.width, 'height': screen?.height};
    } catch (_) {
      return {'width': null, 'height': null};
    }
  }
}\n\n

