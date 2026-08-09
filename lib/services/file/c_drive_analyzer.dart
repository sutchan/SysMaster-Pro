// lib/services/file/c_drive_analyzer.dart v1.5.0

import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/system_cleanup.dart';
import '../modules/log_manager.dart';

// C盘分析器类
class CDriveAnalyzer {
  final LogManager _logManager;

  CDriveAnalyzer(this._logManager);

  // 扫描大文件
  Future<List<LargeFile>> scanLargeFiles() async {
    final List<LargeFile> largeFiles = [];
    try {
      // 扫描常见目录
      final scanPaths = [
        '${Platform.environment['USERPROFILE']}\Documents',
        '${Platform.environment['USERPROFILE']}\Downloads',
        '${Platform.environment['USERPROFILE']}\Pictures',
        '${Platform.environment['USERPROFILE']}\Music',
        '${Platform.environment['USERPROFILE']}\Videos',
      ];
      
      for (final path in scanPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File) {
              try {
                final stat = await entity.stat();
                // 只扫描大于100MB的文件
                if (stat.size > 100 * 1024 * 1024) {
                  final extension = entity.path.split('.').last.toLowerCase();
                  largeFiles.add(LargeFile(
                    path: entity.path,
                    name: entity.uri.pathSegments.last,
                    size: stat.size,
                    extension: extension,
                    lastModified: stat.modified,
                  ));
                }
              } catch (e, stackTrace) {
                continue;
              }
            }
          }
        }
      }
      
      // 按大小排序
      largeFiles.sort((a, b) => b.size.compareTo(a.size));
      
      return largeFiles;
    } catch (e, stackTrace) {
      await _logManager.logError('Failed to scan large files: $e', 'CDriveAnalyzer');
      return [];
    }
  }

  // 扫描重复文件
  Future<List<DuplicateFileGroup>> scanDuplicateFiles() async {
    final List<DuplicateFileGroup> duplicateGroups = [];
    final Map<String, List<LargeFile>> fileGroups = {};
    
    try {
      final scanPaths = [
        '${Platform.environment['USERPROFILE']}\Documents',
        '${Platform.environment['USERPROFILE']}\Downloads',
        '${Platform.environment['USERPROFILE']}\Pictures',
        '${Platform.environment['USERPROFILE']}\Music',
        '${Platform.environment['USERPROFILE']}\Videos',
      ];
      
      for (final path in scanPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File) {
              try {
                final stat = await entity.stat();
                if (stat.size > 1024 * 1024) { // 只扫描大于1MB的文件
                  final hash = await _calculateFileHash(entity);
                  if (hash.isNotEmpty) {
                    final key = '$hash-${stat.size}';
                    final extension = entity.path.split('.').last.toLowerCase();
                    final fileList = fileGroups.putIfAbsent(key, () => []);
                    fileList.add(LargeFile(
                      path: entity.path,
                      name: entity.uri.pathSegments.last,
                      size: stat.size,
                      extension: extension,
                      lastModified: stat.modified,
                    ));
                  }
                }
              } catch (e, stackTrace) {
                continue;
              }
            }
          }
        }
      }
      
      for (final entry in fileGroups.entries) {
        if (entry.value.length > 1) {
          duplicateGroups.add(DuplicateFileGroup(
            files: entry.value,
            totalSize: entry.value.fold(0, (sum, file) => sum + file.size),
          ));
        }
      }
      
      // 按总大小排序
      duplicateGroups.sort((a, b) => b.totalSize.compareTo(a.totalSize));
      
      return duplicateGroups;
    } catch (e, stackTrace) {
      await _logManager.logError('Failed to scan duplicate files: $e', 'CDriveAnalyzer');
      return [];
    }
  }

  // 计算文件哈希值
  Future<String> _calculateFileHash(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final digest = await _calculateMd5(bytes);
      return digest;
    } catch (e, stackTrace) {
      return '';
    }
  }

  // 计算MD5哈希值
  Future<String> _calculateMd5(List<int> bytes) async {
    try {
      final md5 = md5.convert(bytes);
      return md5.toString();
    } catch (e, stackTrace) {
      return '';
    }
  }
}
