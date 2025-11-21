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

// For Web platforms, use the html library dynamically
Future<dynamic> _importHtml() async {
  if (kIsWeb) {
    try {
      // This is a placeholder for dynamic import
      // In actual implementation, you'd use dart:html directly
      // or use a package like universal_html
      return null;
    } catch (e) {
      log.LogManager.logError('Error importing html library: $e', 'FileUtil');
      return null;
    }
  }
  return null;
}

/// File operation utility class
/// Provides cross-platform file and directory operations
class FileUtil {
  /// Create directory
  static Future<bool> createDirectory(String directoryPath) async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support directory creation in filesystem
        log.LogManager.logInfo('Web platform: Directory creation is not supported', 'FileUtil');
        return false;
      } else {
        final directory = io.Directory(directoryPath);
        if (!await directory.exists()) {
          await directory.create(recursive: true);
          log.LogManager.logInfo('Directory created: $directoryPath', 'FileUtil');
          return true;
        }
        return true;
      }
    } catch (e) {
      log.LogManager.logError('Error creating directory $directoryPath: $e', 'FileUtil');
      return false;
    }
  }

  /// Check if directory exists
  static Future<bool> directoryExists(String directoryPath) async {
    try {
      if (kIsWeb) {
        // Web platform doesn't have direct directory access
        return false;
      } else {
        return await io.Directory(directoryPath).exists();
      }
    } catch (e) {
      log.LogManager.logError('Error checking directory existence: $e', 'FileUtil');
      return false;
    }
  }

  /// List files in directory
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
        await for (var entity in directory.list(recursive: false, followLinks: false)) {
          if (entity is io.File) {
            if (extension == null || path.extension(entity.path) == extension) {
              files.add(entity.path);
            }
          }
        }
        return files;
      }
    } catch (e) {
      log.LogManager.logError('Error listing files in $directoryPath: $e', 'FileUtil');
      return [];
    }
  }

  /// Read file content as string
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
      log.LogManager.logError('Error reading file $filePath: $e', 'FileUtil');
      return null;
    }
  }

  /// Write string content to file
  static Future<bool> writeStringToFile(String filePath, String content) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return false;
      } else {
        final file = io.File(filePath);
        await file.writeAsString(content, flush: true);
        log.LogManager.logInfo('File written: $filePath', 'FileUtil');
        return true;
      }
    } catch (e) {
      log.LogManager.logError('Error writing to file $filePath: $e', 'FileUtil');
      return false;
    }
  }

  /// Read file content as bytes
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
      log.LogManager.logError('Error reading file as bytes: $e', 'FileUtil');
      return null;
    }
  }

  /// Write bytes to file
  static Future<bool> writeBytesToFile(String filePath, Uint8List bytes) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return false;
      } else {
        final file = io.File(filePath);
        await file.writeAsBytes(bytes, flush: true);
        log.LogManager.logInfo('Bytes written to file: $filePath', 'FileUtil');
        return true;
      }
    } catch (e) {
      log.LogManager.logError('Error writing bytes to file: $e', 'FileUtil');
      return false;
    }
  }

  /// Delete file
  static Future<bool> deleteFile(String filePath) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return false;
      } else {
        final file = io.File(filePath);
        if (await file.exists()) {
          await file.delete();
          log.LogManager.logInfo('File deleted: $filePath', 'FileUtil');
          return true;
        }
        return false;
      }
    } catch (e) {
      log.LogManager.logError('Error deleting file: $e', 'FileUtil');
      return false;
    }
  }

  /// Delete directory
  static Future<bool> deleteDirectory(String directoryPath) async {
    try {
      if (kIsWeb) {
        // Web platform doesn't support directory deletion
        return false;
      } else {
        final directory = io.Directory(directoryPath);
        if (await directory.exists()) {
          await directory.delete(recursive: true);
          log.LogManager.logInfo('Directory deleted: $directoryPath', 'FileUtil');
          return true;
        }
        return false;
      }
    } catch (e) {
      log.LogManager.logError('Error deleting directory: $e', 'FileUtil');
      return false;
    }
  }

  /// Get file size in bytes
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
      log.LogManager.logError('Error getting file size: $e', 'FileUtil');
      return 0;
    }
  }

  /// Get file modification time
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
      log.LogManager.logError('Error getting file modification time: $e', 'FileUtil');
      return null;
    }
  }

  /// Calculate file MD5 hash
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
      log.LogManager.logError('Error calculating MD5 hash: $e', 'FileUtil');
      return null;
    }
  }

  /// Copy file
  static Future<bool> copyFile(String sourcePath, String destinationPath) async {
    try {
      if (kIsWeb) {
        return false;
      } else {
        final sourceFile = io.File(sourcePath);
        if (await sourceFile.exists()) {
          await sourceFile.copy(destinationPath);
          log.LogManager.logInfo('File copied from $sourcePath to $destinationPath', 'FileUtil');
          return true;
        }
        return false;
      }
    } catch (e) {
      log.LogManager.logError('Error copying file: $e', 'FileUtil');
      return false;
    }
  }

  /// Move file
  static Future<bool> moveFile(String sourcePath, String destinationPath) async {
    try {
      if (kIsWeb) {
        return false;
      } else {
        final sourceFile = io.File(sourcePath);
        if (await sourceFile.exists()) {
          await sourceFile.rename(destinationPath);
          log.LogManager.logInfo('File moved from $sourcePath to $destinationPath', 'FileUtil');
          return true;
        }
        return false;
      }
    } catch (e) {
      log.LogManager.logError('Error moving file: $e', 'FileUtil');
      return false;
    }
  }

  /// Get file extension
  static String getFileExtension(String filePath) {
    return path.extension(filePath);
  }

  /// Get file name without extension
  static String getFileNameWithoutExtension(String filePath) {
    return path.basenameWithoutExtension(filePath);
  }

  /// Get file name with extension
  static String getFileName(String filePath) {
    return path.basename(filePath);
  }

  /// Get directory path from file path
  static String getDirectoryPath(String filePath) {
    return path.dirname(filePath);
  }

  /// Join path components
  static String joinPaths(List<String> parts) {
    return path.joinAll(parts);
  }

  /// Normalize path
  static String normalizePath(String filePath) {
    return path.normalize(filePath);
  }

  /// Check if file exists
  static Future<bool> fileExists(String filePath) async {
    try {
      if (kIsWeb) {
        // Web platform implementation
        return false;
      } else {
        return await io.File(filePath).exists();
      }
    } catch (e) {
      log.LogManager.logError('Error checking file existence: $e', 'FileUtil');
      return false;
    }
  }

  /// List subdirectories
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
        await for (var entity in directory.list(recursive: false, followLinks: false)) {
          if (entity is io.Directory) {
            subdirectories.add(entity.path);
          }
        }
        return subdirectories;
      }
    } catch (e) {
      log.LogManager.logError('Error listing subdirectories: $e', 'FileUtil');
      return [];
    }
  }

  /// Delete all files in directory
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
        await for (var entity in directory.list(recursive: recursive, followLinks: false)) {
          if (entity is io.File) {
            await entity.delete();
            deletedCount++;
          }
        }
        log.LogManager.logInfo('Deleted $deletedCount files from $directoryPath', 'FileUtil');
        return deletedCount;
      }
    } catch (e) {
      log.LogManager.logError('Error deleting files in directory: $e', 'FileUtil');
      return 0;
    }
  }

  /// Clean directory (delete all files and subdirectories)
  static Future<bool> cleanDirectory(String directoryPath) async {
    try {
      if (kIsWeb) {
        return false;
      } else {
        final directory = io.Directory(directoryPath);
        if (!await directory.exists()) {
          return false;
        }

        await for (var entity in directory.list(recursive: false, followLinks: false)) {
          if (entity is io.File) {
            await entity.delete();
          } else if (entity is io.Directory) {
            await entity.delete(recursive: true);
          }
        }
        log.LogManager.logInfo('Directory cleaned: $directoryPath', 'FileUtil');
        return true;
      }
    } catch (e) {
      log.LogManager.logError('Error cleaning directory: $e', 'FileUtil');
      return false;
    }
  }
}
