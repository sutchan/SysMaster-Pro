/// 鏂囦欢鍚? file_util.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-11-29
/// 浣滆€? Sut
/// 鎻忚堪: 鏂囦欢宸ュ叿绫伙紝鎻愪緵鏂囦欢璇诲啓銆佹牸寮忚浆鎹㈢瓑閫氱敤鍔熻兘

import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart' show kIsWeb;

/// 鏂囦欢宸ュ叿绫?class FileUtil {
  /// 璇诲彇鏂囦欢鍐呭
  ///
  /// [filePath] 鏂囦欢璺緞
  /// 杩斿洖鏂囦欢鍐呭瀛楃涓?  static Future<String> readFile(String filePath) async {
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
      throw Exception('璇诲彇鏂囦欢澶辫触: $e');
    }
  }

  /// 鍐欏叆鏂囦欢鍐呭
  ///
  /// [filePath] 鏂囦欢璺緞
  /// [content] 鏂囦欢鍐呭
  /// [append] 鏄惁杩藉姞鍐欏叆锛岄粯璁や负false锛堣鐩栨ā寮忥級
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
      throw Exception('鍐欏叆鏂囦欢澶辫触: $e');
    }
  }

  /// 妫€鏌ユ枃浠舵槸鍚﹀瓨鍦?  ///
  /// [filePath] 鏂囦欢璺緞
  /// 杩斿洖鏂囦欢鏄惁瀛樺湪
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
      return false;
    }
  }

  /// 鍒犻櫎鏂囦欢
  ///
  /// [filePath] 鏂囦欢璺緞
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
      throw Exception('鍒犻櫎鏂囦欢澶辫触: $e');
    }
  }

  /// 鏍煎紡鍖栨枃浠跺ぇ灏?  ///
  /// [bytes] 瀛楄妭鏁?  /// 杩斿洖鏍煎紡鍖栧悗鐨勬枃浠跺ぇ灏忓瓧绗︿覆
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

  /// 鑾峰彇鏂囦欢鎵╁睍鍚?  ///
  /// [filePath] 鏂囦欢璺緞
  /// 杩斿洖鏂囦欢鎵╁睍鍚嶏紙涓嶅寘鍚偣锛?  static String getFileExtension(String filePath) {
    try {
      return filePath.split('.').last;
    } catch (e) {
      return '';
    }
  }

  /// 鑾峰彇鏂囦欢鍚嶏紙涓嶅惈璺緞锛?  ///
  /// [filePath] 鏂囦欢璺緞
  /// 杩斿洖鏂囦欢鍚?  static String getFileName(String filePath) {
    try {
      return filePath.split('/').last.split('\\').last;
    } catch (e) {
      return filePath;
    }
  }

  /// 璇诲彇JSON鏂囦欢
  ///
  /// [filePath] 鏂囦欢璺緞
  /// 杩斿洖瑙ｆ瀽鍚庣殑JSON鏁版嵁
  static Future<Map<String, dynamic>> readJsonFile(String filePath) async {
    try {
      final content = await readFile(filePath);
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('璇诲彇JSON鏂囦欢澶辫触: $e');
    }
  }

  /// 鍐欏叆JSON鏂囦欢
  ///
  /// [filePath] 鏂囦欢璺緞
  /// [data] 瑕佸啓鍏ョ殑JSON鏁版嵁
  static Future<void> writeJsonFile(String filePath, Map<String, dynamic> data) async {
    try {
      final content = jsonEncode(data);
      await writeFile(filePath, content);
    } catch (e) {
      throw Exception('鍐欏叆JSON鏂囦欢澶辫触: $e');
    }
  }

  /// 杩藉姞鍐欏叆鏂囦欢
  ///
  /// [file] 鏂囦欢瀵硅薄
  /// [content] 瑕佽拷鍔犵殑鍐呭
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
      throw Exception('杩藉姞鏂囦欢鍐呭澶辫触: $e');
    }
  }

  /// 鑾峰彇搴旂敤鏁版嵁鐩綍
  ///
  /// 杩斿洖搴旂敤鏁版嵁鐩綍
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
