/// 文件名: file_util.dart
/// 版本: 1.0.7
/// 更新日期: 2025-11-30
/// 作者: Sut
/// 描述: 文件工具类，提供文件读写、格式转换等通用功能

import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
import './custom_error.dart';

/// 文件工具类
class FileUtil {
  /// 读取文件内容
  ///
  /// [filePath] 文件路径
  /// 返回文件内容字符串
  static Future<String> readFile(String filePath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴瀹炵幇
        final file = io.File(filePath);
        return await file.readAsString();
      } else {
        // 妗岄潰骞冲彴瀹炵幇
        final file = io.File(filePath);
        return await file.readAsString();
      }
    } catch (e) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '读取文件失败',
        details: '无法读取文件: $filePath',
        originalError: e,
        location: 'FileUtil.readFile',
        solution: '请检查文件路径是否正确，以及是否有读取权限',
      );
    }
  }

  /// 写入文件内容
  ///
  /// [filePath] 文件路径
  /// [content] 文件内容
  /// [append] 是否追加写入，默认为false（覆盖模式）
  static Future<void> writeFile(String filePath, String content, {bool append = false}) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴瀹炵幇
        final file = io.File(filePath);
        if (append) {
          final existingContent = await file.readAsString();
          await file.writeAsString(existingContent + content);
        } else {
          await file.writeAsString(content);
        }
      } else {
        // 妗岄潰骞冲彴瀹炵幇
        final file = io.File(filePath);
        if (append) {
          await file.writeAsString(content, mode: io.FileMode.append);
        } else {
          await file.writeAsString(content);
        }
      }
    } catch (e) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '写入文件失败',
        details: '无法写入文件: $filePath',
        originalError: e,
        location: 'FileUtil.writeFile',
        solution: '请检查文件路径是否正确，以及是否有写入权限',
      );
    }
  }

  /// 检查文件是否存在
  ///
  /// [filePath] 文件路径
  /// 返回文件是否存在
  static Future<bool> fileExists(String filePath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴瀹炵幇
        final file = io.File(filePath);
        return await file.exists();
      } else {
        // 妗岄潰骞冲彴瀹炵幇
        final file = io.File(filePath);
        return await file.exists();
      }
    } catch (e) {
      // 文件存在检查失败时，返回false，不抛出异常
      return false;
    }
  }

  /// 删除文件
  ///
  /// [filePath] 文件路径
  static Future<void> deleteFile(String filePath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴瀹炵幇
        final file = io.File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      } else {
        // 妗岄潰骞冲彴瀹炵幇
        final file = io.File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      }
    } catch (e) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '删除文件失败',
        details: '无法删除文件: $filePath',
        originalError: e,
        location: 'FileUtil.deleteFile',
        solution: '请检查文件路径是否正确，以及是否有删除权限',
      );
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
  /// 返回文件扩展名（不包含点）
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
  /// 返回解析后的JSON数据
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

  /// 追加写入文件
  ///
  /// [file] 文件对象
  /// [content] 要追加的内容
  static Future<void> appendToFile(io.File file, String content) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴瀹炵幇
        if (await file.exists()) {
          final existingContent = await file.readAsString();
          await file.writeAsString(existingContent + content);
        } else {
          await file.writeAsString(content);
        }
      } else {
        // 妗岄潰骞冲彴瀹炵幇
        await file.writeAsString(content, mode: io.FileMode.append, flush: true);
      }
    } catch (e) {
      throw Exception('追加文件内容失败: $e');
    }
  }

  /// 获取应用数据目录
  ///
  /// 返回应用数据目录
  static Future<io.Directory> getAppDirectory() async {
    if (kIsWeb) {
      // Web骞冲彴杩斿洖褰撳墠鐩綍
      return io.Directory.current;
    } else {
      // 妗岄潰骞冲彴杩斿洖绯荤粺涓存椂鐩綍
      return io.Directory.systemTemp;
    }
  }
}
