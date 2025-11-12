import 'dart:io';
import 'dart:convert';

/// 缁崵绮哄銉ュ徔缁紮绱濋幓鎰返缁崵绮洪惄绋垮彠閻ㄥ嫰鈧氨鏁ゅ姛鑳?class SystemUtils {
  /// 閼惧嘲褰囧钩鍙版穱鈩冧紖
  static String getPlatformInfo() {
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isLinux) return 'Linux';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    return 'Unknown';
  }

  /// 妫€娴嬨儲妲搁崥锔芥Ц濡楀矂娼板钩鍙?  static bool isDesktopPlatform() {
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }

  /// 閼惧嘲褰囩化鑽ょ埠閺嬭埖鐎?  static String getSystemArchitecture() {
    return Platform.operatingSystemVersion;
  }

  /// 鐎瑰鍙忛崷鎷屝掗弸鎬濻ON
  static Map<String, dynamic>? safeJsonDecode(String jsonString) {
    try {
      return jsonDecode(jsonString);
    } catch (e) {
      return null;
    }
  }

  /// 鐎瑰鍙忛崷鐗堢壐瀵繐瀵叉枃浠舵径褍鐨?  static String formatFileSize(int bytes) {
    if (bytes < 0) return '0 B';
    if (bytes == 0) return '0 B';

    const List<String> units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int unitIndex = 0;
    double size = bytes.toDouble();

    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }

    return '${size.toStringAsFixed(2)} ${units[unitIndex]}';
  }

  /// 鐎瑰鍙忛崷鐗堢壐瀵繐瀵查幐浣虹敾閺冨爼妫?  static String formatDuration(int milliseconds) {
    if (milliseconds < 0) return '0 ms';
    if (milliseconds < 1000) return '$milliseconds ms';
    
    final seconds = milliseconds / 1000;
    if (seconds < 60) return '${seconds.toStringAsFixed(1)} s';
    
    final minutes = seconds / 60;
    if (minutes < 60) return '${minutes.toStringAsFixed(1)} m';
    
    final hours = minutes / 60;
    return '${hours.toStringAsFixed(1)} h';
  }

  /// 鐎瑰鍙忛崷鏉跨殺鐎涙顑佹稉鑼舵祮閹诡澀璐熼弫瀛樻殶
  static int? safeParseInt(String? value, {int? defaultValue}) {
    if (value == null || value.trim().isEmpty) return defaultValue;
    try {
      return int.parse(value.trim());
    } catch (e) {
      return defaultValue;
    }
  }

  /// 鐎瑰鍙忛崷鏉跨殺鐎涙顑佹稉鑼舵祮閹诡澀璐熷ù顔惧仯閺?  static double? safeParseDouble(String? value, {double? defaultValue}) {
    if (value == null || value.trim().isEmpty) return defaultValue;
    try {
      return double.parse(value.trim());
    } catch (e) {
      return defaultValue;
    }
  }
}

