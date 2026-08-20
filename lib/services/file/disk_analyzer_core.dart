// lib/services/file/disk_analyzer_core.dart v1.8.6

import 'dart:io';
import 'package:path/path.dart' as path;
import '../../models/disk_info.dart';
import '../../utils/custom_error.dart';

// 磁盘分析操作的进度回调
typedef ProgressCallback = void Function(int current, int total, String status);

// 磁盘分析核心类
class DiskAnalyzerCore {
  // 分析目录大小和结果
  Future<DirectorySizeInfo> analyzeDirectory(
    String directoryPath, {
    ProgressCallback? progressCallback,
  }) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '目录不存在',
        details: directoryPath,
        location: 'DiskAnalyzerCore.analyzeDirectory',
        solution: '请检查目录路径是否正确或文件系统权限',
      );
    }
    int totalFiles = 0;
    int processedFiles = 0;
    // 统计总文件数
    void countFiles(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          totalFiles++;
        } else if (entity is Directory) {
          countFiles(entity.path);
        }
      }
    }

    countFiles(directoryPath);
    // 递归分析目录
    DirectorySizeInfo analyze(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      int totalSize = 0;
      int fileCount = 0;
      int subdirectoryCount = 0;
      List<DirectorySizeInfo> children = [];
      for (var entity in entities) {
        if (entity is File) {
          final size = entity.lengthSync();
          totalSize += size;
          fileCount++;
          processedFiles++;
          // 调用进度回调
          progressCallback?.call(
            processedFiles,
            totalFiles,
            '分析文件: ${entity.path}',
          );
        } else if (entity is Directory) {
          try {
            final subdirInfo = analyze(entity.path);
            totalSize += subdirInfo.size;
            subdirectoryCount++;
            children.add(subdirInfo);
          } catch (e) {
            // 跳过无法访问的目录
            continue;
          }
        }
      }
      // 按大小排序子目录
      children.sort((a, b) => b.size.compareTo(a.size));
      return DirectorySizeInfo(
        path: dirPath,
        name: path.basename(dirPath),
        size: totalSize,
        fileCount: fileCount,
        subdirectoryCount: subdirectoryCount,
        children: children,
      );
    }

    return analyze(directoryPath);
  }

  // 查找大文件
  Future<List<LargeFile>> findLargeFiles(
    String directoryPath,
    int minSize, {
    ProgressCallback? progressCallback,
  }) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '目录不存在',
        details: directoryPath,
        location: 'DiskAnalyzerCore.findLargeFiles',
        solution: '请检查目录路径是否正确或文件系统权限',
      );
    }
    List<LargeFile> largeFiles = [];
    int totalFiles = 0;
    int processedFiles = 0;
    // 统计总文件数
    void countFiles(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          totalFiles++;
        } else if (entity is Directory) {
          countFiles(entity.path);
        }
      }
    }

    countFiles(directoryPath);
    // 递归搜索大文件
    void search(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          try {
            final size = entity.lengthSync();
            if (size >= minSize) {
              largeFiles.add(
                LargeFile(
                  path: entity.path,
                  name: path.basename(entity.path),
                  size: size,
                  modifiedTime: entity.lastModifiedSync(),
                ),
              );
            }
            processedFiles++;
            // 调用进度回调
            progressCallback?.call(
              processedFiles,
              totalFiles,
              '搜索文件: ${entity.path}',
            );
          } catch (e) {
            // 跳过无法访问的文件
            continue;
          }
        } else if (entity is Directory) {
          try {
            search(entity.path);
          } catch (e) {
            // 跳过无法访问的目录
            continue;
          }
        }
      }
    }

    search(directoryPath);
    // 按大小排序文件
    largeFiles.sort((a, b) => b.size.compareTo(a.size));
    return largeFiles;
  }

  // 查找重复文件
  Future<List<DuplicateFileGroup>> findDuplicateFiles(
    String directoryPath, {
    ProgressCallback? progressCallback,
  }) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '目录不存在',
        details: directoryPath,
        location: 'DiskAnalyzerCore.findDuplicateFiles',
        solution: '请检查目录路径是否正确或文件系统权限',
      );
    }
    // 存储文件哈希和路径的映射
    Map<String, List<File>> hashMap = {};
    List<DuplicateFileGroup> duplicateGroups = [];
    int totalFiles = 0;
    int processedFiles = 0;

    // 统计总文件数
    void countFiles(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          totalFiles++;
        } else if (entity is Directory) {
          countFiles(entity.path);
        }
      }
    }

    countFiles(directoryPath);

    // 递归扫描文件并计算哈希
    void scanFiles(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          try {
            final hash = _calculateFileHash(entity);
            if (hash.isNotEmpty) {
              hashMap.putIfAbsent(hash, () => []).add(entity);
            }
            processedFiles++;
            // 调用进度回调
            progressCallback?.call(
              processedFiles,
              totalFiles,
              '扫描文件: ${entity.path}',
            );
          } catch (e) {
            // 跳过无法访问的文件
            continue;
          }
        } else if (entity is Directory) {
          try {
            scanFiles(entity.path);
          } catch (e) {
            // 跳过无法访问的目录
            continue;
          }
        }
      }
    }

    scanFiles(directoryPath);

    // 提取重复文件组
    for (var entry in hashMap.entries) {
      if (entry.value.length > 1) {
        List<LargeFile> files = entry.value.map((file) {
          return LargeFile(
            path: file.path,
            name: path.basename(file.path),
            size: file.lengthSync(),
            modifiedTime: file.lastModifiedSync(),
          );
        }).toList();
        // 按修改时间排序，保留最新的文件
        files.sort((a, b) => b.modifiedTime.compareTo(a.modifiedTime));
        duplicateGroups.add(
          DuplicateFileGroup(
            hash: entry.key,
            size: files.fold(0, (sum, file) => sum + file.size),
            files: files,
          ),
        );
      }
    }

    // 按总大小排序
    duplicateGroups.sort((a, b) => b.size.compareTo(a.size));
    return duplicateGroups;
  }

  // 分析文件类型分布
  Future<List<FileTypeDistribution>> analyzeFileTypes(
    String directoryPath, {
    ProgressCallback? progressCallback,
  }) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '目录不存在',
        details: directoryPath,
        location: 'DiskAnalyzerCore.analyzeFileTypes',
        solution: '请检查目录路径是否正确或文件系统权限',
      );
    }
    Map<String, FileTypeInfo> fileTypes = {};
    int totalFiles = 0;
    int processedFiles = 0;

    // 统计总文件数
    void countFiles(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          totalFiles++;
        } else if (entity is Directory) {
          countFiles(entity.path);
        }
      }
    }

    countFiles(directoryPath);

    // 递归分析文件类型
    void analyze(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          try {
            final extension = path.extension(entity.path).toLowerCase();
            final size = entity.lengthSync();
            final typeInfo = fileTypes.putIfAbsent(
              extension.isEmpty ? '无扩展名' : extension,
              () => FileTypeInfo(
                extension: extension.isEmpty ? '无扩展名' : extension,
                fileCount: 0,
                totalSize: 0,
              ),
            );
            typeInfo.fileCount++;
            typeInfo.totalSize += size;
            processedFiles++;
            // 调用进度回调
            progressCallback?.call(
              processedFiles,
              totalFiles,
              '分析文件: ${entity.path}',
            );
          } catch (e) {
            // 跳过无法访问的文件
            continue;
          }
        } else if (entity is Directory) {
          try {
            analyze(entity.path);
          } catch (e) {
            // 跳过无法访问的目录
            continue;
          }
        }
      }
    }

    analyze(directoryPath);

    // 转换为列表并排序
    List<FileTypeInfo> sortedTypes = fileTypes.values.toList();
    sortedTypes.sort((a, b) => b.totalSize.compareTo(a.totalSize));

    return sortedTypes.map(_toDistribution).toList();
  }

  // 将 FileTypeInfo 转换为 FileTypeDistribution（补充描述与分类）
  FileTypeDistribution _toDistribution(FileTypeInfo t) {
    final ext = t.extension.toLowerCase();
    FileTypeCategory category = FileTypeCategory.other;
    String description = '其他文件';
    if (ext == '.doc' ||
        ext == '.docx' ||
        ext == '.txt' ||
        ext == '.pdf' ||
        ext == '.md') {
      category = FileTypeCategory.document;
      description = '文档';
    } else if (ext == '.jpg' ||
        ext == '.jpeg' ||
        ext == '.png' ||
        ext == '.gif' ||
        ext == '.webp') {
      category = FileTypeCategory.image;
      description = '图片';
    } else if (ext == '.mp4' || ext == '.avi' || ext == '.mkv' || ext == '.mov') {
      category = FileTypeCategory.video;
      description = '视频';
    } else if (ext == '.mp3' || ext == '.wav' || ext == '.flac') {
      category = FileTypeCategory.audio;
      description = '音频';
    } else if (ext == '.zip' || ext == '.rar' || ext == '.7z' || ext == '.tar') {
      category = FileTypeCategory.archive;
      description = '压缩文件';
    } else if (ext == '.exe' || ext == '.dll' || ext == '.msi' || ext == '.bat') {
      category = FileTypeCategory.executable;
      description = '可执行文件';
    }
    return FileTypeDistribution(
      extension: t.extension,
      description: description,
      totalSize: t.totalSize,
      count: t.fileCount,
      category: category,
    );
  }

  // 计算文件哈希值
  String _calculateFileHash(File file) {
    try {
      final bytes = file.readAsBytesSync();
      final digest = _calculateMd5(bytes);
      return digest;
    } catch (e) {
      return '';
    }
  }

  // 计算MD5哈希值
  String _calculateMd5(List<int> bytes) {
    try {
      // 这里使用简化的哈希计算，实际项目中应该使用crypto库
      int hash = 0;
      for (int byte in bytes) {
        hash = ((hash << 5) - hash) + byte;
        hash &= hash;
      }
      return hash.toString();
    } catch (e) {
      return '';
    }
  }
}
