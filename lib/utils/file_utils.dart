import 'dart:io';
import 'dart:async';
import 'dart:math' as math;
import '../modules/log_manager.dart' as log;

/// 文件工具类，提供常用的文件操作功能
class FileUtils {
  /// 安全删除文件，使用多次覆盖确保数据不可恢复
  /// [filePath] 文件路径
  /// [overwriteCount] 覆盖次数，默认为3次
  static Future<bool> secureDeleteFile(String filePath, {int overwriteCount = 3}) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return true; // 文件不存在，视为删除成功
      }

      final fileLength = await file.length();
      final random = math.Random.secure();

      // 多次覆盖文件内容
      for (int i = 0; i < overwriteCount; i++) {
        await file.writeAsBytes(List<int>.generate(fileLength, (_) => random.nextInt(256)));
      }

      // 最后一次写入全0
      await file.writeAsBytes(List<int>.filled(fileLength, 0));

      // 删除文件
      await file.delete();
      return true;
    } catch (e) {
      log.LogManager.logError('安全删除文件失败: $e', 'FileUtils');
      return false;
    }
  }

  /// 删除目录及其内容
  /// [dirPath] 目录路径
  static Future<bool> deleteDirectory(String dirPath) async {
    try {
      final directory = Directory(dirPath);
      if (!await directory.exists()) {
        return true; // 目录不存在，视为删除成功
      }

      await directory.delete(recursive: true);
      return true;
    } catch (e) {
      log.LogManager.logError('删除目录失败: $e', 'FileUtils');
      return false;
    }
  }

  /// 获取目录大小
  /// [dirPath] 目录路径
  static Future<int> getDirectorySize(String dirPath) async {
    int totalSize = 0;
    try {
      final directory = Directory(dirPath);
      if (!await directory.exists()) {
        return 0;
      }

      final List<FileSystemEntity> entities = await directory.list(recursive: true).toList();
      for (final entity in entities) {
        if (entity is File) {
          final fileSize = await entity.length();
          totalSize += fileSize;
        }
      }
    } catch (e) {
      log.LogManager.logError('获取目录大小失败: $e', 'FileUtils');
    }
    return totalSize;
  }

  /// 清理目录中指定天数之前的文件
  /// [dirPath] 目录路径
  /// [days] 文件天数阈值
  static Future<Map<String, int>> cleanupOldFiles(String dirPath, int days) async {
    int deletedFiles = 0;
    int freedSpace = 0;

    try {
      final directory = Directory(dirPath);
      if (!await directory.exists()) {
        return {'deletedFiles': deletedFiles, 'freedSpace': freedSpace};
      }

      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      final List<FileSystemEntity> entities = await directory.list(recursive: true).toList();

      for (final entity in entities) {
        if (entity is File) {
          try {
            final fileStat = await entity.stat();
            if (fileStat.modified.isBefore(cutoffDate)) {
              final fileSize = fileStat.size;
              await entity.delete();
              deletedFiles++;
              freedSpace += fileSize;
            }
          } catch (e) {
            // 单个文件删除失败不影响整体
            log.LogManager.logWarning('删除文件失败: ${entity.path}, 错误: $e', 'FileUtils');
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('清理旧文件失败: $e', 'FileUtils');
    }

    return {'deletedFiles': deletedFiles, 'freedSpace': freedSpace};
  }

  /// 检查文件是否为系统或受保护文件
  /// [filePath] 文件路径
  static bool isProtectedFile(String filePath) {
    // 定义受保护的路径列表
    final protectedPaths = [
      '/System/',
      '/bin/',
      '/sbin/',
      '/usr/bin/',
      '/usr/sbin/',
      'C:\\Windows\\',
      'C:\\Program Files\\',
      'C:\\Program Files (x86)\\',
    ];

    // 转换为小写进行比较
    final lowerPath = filePath.toLowerCase();
    return protectedPaths.any((path) => lowerPath.contains(path.toLowerCase()));
  }

  /// 格式化文件大小为人类可读形式
  /// [bytes] 字节数
  static String formatFileSize(int bytes) {
    if (bytes == 0) return '0 B';

    const k = 1024;
    final sizes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    final i = (math.log(bytes) / math.log(k)).floor();

    return '${(bytes / math.pow(k, i)).toStringAsFixed(2)} ${sizes[i]}';
  }
}