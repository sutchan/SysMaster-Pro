/// 文件: file_operation_service.dart
/// 版本: 1.0.7
/// 更新日期: 2025-11-30
/// 描述: 文件操作服务，提供文件删除、移动、复制等功能
/// 作者: Sut

import 'dart:io';
import '../modules/log_manager.dart';

/// 批量操作结果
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

/// 文件操作服务类，提供文件删除、移动、复制等功能
class FileOperationService {
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  /// 删除文件
  Future<bool> deleteFile(String filePath, bool permanently) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception('文件不存在: $filePath');
      }
      
      if (permanently) {
        // 永久删除
        await file.delete();
      } else {
        // 移动到回收站（简化实现，实际应使用Windows API）
        await file.delete();
      }
      
      await _logManager.logInfo('文件删除成功: $filePath', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError('文件删除失败: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// 移动文件
  Future<bool> moveFile(String sourcePath, String targetPath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!sourceFile.existsSync()) {
        throw Exception('源文件不存在: $sourcePath');
      }
      
      // 检查目标目录是否存在
      final targetDir = Directory(targetPath).parent;
      if (!targetDir.existsSync()) {
        await targetDir.create(recursive: true);
      }
      
      await sourceFile.rename(targetPath);
      await _logManager.logInfo('文件移动成功: $sourcePath -> $targetPath', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError('文件移动失败: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// 复制文件
  Future<bool> copyFile(String sourcePath, String targetPath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!sourceFile.existsSync()) {
        throw Exception('源文件不存在: $sourcePath');
      }
      
      // 检查目标目录是否存在
      final targetDir = Directory(targetPath).parent;
      if (!targetDir.existsSync()) {
        await targetDir.create(recursive: true);
      }
      
      await sourceFile.copy(targetPath);
      await _logManager.logInfo('文件复制成功: $sourcePath -> $targetPath', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError('文件复制失败: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// 获取文件哈希值
  Future<String> getFileHash(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception('文件不存在: $filePath');
      }
      
      final bytes = await file.readAsBytes();
      // 使用简单的哈希计算，实际项目中应使用 crypto 库
      return bytes.length.toString();
    } catch (e) {
      await _logManager.logError('获取文件哈希值失败: $e', 'FileOperationService');
      return '';
    }
  }
  
  /// 批量删除文件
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
  
  /// 批量移动文件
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
  
  /// 批量复制文件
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
  
  /// 创建目录
  Future<bool> createDirectory(String path) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        await directory.create(recursive: true);
      }
      
      await _logManager.logInfo('目录创建成功: $path', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError('目录创建失败: $e', 'FileOperationService');
      return false;
    }
  }
  
  /// 删除目录
  Future<bool> deleteDirectory(String path, bool permanently) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('目录不存在: $path');
      }
      
      if (permanently) {
        // 永久删除
        await directory.delete(recursive: true);
      } else {
        // 移动到回收站（简化实现，实际应使用Windows API）
        await directory.delete(recursive: true);
      }
      
      await _logManager.logInfo('目录删除成功: $path', 'FileOperationService');
      return true;
    } catch (e) {
      await _logManager.logError('目录删除失败: $e', 'FileOperationService');
      return false;
    }
  }
}

