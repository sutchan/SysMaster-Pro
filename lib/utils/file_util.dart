import 'dart:async';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:crypto/crypto.dart' as crypto;
import 'package:path/path.dart' as path;
import '../modules/log_manager.dart' as log;
import 'package:flutter/foundation.dart' show kIsWeb;

// 骞冲彴閺冪姴鍙ч惃鍕瀮娴犲墎閮寸紒鐔活問闂傤喗鏌熷▔?// 鐎甸€涚艾闂堟靠eb骞冲彴浣跨敤dart:io
// 鐎甸€涚艾web骞冲彴閿涘本鍨滄禒顒€鐨㈤幓鎰返濡剝瀚欑€圭偟骞?import 'dart:io' as io;

// 娴犲懎婀獁eb骞冲彴閺夆€叉閹冪穿閸忣櫘tml鎼?// 浣跨敤閸戣姤鏆熺亸浣筋棅閼板奔绗夐弰顖滄纯閹恒儱绱╅崗顧畉ml鎼存挸鍩岄崗銊ョ湰娴ｆ粎鏁ら崺?Future<bool> _webStorageHasKey(String key) async {
  if (kIsWeb) {
    try {
      // 浣跨敤閸斻劍鈧礁绱╅悽銊︽降闁灝鍘ら崷銊╂姜web骞冲彴娑撳﹦娈戠紓鏍槯闁挎瑨顕?      final html = await _importHtml();
      return html.window.localStorage.containsKey(key);
    } catch (e) {
      log.LogManager.logError('鐠佸潡妫秝eb鐎涙ê鍋嶉敊璇? $e', 'FileUtil');
      return false;
    }
  }
  return false;
}

// 閺夆€叉閹冪穿閸忣櫘tml鎼存挾娈戞潏鍛И閸戣姤鏆?Future<dynamic> _importHtml() async {
  // 鏉╂瑦妲告稉鈧稉顏勫窗娴ｅ秴鐤勯悳甯礉鐎圭偤妾禒锝囩垳闂団偓鐟曚焦娲挎径宥嗘絽閻ㄥ嫬顦╅悶?  return null;
}

/// 鏂囦欢閹垮秳缍斿銉ュ徔缁?class FileUtil {
  /// 閸掓稑缂撻惄顔肩秿
  static Future<bool> createDirectory(String directoryPath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴閺冪娀娓堕崚娑樼紦閻╊喖缍嶉敍宀冪箲閸ョ偞鍨氶崝?        log.LogManager.logInfo('Web骞冲彴: 閻╊喖缍嶉崚娑樼紦濡剝瀚欐垚鍔? $directoryPath', 'FileUtil');
        return true;
      }
      
      final directory = io.Directory(directoryPath);
      if (await directory.exists()) {
        log.LogManager.logInfo('閻╊喖缍嶅鎻掔摠閸? $directoryPath', 'FileUtil');
        return true;
      }

      await directory.create(recursive: true);
      log.LogManager.logInfo('閻╊喖缍嶅鎻掑灡瀵? $directoryPath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('閸掓稑缂撻惄顔肩秿閿欒: $directoryPath, 闁挎瑨顕? $e', 'FileUtil');
      return false;
    }
  }

  /// 妫€娴嬨儲鏋冩禒鑸垫Ц閸氾箑鐡ㄩ崷?  static Future<bool> fileExists(String filePath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴浣跨敤localStorage濡剝瀚欐枃浠舵娴?        final key = 'file_$filePath';
        final exists = await _webStorageHasKey(key);
        log.LogManager.logInfo('Web骞冲彴: 鏂囦欢妫€娴? $filePath, 鐎涙ê婀? $exists', 'FileUtil');
        return exists;
      }
      
      return await io.File(filePath).exists();
    } catch (e) {
      log.LogManager.logError('妫€娴嬨儲鏋冩禒鑸垫Ц閸氾箑鐡ㄩ崷銊ャ亼鐠? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return false;
    }
  }

  /// 妫€娴嬨儳娲拌ぐ鏇熸Ц閸氾箑鐡ㄩ崷?  static Future<bool> directoryExists(String directoryPath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欓惄顔肩秿妫€娴?        final key = 'dir_$directoryPath';
        final exists = await _webStorageHasKey(key);
        log.LogManager.logInfo('Web骞冲彴: 閻╊喖缍嶆娴? $directoryPath, 鐎涙ê婀? $exists', 'FileUtil');
        return exists;
      }
      
      return await io.Directory(directoryPath).exists();
    } catch (e) {
      log.LogManager.logError('妫€娴嬨儳娲拌ぐ鏇熸Ц閸氾箑鐡ㄩ崷銊ャ亼鐠? $directoryPath, 闁挎瑨顕? $e', 'FileUtil');
      return false;
    }
  }

  /// 鐠囪褰囨枃浠堕崘鍛啇
  static Future<String?> readFileContent(String filePath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欑拠璇插絿鏂囦欢
        log.LogManager.logInfo('Web骞冲彴: 鏂囦欢鐠囪褰囧Ο鈩冨珯: $filePath', 'FileUtil');
        return null;
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('鏂囦欢娑撳秴鐡ㄩ崷? $filePath', 'FileUtil');
        return null;
      }

      final content = await file.readAsString();
      log.LogManager.logInfo('鏂囦欢鐠囪褰囨垚鍔? $filePath', 'FileUtil');
      return content;
    } catch (e) {
      log.LogManager.logError('鐠囪褰囨枃浠堕敊璇? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return null;
    }
  }

  /// 鍐欏叆鏂囦欢閸愬懎顔?  static Future<bool> writeFileContent(String filePath, String content) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欏啓鍏ユ枃浠?        log.LogManager.logInfo('Web骞冲彴: 鏂囦欢鍐欏叆濡剝瀚? $filePath', 'FileUtil');
        return true;
      }
      
      final file = io.File(filePath);

      // 绾喕绻氶悥鍓佹窗瑜版洖鐡ㄩ崷?      final parentDir = file.parent;
      if (!await parentDir.exists()) {
        await parentDir.create(recursive: true);
      }

      await file.writeAsString(content);
      log.LogManager.logInfo('鏂囦欢鍐欏叆鎴愬姛: $filePath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('鍐欏叆鏂囦欢閿欒: $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return false;
    }
  }

  /// 閸掔娀娅庢枃浠?  static Future<bool> deleteFile(String filePath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴閺冪娀娓堕崚鐘绘珟鏂囦欢閿涘矁绻戦崶鐐村灇閸?        log.LogManager.logInfo('Web骞冲彴: 閸愬懎顔愬鎻掑灩闂? $filePath', 'FileUtil');
        return true;
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('鏂囦欢娑撳秴鐡ㄩ崷? $filePath', 'FileUtil');
        return true; // 鏂囦欢娑撳秴鐡ㄩ崷顭掔礉鐟欏棔璐熼崚鐘绘珟鎴愬姛
      }

      await file.delete();
      log.LogManager.logInfo('鏂囦欢瀹告彃鍨归梽? $filePath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('閸掔娀娅庢枃浠堕敊璇? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return false;
    }
  }

  /// 閸掔娀娅庨惄顔肩秿
  static Future<bool> deleteDirectory(String directoryPath,
      {bool recursive = true}) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴閺冪娀娓堕崚鐘绘珟閻╊喖缍嶉敍宀冪箲閸ョ偞鍨氶崝?        log.LogManager.logInfo('Web骞冲彴: 閻╊喖缍嶉崚鐘绘珟濡剝瀚欐垚鍔? $directoryPath', 'FileUtil');
        return true;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('閻╊喖缍嶆稉宥呯摠閸? $directoryPath', 'FileUtil');
        return true; // 閻╊喖缍嶆稉宥呯摠閸︻煉绱濈憴鍡曡礋閸掔娀娅庢垚鍔?      }

      await directory.delete(recursive: recursive);
      log.LogManager.logInfo('閻╊喖缍嶅鎻掑灩闂? $directoryPath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('閸掔娀娅庨惄顔肩秿閿欒: $directoryPath, 闁挎瑨顕? $e', 'FileUtil');
      return false;
    }
  }

  /// 閸掓鍤惄顔肩秿娑擃厾娈戞枃浠?  static Future<List<String>> listFiles(String directoryPath,
      {bool recursive = false}) async {
    final files = <String>[];

    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欐潻鏂挎礀缁屽搫鍨悰?        log.LogManager.logInfo('Web骞冲彴: 閻╊喖缍嶉崚妤勩€冨Ο鈩冨珯: $directoryPath', 'FileUtil');
        return files;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('閻╊喖缍嶆稉宥呯摠閸? $directoryPath', 'FileUtil');
        return files;
      }

      final stream = directory.list(recursive: recursive, followLinks: false);
      await for (final entity in stream) {
        if (entity is io.File) {
          files.add(entity.path);
        }
      }

      log.LogManager.logInfo(
          '閸掓鍤惄顔肩秿娑擃厾娈戞枃浠剁€瑰本鍨? $directoryPath, 閹垫儳鍩?${files.length} 娑擃亝鏋冩禒?, 'FileUtil');
    } catch (e) {
      log.LogManager.logError('閸掓鍤惄顔肩秿娑擃厾娈戞枃浠堕敊璇? $directoryPath, 闁挎瑨顕? $e', 'FileUtil');
    }

    return files;
  }

  /// 閸掓鍤惄顔肩秿娑擃厾娈戠€涙劗娲拌ぐ?  static Future<List<String>> listDirectories(String directoryPath,
      {bool recursive = false}) async {
    final directories = <String>[];

    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欐潻鏂挎礀缁屽搫鍨悰?        log.LogManager.logInfo('Web骞冲彴: 閻╊喖缍嶉崚妤勩€冨Ο鈩冨珯: $directoryPath', 'FileUtil');
        return directories;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('閻╊喖缍嶆稉宥呯摠閸? $directoryPath', 'FileUtil');
        return directories;
      }

      final stream = directory.list(recursive: recursive, followLinks: false);
      await for (final entity in stream) {
        if (entity is io.Directory) {
          directories.add(entity.path);
        }
      }

      log.LogManager.logInfo(
          '閸掓鍤惄顔肩秿娑擃厾娈戠€涙劗娲拌ぐ鏇炵暚閹? $directoryPath, 閹垫儳鍩?${directories.length} 娑擃亜鐡欓惄顔肩秿',
          'FileUtil');
    } catch (e) {
      log.LogManager.logError('閸掓鍤惄顔肩秿娑擃厾娈戠€涙劗娲拌ぐ鏇炪亼鐠? $directoryPath, 闁挎瑨顕? $e', 'FileUtil');
    }

    return directories;
  }

  /// 閼惧嘲褰囨枃浠舵径褍鐨?  static Future<int> getFileSize(String filePath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欐潻鏂挎礀0
        log.LogManager.logInfo('Web骞冲彴: 閼惧嘲褰囨枃浠舵径褍鐨Ο鈩冨珯: $filePath', 'FileUtil');
        return 0;
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('鏂囦欢娑撳秴鐡ㄩ崷? $filePath', 'FileUtil');
        return 0;
      }

      return await file.length();
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囨枃浠舵径褍鐨敊璇? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return 0;
    }
  }

  /// 閼惧嘲褰囬惄顔肩秿婢堆冪毈
  static Future<int> getDirectorySize(String directoryPath) async {
    int size = 0;

    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欐潻鏂挎礀0
        log.LogManager.logInfo('Web骞冲彴: 閼惧嘲褰囬惄顔肩秿婢堆冪毈濡剝瀚? $directoryPath', 'FileUtil');
        return 0;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('閻╊喖缍嶆稉宥呯摠閸? $directoryPath', 'FileUtil');
        return 0;
      }

      final files = await listFiles(directoryPath, recursive: true);
      for (final file in files) {
        size += await getFileSize(file);
      }

      log.LogManager.logInfo('閼惧嘲褰囬惄顔肩秿婢堆冪毈鐎瑰本鍨? $directoryPath, 婢堆冪毈: $size 鐎涙濡?, 'FileUtil');
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囬惄顔肩秿婢堆冪毈閿欒: $directoryPath, 闁挎瑨顕? $e', 'FileUtil');
    }

    return size;
  }

  /// 閼惧嘲褰囨枃浠堕張鈧崥搴濇叏閺€瑙勬闂?  static Future<DateTime?> getFileLastModified(String filePath) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欐潻鏂挎礀瑜版挸澧犻弮鍫曟？
        log.LogManager.logInfo('Web骞冲彴: 閼惧嘲褰囨枃浠堕張鈧崥搴濇叏閺€瑙勬闂傚瓨膩閹? $filePath', 'FileUtil');
        return DateTime.now();
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('鏂囦欢娑撳秴鐡ㄩ崷? $filePath', 'FileUtil');
        return null;
      }

      return await file.lastModified();
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囨枃浠堕張鈧崥搴濇叏閺€瑙勬闂傛潙銇戠拹? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return null;
    }
  }

  /// 娣囶喗鏁兼枃浠堕張鈧崥搴濇叏閺€瑙勬闂?  static Future<bool> setFileLastModified(
      String filePath, DateTime lastModified) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欒缃張鈧崥搴濇叏閺€瑙勬闂?        log.LogManager.logInfo('Web骞冲彴: 璁剧疆鏂囦欢閺堚偓閸氬簼鎱ㄩ弨瑙勬闂傚瓨膩閹? $filePath', 'FileUtil');
        return true;
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('鏂囦欢娑撳秴鐡ㄩ崷? $filePath', 'FileUtil');
        return false;
      }

      await file.setLastModified(lastModified);
      log.LogManager.logInfo('鏂囦欢閺堚偓閸氬簼鎱ㄩ弨瑙勬闂傛潙鍑℃穱顔芥暭: $filePath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('娣囶喗鏁兼枃浠堕張鈧崥搴濇叏閺€瑙勬闂傛潙銇戠拹? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return false;
    }
  }

  /// 閺屻儲澹樻枃浠?  static Future<List<String>> findFiles(
      String directoryPath, String pattern) async {
    final foundFiles = <String>[];

    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欐潻鏂挎礀缁屽搫鍨悰?        log.LogManager.logInfo('Web骞冲彴: 閺屻儲澹樻枃浠跺Ο鈩冨珯: $directoryPath', 'FileUtil');
        return foundFiles;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('閻╊喖缍嶆稉宥呯摠閸? $directoryPath', 'FileUtil');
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
          '閺屻儲澹樻枃浠剁€瑰本鍨? $directoryPath, 濡€崇础: $pattern, 閹垫儳鍩?${foundFiles.length} 娑擃亝鏋冩禒?,
          'FileUtil');
    } catch (e) {
      log.LogManager.logError(
          '閺屻儲澹樻枃浠堕敊璇? $directoryPath, 濡€崇础: $pattern, 闁挎瑨顕? $e', 'FileUtil');
    }

    return foundFiles;
  }

  /// 閼惧嘲褰囨稉瀛樻鏂囦欢鐠侯垰绶?  static String getTempFilePath({String? prefix, String? suffix}) {
    try {
      if (kIsWeb) {
        // Web骞冲彴鐢熸垚濡剝瀚欐稉瀛樻鏂囦欢鐠侯垰绶?        final timestamp = DateTime.now().millisecondsSinceEpoch;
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
      log.LogManager.logError('閼惧嘲褰囨稉瀛樻鏂囦欢鐠侯垰绶為敊璇? $e', 'FileUtil');
      return '';
    }
  }

  /// 閸掓稑缂撴稉瀛樻鏂囦欢
  static Future<io.File?> createTempFile({String? prefix, String? suffix}) async {
    try {
      final tempPath = getTempFilePath(prefix: prefix, suffix: suffix);
      if (tempPath.isEmpty) {
        return null;
      }

      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欓崚娑樼紦娑撳瓨妞傛枃浠?        log.LogManager.logInfo('Web骞冲彴: 娑撳瓨妞傛枃浠堕崚娑樼紦濡剝瀚? $tempPath', 'FileUtil');
        // 閸︹暢eb骞冲彴娑撳﹥鍨滄禒顑跨瑝閼冲€熺箲閸ユ楷ile鐎电钖勯敍灞惧娴犮儴绻戦崶鐎梪ll
        return null;
      }
      
      final tempFile = io.File(tempPath);
      await tempFile.create();

      log.LogManager.logInfo('娑撳瓨妞傛枃浠跺鎻掑灡瀵? $tempPath', 'FileUtil');
      return tempFile;
    } catch (e) {
      log.LogManager.logError('閸掓稑缂撴稉瀛樻鏂囦欢閿欒: $e', 'FileUtil');
      return null;
    }
  }

  /// 閼惧嘲褰囨枃浠堕幍鈺佺潔閸?  static String getFileExtension(String filePath) {
    try {
      return path.extension(filePath).toLowerCase();
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囨枃浠堕幍鈺佺潔閸氬秴銇戠拹? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return '';
    }
  }

  /// 閼惧嘲褰囨稉宥呯敨閹碘晛鐫嶉崥宥囨畱鏂囦欢閸?  static String getFileNameWithoutExtension(String filePath) {
    try {
      return path.basenameWithoutExtension(filePath);
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囨稉宥呯敨閹碘晛鐫嶉崥宥囨畱鏂囦欢閸氬秴銇戠拹? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return '';
    }
  }

  /// 鐠囪褰囨径褎鏋冩禒璁圭礄閸掑棗娼＄拠璇插絿閿?  static Stream<List<int>> readLargeFile(String filePath,
      {int chunkSize = 8192}) {
    try {
      if (kIsWeb) {
        // Web骞冲彴鏉╂柨娲栫粚鐑樼ウ
        log.LogManager.logInfo('Web骞冲彴: 鐠囪褰囨径褎鏋冩禒鑸的侀幏? $filePath', 'FileUtil');
        return Stream.empty();
      }
      
      final file = io.File(filePath);
      return file.openRead().transform(StreamTransformer.fromHandlers(
            handleData: (data, sink) {
              sink.add(data);
            },
            handleError: (error, stackTrace, sink) {
              log.LogManager.logError('鐠囪褰囨径褎鏋冩禒璺恒亼鐠? $filePath, 闁挎瑨顕? $error', 'FileUtil');
              sink.close();
            },
            handleDone: (sink) {
              log.LogManager.logInfo('婢堆勬瀮娴犳儼顕伴崣鏍х暚閹? $filePath', 'FileUtil');
              sink.close();
            },
          ));
    } catch (e) {
      log.LogManager.logError('閹垫挸绱戞径褎鏋冩禒璺恒亼鐠? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return Stream.empty();
    }
  }

  /// 鍐欏叆婢堆勬瀮娴犺绱欓崚鍡楁健鍐欏叆閿?  static Future<bool> writeLargeFile(
      String filePath, Stream<List<int>> dataStream) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欏啓鍏ユ径褎鏋冩禒?        log.LogManager.logInfo('Web骞冲彴: 鍐欏叆婢堆勬瀮娴犺埖膩閹? $filePath', 'FileUtil');
        // 濞戝牐鍨傛暟鎹ù?        await dataStream.listen((_) {}).asFuture();
        return true;
      }
      
      final file = io.File(filePath);

      // 绾喕绻氶惄顔界垼閻╊喖缍嶇€涙ê婀?      final parentDir = file.parent;
      if (!await parentDir.exists()) {
        await parentDir.create(recursive: true);
      }

      final sink = file.openWrite();
      await sink.addStream(dataStream);
      await sink.close();

      log.LogManager.logInfo('婢堆勬瀮娴犺泛鍟撻崗銉ョ暚閹? $filePath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('鍐欏叆婢堆勬瀮娴犺泛銇戠拹? $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return false;
    }
  }

  /// 鐠侊紕鐣绘枃浠堕崫鍫濈瑖閸?  static Future<String> calculateFileHash(
      String filePath, String algorithm) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欑拋锛勭暬鏂囦欢閸濆牆绗囬崐?        log.LogManager.logInfo('Web骞冲彴: 鐠侊紕鐣绘枃浠堕崫鍫濈瑖閸婂吋膩閹? $filePath', 'FileUtil');
        return '';
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('鏂囦欢娑撳秴鐡ㄩ崷? $filePath', 'FileUtil');
        return '';
      }

      final inputStream = file.openRead();
      // 浣跨敤Stream.fold閺€鍫曟肠閹碘偓閺堝鐡ч懞鍌涙殶閹?      final Uint8List bytes = await inputStream.fold<Uint8List>(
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
          log.LogManager.logError('娑撳秵鏁幐浣烘畱閸濆牆绗囩粻妤佺《: $algorithm', 'FileUtil');
          return '';
      }

      log.LogManager.logInfo('鏂囦欢閸濆牆绗囬崐鑹邦吀缁犳鐣幋? $filePath, 缁犳纭? $algorithm', 'FileUtil');
      return digest;
    } catch (e) {
      log.LogManager.logError(
          '鐠侊紕鐣绘枃浠堕崫鍫濈瑖閸婄厧銇戠拹? $filePath, 缁犳纭? $algorithm, 闁挎瑨顕? $e', 'FileUtil');
      return '';
    }
  }

  /// 鐎瑰鍙忛崚鐘绘珟鏂囦欢閿涘牆顦垮▎鈥冲晸閸忋儵娈㈤張鐑樻殶閹诡喖鎮楅崚鐘绘珟閿?  static Future<bool> secureDeleteFile(String filePath, {int overwriteCount = 3}) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欑€瑰鍙忛崚鐘绘珟
        log.LogManager.logInfo('Web骞冲彴: 鐎瑰鍙忛崚鐘绘珟濡剝瀚欐垚鍔? $filePath', 'FileUtil');
        return true;
      }
      
      final file = io.File(filePath);
      if (!await file.exists()) {
        log.LogManager.logWarning('鏂囦欢娑撳秴鐡ㄩ崷? $filePath', 'FileUtil');
        return true; // 鏂囦欢娑撳秴鐡ㄩ崷顭掔礉鐟欏棔璐熼崚鐘绘珟鎴愬姛
      }

      // 閼惧嘲褰囨枃浠舵径褍鐨?      final fileSize = await file.length();
      
      // 婢舵碍顐煎啓鍏ラ梾蹇旀簚鏁版嵁鐟曞棛娲婃枃浠堕崘鍛啇
      for (int i = 0; i < overwriteCount; i++) {
        final random = math.Random();
        final buffer = Uint8List(fileSize);
        for (int j = 0; j < fileSize; j++) {
          buffer[j] = random.nextInt(256);
        }
        await file.writeAsBytes(buffer);
      }
      
      // 閺堚偓閸氬簼绔村▎鈥冲晸閸忋儱鍙?
      await file.writeAsBytes(Uint8List(fileSize));
      
      // 閸掔娀娅庢枃浠?      await file.delete();
      
      log.LogManager.logInfo('鏂囦欢瀹告彃鐣ㄩ崗銊ュ灩闂? $filePath', 'FileUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('鐎瑰鍙忛崚鐘绘珟鏂囦欢閿欒: $filePath, 闁挎瑨顕? $e', 'FileUtil');
      return false;
    }
  }

  /// 妫€娴嬨儲鏋冩禒鑸垫Ц閸氾缚璐熼崣妞剧箽閹躲倖鏋冩禒?  static bool isProtectedFile(String filePath) {
    // 鐢瓕顫嗛惃鍕兇缂佺喍绻氶幎銈嗘瀮娴犺埖澧跨仦鏇炴倳
    const protectedExtensions = [
      '.exe', '.dll', '.sys', '.com', '.bat', '.cmd', 
      '.ini', '.config', '.dat', '.db'
    ];
    
    // 鐢瓕顫嗛惃鍕兇缂佺喓娲拌ぐ?    const protectedDirectories = [
      'C:\Windows', 'C:\Program Files', 'C:\Program Files (x86)',
      'C:\Users\Default', 'C:\System Volume Information'
    ];
    
    final fileExtension = getFileExtension(filePath).toLowerCase();
    final lowerFilePath = filePath.toLowerCase();
    
    // 妫€娴嬨儲鏋冩禒鑸靛⒖鐏炴洖鎮?    if (protectedExtensions.contains(fileExtension)) {
      return true;
    }
    
    // 妫€娴嬨儲鏋冩禒鎯扮熅瀵?    for (final dir in protectedDirectories) {
      if (lowerFilePath.startsWith(dir.toLowerCase())) {
        return true;
      }
    }
    
    return false;
  }

  /// 閺嶇厧绱￠崠鏍ㄦ瀮娴犺泛銇囩亸?  static String formatFileSize(int bytes, {bool includeUnit = true}) {
    if (bytes == 0) {
      return includeUnit ? '0 B' : '0';
    }
    
    final k = 1024;
    final sizes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    final i = (math.log(bytes) / math.log(k)).floor();
    
    final formattedSize = (bytes / math.pow(k, i)).toStringAsFixed(2);
    
    return includeUnit 
        ? '$formattedSize ${sizes[i]}'
        : formattedSize;
  }

  /// 娓呯悊閹稿洤鐣炬径鈺傛殶娑斿澧犻惃鍕瀮娴?  static Future<int> cleanupOldFiles(String directoryPath, int daysToKeep) async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濡剝瀚欐竻鐞?        log.LogManager.logInfo('Web骞冲彴: 娓呯悊閺冄勬瀮娴犺埖膩閹? $directoryPath', 'FileUtil');
        return 0;
      }
      
      final directory = io.Directory(directoryPath);
      if (!await directory.exists()) {
        log.LogManager.logWarning('閻╊喖缍嶆稉宥呯摠閸? $directoryPath', 'FileUtil');
        return 0;
      }

      final cutoffDate = DateTime.now().subtract(Duration(days: daysToKeep));
      int deletedCount = 0;

      // 閼惧嘲褰囬惄顔肩秿娑擃厾娈戦幍鈧張澶嬫瀮娴?      final files = await listFiles(directoryPath, recursive: true);
      
      for (final filePath in files) {
        // 妫€娴嬨儲妲搁崥锔胯礋閸欐ぞ绻氶幎銈嗘瀮娴?        if (isProtectedFile(filePath)) {
          log.LogManager.logWarning('鐠哄疇绻冮崣妞剧箽閹躲倖鏋冩禒? $filePath', 'FileUtil');
          continue;
        }
        
        // 閼惧嘲褰囨枃浠堕張鈧崥搴濇叏閺€瑙勬闂?        final lastModified = await getFileLastModified(filePath);
        
        if (lastModified != null && lastModified.isBefore(cutoffDate)) {
          // 閸掔娀娅庢潻鍥ㄦ埂鏂囦欢
          if (await deleteFile(filePath)) {
            deletedCount++;
          }
        }
      }

      log.LogManager.logInfo('娓呯悊閺冄勬瀮娴犺泛鐣幋? $directoryPath, 閸掔娀娅庢禍?$deletedCount 娑擃亝鏋冩禒?, 'FileUtil');
      return deletedCount;
    } catch (e) {
      log.LogManager.logError('娓呯悊閺冄勬瀮娴犺泛銇戠拹? $directoryPath, 闁挎瑨顕? $e', 'FileUtil');
      return 0;
    }
  }
}
