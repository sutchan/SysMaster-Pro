/// 文件名: fileUtil.dart
import 'dart:async';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:crypto/crypto.dart' as crypto;
import 'package:path/path.dart' as path;
import '../modules/logManager.dart' as log;
import 'package:flutter/foundation.dart' show kIsWeb;

// For non-Web platforms, use dart:io
import 'dart:io' as io;

/// 文件操作工具类
/// 
/// 提供跨平台的文件和目录操作功能，
/// 包括文件读写、目录创建、文件列表等功能。
class FileUtil {
  /// 创建目录
  ///
  /// [directoryPath] 要创建的目录路径
  /// 
  /// 返回true表示创建成功，false表示创建失败
  static Future<bool> createDirectory(String directoryPath) async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support directory creation in filesystem
        log.LogManager.logInfo(
          'Web platform: Directory creation is not supported', 
          'FileUtil'
        );
        return false;
      } else {
        final directory = io.Directory(directoryPath);
        if (!await directory.exists()) {
          await directory.create(recursive: true);
          log.LogManager.logInfo(
            'Directory created: $directoryPath', 
            'FileUtil'
          );
          return true;
        }
        return true;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error creating directory $directoryPath: $e', 
        'FileUtil'
      );
      return false;
    }
  }

  /// 检查目录是否存在
  ///
  /// [directoryPath] 要检查的目录路径
  /// 
  /// 返回true表示目录存在，false表示目录不存在
  static Future<bool> directoryExists(String directoryPath) async {
    try {
      if (kIsWeb) {
        // Web platform doesn't have direct directory access
        return false;
      } else {
        return await io.Directory(directoryPath).exists();
      }
    } catch (e) {
      log.LogManager.logError(
        'Error checking directory existence: $e', 
        'FileUtil'
      );
      return false;
    }
  }

  /// 列出目录中的文件
  ///
  /// [directoryPath] 要列出文件的目录路径
  /// [extension] 可选参数，指定文件扩展名过滤
  /// 
  /// 返回文件路径列表，如果目录不存在或出错则返回空列表
  static Future<List<String>> listFiles(String directoryPath, {String? extension}) async {
    try {
      if (kIsWeb) {
        return [];
      } else {
        final directory = io.Directory(directoryPath);
        if (!await directory.exists()) {
          return [];
        }

        final List<String> files = [];
        // 遍历目录中的所有实体，不递归子目录
        await for (
          var entity in directory.list(recursive: false, followLinks: false)
        ) {
          if (entity is io.File) {
            // 如果未指定扩展名或文件扩展名匹配，则添加到结果列表
            if (extension == null || path.extension(entity.path) == extension) {
              files.add(entity.path);
            }
          }
        }
        return files;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error listing files in $directoryPath: $e', 
        'FileUtil'
      );
      return [];
    }
  }

  /// 以字符串形式读取文件内容
  ///
  /// [filePath] 要读取的文件路径
  /// 
  /// 返回文件内容字符串，读取失败返回null
  static Future<String?> readFileAsString(String filePath) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return null;
      } else {
        final file = io.File(filePath);
        if (await file.exists()) {
          return await file.readAsString();
        }
        return null;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error reading file $filePath: $e', 
        'FileUtil'
      );
      return null;
    }
  }

  /// 将字符串内容写入文件
  ///
  /// [filePath] 要写入的文件路径
  /// [content] 要写入的字符串内容
  /// 
  /// 返回true表示写入成功，false表示写入失败
  static Future<bool> writeStringToFile(String filePath, String content) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return false;
      } else {
        final file = io.File(filePath);
        await file.writeAsString(content, flush: true);
        log.LogManager.logInfo(
          'File written: $filePath', 
          'FileUtil'
        );
        return true;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error writing to file $filePath: $e', 
        'FileUtil'
      );
      return false;
    }
  }

  /// 以字节数组形式读取文件内容
  ///
  /// [filePath] 要读取的文件路径
  /// 
  /// 返回文件内容的字节数组，读取失败返回null
  static Future<Uint8List?> readFileAsBytes(String filePath) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return null;
      } else {
        final file = io.File(filePath);
        if (await file.exists()) {
          return await file.readAsBytes();
        }
        return null;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error reading file as bytes: $e', 
        'FileUtil'
      );
      return null;
    }
  }

  /// 将字节数组写入文件
  ///
  /// [filePath] 要写入的文件路径
  /// [bytes] 要写入的字节数组
  /// 
  /// 返回true表示写入成功，false表示写入失败
  static Future<bool> writeBytesToFile(String filePath, Uint8List bytes) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return false;
      } else {
        final file = io.File(filePath);
        await file.writeAsBytes(bytes, flush: true);
        log.LogManager.logInfo(
          'Bytes written to file: $filePath', 
          'FileUtil'
        );
        return true;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error writing bytes to file: $e', 
        'FileUtil'
      );
      return false;
    }
  }

  /// 删除文件
  ///
  /// [filePath] 要删除的文件路径
  /// 
  /// 返回true表示删除成功，false表示删除失败
  static Future<bool> deleteFile(String filePath) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return false;
      } else {
        final file = io.File(filePath);
        if (await file.exists()) {
          await file.delete();
          log.LogManager.logInfo(
            'File deleted: $filePath', 
            'FileUtil'
          );
          return true;
        }
        return false;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error deleting file: $e', 
        'FileUtil'
      );
      return false;
    }
  }

  /// 删除目录
  ///
  /// [directoryPath] 要删除的目录路径
  /// 
  /// 返回true表示删除成功，false表示删除失败
  static Future<bool> deleteDirectory(String directoryPath) async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support directory deletion
        return false;
      } else {
        final directory = io.Directory(directoryPath);
        if (await directory.exists()) {
          await directory.delete(recursive: true);
          log.LogManager.logInfo(
            'Directory deleted: $directoryPath', 
            'FileUtil'
          );
          return true;
        }
        return false;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error deleting directory: $e', 
        'FileUtil'
      );
      return false;
    }
  }

  /// 获取文件大小（字节）
  ///
  /// [filePath] 要获取大小的文件路径
  /// 
  /// 返回文件大小（字节），如果文件不存在或出错则返回0
  static Future<int> getFileSize(String filePath) async {
    try {
      if (kIsWeb) {
        return 0;
      } else {
        final file = io.File(filePath);
        if (await file.exists()) {
          return await file.length();
        }
        return 0;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting file size: $e', 
        'FileUtil'
      );
      return 0;
    }
  }

  /// 获取文件修改时间
  ///
  /// [filePath] 要获取修改时间的文件路径
  /// 
  /// 返回文件的最后修改时间，如果文件不存在或出错则返回null
  static Future<DateTime?> getFileModifiedTime(String filePath) async {
    try {
      if (kIsWeb) {
        return null;
      } else {
        final file = io.File(filePath);
        if (await file.exists()) {
          return await file.lastModified();
        }
        return null;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error getting file modification time: $e', 
        'FileUtil'
      );
      return null;
    }
  }

  /// 计算文件的MD5哈希值
  ///
  /// [filePath] 要计算MD5哈希值的文件路径
  /// 
  /// 返回文件的MD5哈希值字符串，如果文件不存在或出错则返回null
  static Future<String?> calculateFileMD5(String filePath) async {
    try {
      if (kIsWeb) {
        return null;
      } else {
        final file = io.File(filePath);
        if (!await file.exists()) {
          return null;
        }

        final bytes = await file.readAsBytes();
        final md5Hash = crypto.md5.convert(bytes);
        return md5Hash.toString();
      }
    } catch (e) {
      log.LogManager.logError(
        'Error calculating MD5 hash: $e', 
        'FileUtil'
      );
      return null;
    }
  }

  /// 复制文件
  ///
  /// [sourcePath] 源文件路径
  /// [destinationPath] 目标文件路径
  /// 
  /// 返回true表示复制成功，false表示复制失败
  static Future<bool> copyFile(String sourcePath, String destinationPath) async {
    try {
      if (kIsWeb) {
        return false;
      } else {
        final sourceFile = io.File(sourcePath);
        if (await sourceFile.exists()) {
          await sourceFile.copy(destinationPath);
          log.LogManager.logInfo(
            'File copied from $sourcePath to $destinationPath', 
            'FileUtil'
          );
          return true;
        }
        return false;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error copying file: $e', 
        'FileUtil'
      );
      return false;
    }
  }

  /// 移动文件
  ///
  /// [sourcePath] 源文件路径
  /// [destinationPath] 目标文件路径
  /// 
  /// 返回true表示移动成功，false表示移动失败
  static Future<bool> moveFile(String sourcePath, String destinationPath) async {
    try {
      if (kIsWeb) {
        return false;
      } else {
        final sourceFile = io.File(sourcePath);
        if (await sourceFile.exists()) {
          await sourceFile.rename(destinationPath);
          log.LogManager.logInfo(
            'File moved from $sourcePath to $destinationPath', 
            'FileUtil'
          );
          return true;
        }
        return false;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error moving file: $e', 
        'FileUtil'
      );
      return false;
    }
  }

  /// 获取文件扩展名
  ///
  /// [filePath] 文件路径
  /// 
  /// 返回文件扩展名（包含点号），如".dart"
  static String getFileExtension(String filePath) {
    return path.extension(filePath);
  }

  /// 获取不含扩展名的文件名
  ///
  /// [filePath] 文件路径
  /// 
  /// 返回不含扩展名的文件名
  static String getFileNameWithoutExtension(String filePath) {
    return path.basenameWithoutExtension(filePath);
  }

  /// 获取含扩展名的文件名
  ///
  /// [filePath] 文件路径
  /// 
  /// 返回含扩展名的文件名
  static String getFileName(String filePath) {
    return path.basename(filePath);
  }

  /// 从文件路径获取目录路径
  ///
  /// [filePath] 文件路径
  /// 
  /// 返回文件所在目录的路径
  static String getDirectoryPath(String filePath) {
    return path.dirname(filePath);
  }

  /// 连接路径组件
  ///
  /// [parts] 路径组件列表
  /// 
  /// 返回连接后的完整路径
  static String joinPaths(List<String> parts) {
    return path.joinAll(parts);
  }

  /// 规范化路径
  ///
  /// [filePath] 要规范化的文件路径
  /// 
  /// 返回规范化后的路径，解析".."和"."
  static String normalizePath(String filePath) {
    return path.normalize(filePath);
  }

  /// 检查文件是否存在
  ///
  /// [filePath] 要检查的文件路径
  /// 
  /// 返回true表示文件存在，false表示文件不存在
  static Future<bool> fileExists(String filePath) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return false;
      } else {
        return await io.File(filePath).exists();
      }
    } catch (e) {
      log.LogManager.logError(
        'Error checking file existence: $e', 
        'FileUtil'
      );
      return false;
    }
  }

  /// 列出子目录
  ///
  /// [directoryPath] 要列出子目录的目录路径
  /// 
  /// 返回子目录路径列表，如果目录不存在或出错则返回空列表
  static Future<List<String>> listSubdirectories(String directoryPath) async {
    try {
      if (kIsWeb) {
        return [];
      } else {
        final directory = io.Directory(directoryPath);
        if (!await directory.exists()) {
          return [];
        }

        final List<String> subdirectories = [];
        // 遍历目录中的所有实体，不递归子目录
        await for (var entity in directory.list(recursive: false, followLinks: false)) {
          if (entity is io.Directory) {
            subdirectories.add(entity.path);
          }
        }
        return subdirectories;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error listing subdirectories: $e', 
        'FileUtil'
      );
      return [];
    }
  }

  /// 删除目录中的所有文件
  ///
  /// [directoryPath] 要清理文件的目录路径
  /// [recursive] 是否递归删除子目录中的文件，默认为false
  /// 
  /// 返回删除的文件数量
  static Future<int> deleteAllFilesInDirectory(String directoryPath, {bool recursive = false}) async {
    try {
      if (kIsWeb) {
        return 0;
      } else {
        final directory = io.Directory(directoryPath);
        if (!await directory.exists()) {
          return 0;
        }

        int deletedCount = 0;
        // 遍历目录中的所有实体，根据参数决定是否递归
        await for (var entity in directory.list(recursive: recursive, followLinks: false)) {
          if (entity is io.File) {
            await entity.delete();
            deletedCount++;
          }
        }
        log.LogManager.logInfo(
          'Deleted $deletedCount files from $directoryPath', 
          'FileUtil'
        );
        return deletedCount;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error deleting files in directory: $e', 
        'FileUtil'
      );
      return 0;
    }
  }

  /// 清理目录（删除所有文件和子目录）
  ///
  /// [directoryPath] 要清理的目录路径
  /// 
  /// 返回true表示清理成功，false表示清理失败
  static Future<bool> cleanDirectory(String directoryPath) async {
    try {
      if (kIsWeb) {
        return false;
      } else {
        final directory = io.Directory(directoryPath);
        if (!await directory.exists()) {
          return false;
        }

        // 遍历目录中的所有实体，不递归子目录
        await for (var entity in directory.list(recursive: false, followLinks: false)) {
          if (entity is io.File) {
            // 如果是文件，直接删除
            await entity.delete();
          } else if (entity is io.Directory) {
            // 如果是目录，递归删除整个目录及其内容
            await entity.delete(recursive: true);
          }
        }
        log.LogManager.logInfo(
          'Directory cleaned: $directoryPath', 
          'FileUtil'
        );
        return true;
      }
    } catch (e) {
      log.LogManager.logError(
        'Error cleaning directory: $e', 
        'FileUtil'
      );
      return false;
    }
  }
}
