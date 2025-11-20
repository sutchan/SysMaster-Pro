import 'dart:io';
import 'dart:convert';

/// System utilities class providing common system-related functions
class SystemUtils {
  /// Get platform information
  static String getPlatformInfo() {
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isLinux) return 'Linux';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    return 'Unknown';
  }

  /// Check if current platform is desktop platform
  static bool isDesktopPlatform() {
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }

  /// Get system architecture
  static String getSystemArchitecture() {
    return Platform.operatingSystemVersion;
  }

  /// Safely decode JSON string
  static Map<String, dynamic>? safeJsonDecode(String jsonString) {
    try {
      return jsonDecode(jsonString);
    } catch (e) {
      return null;
    }
  }

  /// Format file size in human readable format
  static String formatFileSize(int bytes) {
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

  /// Format duration in human readable format
  static String formatDuration(int milliseconds) {
    if (milliseconds < 0) return '0 ms';
    if (milliseconds < 1000) return '$milliseconds ms';
    
    final seconds = milliseconds / 1000;
    if (seconds < 60) return '${seconds.toStringAsFixed(1)} s';
    
    final minutes = seconds / 60;
    if (minutes < 60) return '${minutes.toStringAsFixed(1)} m';
    
    final hours = minutes / 60;
    return '${hours.toStringAsFixed(1)} h';
  }

  /// Safely parse integer value with optional default value
  static int? safeParseInt(String? value, {int? defaultValue}) {
    if (value == null || value.trim().isEmpty) return defaultValue;
    try {
      return int.parse(value.trim());
    } catch (e) {
      return defaultValue;
    }
  }

  /// Safely parse double value with optional default value
  static double? safeParseDouble(String? value, {double? defaultValue}) {
    if (value == null || value.trim().isEmpty) return defaultValue;
    try {
      return double.parse(value.trim());
    } catch (e) {
      return defaultValue;
    }
  }
}

