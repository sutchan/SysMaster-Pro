/// 文件名: disk_analyzer_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 磁盘空间分析服务，提供磁盘空间分析、大文件查找、重复文件检测等功能
/// 作者: Sut

import 'dart:async';
import 'dart:io';
import '../modules/log_manager.dart';
import '../models/disk_info.dart';

/// 磁盘分析服务类，提供磁盘空间分析功能
class DiskAnalyzerService {
  /// 获取磁盘列表
  Future<List<DiskInfo>> getDisks() async {
    try {
      // 使用wmic命令获取磁盘信息
      final result = await Process.run(
        'wmic',
        ['logicaldisk', 'where', 'DriveType=3', 'get', 'DeviceID,Size,FreeSpace,VolumeName', '/value'],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final disks = <DiskInfo>[];
      
      // 分割输出为多个磁盘信息块
      final diskBlocks = output.split('\r\n\r\n');
      for (final block in diskBlocks) {
        if (block.isEmpty) continue;
        
        final deviceIdMatch = RegExp(r'DeviceID=(\w:)').firstMatch(block);
        final sizeMatch = RegExp(r'Size=(\d+)').firstMatch(block);
        final freeSpaceMatch = RegExp(r'FreeSpace=(\d+)').firstMatch(block);
        final volumeNameMatch = RegExp(r'VolumeName=(.*)').firstMatch(block);
        
        if (deviceIdMatch != null && sizeMatch != null && freeSpaceMatch != null) {
          final deviceId = deviceIdMatch.group(1)!;
          final size = int.parse(sizeMatch.group(1)!);
          final freeSpace = int.parse(freeSpaceMatch.group(1)!);
          final volumeName = volumeNameMatch?.group(1)?.trim() ?? '';
          
          disks.add(DiskInfo(
            deviceId: deviceId,
            volumeName: volumeName,
            totalSize: size,
            freeSpace: freeSpace,
            usedSpace: size - freeSpace,
          ));
        }
      }
      
      return disks;
    } catch (e) {
      LogManager.logError('获取磁盘列表失败: $e', 'DiskAnalyzerService');
      return [];
    }
  }
  
  /// 分析目录大小
  Future<DirectorySizeInfo> analyzeDirectory(String path) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('目录不存在: $path');
      }
      
      int totalSize = 0;
      int fileCount = 0;
      int directoryCount = 0;
      
      // 递归计算目录大小
      Future<void> calculateSize(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          
          for (final entity in entities) {
            if (entity is File) {
              totalSize += entity.lengthSync();
              fileCount++;
            } else if (entity is Directory) {
              directoryCount++;
              await calculateSize(entity);
            }
          }
        } catch (e) {
          LogManager.logError('计算目录大小失败: $e', 'DiskAnalyzerService');
        }
      }
      
      await calculateSize(directory);
      
      return DirectorySizeInfo(
        path: path,
        size: totalSize,
        fileCount: fileCount,
        directoryCount: directoryCount,
      );
    } catch (e) {
      LogManager.logError('分析目录失败: $e', 'DiskAnalyzerService');
      return DirectorySizeInfo(
        path: path,
        size: 0,
        fileCount: 0,
        directoryCount: 0,
      );
    }
  }
  
  /// 查找大文件
  Future<List<LargeFile>> findLargeFiles(String path, int minSize) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('目录不存在: $path');
      }
      
      final largeFiles = <LargeFile>[];
      
      // 递归查找大文件
      Future<void> searchLargeFiles(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          
          for (final entity in entities) {
            if (entity is File) {
              final fileSize = entity.lengthSync();
              if (fileSize >= minSize) {
                final stat = entity.statSync();
                largeFiles.add(LargeFile(
                  path: entity.path,
                  size: fileSize,
                  lastModified: stat.modified,
                  name: entity.path.split('\\').last,
                ));
              }
            } else if (entity is Directory) {
              await searchLargeFiles(entity);
            }
          }
        } catch (e) {
          LogManager.logError('查找大文件失败: $e', 'DiskAnalyzerService');
        }
      }
      
      await searchLargeFiles(directory);
      
      // 按大小排序
      largeFiles.sort((a, b) => b.size.compareTo(a.size));
      
      return largeFiles;
    } catch (e) {
      LogManager.logError('查找大文件失败: $e', 'DiskAnalyzerService');
      return [];
    }
  }
  
  /// 检测重复文件
  Future<List<DuplicateFileGroup>> findDuplicateFiles(String path) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('目录不存在: $path');
      }
      
      // 先按大小分组
      final filesBySize = <int, List<File>>{};
      
      Future<void> collectFiles(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          
          for (final entity in entities) {
            if (entity is File) {
              final size = entity.lengthSync();
              if (size > 0) {
                filesBySize.putIfAbsent(size, () => []).add(entity);
              }
            } else if (entity is Directory) {
              await collectFiles(entity);
            }
          }
        } catch (e) {
          LogManager.logError('收集文件失败: $e', 'DiskAnalyzerService');
        }
      }
      
      await collectFiles(directory);
      
      // 只处理有多个文件的大小组
      final duplicateGroups = <DuplicateFileGroup>[];
      
      for (final sizeGroup in filesBySize.entries) {
        if (sizeGroup.value.length < 2) continue;
        
        // 按内容哈希分组（简化实现，实际应计算文件哈希）
        final filesByContent = <String, List<File>>{};
        
        for (final file in sizeGroup.value) {
          // 简化实现：使用文件名作为临时哈希
          final contentHash = file.path.split('\\').last;
          filesByContent.putIfAbsent(contentHash, () => []).add(file);
        }
        
        // 添加重复文件组
        for (final contentGroup in filesByContent.entries) {
          if (contentGroup.value.length < 2) continue;
          
          final duplicateFiles = contentGroup.value.map((file) {
            final stat = file.statSync();
            return DuplicateFile(
              path: file.path,
              size: file.lengthSync(),
              lastModified: stat.modified,
              name: file.path.split('\\').last,
            );
          }).toList();
          
          duplicateGroups.add(DuplicateFileGroup(
            files: duplicateFiles,
            size: sizeGroup.key,
          ));
        }
      }
      
      return duplicateGroups;
    } catch (e) {
      LogManager.logError('检测重复文件失败: $e', 'DiskAnalyzerService');
      return [];
    }
  }
  
  /// 分析文件类型分布
  Future<FileTypeDistribution> analyzeFileTypes(String path) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('目录不存在: $path');
      }
      
      final fileTypes = <String, FileTypeInfo>{};
      
      Future<void> analyzeFiles(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          
          for (final entity in entities) {
            if (entity is File) {
              final extension = entity.path.split('.').last.toLowerCase();
              final size = entity.lengthSync();
              
              if (fileTypes.containsKey(extension)) {
                final info = fileTypes[extension]!;
                fileTypes[extension] = FileTypeInfo(
                  extension: extension,
                  count: info.count + 1,
                  size: info.size + size,
                );
              } else {
                fileTypes[extension] = FileTypeInfo(
                  extension: extension,
                  count: 1,
                  size: size,
                );
              }
            } else if (entity is Directory) {
              await analyzeFiles(entity);
            }
          }
        } catch (e) {
          LogManager.logError('分析文件类型失败: $e', 'DiskAnalyzerService');
        }
      }
      
      await analyzeFiles(directory);
      
      return FileTypeDistribution(
        fileTypes: fileTypes.values.toList(),
      );
    } catch (e) {
      LogManager.logError('分析文件类型失败: $e', 'DiskAnalyzerService');
      return FileTypeDistribution(fileTypes: []);
    }
  }
}

/// 目录大小信息
class DirectorySizeInfo {
  final String path;
  final int size;
  final int fileCount;
  final int directoryCount;
  
  DirectorySizeInfo({
    required this.path,
    required this.size,
    required this.fileCount,
    required this.directoryCount,
  });
}

/// 大文件信息
class LargeFile {
  final String path;
  final String name;
  final int size;
  final DateTime lastModified;
  
  LargeFile({
    required this.path,
    required this.name,
    required this.size,
    required this.lastModified,
  });
}

/// 重复文件信息
class DuplicateFile {
  final String path;
  final String name;
  final int size;
  final DateTime lastModified;
  
  DuplicateFile({
    required this.path,
    required this.name,
    required this.size,
    required this.lastModified,
  });
}

/// 重复文件组
class DuplicateFileGroup {
  final List<DuplicateFile> files;
  final int size;
  
  DuplicateFileGroup({
    required this.files,
    required this.size,
  });
}

/// 文件类型信息
class FileTypeInfo {
  final String extension;
  final int count;
  final int size;
  
  FileTypeInfo({
    required this.extension,
    required this.count,
    required this.size,
  });
}

/// 文件类型分布
class FileTypeDistribution {
  final List<FileTypeInfo> fileTypes;
  
  FileTypeDistribution({
    required this.fileTypes,
  });
}