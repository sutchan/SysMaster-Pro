/// :? file_util.dart
/// : 1.0.7
/// : 2025-11-30
/// : Sut
/// : ::

import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
import './custom_error.dart';

/// :?class FileUtil {
  /// :
  ///
  /// [filePath] :
  /// :?  static Future<String> readFile(String filePath) async {
    try {
      if (kIsWeb) {
        // Web?        final file = io.File(filePath);
        return await file.readAsString();
      } else {
        // ?        final file = io.File(filePath);
        return await file.readAsString();
      }
    } catch (e) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: ':',
        details: ':: $filePath',
        originalError: e,
        location: 'FileUtil.readFile',
        solution: '?,
      );
    }
  }

  /// :
  ///
  /// [filePath] :
  /// [content] :
  /// [append] false
  static Future<void> writeFile(String filePath, String content, {bool append = false}) async {
    try {
      if (kIsWeb) {
        // Web?        final file = io.File(filePath);
        if (append) {
          final existingContent = await file.readAsString();
          await file.writeAsString(existingContent + content);
        } else {
          await file.writeAsString(content);
        }
      } else {
        // ?        final file = io.File(filePath);
        if (append) {
          await file.writeAsString(content, mode: io.FileMode.append);
        } else {
          await file.writeAsString(content);
        }
      }
    } catch (e) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: ':',
        details: ':: $filePath',
        originalError: e,
        location: 'FileUtil.writeFile',
        solution: '?,
      );
    }
  }

  /// ?  ///
  /// [filePath] :
  /// :
  static Future<bool> fileExists(String filePath) async {
    try {
      if (kIsWeb) {
        // Web?        final file = io.File(filePath);
        return await file.exists();
      } else {
        // ?        final file = io.File(filePath);
        return await file.exists();
      }
    } catch (e) {
      // :alse
      return false;
    }
  }

  /// :
  ///
  /// [filePath] :
  static Future<void> deleteFile(String filePath) async {
    try {
      if (kIsWeb) {
        // Web?        final file = io.File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      } else {
        // ?        final file = io.File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      }
    } catch (e) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: ':',
        details: ':: $filePath',
        originalError: e,
        location: 'FileUtil.deleteFile',
        solution: '?,
      );
    }
  }

  /// ?  ///
  /// [bytes] ?  /// 
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  /// :?  ///
  /// [filePath] :
  /// :?  static String getFileExtension(String filePath) {
    try {
      return filePath.split('.').last;
    } catch (e) {
      return '';
    }
  }

  /// :?  ///
  /// [filePath] :
  /// :?  static String getFileName(String filePath) {
    try {
      return filePath.split('/').last.split('\\').last;
    } catch (e) {
      return filePath;
    }
  }

  /// JSON:
  ///
  /// [filePath] :
  /// JSON
  static Future<Map<String, dynamic>> readJsonFile(String filePath) async {
    try {
      final content = await readFile(filePath);
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('JSON:: $e');
    }
  }

  /// JSON:
  ///
  /// [filePath] :
  /// [data] JSON
  static Future<void> writeJsonFile(String filePath, Map<String, dynamic> data) async {
    try {
      final content = jsonEncode(data);
      await writeFile(filePath, content);
    } catch (e) {
      throw Exception('JSON:: $e');
    }
  }

  /// :
  ///
  /// [file] :
  /// [content] 
  static Future<void> appendToFile(io.File file, String content) async {
    try {
      if (kIsWeb) {
        // Web?        if (await file.exists()) {
          final existingContent = await file.readAsString();
          await file.writeAsString(existingContent + content);
        } else {
          await file.writeAsString(content);
        }
      } else {
        // ?        await file.writeAsString(content, mode: io.FileMode.append, flush: true);
      }
    } catch (e) {
      throw Exception(':: $e');
    }
  }

  /// 
  ///
  /// 
  static Future<io.Directory> getAppDirectory() async {
    if (kIsWeb) {
      // Web
      return io.Directory.current;
    } else {
      // 
      return io.Directory.systemTemp;
    }
  }
}

