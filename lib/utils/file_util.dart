/// 文件名: file_util.dart
///
/// 版本: 1.0.0
/// 更新日期: 2025-11-22
/// 描述: 文件操作工具类，提供文件读写、格式化等通用功能

import 'dart:convert';
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:flutter/foundation.dart' show kIsWeb;

// 导入 FileMode 用于文件写入模式
import 'dart:io';

/// 文件操作工具类
class FileUtil {
  /// 读取文件内容
  ///
  /// [filePath] 文件路径
  /// 返回文件内容字符串
  static Future<String> readFile(String filePath) async {
    try {
      if (kIsWeb) {
        // Web平台实现
        final file = io.File(filePath);
        return await file.readAsString();
      } else {
        // 桌面平台实现
        final file = io.File(filePath);
        return await file.readAsString();
      }
    } catch (e) {
      throw Exception('读取文件失败: $e');
    }
  }

  /// 写入文件内容
  ///
  /// [filePath] 文件路径
  /// [content] 文件内容
  /// [append] 是否追加内容，默认为false（覆盖模式）
  static Future<void> writeFile(String filePath, String content, {bool append = false}) async {
    try {
      if (kIsWeb) {
        // Web平台实现
        final file = io.File(filePath);
        if (append) {
          final existingContent = await file.readAsString();
          await file.writeAsString(existingContent + content);
        } else {
          await file.writeAsString(content);
        }
      } else {
        // 桌面平台实现
        final file = io.File(filePath);
        if (append) {
          await file.writeAsString(content, mode: FileMode.append);
        } else {
          await file.writeAsString(content);
        }
      }
    } catch (e) {
      throw Exception('写入文件失败: $e');
    }
  }

  /// 检查文件是否存在
  ///
  /// [filePath] 文件路径
  /// 返回文件是否存在
  static Future<bool> fileExists(String filePath) async {
    try {
      if (kIsWeb) {
        // Web平台实现
        final file = io.File(filePath);
        return await file.exists();
      } else {
        // 桌面平台实现
        final file = io.File(filePath);
        return await file.exists();
      }
    } catch (e) {
      return false;
    }
  }

  /// 删除文件
  ///
  /// [filePath] 文件路径
  static Future<void> deleteFile(String filePath) async {
    try {
      if (kIsWeb) {
        // Web平台实现
        final file = io.File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      } else {
        // 桌面平台实现
        final file = io.File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      }
    } catch (e) {
      throw Exception('删除文件失败: $e');
    }
  }

  /// 格式化文件大小
  ///
  /// [bytes] 字节数
  /// 返回格式化后的文件大小字符串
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

  /// 获取文件扩展名
  ///
  /// [filePath] 文件路径
  /// 返回文件扩展名（包含点号）
  static String getFileExtension(String filePath) {
    try {
      return filePath.split('.').last;
    } catch (e) {
      return '';
    }
  }

  /// 获取文件名（不含路径）
  ///
  /// [filePath] 文件路径
  /// 返回文件名
  static String getFileName(String filePath) {
    try {
      return filePath.split('/').last.split('\\').last;
    } catch (e) {
      return filePath;
    }
  }

  /// 读取JSON文件
  ///
  /// [filePath] 文件路径
  /// 返回解析后的JSON对象
  static Future<Map<String, dynamic>> readJsonFile(String filePath) async {
    try {
      final content = await readFile(filePath);
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('读取JSON文件失败: $e');
    }
  }

  /// 写入JSON文件
  ///
  /// [filePath] 文件路径
  /// [data] 要写入的JSON数据
  static Future<void> writeJsonFile(String filePath, Map<String, dynamic> data) async {
    try {
      final content = jsonEncode(data);
      await writeFile(filePath, content);
    } catch (e) {
      throw Exception('写入JSON文件失败: $e');
    }
  }

  /// 追加内容到文件
  ///
  /// [file] 文件对象
  /// [content] 要追加的内容
  static Future<void> appendToFile(io.File file, String content) async {
    try {
      if (kIsWeb) {
        // Web平台实现
        if (await file.exists()) {
          final existingContent = await file.readAsString();
          await file.writeAsString(existingContent + content);
        } else {
          await file.writeAsString(content);
        }
      } else {
        // 桌面平台实现
        await file.writeAsString(content, mode: FileMode.append, flush: true);
      }
    } catch (e) {
      throw Exception('追加文件内容失败: $e');
    }
  }

  /// 获取应用程序目录
  ///
  /// 返回应用程序文档目录
  static Future<io.Directory> getAppDirectory() async {
    if (kIsWeb) {
      // Web平台返回当前目录
      return io.Directory.current;
    } else {
      // 桌面平台返回应用程序文档目录
      return io.Directory.systemTemp;
    }
  }
}