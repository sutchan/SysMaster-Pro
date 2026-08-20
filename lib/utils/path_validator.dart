// lib/utils/path_validator.dart v1.8.13
// 路径安全验证工具（从 command_executor.dart 抽离）。
import 'dart:io';

class PathValidator {
  /// 允许的基础目录列表
  static const List<String> allowedBaseDirs = [
    r'C:\Windows\Temp',
    r'C:\Users',
  ];

  /// 检查路径是否安全（防止路径遍历攻击 + 白名单越界）
  static bool isPathSafe(String filePath) {
    // 检查是否包含路径遍历字符（'....' 也会残留 '..'，故额外校验）
    if (filePath.contains('..') || filePath.contains('~')) {
      return false;
    }

    // 必须为绝对路径
    if (!RegExp(r'^[A-Za-z]:[\\/]').hasMatch(filePath)) {
      return false;
    }

    // 必须在白名单目录边界内（防止 C:\WindowsA 绕过 C:\Windows）
    return isPathInAllowedDirs(filePath, allowedBaseDirs);
  }

  /// 检查路径是否在允许的目录范围内
  static bool isPathInAllowedDirs(String filePath, List<String> allowedDirs) {
    final normalizedPath = _normalizePath(filePath);

    for (final dir in allowedDirs) {
      final normalizedDir = _normalizePath(dir);
      // 目录边界：自身或子路径（带分隔符），避免前缀绕过
      if (normalizedPath == normalizedDir ||
          normalizedPath.startsWith('$normalizedDir\\')) {
        return true;
      }
    }

    return false;
  }

  /// 标准化路径
  static String _normalizePath(String path) {
    return path
        .replaceAll('/', Platform.pathSeparator)
        .replaceAll('\\', Platform.pathSeparator)
        .toLowerCase();
  }

  /// 清理路径中的潜在危险字符
  static String sanitizePath(String path) {
    return path
        .replaceAll('..', '')
        .replaceAll('~', '')
        .replaceAll(';', '')
        .replaceAll('&', '')
        .replaceAll('|', '')
        .replaceAll('>', '')
        .replaceAll('<', '')
        .trim();
  }

  /// 导出文件扩展名白名单（SEC-007）
  /// 仅允许显式声明的扩展名，避免 endsWith 被 'file.log.exe' 之类绕过。
  static const List<String> allowedExportExtensions = ['.log', '.json', '.txt'];

  /// 判断文件路径的扩展名是否在白名单内（SEC-007）
  static bool isExtensionAllowed(String path) {
    final lower = path.toLowerCase();
    return allowedExportExtensions.any((ext) => lower.endsWith(ext));
  }
}
