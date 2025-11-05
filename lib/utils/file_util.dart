import 'dart:async';
import 'dart:typed_data';
import 'package:crypto/crypto.dart' as crypto;
import 'package:path/path.dart' as path;
import '../modules/log_manager.dart' as log;
import 'package:flutter/foundation.dart' show kIsWeb;

// 平台无关的文件系统访问方式
// 对于非web平台使用dart:io
// 对于web平台，我们将提供替代实现
import 'dart:io' as io;

// 仅在web平台条件性导入html库
// 使用函数封装而不是直接导入html库到全局作用域
Future<bool> _webStorageHasKey(String key) async {
  if (kIsWeb) {
    try {
      // 使用动态导入来避免在非web平台上的编译错误
      final html = await _importHtml();
      return html.window.localStorage.containsKey(key);
    } catch (e) {
      log.LogManager.logError('访问web存储失败: $e', 'FileUtil');
      return false;
    }
  }
  return false;
}

// 条件性导入html库的辅助函数
Future<dynamic> _importHtml() async {
  // 这是一个占位实现，实际代码需要更复杂的处理
  // 在真实实现中，应该使用平台特定的文件或方法
  throw UnimplementedError('Web平台特定代码需要在运行时处理');
}

/// 文件操作工具类，提供文件和目录的基本操作功能
class FileUtil {
  /// 获取用于Web平台的localStorage键名
  static String _getStorageKey(String path) {
    // 将路径转换为安全的localStorage键名
    return 'sysmaster_${crypto.md5.convert(path.codeUnits).toString()}';
  }

  /// 创建目录（如果不存在）
  static Future<bool> createDirectory(String directoryPath,
      {bool recursive = true}) async {
    try {
      if (kIsWeb) {
        // Web平台无需创建目录，返回成功
        log.LogManager.logInfo('Web平台: 目录操作模拟成功: $directoryPath', 'FileUtil');
        return true;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        await directory.create(recursive: recursive);
        log.LogManager.logInfo('目录已创建: $directoryPath', 'FileUtil');
      }
      return true;
    } catch (e) {
      log.LogManager.logError('创建目录失败: $directoryPath, 错误: $e', 'FileUtil');
      return false;
    }
  }

  /// 检查文件是否存在
  static Future<bool> fileExists(String filePath) async {
    try {
      if (kIsWeb) {
        // 在Web平台上使用封装的web存储检查
        final key = _getStorageKey(filePath);
        return await _webStorageHasKey(key);
      }
      
      final file = io.File(filePath);
      return await file.exists();
    } catch (e) {
      log.LogManager.logError('检查文件是否存在失败: $filePath, 错误: $e', 'FileUtil');
      return false;
    }
  }

  /// 检查目录是否存在
  static Future<bool> directoryExists(String directoryPath) async {
    try {
      if (kIsWeb) {
        // Web平台无需检查目录，返回成功
        log.LogManager.logInfo('Web平台: 目录检查模拟成功: $directoryPath', 'FileUtil');
        return true;
      }
      
      final directory = io.Directory(directoryPath);
      return await directory.exists();
    } catch (e) {
      log.LogManager.logError('检查目录是否存在失败: $directoryPath, 错误: $e', 'FileUtil');
      return false;
    }
  }

  /// 读取文件内容
  static Future<String> readFileContent(String filePath) async {
    try {
      if (kIsWeb) {
        // 在Web平台上使用localStorage读取
        final key = _getStorageKey(filePath);
        final html = await _importHtml();
        final content = html.window.localStorage[key];
        if (content == null) {
          log.LogManager.logWarning('Web平台: 存储项不存在: $filePath', 'FileUtil');
          return '';
        }
        return content;
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('文件不存在: $filePath', 'FileUtil');
        return '';
      }
      return await file.readAsString();
    } catch (e) {
      log.LogManager.logError('读取文件内容失败: $filePath, 错误: $e', 'FileUtil');
      return '';
    }
  }

  /// 写入文件内容
  static Future<bool> writeFileContent(String filePath, String content,
      {bool append = false}) async {
    try {
      if (kIsWeb) {
        // 在Web平台上使用localStorage写入
        final key = _getStorageKey(filePath);
        final html = await _importHtml();
        
        if (append) {
          // 处理追加模式
          final existingContent = html.window.localStorage[key] ?? '';
          html.window.localStorage[key] = existingContent + content;
        } else {
          html.window.localStorage[key] = content;
        }
        
        log.LogManager.logInfo('Web平台: 内容已保存: $filePath', 'FileUtil');
        return true;
      }
      
      final file = io.File(filePath);

      // 确保父目录存在
      final parentDir = file.parent;
      if (!await parentDir.exists()) {
        await parentDir.create(recursive: true);
      }

      if (append) {
        await file.writeAsString(content, mode: io.FileMode.append);
      } else {
        await file.writeAsString(content, flush: true);
      }

      log.LogManager.logInfo('文件内容已写入: $filePath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('写入文件内容失败: $filePath, 错误: $e', 'FileUtil');
      return false;
    }
  }

  /// 复制文件
  static Future<bool> copyFile(
      String sourcePath, String destinationPath) async {
    try {
      if (kIsWeb) {
        // 在Web平台上模拟复制操作
        final sourceKey = _getStorageKey(sourcePath);
          final destKey = _getStorageKey(destinationPath);
          final html = await _importHtml();
          
          if (html.window.localStorage.containsKey(sourceKey)) {
          html.window.localStorage[destKey] = html.window.localStorage[sourceKey]!;
          log.LogManager.logInfo('Web平台: 内容已复制: $sourcePath -> $destinationPath', 'FileUtil');
          return true;
        } else {
          log.LogManager.logWarning('Web平台: 源存储项不存在: $sourcePath', 'FileUtil');
          return false;
        }
      }
      
      final sourceFile = io.File(sourcePath);
      if (!await sourceFile.exists()) {
        log.LogManager.logWarning('源文件不存在: $sourcePath', 'FileUtil');
        return false;
      }

      // 确保目标目录存在
      final destinationFile = io.File(destinationPath);
      final parentDir = destinationFile.parent;
      if (!await parentDir.exists()) {
        await parentDir.create(recursive: true);
      }

      await sourceFile.copy(destinationPath);
      log.LogManager.logInfo('文件已复制: $sourcePath -> $destinationPath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError(
          '复制文件失败: $sourcePath -> $destinationPath, 错误: $e', 'FileUtil');
      return false;
    }
  }

  /// 移动文件
  static Future<bool> moveFile(
      String sourcePath, String destinationPath) async {
    try {
      if (kIsWeb) {
        // 在Web平台上模拟移动操作
        final sourceKey = _getStorageKey(sourcePath);
        final destKey = _getStorageKey(destinationPath);
        final html = await _importHtml();
        
        if (html.window.localStorage.containsKey(sourceKey)) {
          // 复制内容
          html.window.localStorage[destKey] = html.window.localStorage[sourceKey]!;
          // 删除原内容
          html.window.localStorage.remove(sourceKey);
          log.LogManager.logInfo('Web平台: 内容已移动: $sourcePath -> $destinationPath', 'FileUtil');
          return true;
        } else {
          log.LogManager.logWarning('Web平台: 源存储项不存在: $sourcePath', 'FileUtil');
          return false;
        }
      }
      
      final sourceFile = io.File(sourcePath);
      if (!await sourceFile.exists()) {
        log.LogManager.logWarning('源文件不存在: $sourcePath', 'FileUtil');
        return false;
      }

      // 确保目标目录存在
      final destinationFile = io.File(destinationPath);
      final parentDir = destinationFile.parent;
      if (!await parentDir.exists()) {
        await parentDir.create(recursive: true);
      }

      await sourceFile.rename(destinationPath);
      log.LogManager.logInfo('文件已移动: $sourcePath -> $destinationPath', 'FileUtil');
      return true;
    } catch (e) {
      // 如果rename失败（跨设备移动），尝试复制后删除源文件
      log.LogManager.logWarning('移动文件失败，尝试复制后删除: $e', 'FileUtil');

      final success = await copyFile(sourcePath, destinationPath);
      if (success) {
        await deleteFile(sourcePath);
        return true;
      }

      return false;
    }
  }

  /// 删除文件
  static Future<bool> deleteFile(String filePath) async {
    try {
      if (kIsWeb) {
        // 在Web平台上使用localStorage删除
          final key = _getStorageKey(filePath);
          final html = await _importHtml();
          if (!html.window.localStorage.containsKey(key)) {
          log.LogManager.logWarning('Web平台: 存储项不存在: $filePath', 'FileUtil');
          return true; // 存储项不存在，视为删除成功
        }
        html.window.localStorage.remove(key);
        log.LogManager.logInfo('Web平台: 存储项已删除: $filePath', 'FileUtil');
        return true;
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('文件不存在: $filePath', 'FileUtil');
        return true; // 文件不存在，视为删除成功
      }

      await file.delete();
      log.LogManager.logInfo('文件已删除: $filePath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('删除文件失败: $filePath, 错误: $e', 'FileUtil');
      return false;
    }
  }

  /// 删除目录
  static Future<bool> deleteDirectory(String directoryPath,
      {bool recursive = true}) async {
    try {
      if (kIsWeb) {
        // Web平台无需删除目录，返回成功
        log.LogManager.logInfo('Web平台: 目录删除模拟成功: $directoryPath', 'FileUtil');
        return true;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('目录不存在: $directoryPath', 'FileUtil');
        return true; // 目录不存在，视为删除成功
      }

      await directory.delete(recursive: recursive);
      log.LogManager.logInfo('目录已删除: $directoryPath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('删除目录失败: $directoryPath, 错误: $e', 'FileUtil');
      return false;
    }
  }

  /// 列出目录中的文件
  static Future<List<String>> listFiles(String directoryPath,
      {bool recursive = false}) async {
    final files = <String>[];

    try {
      if (kIsWeb) {
        // Web平台模拟返回空列表
        log.LogManager.logInfo('Web平台: 目录列表模拟: $directoryPath', 'FileUtil');
        return files;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('目录不存在: $directoryPath', 'FileUtil');
        return files;
      }

      final stream = directory.list(recursive: recursive, followLinks: false);
      await for (final entity in stream) {
        if (entity is io.File) {
        files.add(entity.path);
      }
      }

      log.LogManager.logInfo(
          '列出目录中的文件完成: $directoryPath, 找到 ${files.length} 个文件', 'FileUtil');
    } catch (e) {
      log.LogManager.logError('列出目录中的文件失败: $directoryPath, 错误: $e', 'FileUtil');
    }

    return files;
  }

  /// 列出目录中的子目录
  static Future<List<String>> listDirectories(String directoryPath,
      {bool recursive = false}) async {
    final directories = <String>[];

    try {
      if (kIsWeb) {
        // Web平台模拟返回空列表
        log.LogManager.logInfo('Web平台: 目录列表模拟: $directoryPath', 'FileUtil');
        return directories;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('目录不存在: $directoryPath', 'FileUtil');
        return directories;
      }

      final stream = directory.list(recursive: recursive, followLinks: false);
      await for (final entity in stream) {
        if (entity is io.Directory) {
          directories.add(entity.path);
        }
      }

      log.LogManager.logInfo(
          '列出目录中的子目录完成: $directoryPath, 找到 ${directories.length} 个子目录',
          'FileUtil');
    } catch (e) {
      log.LogManager.logError('列出目录中的子目录失败: $directoryPath, 错误: $e', 'FileUtil');
    }

    return directories;
  }

  /// 获取文件大小
  static Future<int> getFileSize(String filePath) async {
    try {
      if (kIsWeb) {
        // Web平台模拟返回0
        log.LogManager.logInfo('Web平台: 获取文件大小模拟: $filePath', 'FileUtil');
        return 0;
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('文件不存在: $filePath', 'FileUtil');
        return 0;
      }

      return await file.length();
    } catch (e) {
      log.LogManager.logError('获取文件大小失败: $filePath, 错误: $e', 'FileUtil');
      return 0;
    }
  }

  /// 获取目录大小
  static Future<int> getDirectorySize(String directoryPath) async {
    int size = 0;

    try {
      if (kIsWeb) {
        // Web平台模拟返回0
        log.LogManager.logInfo('Web平台: 获取目录大小模拟: $directoryPath', 'FileUtil');
        return 0;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('目录不存在: $directoryPath', 'FileUtil');
        return 0;
      }

      final files = await listFiles(directoryPath, recursive: true);
      for (final file in files) {
        size += await getFileSize(file);
      }

      log.LogManager.logInfo('获取目录大小完成: $directoryPath, 大小: $size 字节', 'FileUtil');
    } catch (e) {
      log.LogManager.logError('获取目录大小失败: $directoryPath, 错误: $e', 'FileUtil');
    }

    return size;
  }

  /// 获取文件最后修改时间
  static Future<DateTime?> getFileLastModified(String filePath) async {
    try {
      if (kIsWeb) {
        // Web平台模拟返回当前时间
        log.LogManager.logInfo('Web平台: 获取文件最后修改时间模拟: $filePath', 'FileUtil');
        return DateTime.now();
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('文件不存在: $filePath', 'FileUtil');
        return null;
      }

      return await file.lastModified();
    } catch (e) {
      log.LogManager.logError('获取文件最后修改时间失败: $filePath, 错误: $e', 'FileUtil');
      return null;
    }
  }

  /// 更改文件最后修改时间
  static Future<bool> setFileLastModified(
      String filePath, DateTime lastModified) async {
    try {
      if (kIsWeb) {
        // Web平台模拟设置最后修改时间
        log.LogManager.logInfo('Web平台: 设置文件最后修改时间模拟: $filePath', 'FileUtil');
        return true;
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('文件不存在: $filePath', 'FileUtil');
        return false;
      }

      await file.setLastModified(lastModified);
      log.LogManager.logInfo('文件最后修改时间已更改: $filePath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('更改文件最后修改时间失败: $filePath, 错误: $e', 'FileUtil');
      return false;
    }
  }

  /// 查找文件
  static Future<List<String>> findFiles(
      String directoryPath, String pattern) async {
    final foundFiles = <String>[];

    try {
      if (kIsWeb) {
        // Web平台模拟返回空列表
        log.LogManager.logInfo('Web平台: 查找文件模拟: $directoryPath', 'FileUtil');
        return foundFiles;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('目录不存在: $directoryPath', 'FileUtil');
        return foundFiles;
      }

      final stream = directory.list(recursive: true, followLinks: false);
      final regex = RegExp(pattern);

      await for (final entity in stream) {
        if (entity is io.File && regex.hasMatch(path.basename(entity.path))) {
          foundFiles.add(entity.path);
        }
      }

      log.LogManager.logInfo(
          '查找文件完成: $directoryPath, 模式: $pattern, 找到 ${foundFiles.length} 个文件',
          'FileUtil');
    } catch (e) {
      log.LogManager.logError(
          '查找文件失败: $directoryPath, 模式: $pattern, 错误: $e', 'FileUtil');
    }

    return foundFiles;
  }

  /// 获取临时文件路径
  static String getTempFilePath({String? prefix, String? suffix}) {
    try {
      if (kIsWeb) {
        // Web平台生成虚拟临时文件路径
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final random = DateTime.now().microsecondsSinceEpoch % 1000;
        
        String fileName = '$timestamp$random';
        if (prefix != null) fileName = '$prefix$fileName';
        if (suffix != null) fileName = '$fileName$suffix';
        
        return '/virtual/temp/$fileName';
      }
      
      final tempDir = io.Directory.systemTemp;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final random = DateTime.now().microsecondsSinceEpoch % 1000;

      String fileName = '$timestamp$random';
      if (prefix != null) fileName = '$prefix$fileName';
      if (suffix != null) fileName = '$fileName$suffix';

      return path.join(tempDir.path, fileName);
    } catch (e) {
      log.LogManager.logError('获取临时文件路径失败: $e', 'FileUtil');
      return '';
    }
  }

  /// 创建临时文件
  static Future<io.File?> createTempFile({String? prefix, String? suffix}) async {
    try {
      final tempPath = getTempFilePath(prefix: prefix, suffix: suffix);
      if (tempPath.isEmpty) {
        return null;
      }

      if (kIsWeb) {
        // Web平台模拟创建临时文件
        log.LogManager.logInfo('Web平台: 临时文件创建模拟: $tempPath', 'FileUtil');
        // 在Web平台上我们不能返回File对象，所以返回null
        return null;
      }
      
      final tempFile = io.File(tempPath);
      await tempFile.create();

      log.LogManager.logInfo('临时文件已创建: $tempPath', 'FileUtil');
      return tempFile;
    } catch (e) {
      log.LogManager.logError('创建临时文件失败: $e', 'FileUtil');
      return null;
    }
  }

  /// 获取文件扩展名
  static String getFileExtension(String filePath) {
    try {
      return path.extension(filePath).toLowerCase();
    } catch (e) {
      log.LogManager.logError('获取文件扩展名失败: $filePath, 错误: $e', 'FileUtil');
      return '';
    }
  }

  /// 获取不带扩展名的文件名
  static String getFileNameWithoutExtension(String filePath) {
    try {
      return path.basenameWithoutExtension(filePath);
    } catch (e) {
      log.LogManager.logError('获取不带扩展名的文件名失败: $filePath, 错误: $e', 'FileUtil');
      return '';
    }
  }

  /// 读取大文件（分块读取）
  static Stream<List<int>> readLargeFile(String filePath,
      {int chunkSize = 8192}) {
    try {
      if (kIsWeb) {
        // Web平台返回空流
        log.LogManager.logInfo('Web平台: 读取大文件模拟: $filePath', 'FileUtil');
        return Stream.empty();
      }
      
      final file = io.File(filePath);
      return file.openRead().transform(StreamTransformer.fromHandlers(
            handleData: (data, sink) {
              sink.add(data);
            },
            handleError: (error, stackTrace, sink) {
              log.LogManager.logError('读取大文件失败: $filePath, 错误: $error', 'FileUtil');
              sink.close();
            },
            handleDone: (sink) {
              log.LogManager.logInfo('大文件读取完成: $filePath', 'FileUtil');
              sink.close();
            },
          ));
    } catch (e) {
      log.LogManager.logError('打开大文件失败: $filePath, 错误: $e', 'FileUtil');
      return Stream.empty();
    }
  }

  /// 写入大文件（分块写入）
  static Future<bool> writeLargeFile(
      String filePath, Stream<List<int>> dataStream) async {
    try {
      if (kIsWeb) {
        // Web平台模拟写入大文件
        log.LogManager.logInfo('Web平台: 写入大文件模拟: $filePath', 'FileUtil');
        // 消耗数据流
        await dataStream.listen((_) {}).asFuture();
        return true;
      }
      
      final file = io.File(filePath);

      // 确保父目录存在
      final parentDir = file.parent;
      if (!await parentDir.exists()) {
        await parentDir.create(recursive: true);
      }

      final sink = file.openWrite();
      await sink.addStream(dataStream);
      await sink.close();

      log.LogManager.logInfo('大文件写入完成: $filePath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('写入大文件失败: $filePath, 错误: $e', 'FileUtil');
      return false;
    }
  }

  /// 计算文件哈希值
  static Future<String> calculateFileHash(
      String filePath, String algorithm) async {
    try {
      if (kIsWeb) {
        // Web平台模拟计算文件哈希值
        log.LogManager.logInfo('Web平台: 计算文件哈希值模拟: $filePath', 'FileUtil');
        return '';
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('文件不存在: $filePath', 'FileUtil');
        return '';
      }

      final inputStream = file.openRead();
      // 使用Stream.fold收集所有字节数据
      final Uint8List bytes = await inputStream.fold<Uint8List>(
        Uint8List(0),
        (previous, chunk) {
          final buffer = Uint8List(previous.length + chunk.length);
          buffer.setAll(0, previous);
          buffer.setAll(previous.length, chunk);
          return buffer;
        },
      );

      String digest;

      switch (algorithm.toLowerCase()) {
        case 'md5':
          final md5Digest = crypto.md5.convert(bytes);
          digest = md5Digest.toString();
          break;
        case 'sha1':
          final sha1Digest = crypto.sha1.convert(bytes);
          digest = sha1Digest.toString();
          break;
        case 'sha256':
          final sha256Digest = crypto.sha256.convert(bytes);
          digest = sha256Digest.toString();
          break;
        default:
          log.LogManager.logError('不支持的哈希算法: $algorithm', 'FileUtil');
          return '';
      }

      log.LogManager.logInfo('文件哈希值计算完成: $filePath, 算法: $algorithm', 'FileUtil');
      return digest;
    } catch (e) {
      log.LogManager.logError(
          '计算文件哈希值失败: $filePath, 算法: $algorithm, 错误: $e', 'FileUtil');
      return '';
    }
  }
}
