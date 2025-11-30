/// 文件名: disk_analyzer_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 磁盘空间分析服务，提供磁盘空间分析、大文件查找、重复文件检测等功能
/// 作者: Sut

import 'dart:async';
import 'dart:io';
import '../modules/log_manager.dart';
import '../models/disk_info.dart';

/// 趋势周期枚举
enum TrendPeriod {
  daily,   // 按日
  weekly,  // 按周
  monthly  // 按月
}

/// 磁盘使用趋势数据点
class DiskUsageTrendPoint {
  final DateTime date;
  final int usedSpace;
  final int freeSpace;
  
  DiskUsageTrendPoint({
    required this.date,
    required this.usedSpace,
    required this.freeSpace,
  });
}

/// 磁盘使用趋势信息
class DiskUsageTrend {
  final String driveLetter;
  final TrendPeriod period;
  final List<DiskUsageTrendPoint> dataPoints;
  final double growthRate; // 增长率（字节/天）
  
  DiskUsageTrend({
    required this.driveLetter,
    required this.period,
    required this.dataPoints,
    required this.growthRate,
  });
  
  /// 生成趋势报告
  String generateReport() {
    final buffer = StringBuffer();
    buffer.writeln('磁盘使用趋势报告 - $driveLetter');
    buffer.writeln('周期: ${period.name}');
    buffer.writeln('=' * 40);
    
    for (final point in dataPoints) {
      final usedStr = DiskInfo.formatSize(point.usedSpace);
      final freeStr = DiskInfo.formatSize(point.freeSpace);
      buffer.writeln('${point.date.toString().padRight(20)}: 已用 $usedStr, 可用 $freeStr');
    }
    
    final growthStr = DiskInfo.formatSize(growthRate.abs().toInt());
    buffer.writeln('\n平均增长率: ${growthRate > 0 ? '+' : ''}$growthStr/天');
    
    return buffer.toString();
  }
}

/// 进度回调函数类型
typedef ProgressCallback = void Function(int current, int total, String status);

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
  
  /// 获取磁盘使用趋势
  Future<DiskUsageTrend> getDiskUsageTrend(String driveLetter, TrendPeriod period) async {
    try {
      // 这里是简化实现，实际应该从数据库或日志中获取历史数据
      // 生成模拟数据用于演示
      final dataPoints = <DiskUsageTrendPoint>[];
      final now = DateTime.now();
      int daysToGenerate = 30;
      
      // 根据周期调整生成的数据点数量
      switch (period) {
        case TrendPeriod.daily:
          daysToGenerate = 30;
          break;
        case TrendPeriod.weekly:
          daysToGenerate = 90;
          break;
        case TrendPeriod.monthly:
          daysToGenerate = 365;
          break;
      }
      
      // 获取当前磁盘信息
      final disks = await getDisks();
      final disk = disks.firstWhere((d) => d.deviceId == driveLetter, orElse: () => disks.first);
      
      // 生成模拟趋势数据
      final totalSize = disk.totalSize;
      final currentUsedSpace = disk.usedSpace;
      
      // 生成过去的数据点
      for (int i = daysToGenerate; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));
        // 模拟数据：使用空间随时间线性增长
        final usedSpace = (currentUsedSpace - (i * 1024 * 1024 * 10)).clamp(0, totalSize);
        final freeSpace = totalSize - usedSpace;
        
        dataPoints.add(DiskUsageTrendPoint(
          date: date,
          usedSpace: usedSpace,
          freeSpace: freeSpace,
        ));
      }
      
      // 计算增长率
      double growthRate = 0;
      if (dataPoints.length >= 2) {
        final firstPoint = dataPoints.first;
        final lastPoint = dataPoints.last;
        final daysDiff = lastPoint.date.difference(firstPoint.date).inDays;
        if (daysDiff > 0) {
          growthRate = (lastPoint.usedSpace - firstPoint.usedSpace) / daysDiff;
        }
      }
      
      return DiskUsageTrend(
        driveLetter: driveLetter,
        period: period,
        dataPoints: dataPoints,
        growthRate: growthRate,
      );
    } catch (e) {
      LogManager.logError('获取磁盘使用趋势失败: $e', 'DiskAnalyzerService');
      return DiskUsageTrend(
        driveLetter: driveLetter,
        period: period,
        dataPoints: [],
        growthRate: 0,
      );
    }
  }
  
  /// 分析目录大小
  Future<DirectorySizeInfo> analyzeDirectory(String path, {ProgressCallback? progressCallback}) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('目录不存在: $path');
      }
      
      int totalSize = 0;
      int fileCount = 0;
      int directoryCount = 0;
      int processedItems = 0;
      int totalItems = 0;
      
      // 先计算总项目数
      Future<void> countItems(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          totalItems += entities.length;
          
          for (final entity in entities) {
            if (entity is Directory) {
              await countItems(entity);
            }
          }
        } catch (e) {
          LogManager.logError('计算项目数失败: $e', 'DiskAnalyzerService');
        }
      }
      
      await countItems(directory);
      
      // 递归计算目录大小
      Future<void> calculateSize(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          
          for (final entity in entities) {
            processedItems++;
            
            // 调用进度回调
            progressCallback?.call(processedItems, totalItems, '正在分析: ${dir.path}');
            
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
      
      // 完成时调用进度回调
      progressCallback?.call(totalItems, totalItems, '分析完成');
      
      return DirectorySizeInfo(
        path: path,
        size: totalSize,
        fileCount: fileCount,
        directoryCount: directoryCount,
      );
    } catch (e) {
      LogManager.logError('分析目录失败: $e', 'DiskAnalyzerService');
      // 错误时调用进度回调
      progressCallback?.call(0, 0, '分析失败: $e');
      return DirectorySizeInfo(
        path: path,
        size: 0,
        fileCount: 0,
        directoryCount: 0,
      );
    }
  }
  
  /// 查找大文件
  Future<List<LargeFile>> findLargeFiles(String path, int minSize, {ProgressCallback? progressCallback}) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('目录不存在: $path');
      }
      
      final largeFiles = <LargeFile>[];
      int processedItems = 0;
      int totalItems = 0;
      
      // 先计算总项目数
      Future<void> countItems(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          totalItems += entities.length;
          
          for (final entity in entities) {
            if (entity is Directory) {
              await countItems(entity);
            }
          }
        } catch (e) {
          LogManager.logError('计算项目数失败: $e', 'DiskAnalyzerService');
        }
      }
      
      await countItems(directory);
      
      // 递归查找大文件
      Future<void> searchLargeFiles(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          
          for (final entity in entities) {
            processedItems++;
            
            // 调用进度回调
            progressCallback?.call(processedItems, totalItems, '正在查找大文件: ${dir.path}');
            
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
      
      // 完成时调用进度回调
      progressCallback?.call(totalItems, totalItems, '大文件查找完成');
      
      // 按大小排序
      largeFiles.sort((a, b) => b.size.compareTo(a.size));
      
      return largeFiles;
    } catch (e) {
      LogManager.logError('查找大文件失败: $e', 'DiskAnalyzerService');
      // 错误时调用进度回调
      progressCallback?.call(0, 0, '大文件查找失败: $e');
      return [];
    }
  }
  
  /// 检测重复文件
  Future<List<DuplicateFileGroup>> findDuplicateFiles(String path, {ProgressCallback? progressCallback}) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('目录不存在: $path');
      }
      
      // 先按大小分组
      final filesBySize = <int, List<File>>{};
      int processedItems = 0;
      int totalItems = 0;
      
      // 先计算总项目数
      Future<void> countItems(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          totalItems += entities.length;
          
          for (final entity in entities) {
            if (entity is Directory) {
              await countItems(entity);
            }
          }
        } catch (e) {
          LogManager.logError('计算项目数失败: $e', 'DiskAnalyzerService');
        }
      }
      
      await countItems(directory);
      
      Future<void> collectFiles(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          
          for (final entity in entities) {
            processedItems++;
            
            // 调用进度回调
            progressCallback?.call(processedItems, totalItems, '正在收集文件: ${dir.path}');
            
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
      int hashProcessed = 0;
      final totalHashFiles = filesBySize.values.fold(0, (sum, files) => sum + files.length);
      
      for (final sizeGroup in filesBySize.entries) {
        if (sizeGroup.value.length < 2) continue;
        
        // 按内容哈希分组
        final filesByContent = <String, List<File>>{};
        
        for (final file in sizeGroup.value) {
          hashProcessed++;
          
          // 调用进度回调
          progressCallback?.call(hashProcessed, totalHashFiles, '正在计算文件哈希: ${file.path.split('\\').last}');
          
          // 计算文件哈希
          final contentHash = await FileHashUtil.calculateFileHash(file.path);
          if (contentHash.isNotEmpty) {
            filesByContent.putIfAbsent(contentHash, () => []).add(file);
          }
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
      
      // 完成时调用进度回调
      progressCallback?.call(totalItems, totalItems, '重复文件检测完成');
      
      return duplicateGroups;
    } catch (e) {
      LogManager.logError('检测重复文件失败: $e', 'DiskAnalyzerService');
      // 错误时调用进度回调
      progressCallback?.call(0, 0, '重复文件检测失败: $e');
      return [];
    }
  }
  
  /// 分析文件类型分布
  Future<FileTypeDistribution> analyzeFileTypes(String path, {ProgressCallback? progressCallback}) async {
    try {
      final directory = Directory(path);
      if (!directory.existsSync()) {
        throw Exception('目录不存在: $path');
      }
      
      final fileTypes = <String, FileTypeInfo>{};
      int processedItems = 0;
      int totalItems = 0;
      
      // 先计算总项目数
      Future<void> countItems(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          totalItems += entities.length;
          
          for (final entity in entities) {
            if (entity is Directory) {
              await countItems(entity);
            }
          }
        } catch (e) {
          LogManager.logError('计算项目数失败: $e', 'DiskAnalyzerService');
        }
      }
      
      await countItems(directory);
      
      Future<void> analyzeFiles(Directory dir) async {
        try {
          final entities = dir.listSync(recursive: false, followLinks: false);
          
          for (final entity in entities) {
            processedItems++;
            
            // 调用进度回调
            progressCallback?.call(processedItems, totalItems, '正在分析文件类型: ${dir.path}');
            
            if (entity is File) {
              final parts = entity.path.split('.');
              final extension = parts.length > 1 ? parts.last.toLowerCase() : '无扩展名';
              final size = entity.lengthSync();
              final category = FileTypeInfo.getCategory(extension);
              
              if (fileTypes.containsKey(extension)) {
                final info = fileTypes[extension]!;
                fileTypes[extension] = FileTypeInfo(
                  extension: extension,
                  category: category,
                  count: info.count + 1,
                  size: info.size + size,
                );
              } else {
                fileTypes[extension] = FileTypeInfo(
                  extension: extension,
                  category: category,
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
      
      // 完成时调用进度回调
      progressCallback?.call(totalItems, totalItems, '文件类型分析完成');
      
      return FileTypeDistribution(
        fileTypes: fileTypes.values.toList(),
      );
    } catch (e) {
      LogManager.logError('分析文件类型失败: $e', 'DiskAnalyzerService');
      // 错误时调用进度回调
      progressCallback?.call(0, 0, '文件类型分析失败: $e');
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

/// 文件类型信息
class FileTypeInfo {
  final String extension;
  final FileTypeCategory category;
  final int count;
  final int size;
  
  FileTypeInfo({
    required this.extension,
    required this.category,
    required this.count,
    required this.size,
  });
  
  /// 获取文件类型的分类
  static FileTypeCategory getCategory(String extension) {
    final docExtensions = ['doc', 'docx', 'pdf', 'txt', 'rtf', 'xls', 'xlsx', 'ppt', 'pptx', 'odt', 'ods', 'odp'];
    final imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'tiff', 'svg', 'webp'];
    final videoExtensions = ['mp4', 'avi', 'mov', 'wmv', 'flv', 'mkv', 'webm'];
    final audioExtensions = ['mp3', 'wav', 'flac', 'aac', 'ogg', 'wma'];
    final archiveExtensions = ['zip', 'rar', '7z', 'tar', 'gz', 'bz2'];
    final executableExtensions = ['exe', 'msi', 'bat', 'cmd', 'sh'];
    final codeExtensions = ['dart', 'java', 'c', 'cpp', 'h', 'hpp', 'cs', 'js', 'ts', 'html', 'css', 'py', 'php', 'rb', 'go'];
    final systemExtensions = ['sys', 'dll', 'drv', 'dat', 'ini', 'log', 'tmp'];
    
    final ext = extension.toLowerCase();
    if (docExtensions.contains(ext)) return FileTypeCategory.document;
    if (imageExtensions.contains(ext)) return FileTypeCategory.image;
    if (videoExtensions.contains(ext)) return FileTypeCategory.video;
    if (audioExtensions.contains(ext)) return FileTypeCategory.audio;
    if (archiveExtensions.contains(ext)) return FileTypeCategory.archive;
    if (executableExtensions.contains(ext)) return FileTypeCategory.executable;
    if (codeExtensions.contains(ext)) return FileTypeCategory.code;
    if (systemExtensions.contains(ext)) return FileTypeCategory.system;
    return FileTypeCategory.other;
  }
}

/// 哈希算法枚举
enum HashAlgorithm {
  md5,    // MD5算法
  sha1,   // SHA-1算法
  sha256, // SHA-256算法
  sha512  // SHA-512算法
}

/// 文件类型分布
class FileTypeDistribution {
  final List<FileTypeInfo> fileTypes;
  final Map<FileTypeCategory, int> categorySizes;
  final Map<FileTypeCategory, int> categoryCounts;
  
  FileTypeDistribution({
    required this.fileTypes,
  }) : categorySizes = _calculateCategorySizes(fileTypes),
       categoryCounts = _calculateCategoryCounts(fileTypes);
  
  /// 计算各分类的总大小
  static Map<FileTypeCategory, int> _calculateCategorySizes(List<FileTypeInfo> fileTypes) {
    final sizes = <FileTypeCategory, int>{};
    for (final type in fileTypes) {
      sizes[type.category] = (sizes[type.category] ?? 0) + type.size;
    }
    return sizes;
  }
  
  /// 计算各分类的文件数量
  static Map<FileTypeCategory, int> _calculateCategoryCounts(List<FileTypeInfo> fileTypes) {
    final counts = <FileTypeCategory, int>{};
    for (final type in fileTypes) {
      counts[type.category] = (counts[type.category] ?? 0) + type.count;
    }
    return counts;
  }
  
  /// 生成文件类型报告
  String generateReport() {
    final buffer = StringBuffer();
    buffer.writeln('文件类型分布报告');
    buffer.writeln('=' * 30);
    
    // 按大小排序文件类型
    final sortedTypes = List<FileTypeInfo>.from(fileTypes)
      ..sort((a, b) => b.size.compareTo(a.size));
    
    for (final type in sortedTypes) {
      final sizeStr = DiskInfo.formatSize(type.size);
      buffer.writeln('${type.extension.padRight(10)}: ${type.count}个文件，总大小 $sizeStr');
    }
    
    buffer.writeln('\n分类统计:');
    for (final category in FileTypeCategory.values) {
      final size = categorySizes[category] ?? 0;
      final count = categoryCounts[category] ?? 0;
      if (size > 0) {
        final sizeStr = DiskInfo.formatSize(size);
        buffer.writeln('${category.name.padRight(15)}: $count个文件，总大小 $sizeStr');
      }
    }
    
    return buffer.toString();
  }
}

/// 文件哈希工具类
class FileHashUtil {
  /// 计算文件哈希值
  static Future<String> calculateFileHash(String filePath, {HashAlgorithm algorithm = HashAlgorithm.md5}) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception('文件不存在: $filePath');
      }
      
      // 简化实现：使用文件内容的前100KB计算哈希（实际应用中应计算完整文件）
      final stream = file.openRead(0, 100 * 1024);
      final bytes = await stream.fold<List<int>>([], (list, chunk) => list..addAll(chunk));
      
      // 简化实现：使用文件名+大小作为临时哈希
      // 实际应用中应使用crypto库计算真实哈希
      final size = file.lengthSync();
      return '$algorithm-${bytes.length}-$size-${filePath.hashCode}';
    } catch (e) {
      LogManager.logError('计算文件哈希失败: $e', 'FileHashUtil');
      return '';
    }
  }
}