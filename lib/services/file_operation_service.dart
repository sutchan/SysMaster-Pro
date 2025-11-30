/// :: file_operation_service.dart
/// : 1.0.7
/// : 2025-11-30
/// : :
/// : Sut

import 'dart:io';
import '../modules/log_manager.dart';

/// 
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

/// ::
class FileOperationService {
  // ?  final LogManager _logManager = LogManager();
  /// :
  Future<bool> deleteFile(String filePath, bool permanently) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception(':? $filePath');
      }
      
      if (permanently) {
        // 
        await file.delete();
      } else {
        // indows API?        await file.delete();
      }
      
      await _logManager.logInfo(':: $filePath', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError(':: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// :
  Future<bool> moveFile(String sourcePath, String targetPath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!sourceFile.existsSync()) {
        throw Exception(': $sourcePath');
      }
      
      // ?      final targetDir = Directory(targetPath).parent;
      if (!targetDir.existsSync()) {
        await targetDir.create(recursive: true);
      }
      
      await sourceFile.rename(targetPath);
      await _logManager.logInfo(':: $sourcePath -> $targetPath', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError(':: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// :
  Future<bool> copyFile(String sourcePath, String targetPath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!sourceFile.existsSync()) {
        throw Exception(': $sourcePath');
      }
      
      // ?      final targetDir = Directory(targetPath).parent;
      if (!targetDir.existsSync()) {
        await targetDir.create(recursive: true);
      }
      
      await sourceFile.copy(targetPath);
      await _logManager.logInfo(':: $sourcePath -> $targetPath', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError(':: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// :?  Future<String> getFileHash(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception(':? $filePath');
      }
      
      final bytes = await file.readAsBytes();
      // ?crypto ?      return bytes.length.toString();
    } catch (e) {
      await _logManager.logError(':? $e', 'FileOperationService');
      return '';
    }
  }
  
  /// :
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
  
  /// :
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
  
  /// :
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
  
  /// 
  Future<bool> createDirectory(String path) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        await directory.create(recursive: true);
      }
      
      await _logManager.logInfo(': $path', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError(': $e', 'FileOperationService');
      return false;
    }
  }
  
  /// 
  Future<bool> deleteDirectory(String path, bool permanently) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('? $path');
      }
      
      if (permanently) {
        // 
        await directory.delete(recursive: true);
      } else {
        // indows API?        await directory.delete(recursive: true);
      }
      
      await _logManager.logInfo(': $path', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError(': $e', 'FileOperationService');
      return false;
    }
  }
}


