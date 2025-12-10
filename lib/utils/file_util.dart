/// 文件名: file_util.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-01

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

import 'dart:convert';

import 'dart:io' as io;

import 'package:flutter/foundation.dart' show kIsWeb;

import './custom_error.dart';

/// 文件操作工具类

class FileUtil {

  /// 读取文件内容

  ///

  /// [filePath] : 文件路径

  static Future<String> readFile(String filePath) async {

    try {

      final file = io.File(filePath);

      return await file.readAsString();

    } catch (e) {

      throw CustomError(

        type: ErrorType.fileOperation,

        message: '读取文件失败',

        details: '无法读取文件: $filePath',

        originalError: e,

        location: 'FileUtil.readFile',

        solution: '请检查文件路径是否正确，文件是否存在且有读取权限',

      );

    }

  }

  /// 写入文件内容

  ///

  /// [filePath] : 文件路径

  /// [content] : 要写入的内容

  /// [append] : 是否追加写入，默认为false

  static Future<void> writeFile(String filePath, String content,

      {bool append = false}) async {

    try {

      final file = io.File(filePath);

      if (append) {

        await file.writeAsString(content, mode: io.FileMode.append);

      } else {

        await file.writeAsString(content);

      }

    } catch (e) {

      throw CustomError(

        type: ErrorType.fileOperation,

        message: '写入文件失败',

        details: '无法写入文件: $filePath',

        originalError: e,

        location: 'FileUtil.writeFile',

        solution: '请检查文件路径是否正确，是否有写入权限',

      );

    }

  }

  /// 检查文件是否存在

  ///

  /// [filePath] : 文件路径

  /// 返回值: 文件是否存在

  static Future<bool> fileExists(String filePath) async {

    try {

      final file = io.File(filePath);

      return await file.exists();

    } catch (e) {

      // 发生错误时返回false

      return false;

    }

  }

  /// 删除文件

  ///

  /// [filePath] : 文件路径

  static Future<void> deleteFile(String filePath) async {

    try {

      final file = io.File(filePath);

      if (await file.exists()) {

        await file.delete();

      }

    } catch (e) {

      throw CustomError(

        type: ErrorType.fileOperation,

        message: '删除文件失败',

        details: '无法删除文件: $filePath',

        originalError: e,

        location: 'FileUtil.deleteFile',

        solution: '请检查文件路径是否正确，文件是否存在且有删除权限',

      );

    }

  }

  /// 格式化文件大小

  ///

  /// [bytes] : 文件大小（字节）

  /// 返回值: 格式化后的文件大小字符串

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

  /// [filePath] : 文件路径

  /// 返回值: 文件扩展名

  static String getFileExtension(String filePath) {

    try {

      return filePath.split('.').last;

    } catch (e) {

      return '';

    }

  }

  /// 获取文件名

  ///

  /// [filePath] : 文件路径

  /// 返回值: 文件名

  static String getFileName(String filePath) {

    try {

      return filePath.split('/').last.split('\\').last;

    } catch (e) {

      return filePath;

    }

  }

  /// 读取JSON文件

  ///

  /// [filePath] : 文件路径

  /// 返回值: JSON数据

  static Future<Map<String, dynamic>> readJsonFile(String filePath) async {

    try {

      final content = await readFile(filePath);

      return jsonDecode(content) as Map<String, dynamic>;

    } catch (e) {

      throw CustomError(

        type: ErrorType.fileOperation,

        message: '读取JSON文件失败',

        details: '无法解析JSON文件: $filePath',

        originalError: e,

        location: 'FileUtil.readJsonFile',

        solution: '请检查文件是否为有效的JSON格式',

      );

    }

  }

  /// 写入JSON文件

  ///

  /// [filePath] : 文件路径

  /// [data] : 要写入的JSON数据

  static Future<void> writeJsonFile(

      String filePath, Map<String, dynamic> data) async {

    try {

      final content = jsonEncode(data);

      await writeFile(filePath, content);

    } catch (e) {

      throw CustomError(

        type: ErrorType.fileOperation,

        message: '写入JSON文件失败',

        details: '无法写入JSON文件: $filePath',

        originalError: e,

        location: 'FileUtil.writeJsonFile',

        solution: '请检查文件路径是否正确，是否有写入权限',

      );

    }

  }

  /// 追加内容到文件

  ///

  /// [file] : 文件对象

  /// [content] : 要追加的内容

  static Future<void> appendToFile(io.File file, String content) async {

    try {

      await file.writeAsString(content, mode: io.FileMode.append, flush: true);

    } catch (e) {

      throw CustomError(

        type: ErrorType.fileOperation,

        message: '追加文件内容失败',

        details: '无法追加内容到文件',

        originalError: e,

        location: 'FileUtil.appendToFile',

        solution: '请检查文件是否存在且有写入权限',

      );

    }

  }

  /// 获取应用目录

  ///

  /// 返回值: 应用目录

  static Future<io.Directory> getAppDirectory() async {

    if (kIsWeb) {

      // Web平台返回当前目录

      return io.Directory.current;

    } else {

      // 非Web平台返回系统临时目录

      return io.Directory.systemTemp;

    }

  }

}
