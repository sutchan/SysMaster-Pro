// 文件名:disk_analyzer_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-04
// 作者: Sut
// 描述: 磁盘分析服务锛岀敤浜庣洰褰曞垎鏋愩佸文件妫娴嬨侀噸澶嶆枃浠舵煡鎵惧拰文件类型分析
import 'dart:io';
import 'package:path/path.dart' as path;
import '../models/disk_info.dart';
// 磁盘分析操作鐨勮繘搴洖璋
typedef ProgressCallback = void Function(int current, int total, String status);
// 磁盘分析服务锛岀敤浜庡垎鏋愮鐩樹娇鐢儏鍐
// 实现浜嗗崟渚嬫寮忥, 鎻愪緵鐩綍分析銆佸文件妫娴嬨侀噸澶嶆枃浠舵煡鎵惧拰文件类型分析鍔熻兘
class DiskAnalyzerService {
  static final DiskAnalyzerService _instance = DiskAnalyzerService._internal();
  // 宸巶鏋勯犲嚱鏁帮, 返回鍗曚緥实例
  factory DiskAnalyzerService() {
    return _instance;
  }
  // 绉佹湁鏋勯犲嚱鏁
  DiskAnalyzerService._internal();
  // 分析鐩綍澶皬鍜岀粨鏋
  // [directoryPath] 瑕佸垎鏋愮殑鐩綍璺緞
  // [progressCallback] 杩涘害鍥炶皟函数
  Future<DirectorySizeInfo> analyzeDirectory(String directoryPath,
      {ProgressCallback progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception('鐩綍涓嶅瓨鍦 $directoryPath');
    }
    int totalFiles = 0;
    int processedFiles = 0;
    // 缁熻鎬绘枃浠舵暟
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
    // 閫掑綊分析鐩綍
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
          // 璋冪敤杩涘害鍥炶皟
          if (progressCallback != null) {
            progressCallback(
                processedFiles, totalFiles, '分析文件: ${entity.path}');
          }
        } else if (entity is Directory) {
          try {
            final subdirInfo = analyze(entity.path);
            totalSize += subdirInfo.size;
            subdirectoryCount++;
            children.add(subdirInfo);
          } catch (e) {
            // 蹇界暐鏃犳硶璁块棶鐨勭洰褰
            continue;
          }
        }
      }
      // 鎸夊灏忔帓搴忓瓙鐩綍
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
  // 鏌壘澶枃浠
  // [directoryPath] 瑕佹悳绱殑鐩綍璺緞
  // [minSize] 澶枃浠剁殑鏈灏忓灏忥紙瀛楄妭锛
  // [progressCallback] 杩涘害鍥炶皟函数
  Future<List<LargeFile>> findLargeFiles(String directoryPath, int minSize,
      {ProgressCallback progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception('鐩綍涓嶅瓨鍦 $directoryPath');
    }
    List<LargeFile> largeFiles = [];
    int totalFiles = 0;
    int processedFiles = 0;
    // 缁熻鎬绘枃浠舵暟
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
    // 閫掑綊鎼滅储澶枃浠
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
            // 璋冪敤杩涘害鍥炶皟
            if (progressCallback != null) {
              progressCallback(
                  processedFiles, totalFiles, '鎼滅储文件: ${entity.path}');
            }
          } catch (e) {
            // 蹇界暐鏃犳硶璁块棶鐨勬枃浠
            continue;
          }
        } else if (entity is Directory) {
          try {
            search(entity.path);
          } catch (e) {
            // 蹇界暐鏃犳硶璁块棶鐨勭洰褰
            continue;
          }
        }
      }
    }
    search(directoryPath);
    // 鎸夊灏忔帓搴忓文件
    largeFiles.sort((a, b) => b.size.compareTo(a.size));
    return largeFiles;
  }
  // 鏌壘閲嶅文件
  // [directoryPath] 瑕佹悳绱殑鐩綍璺緞
  // [progressCallback] 杩涘害鍥炶皟函数
  Future<List<DuplicateFileGroup>> findDuplicateFiles(String directoryPath,
      {ProgressCallback progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception('鐩綍涓嶅瓨鍦 $directoryPath');
    }
    // 鏀堕泦鎵鏈夋枃浠
    List<LargeFile> allFiles = [];
    int totalFiles = 0;
    int processedFiles = 0;
    // 缁熻鎬绘枃浠舵暟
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
    // 閫掑綊鎼滅储文件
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
            // 璋冪敤杩涘害鍥炶皟
            if (progressCallback != null) {
              progressCallback(
                  processedFiles, totalFiles, '鏀堕泦文件: ${entity.path}');
            }
          } catch (e) {
            // 蹇界暐鏃犳硶璁块棶鐨勬枃浠
            continue;
          }
        } else if (entity is Directory) {
          try {
            searchFiles(entity.path);
          } catch (e) {
            // 蹇界暐鏃犳硶璁块棶鐨勭洰褰
            continue;
          }
        }
      }
    }
    collectFiles(directoryPath);
    searchFiles(directoryPath);
    // 鎸夊灏忓垎缁勬枃浠
    Map<int, List<LargeFile>> filesBySize = {};
    for (var file in allFiles) {
      if (file.size < 1024 * 1024) {
        // 蹇界暐灏忎簬1MB鐨勬枃浠
        continue;
      }
      if (!filesBySize.containsKey(file.size)) {
        filesBySize[file.size] = [];
      }
      filesBySize[file.size]!.add(file);
    }
    // 生成閲嶅文件缁
    List<DuplicateFileGroup> duplicateGroups = [];
    for (var entry in filesBySize.entries) {
      if (entry.value.length > 1) {
        duplicateGroups.add(DuplicateFileGroup(
          size: entry.key,
          hash: 'dummy-hash', // 鍚庣画灏嗗疄鐜扮湡瀹炴枃浠跺搱甯岃绠
          files: entry.value,
        ));
      }
    }
    return duplicateGroups;
  }
  // 分析文件类型鍒嗗竷
  // [directoryPath] 瑕佸垎鏋愮殑鐩綍璺緞
  // [progressCallback] 杩涘害鍥炶皟函数
  Future<List<FileTypeDistribution>> analyzeFileTypes(String directoryPath,
      {ProgressCallback progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw Exception('鐩綍涓嶅瓨鍦 $directoryPath');
    }
    // 文件鎵睍鍚嶅埌类型绫诲埆鐨勬槧灏
    Map<String, FileTypeCategory> extensionCategoryMap = {
      // 鏂囨类型
      'txt': FileTypeCategory.document,
      'doc': FileTypeCategory.document,
      'docx': FileTypeCategory.document,
      'pdf': FileTypeCategory.document,
      'xls': FileTypeCategory.document,
      'xlsx': FileTypeCategory.document,
      'ppt': FileTypeCategory.document,
      'pptx': FileTypeCategory.document,
      'md': FileTypeCategory.document,
      // 鍥剧墖类型
      'jpg': FileTypeCategory.image,
      'jpeg': FileTypeCategory.image,
      'png': FileTypeCategory.image,
      'gif': FileTypeCategory.image,
      'bmp': FileTypeCategory.image,
      'svg': FileTypeCategory.image,
      // 瑙嗛类型
      'mp4': FileTypeCategory.video,
      'avi': FileTypeCategory.video,
      'mov': FileTypeCategory.video,
      'wmv': FileTypeCategory.video,
      'flv': FileTypeCategory.video,
      // 闊抽类型
      'mp3': FileTypeCategory.audio,
      'wav': FileTypeCategory.audio,
      'flac': FileTypeCategory.audio,
      'aac': FileTypeCategory.audio,
      // 鍘嬬缉鍖呯被鍨
      'zip': FileTypeCategory.archive,
      'rar': FileTypeCategory.archive,
      '7z': FileTypeCategory.archive,
      'tar': FileTypeCategory.archive,
      'gz': FileTypeCategory.archive,
      // 鍙墽琛屾枃浠剁被鍨
      'exe': FileTypeCategory.executable,
      'dll': FileTypeCategory.executable,
      'sys': FileTypeCategory.system,
    };
    Map<String, int> extensionSizeMap = {};
    Map<String, int> extensionCountMap = {};
    int totalFiles = 0;
    int processedFiles = 0;
    // 缁熻鎬绘枃浠舵暟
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
    // 閫掑綊分析文件类型
    void analyze(String dirPath) {
      final dir = Directory(dirPath);
      final entities = dir.listSync(recursive: false, followLinks: false);
      for (var entity in entities) {
        if (entity is File) {
          try {
            final size = entity.lengthSync();
            final extension =
                path.extension(entity.path).toLowerCase().replaceFirst('.', '');
            extensionSizeMap[extension] =
                (extensionSizeMap[extension]  0) + size;
            extensionCountMap[extension] =
                (extensionCountMap[extension]  0) + 1;
            processedFiles++;
            // 璋冪敤杩涘害鍥炶皟
            if (progressCallback != null) {
              progressCallback(
                  processedFiles, totalFiles, '分析文件: ${entity.path}');
            }
          } catch (e) {
            // 蹇界暐鏃犳硶璁块棶鐨勬枃浠
            continue;
          }
        } else if (entity is Directory) {
          try {
            analyze(entity.path);
          } catch (e) {
            // 蹇界暐鏃犳硶璁块棶鐨勭洰褰
            continue;
          }
        }
      }
    }
    countFiles(directoryPath);
    analyze(directoryPath);
    // 生成文件类型鍒嗗竷鍒楄
    List<FileTypeDistribution> distributions = [];
    for (var entry in extensionSizeMap.entries) {
      final extension = entry.key;
      final category =
          extensionCategoryMap[extension]  FileTypeCategory.other;
      distributions.add(FileTypeDistribution(
        extension: extension,
        description: _getExtensionDescription(extension),
        totalSize: entry.value,
        count: extensionCountMap[extension]  0,
        category: category,
      ));
    }
    // 鎸夊灏忔帓搴忔枃浠剁被鍨嬪垎甯
    distributions.sort((a, b) => b.totalSize.compareTo(a.totalSize));
    return distributions;
  }
  // 鑾峰彇文件鎵睍鍚嶇殑描述
  // [extension] 文件鎵睍
  String _getExtensionDescription(String extension) {
    Map<String, String> descriptionMap = {
      'txt': '鏂囨湰文件',
      'doc': 'Word鏂囨',
      'docx': 'Word鏂囨',
      'pdf': 'PDF鏂囨',
      'xls': 'Excel琛牸',
      'xlsx': 'Excel琛牸',
      'ppt': 'PowerPoint婕旂鏂囩',
      'pptx': 'PowerPoint婕旂鏂囩',
      'md': 'Markdown文件',
      'jpg': 'JPEG鍥剧墖',
      'jpeg': 'JPEG鍥剧墖',
      'png': 'PNG鍥剧墖',
      'gif': 'GIF鍥剧墖',
      'bmp': 'BMP鍥剧墖',
      'svg': 'SVG鍥剧墖',
      'mp4': 'MP4瑙嗛',
      'avi': 'AVI瑙嗛',
      'mov': 'MOV瑙嗛',
      'mp3': 'MP3闊抽',
      'wav': 'WAV闊抽',
      'zip': 'ZIP鍘嬬缉鍖,
      'rar': 'RAR鍘嬬缉鍖,
      '7z': '7Z鍘嬬缉鍖,
      'exe': '鍙墽琛屾枃浠,
      'dll': '鍔侀摼鎺簱',
    };
    return descriptionMap[extension]  '鏈煡文件类型';
  }
}
