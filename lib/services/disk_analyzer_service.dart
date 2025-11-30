/// 文件: disk_analyzer_service.dart
/// 版本: 1.0.7
/// 更新日期: 2025-11-30
/// 描述: 磁盘分析服务类，用于分析磁盘空间使用情况
/// 作者: Sut

import 'dart:io';
import 'package:path/path.dart' as path;

/// 文件类型分类枚举
enum FileTypeCategory {
  document, // 文档
  image,    // 图片
  video,    // 视频
  audio,    // 音频
  archive,  // 压缩包
  executable, // 可执行文件
  code,     // 代码文件
  system,   // 系统文件
  other     // 其他文件
}

/// 趋势周期枚举
enum TrendPeriod {
  daily,    // 每日
  weekly,   // 每周
  monthly   // 每月
}

/// 进度回调类型定义
typedef ProgressCallback = void Function(int current, int total, String status);

/// 目录大小信息类
class DirectorySizeInfo {
  /// 目录路径
  final String path;
  /// 目录大小（字节）
  final int size;
  /// 包含的文件数量
  final int fileCount;
  /// 包含的子目录数量
  final int subdirectoryCount;
  /// 子目录大小信息
  final List<DirectorySizeInfo> children;
  
  DirectorySizeInfo({
    required this.path,
    required this.size,
    required this.fileCount,
    required this.subdirectoryCount,
    this.children = const [],
  });
}

/// 大文件信息类
class LargeFile {
  /// 文件路径
  final String path;
  /// 文件名
  final String name;
  /// 文件大小（字节）
  final int size;
  /// 文件修改时间
  final DateTime modifiedTime;
  
  LargeFile({
    required this.path,
    required this.name,
    required this.size,
    required this.modifiedTime,
  });
}

/// 重复文件组类
class DuplicateFileGroup {
  /// 文件大小（字节）
  final int size;
  /// 重复文件列表
  final List<DuplicateFile> files;
  
  DuplicateFileGroup({
    required this.size,
    required this.files,
  });
}

/// 重复文件类
class DuplicateFile {
  /// 文件路径
  final String path;
  /// 文件名
  final String name;
  /// 文件哈希值
  final String hash;
  /// 文件修改时间
  final DateTime modifiedTime;
  
  DuplicateFile({
    required this.path,
    required this.name,
    required this.hash,
    required this.modifiedTime,
  });
}

/// 文件类型分布类
class FileTypeDistribution {
  /// 文件类型分类
  final FileTypeCategory category;
  /// 文件扩展名列表
  final List<String> extensions;
  /// 该类型文件总大小（字节）
  final int totalSize;
  /// 该类型文件数量
  final int fileCount;
  /// 该类型文件占比（%）
  final double percentage;
  
  FileTypeDistribution({
    required this.category,
    required this.extensions,
    required this.totalSize,
    required this.fileCount,
    required this.percentage,
  });
}

/// 磁盘趋势数据类
class DiskTrendData {
  /// 日期
  final DateTime date;
  /// 磁盘使用大小（字节）
  final int usedSize;
  /// 磁盘可用大小（字节）
  final int freeSize;
  
  DiskTrendData({
    required this.date,
    required this.usedSize,
    required this.freeSize,
  });
}

/// 磁盘分析服务类
class DiskAnalyzerService {
  /// 分析目录大小
  Future<DirectorySizeInfo> analyzeDirectory(String directoryPath, {ProgressCallback? progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception('目录不存在: $directoryPath');
    }
    
    int totalFiles = 0;
    int processedFiles = 0;
    
    // 先计算总文件数，用于进度回调
    void countFiles(String path) {
      final dir = Directory(path);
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
    
    // 递归计算目录大小
    DirectorySizeInfo _analyze(String path) {
      final dir = Directory(path);
      int size = 0;
      int fileCount = 0;
      int subdirectoryCount = 0;
      List<DirectorySizeInfo> children = [];
      
      final entities = dir.listSync(recursive: false, followLinks: false);
      
      for (var entity in entities) {
        if (entity is File) {
          try {
            final fileSize = entity.lengthSync();
            size += fileSize;
            fileCount++;
            processedFiles++;
            
            // 调用进度回调
            if (progressCallback != null) {
              progressCallback(processedFiles, totalFiles, '分析文件: ${entity.path}');
            }
          } catch (e) {
            // 忽略无法访问的文件
            continue;
          }
        } else if (entity is Directory) {
          final subDirInfo = _analyze(entity.path);
          size += subDirInfo.size;
          fileCount += subDirInfo.fileCount;
          subdirectoryCount++;
          children.add(subDirInfo);
        }
      }
      
      // 按大小排序子目录
      children.sort((a, b) => b.size.compareTo(a.size));
      
      return DirectorySizeInfo(
        path: path,
        size: size,
        fileCount: fileCount,
        subdirectoryCount: subdirectoryCount,
        children: children,
      );
    }
    
    return _analyze(directoryPath);
  }
  
  /// 查找大文件
  Future<List<LargeFile>> findLargeFiles(String directoryPath, int minSize, {ProgressCallback? progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception('目录不存在: $directoryPath');
    }
    
    final List<LargeFile> largeFiles = [];
    int totalFiles = 0;
    int processedFiles = 0;
    
    // 先计算总文件数，用于进度回调
    void countFiles(String path) {
      final dir = Directory(path);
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
    
    // 递归查找大文件
    void _find(String path) {
      final dir = Directory(path);
      final entities = dir.listSync(recursive: false, followLinks: false);
      
      for (var entity in entities) {
        if (entity is File) {
          try {
            final fileSize = entity.lengthSync();
            processedFiles++;
            
            // 调用进度回调
            if (progressCallback != null) {
              progressCallback(processedFiles, totalFiles, '查找大文件: ${entity.path}');
            }
            
            if (fileSize >= minSize) {
              largeFiles.add(LargeFile(
                path: entity.path,
                name: entity.path.split(Platform.pathSeparator).last,
                size: fileSize,
                modifiedTime: entity.lastModifiedSync(),
              ));
            }
          } catch (e) {
            // 忽略无法访问的文件
            continue;
          }
        } else if (entity is Directory) {
          _find(entity.path);
        }
      }
    }
    
    _find(directoryPath);
    
    // 按大小排序
    largeFiles.sort((a, b) => b.size.compareTo(a.size));
    
    return largeFiles;
  }
  
  /// 计算文件哈希值（SHA-256）
  Future<String> _calculateFileHash(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw Exception('文件不存在: $filePath');
    }
    
    final bytes = await file.readAsBytes();
    // 这里应该使用 crypto 库计算哈希值，暂时返回简单的字符串表示
    return bytes.length.toString();
  }
  
  /// 查找重复文件
  Future<List<DuplicateFileGroup>> findDuplicateFiles(String directoryPath, {ProgressCallback? progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception('目录不存在: $directoryPath');
    }
    
    final Map<int, List<String>> filesBySize = {};
    int totalFiles = 0;
    int processedFiles = 0;
    
    // 先按大小分组文件
    void _groupBySize(String path) {
      final dir = Directory(path);
      final entities = dir.listSync(recursive: false, followLinks: false);
      
      for (var entity in entities) {
        if (entity is File) {
          try {
            final fileSize = entity.lengthSync();
            totalFiles++;
            
            if (fileSize > 0) {
              if (!filesBySize.containsKey(fileSize)) {
                filesBySize[fileSize] = [];
              }
              filesBySize[fileSize]!.add(entity.path);
            }
          } catch (e) {
            // 忽略无法访问的文件
            continue;
          }
        } else if (entity is Directory) {
          _groupBySize(entity.path);
        }
      }
    }
    
    _groupBySize(directoryPath);
    
    // 只处理有多个文件的大小组
    final duplicateGroups = <DuplicateFileGroup>[];
    
    for (var size in filesBySize.keys) {
      final files = filesBySize[size]!;
      if (files.length < 2) {
        continue;
      }
      
      final Map<String, List<String>> filesByHash = {};
      
      // 计算每个文件的哈希值
      for (var filePath in files) {
        try {
          processedFiles++;
          
          // 调用进度回调
          if (progressCallback != null) {
            progressCallback(processedFiles, totalFiles, '查找重复文件: $filePath');
          }
          
          final hash = await _calculateFileHash(filePath);
          if (!filesByHash.containsKey(hash)) {
            filesByHash[hash] = [];
          }
          filesByHash[hash]!.add(filePath);
        } catch (e) {
          // 忽略无法访问的文件
          continue;
        }
      }
      
      // 只处理有多个文件的哈希组
      for (var hash in filesByHash.keys) {
        final hashFiles = filesByHash[hash]!;
        if (hashFiles.length < 2) {
          continue;
        }
        
        final duplicateFiles = <DuplicateFile>[];
        for (var filePath in hashFiles) {
          final file = File(filePath);
          duplicateFiles.add(DuplicateFile(
            path: filePath,
            name: path.basename(filePath),
            hash: hash,
            modifiedTime: file.lastModifiedSync(),
          ));
        }
        
        duplicateGroups.add(DuplicateFileGroup(
          size: size,
          files: duplicateFiles,
        ));
      }
    }
    
    // 按大小排序
    duplicateGroups.sort((a, b) => b.size.compareTo(a.size));
    
    return duplicateGroups;
  }
  
  /// 分析文件类型分布
  Future<List<FileTypeDistribution>> analyzeFileTypes(String directoryPath, {ProgressCallback? progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception('目录不存在: $directoryPath');
    }
    
    final Map<FileTypeCategory, Map<String, int>> categoryExtensions = {};
    final Map<FileTypeCategory, int> categorySizes = {};
    final Map<FileTypeCategory, int> categoryFileCounts = {};
    
    // 初始化分类
    for (var category in FileTypeCategory.values) {
      categoryExtensions[category] = {};
      categorySizes[category] = 0;
      categoryFileCounts[category] = 0;
    }
    
    int totalFiles = 0;
    int processedFiles = 0;
    int totalSize = 0;
    
    // 先计算总文件数和总大小
    void _countFiles(String path) {
      final dir = Directory(path);
      final entities = dir.listSync(recursive: false, followLinks: false);
      
      for (var entity in entities) {
        if (entity is File) {
          try {
            final fileSize = entity.lengthSync();
            totalFiles++;
            totalSize += fileSize;
          } catch (e) {
            // 忽略无法访问的文件
            continue;
          }
        } else if (entity is Directory) {
          _countFiles(entity.path);
        }
      }
    }
    
    _countFiles(directoryPath);
    
    // 确定文件类型分类
    FileTypeCategory _getFileCategory(String extension) {
      extension = extension.toLowerCase();
      
      // 文档类型
      if (['txt', 'doc', 'docx', 'pdf', 'xls', 'xlsx', 'ppt', 'pptx', 'md', 'rtf'].contains(extension)) {
        return FileTypeCategory.document;
      }
      
      // 图片类型
      if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'tiff', 'svg', 'webp'].contains(extension)) {
        return FileTypeCategory.image;
      }
      
      // 视频类型
      if (['mp4', 'avi', 'mov', 'wmv', 'flv', 'mkv', 'webm'].contains(extension)) {
        return FileTypeCategory.video;
      }
      
      // 音频类型
      if (['mp3', 'wav', 'ogg', 'flac', 'aac', 'm4a'].contains(extension)) {
        return FileTypeCategory.audio;
      }
      
      // 压缩包类型
      if (['zip', 'rar', '7z', 'tar', 'gz', 'bz2'].contains(extension)) {
        return FileTypeCategory.archive;
      }
      
      // 可执行文件类型
      if (['exe', 'dll', 'bat', 'cmd', 'msi'].contains(extension)) {
        return FileTypeCategory.executable;
      }
      
      // 代码文件类型
      if (['dart', 'java', 'cpp', 'c', 'cs', 'js', 'ts', 'html', 'css', 'py', 'php', 'go', 'rb'].contains(extension)) {
        return FileTypeCategory.code;
      }
      
      // 系统文件类型
      if (['sys', 'ini', 'conf', 'log', 'dat'].contains(extension)) {
        return FileTypeCategory.system;
      }
      
      // 其他类型
      return FileTypeCategory.other;
    }
    
    // 分析文件类型
    void _analyze(String path) {
      final dir = Directory(path);
      final entities = dir.listSync(recursive: false, followLinks: false);
      
      for (var entity in entities) {
        if (entity is File) {
          try {
            final fileSize = entity.lengthSync();
            final fileName = entity.path.split(Platform.pathSeparator).last;
            final extensionIndex = fileName.lastIndexOf('.');
            final extension = extensionIndex > 0 ? fileName.substring(extensionIndex + 1).toLowerCase() : '';
            final category = _getFileCategory(extension);
            
            // 更新分类统计
            categorySizes[category] = categorySizes[category]! + fileSize;
            categoryFileCounts[category] = categoryFileCounts[category]! + 1;
            
            // 更新扩展名统计
            if (!categoryExtensions[category]!.containsKey(extension)) {
              categoryExtensions[category]![extension] = 0;
            }
            categoryExtensions[category]![extension] = categoryExtensions[category]![extension]! + 1;
            
            processedFiles++;
            
            // 调用进度回调
            if (progressCallback != null) {
              progressCallback(processedFiles, totalFiles, '分析文件类型: ${entity.path}');
            }
          } catch (e) {
            // 忽略无法访问的文件
            continue;
          }
        } else if (entity is Directory) {
          _analyze(entity.path);
        }
      }
    }
    
    _analyze(directoryPath);
    
    // 生成文件类型分布列表
    final distributions = <FileTypeDistribution>[];
    
    for (var category in FileTypeCategory.values) {
      final extensions = categoryExtensions[category]!.keys.toList();
      final categoryTotalSize = categorySizes[category]!;
      final fileCount = categoryFileCounts[category]!;
      final percentage = categoryTotalSize > 0 ? (categoryTotalSize / totalSize) * 100 : 0.0;
      
      if (fileCount > 0) {
        distributions.add(FileTypeDistribution(
          category: category,
          extensions: extensions,
          totalSize: categoryTotalSize,
          fileCount: fileCount,
          percentage: percentage,
        ));
      }
    }
    
    // 按大小排序
    distributions.sort((a, b) => b.totalSize.compareTo(a.totalSize));
    
    return distributions;
  }
  
  /// 获取磁盘使用趋势数据
  Future<List<DiskTrendData>> getDiskTrendData(String driveLetter, TrendPeriod period) async {
    // 这里应该从数据库或日志中获取历史数据，暂时返回模拟数据
    final now = DateTime.now();
    final trendData = <DiskTrendData>[];
    
    // 生成模拟数据
    for (int i = 30; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final usedSize = 100 * 1024 * 1024 * 1024 + (i * 1024 * 1024 * 1024); // 100GB + i GB
      final freeSize = 156 * 1024 * 1024 * 1024 - (i * 1024 * 1024 * 1024); // 156GB - i GB
      
      trendData.add(DiskTrendData(
        date: date,
        usedSize: usedSize,
        freeSize: freeSize,
      ));
    }
    
    return trendData;
  }
}
