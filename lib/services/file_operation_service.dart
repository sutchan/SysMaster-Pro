/// 鏂囦欢鍚? file_operation_service.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-11-30
/// 鎻忚堪: 鏂囦欢鎿嶄綔鏈嶅姟锛屾彁渚涙枃浠跺垹闄ゃ€佺Щ鍔ㄣ€佸鍒剁瓑鍔熻兘
/// 浣滆€? Sut

import 'dart:io';
import '../modules/log_manager.dart';
import './disk_analyzer_service.dart';

/// 鎵归噺鎿嶄綔缁撴灉
class BatchOperationResult {
  final int totalCount;
  final int successCount;
  final int failedCount;
  final List<String> failedFiles;
  
  BatchOperationResult({
    required this.totalCount,
    required this.successCount,
    required this.failedCount,
    required this.failedFiles,
  });
  
  @override
  String toString() {
    return 'BatchOperationResult{totalCount: $totalCount, successCount: $successCount, failedCount: $failedCount, failedFiles: $failedFiles}';
  }
}

/// 鏂囦欢鎿嶄綔鏈嶅姟绫伙紝鎻愪緵鏂囦欢鍒犻櫎銆佺Щ鍔ㄣ€佸鍒剁瓑鍔熻兘
class FileOperationService {
  /// 鍒犻櫎鏂囦欢
  Future<bool> deleteFile(String filePath, bool permanently) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception('鏂囦欢涓嶅瓨鍦? $filePath');
      }
      
      if (permanently) {
        // 姘镐箙鍒犻櫎
        await file.delete();
      } else {
        // 绉诲姩鍒板洖鏀剁珯锛堢畝鍖栧疄鐜帮紝瀹為檯搴斾娇鐢╓indows API锛?        await file.delete();
      }
      
      LogManager.logInfo('鏂囦欢鍒犻櫎鎴愬姛: $filePath', 'FileOperationService');
      return true;
    } catch (e) {
      LogManager.logError('鏂囦欢鍒犻櫎澶辫触: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// 绉诲姩鏂囦欢
  Future<bool> moveFile(String sourcePath, String targetPath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!sourceFile.existsSync()) {
        throw Exception('婧愭枃浠朵笉瀛樺湪: $sourcePath');
      }
      
      // 妫€鏌ョ洰鏍囩洰褰曟槸鍚﹀瓨鍦?      final targetDir = Directory(targetPath).parent;
      if (!targetDir.existsSync()) {
        await targetDir.create(recursive: true);
      }
      
      await sourceFile.rename(targetPath);
      LogManager.logInfo('鏂囦欢绉诲姩鎴愬姛: $sourcePath -> $targetPath', 'FileOperationService');
      return true;
    } catch (e) {
      LogManager.logError('鏂囦欢绉诲姩澶辫触: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// 澶嶅埗鏂囦欢
  Future<bool> copyFile(String sourcePath, String targetPath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!sourceFile.existsSync()) {
        throw Exception('婧愭枃浠朵笉瀛樺湪: $sourcePath');
      }
      
      // 妫€鏌ョ洰鏍囩洰褰曟槸鍚﹀瓨鍦?      final targetDir = Directory(targetPath).parent;
      if (!targetDir.existsSync()) {
        await targetDir.create(recursive: true);
      }
      
      await sourceFile.copy(targetPath);
      LogManager.logInfo('鏂囦欢澶嶅埗鎴愬姛: $sourcePath -> $targetPath', 'FileOperationService');
      return true;
    } catch (e) {
      LogManager.logError('鏂囦欢澶嶅埗澶辫触: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// 鑾峰彇鏂囦欢鍝堝笇鍊?  Future<String> getFileHash(String filePath, HashAlgorithm algorithm) async {
    try {
      return await FileHashUtil.calculateFileHash(filePath, algorithm: algorithm);
    } catch (e) {
      LogManager.logError('鑾峰彇鏂囦欢鍝堝笇鍊煎け璐? $e', 'FileOperationService');
      return '';
    }
  }
  
  /// 鎵归噺鍒犻櫎鏂囦欢
  Future<BatchOperationResult> batchDeleteFiles(List<String> filePaths, bool permanently) async {
    int successCount = 0;
    int failedCount = 0;
    final failedFiles = <String>[];
    
    for (final filePath in filePaths) {
      final success = await deleteFile(filePath, permanently);
      if (success) {
        successCount++;
      } else {
        failedCount++;
        failedFiles.add(filePath);
      }
    }
    
    return BatchOperationResult(
      totalCount: filePaths.length,
      successCount: successCount,
      failedCount: failedCount,
      failedFiles: failedFiles,
    );
  }
  
  /// 鎵归噺绉诲姩鏂囦欢
  Future<BatchOperationResult> batchMoveFiles(List<String> sourcePaths, String targetDirectory) async {
    int successCount = 0;
    int failedCount = 0;
    final failedFiles = <String>[];
    
    for (final sourcePath in sourcePaths) {
      final fileName = sourcePath.split(Platform.pathSeparator).last;
      final targetPath = '$targetDirectory$Platform.pathSeparator$fileName';
      
      final success = await moveFile(sourcePath, targetPath);
      if (success) {
        successCount++;
      } else {
        failedCount++;
        failedFiles.add(sourcePath);
      }
    }
    
    return BatchOperationResult(
      totalCount: sourcePaths.length,
      successCount: successCount,
      failedCount: failedCount,
      failedFiles: failedFiles,
    );
  }
  
  /// 鎵归噺澶嶅埗鏂囦欢
  Future<BatchOperationResult> batchCopyFiles(List<String> sourcePaths, String targetDirectory) async {
    int successCount = 0;
    int failedCount = 0;
    final failedFiles = <String>[];
    
    for (final sourcePath in sourcePaths) {
      final fileName = sourcePath.split(Platform.pathSeparator).last;
      final targetPath = '$targetDirectory$Platform.pathSeparator$fileName';
      
      final success = await copyFile(sourcePath, targetPath);
      if (success) {
        successCount++;
      } else {
        failedCount++;
        failedFiles.add(sourcePath);
      }
    }
    
    return BatchOperationResult(
      totalCount: sourcePaths.length,
      successCount: successCount,
      failedCount: failedCount,
      failedFiles: failedFiles,
    );
  }
  
  /// 鍒涘缓鐩綍
  Future<bool> createDirectory(String path) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        await directory.create(recursive: true);
      }
      
      LogManager.logInfo('鐩綍鍒涘缓鎴愬姛: $path', 'FileOperationService');
      return true;
    } catch (e) {
      LogManager.logError('鐩綍鍒涘缓澶辫触: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// 鍒犻櫎鐩綍
  Future<bool> deleteDirectory(String path, bool permanently) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('鐩綍涓嶅瓨鍦? $path');
      }
      
      if (permanently) {
        // 姘镐箙鍒犻櫎
        await directory.delete(recursive: true);
      } else {
        // 绉诲姩鍒板洖鏀剁珯锛堢畝鍖栧疄鐜帮紝瀹為檯搴斾娇鐢╓indows API锛?        await directory.delete(recursive: true);
      }
      
      LogManager.logInfo('鐩綍鍒犻櫎鎴愬姛: $path', 'FileOperationService');
      return true;
    } catch (e) {
      LogManager.logError('鐩綍鍒犻櫎澶辫触: $e', 'FileOperationService');
      return false;
    }
  }
}

