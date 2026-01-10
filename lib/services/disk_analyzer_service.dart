// 文件名: disk_analyzer_service.dart
// 版本: 1.1.0
// 更新日期: 2026-01-07 18:37
// 作者: Sut
// 描述: 磁盘分析服务，用于目录分析、文件扫描、重复文件查找和文件类型分析
import 'dart:io';
import 'package:path/path.dart' as path;
import '../models/disk_info.dart';
import '../utils/custom_error.dart';

// 磁盘分析操作的进度回调
typedef ProgressCallback = void Function(int current, int total, String status);

// 磁盘分析服务，用于分析磁盘使用情况
// 实现了单例模式，提供目录分析、文件扫描、重复文件查找和文件类型分析功能
class DiskAnalyzerService {
  static final DiskAnalyzerService _instance = DiskAnalyzerService._internal();
  // 工厂构造函数，返回单例实例
  factory DiskAnalyzerService() {
    return _instance;
  }
  // 私有构造函数
  DiskAnalyzerService._internal();
  // 分析目录大小和结果
  // [directoryPath] 要分析的目录路径
  // [progressCallback] 进度回调函数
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
        location: 'DiskAnalyzerService.analyzeDirectory',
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
  // [directoryPath] 要扫描的目录路径
  // [minSize] 大文件的最小大小（字节）
  // [progressCallback] 进度回调函数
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
        location: 'DiskAnalyzerService.findLargeFiles',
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
  // [directoryPath] 要扫描的目录路径
  // [progressCallback] 进度回调函数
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
        location: 'DiskAnalyzerService.findDuplicateFiles',
        solution: '请检查目录路径是否正确或文件系统权限',
      );
    }
    // 收集所有文件
    List<LargeFile> allFiles = [];
    int totalFiles = 0;
    int processedFiles = 0;
    // 统计总文件数
    void collectFiles(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          totalFiles++;
        } else if (entity is Directory) {
          collectFiles(entity.path);
        }
      }
    }

    // 递归搜索文件
    void searchFiles(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          try {
            final size = entity.lengthSync();
            allFiles.add(
              LargeFile(
                path: entity.path,
                name: path.basename(entity.path),
                size: size,
                modifiedTime: entity.lastModifiedSync(),
              ),
            );
            processedFiles++;
            // 调用进度回调
            progressCallback?.call(
              processedFiles,
              totalFiles,
              '收集文件: ${entity.path}',
            );
          } catch (e) {
            // 跳过无法访问的文件
            continue;
          }
        } else if (entity is Directory) {
          try {
            searchFiles(entity.path);
          } catch (e) {
            // 跳过无法访问的目录
            continue;
          }
        }
      }
    }

    collectFiles(directoryPath);
    searchFiles(directoryPath);
    // 按大小分组文件
    Map<int, List<LargeFile>> filesBySize = {};
    for (var file in allFiles) {
      if (file.size < 1024 * 1024) {
        // 跳过小于1MB的文件
        continue;
      }
      if (!filesBySize.containsKey(file.size)) {
        filesBySize[file.size] = [];
      }
      filesBySize[file.size]!.add(file);
    }
    // 生成重复文件组
    List<DuplicateFileGroup> duplicateGroups = [];
    for (var entry in filesBySize.entries) {
      if (entry.value.length > 1) {
        duplicateGroups.add(
          DuplicateFileGroup(
            size: entry.key,
            hash: 'dummy-hash', // 后续将实现真实文件哈希计算
            files: entry.value,
          ),
        );
      }
    }
    return duplicateGroups;
  }

  // 分析文件类型分布
  // [directoryPath] 要分析的目录路径
  // [progressCallback] 进度回调函数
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
        location: 'DiskAnalyzerService.analyzeFileTypes',
        solution: '请检查目录路径是否正确或文件系统权限',
      );
    }
    // 文件扩展名到类型分类的映射
    Map<String, FileTypeCategory> extensionCategoryMap = {
      // 文档类型
      'txt': FileTypeCategory.document,
      'doc': FileTypeCategory.document,
      'docx': FileTypeCategory.document,
      'pdf': FileTypeCategory.document,
      'xls': FileTypeCategory.document,
      'xlsx': FileTypeCategory.document,
      'ppt': FileTypeCategory.document,
      'pptx': FileTypeCategory.document,
      'md': FileTypeCategory.document,
      // 图片类型
      'jpg': FileTypeCategory.image,
      'jpeg': FileTypeCategory.image,
      'png': FileTypeCategory.image,
      'gif': FileTypeCategory.image,
      'bmp': FileTypeCategory.image,
      'svg': FileTypeCategory.image,
      // 视频类型
      'mp4': FileTypeCategory.video,
      'avi': FileTypeCategory.video,
      'mov': FileTypeCategory.video,
      'wmv': FileTypeCategory.video,
      'flv': FileTypeCategory.video,
      // 音频类型
      'mp3': FileTypeCategory.audio,
      'wav': FileTypeCategory.audio,
      'flac': FileTypeCategory.audio,
      'aac': FileTypeCategory.audio,
      // 压缩包类型
      'zip': FileTypeCategory.archive,
      'rar': FileTypeCategory.archive,
      '7z': FileTypeCategory.archive,
      'tar': FileTypeCategory.archive,
      'gz': FileTypeCategory.archive,
      // 可执行文件类型
      'exe': FileTypeCategory.executable,
      'dll': FileTypeCategory.executable,
      'sys': FileTypeCategory.system,
    };
    Map<String, int> extensionSizeMap = {};
    Map<String, int> extensionCountMap = {};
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

    // 递归分析文件类型
    void analyze(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          try {
            final size = entity.lengthSync();
            final extension = path
                .extension(entity.path)
                .toLowerCase()
                .replaceFirst('.', '');
            extensionSizeMap[extension] =
                (extensionSizeMap[extension] ?? 0) + size;
            extensionCountMap[extension] =
                (extensionCountMap[extension] ?? 0) + 1;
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

    countFiles(directoryPath);
    analyze(directoryPath);
    // 生成文件类型分布结果
    List<FileTypeDistribution> distributions = [];
    for (var entry in extensionSizeMap.entries) {
      final extension = entry.key;
      final category =
          extensionCategoryMap[extension] ?? FileTypeCategory.other;
      distributions.add(
        FileTypeDistribution(
          extension: extension,
          description: _getExtensionDescription(extension),
          totalSize: entry.value,
          count: extensionCountMap[extension] ?? 0,
          category: category,
        ),
      );
    }
    // 按大小排序文件类型分布
    distributions.sort((a, b) => b.totalSize.compareTo(a.totalSize));
    return distributions;
  }

  // 获取文件扩展名的描述
  // [extension] 文件扩展名
  String _getExtensionDescription(String extension) {
    Map<String, String> descriptionMap = {
      'txt': '文本文件',
      'doc': 'Word文档',
      'docx': 'Word文档',
      'pdf': 'PDF文档',
      'xls': 'Excel表格',
      'xlsx': 'Excel表格',
      'ppt': 'PowerPoint演示文稿',
      'pptx': 'PowerPoint演示文稿',
      'md': 'Markdown文件',
      'jpg': 'JPEG图片',
      'jpeg': 'JPEG图片',
      'png': 'PNG图片',
      'gif': 'GIF图片',
      'bmp': 'BMP图片',
      'svg': 'SVG图片',
      'mp4': 'MP4视频',
      'avi': 'AVI视频',
      'mov': 'MOV视频',
      'mp3': 'MP3音频',
      'wav': 'WAV音频',
      'zip': 'ZIP压缩包',
      'rar': 'RAR压缩包',
      '7z': '7Z压缩包',
      'exe': '可执行文件',
      'dll': '动态链接库文件',
    };
    return descriptionMap[extension] ?? '未知文件类型';
  }
}
