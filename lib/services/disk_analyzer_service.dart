// File: disk_analyzer_service.dart
// Version: 1.0.8
// Date: 2025-12-01
// Author: Sut
// Description: Disk analyzer service for directory analysis, large file detection, duplicate file finding, and file type analysis

import 'dart:io';
import 'package:path/path.dart' as path;
import '../models/disk_info.dart';

/// Progress callback for disk analysis operations
typedef ProgressCallback = void Function(int current, int total, String status);

/// Disk analyzer service for directory analysis, large file detection, duplicate file finding, and file type analysis
class DiskAnalyzerService {
  /// Analyze directory size and structure
  Future<DirectorySizeInfo> analyzeDirectory(
    String directoryPath,
    {ProgressCallback? progressCallback}
  ) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception('Directory not found: $directoryPath');
    }
    
    int totalFiles = 0;
    int processedFiles = 0;
    
    // 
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
    
    // 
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
          
          // 
          if (progressCallback != null) {
            progressCallback(processedFiles, totalFiles, ': ${entity.path}');
          }
        } else if (entity is Directory) {
          try {
            final subdirInfo = analyze(entity.path);
            totalSize += subdirInfo.size;
            subdirectoryCount++;
            children.add(subdirInfo);
          } catch (e) {
            // 
            continue;
          }
        }
      }
      
      // 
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
  
  /// 
  Future<List<LargeFile>> findLargeFiles(
    String directoryPath,
    int minSize,
    {ProgressCallback? progressCallback}
  ) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception(': $directoryPath');
    }
    
    List<LargeFile> largeFiles = [];
    int totalFiles = 0;
    int processedFiles = 0;
    
    // 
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
    
    // 
    void search(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      
      for (var entity in entities) {
        if (entity is File) {
          try {
            final size = entity.lengthSync();
            if (size >= minSize) {
              largeFiles.add(LargeFile(
                path: entity.path,
                name: path.basename(entity.path),
                size: size,
                modifiedTime: entity.lastModifiedSync(),
              ));
            }
            processedFiles++;
            
            // 
            if (progressCallback != null) {
              progressCallback(processedFiles, totalFiles, ': ${entity.path}');
            }
          } catch (e) {
            // 
            continue;
          }
        } else if (entity is Directory) {
          try {
            search(entity.path);
          } catch (e) {
            // 
            continue;
          }
        }
      }
    }
    
    search(directoryPath);
    
    // 
    largeFiles.sort((a, b) => b.size.compareTo(a.size));
    
    return largeFiles;
  }
  
  /// 
  Future<List<DuplicateFileGroup>> findDuplicateFiles(
    String directoryPath,
    {ProgressCallback? progressCallback}
  ) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception(': $directoryPath');
    }
    
    // 
    List<LargeFile> allFiles = [];
    int totalFiles = 0;
    int processedFiles = 0;
    
    // 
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
    
    void searchFiles(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      
      for (var entity in entities) {
        if (entity is File) {
          try {
            final size = entity.lengthSync();
            allFiles.add(LargeFile(
              path: entity.path,
              name: path.basename(entity.path),
              size: size,
              modifiedTime: entity.lastModifiedSync(),
            ));
            processedFiles++;
            
            // 
            if (progressCallback != null) {
              progressCallback(processedFiles, totalFiles, ': ${entity.path}');
            }
          } catch (e) {
            // 
            continue;
          }
        } else if (entity is Directory) {
          try {
            searchFiles(entity.path);
          } catch (e) {
            // 
            continue;
          }
        }
      }
    }
    
    collectFiles(directoryPath);
    searchFiles(directoryPath);
    
    // 
    Map<int, List<LargeFile>> filesBySize = {};
    for (var file in allFiles) {
      if (file.size < 1024 * 1024) { // 1MB
        continue;
      }
      if (!filesBySize.containsKey(file.size)) {
        filesBySize[file.size] = [];
      }
      filesBySize[file.size]!.add(file);
    }
    
    // 
    List<DuplicateFileGroup> duplicateGroups = [];
    for (var entry in filesBySize.entries) {
      if (entry.value.length > 1) {
        duplicateGroups.add(DuplicateFileGroup(
          size: entry.key,
          hash: 'dummy-hash', // 
          files: entry.value,
        ));
      }
    }
    
    return duplicateGroups;
  }
  
  /// 
  Future<List<FileTypeDistribution>> analyzeFileTypes(
    String directoryPath,
    {ProgressCallback? progressCallback}
  ) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception(': $directoryPath');
    }
    
    // 
    Map<String, FileTypeCategory> extensionCategoryMap = {
      // 
      'txt': FileTypeCategory.document,
      'doc': FileTypeCategory.document,
      'docx': FileTypeCategory.document,
      'pdf': FileTypeCategory.document,
      'xls': FileTypeCategory.document,
      'xlsx': FileTypeCategory.document,
      'ppt': FileTypeCategory.document,
      'pptx': FileTypeCategory.document,
      'md': FileTypeCategory.document,
      
      // 
      'jpg': FileTypeCategory.image,
      'jpeg': FileTypeCategory.image,
      'png': FileTypeCategory.image,
      'gif': FileTypeCategory.image,
      'bmp': FileTypeCategory.image,
      'svg': FileTypeCategory.image,
      
      // 
      'mp4': FileTypeCategory.video,
      'avi': FileTypeCategory.video,
      'mov': FileTypeCategory.video,
      'wmv': FileTypeCategory.video,
      'flv': FileTypeCategory.video,
      
      // 
      'mp3': FileTypeCategory.audio,
      'wav': FileTypeCategory.audio,
      'flac': FileTypeCategory.audio,
      'aac': FileTypeCategory.audio,
      
      // 
      'zip': FileTypeCategory.archive,
      'rar': FileTypeCategory.archive,
      '7z': FileTypeCategory.archive,
      'tar': FileTypeCategory.archive,
      'gz': FileTypeCategory.archive,
      
      // 
      'exe': FileTypeCategory.executable,
      'dll': FileTypeCategory.executable,
      'sys': FileTypeCategory.system,
    };
    
    Map<String, int> extensionSizeMap = {};
    Map<String, int> extensionCountMap = {};
    int totalFiles = 0;
    int processedFiles = 0;
    
    // 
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
    
    void analyze(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      
      for (var entity in entities) {
        if (entity is File) {
          try {
            final size = entity.lengthSync();
            
            final extension = path.extension(entity.path).toLowerCase().replaceFirst('.', '');
            extensionSizeMap[extension] = (extensionSizeMap[extension] ?? 0) + size;
            extensionCountMap[extension] = (extensionCountMap[extension] ?? 0) + 1;
            
            processedFiles++;
            
            // 
            if (progressCallback != null) {
              progressCallback(processedFiles, totalFiles, ': ${entity.path}');
            }
          } catch (e) {
            // 
            continue;
          }
        } else if (entity is Directory) {
          try {
            analyze(entity.path);
          } catch (e) {
            // 
            continue;
          }
        }
      }
    }
    
    countFiles(directoryPath);
    analyze(directoryPath);
    
    // FileTypeDistribution
    List<FileTypeDistribution> distributions = [];
    for (var entry in extensionSizeMap.entries) {
      final extension = entry.key;
      final category = extensionCategoryMap[extension] ?? FileTypeCategory.other;
      
      distributions.add(FileTypeDistribution(
        extension: extension,
        description: _getExtensionDescription(extension),
        totalSize: entry.value,
        count: extensionCountMap[extension] ?? 0,
        category: category,
      ));
    }
    
    // 
    distributions.sort((a, b) => b.totalSize.compareTo(a.totalSize));
    
    return distributions;
  }
  
  /// 
  String _getExtensionDescription(String extension) {
    Map<String, String> descriptionMap = {
      'txt': '',
      'doc': 'Word',
      'docx': 'Word',
      'pdf': 'PDF',
      'xls': 'Excel',
      'xlsx': 'Excel',
      'ppt': 'PowerPoint',
      'pptx': 'PowerPoint',
      'md': 'Markdown',
      'jpg': 'JPEG',
      'jpeg': 'JPEG',
      'png': 'PNG',
      'gif': 'GIF',
      'bmp': 'BMP',
      'svg': 'SVG',
      'mp4': 'MP4',
      'avi': 'AVI',
      'mov': 'MOV',
      'mp3': 'MP3',
      'wav': 'WAV',
      'zip': 'ZIP',
      'rar': 'RAR',
      '7z': '7Z',
      'exe': '',
      'dll': '',
    };
    
    return descriptionMap[extension] ?? '';
  }
}