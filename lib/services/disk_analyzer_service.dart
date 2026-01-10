// 鏂囦欢鍚? disk_analyzer_service.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 18:37
// 浣滆€? Sut
// 鎻忚堪: 纾佺洏鍒嗘瀽鏈嶅姟锛岀敤浜庣洰褰曞垎鏋愩€佹枃浠舵壂鎻忋€侀噸澶嶆枃浠舵煡鎵惧拰鏂囦欢绫诲瀷鍒嗘瀽
import 'dart:io';
import 'package:path/path.dart' as path;
import '../models/disk_info.dart';
import '../utils/custom_error.dart';

// 纾佺洏鍒嗘瀽鎿嶄綔鐨勮繘搴﹀洖璋?
typedef ProgressCallback = void Function(int current, int total, String status);

// 纾佺洏鍒嗘瀽鏈嶅姟锛岀敤浜庡垎鏋愮鐩樹娇鐢ㄦ儏鍐?
// 瀹炵幇浜嗗崟渚嬫ā寮忥紝鎻愪緵鐩綍鍒嗘瀽銆佹枃浠舵壂鎻忋€侀噸澶嶆枃浠舵煡鎵惧拰鏂囦欢绫诲瀷鍒嗘瀽鍔熻兘
class DiskAnalyzerService {
  static final DiskAnalyzerService _instance = DiskAnalyzerService._internal();
  // 宸ュ巶鏋勯€犲嚱鏁帮紝杩斿洖鍗曚緥瀹炰緥
  factory DiskAnalyzerService() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  DiskAnalyzerService._internal();
  // 鍒嗘瀽鐩綍澶у皬鍜岀粨鏋?
  // [directoryPath] 瑕佸垎鏋愮殑鐩綍璺緞
  // [progressCallback] 杩涘害鍥炶皟鍑芥暟
  Future<DirectorySizeInfo> analyzeDirectory(String directoryPath,
      {ProgressCallback? progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '鐩綍涓嶅瓨鍦?,',
        details: directoryPath,
        location: 'DiskAnalyzerService.analyzeDirectory',
        solution: '璇锋鏌ョ洰褰曡矾寰勬槸鍚︽纭垨鏂囦欢绯荤粺鏉冮檺',
      );
    }
    int totalFiles = 0;
    int processedFiles = 0;
    // 缁熻鎬绘枃浠舵暟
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
    // 閫掑綊鍒嗘瀽鐩綍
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
          progressCallback?.call(
              processedFiles, totalFiles, '鍒嗘瀽鏂囦欢: ${entity.path}');
        } else if (entity is Directory) {
          try {
            final subdirInfo = analyze(entity.path);
            totalSize += subdirInfo.size;
            subdirectoryCount++;
            children.add(subdirInfo);
          } catch (e) {
            // 璺宠繃鏃犳硶璁块棶鐨勭洰褰?
            continue;
          }
        }
      }
      // 鎸夊ぇ灏忔帓搴忓瓙鐩綍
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

  // 鏌ユ壘澶ф枃浠?
  // [directoryPath] 瑕佹壂鎻忕殑鐩綍璺緞
  // [minSize] 澶ф枃浠剁殑鏈€灏忓ぇ灏忥紙瀛楄妭锛?
  // [progressCallback] 杩涘害鍥炶皟鍑芥暟
  Future<List<LargeFile>> findLargeFiles(String directoryPath, int minSize,
      {ProgressCallback? progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '鐩綍涓嶅瓨鍦?,',
        details: directoryPath,
        location: 'DiskAnalyzerService.findLargeFiles',
        solution: '璇锋鏌ョ洰褰曡矾寰勬槸鍚︽纭垨鏂囦欢绯荤粺鏉冮檺',
      );
    }
    List<LargeFile> largeFiles = [];
    int totalFiles = 0;
    int processedFiles = 0;
    // 缁熻鎬绘枃浠舵暟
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
    // 閫掑綊鎼滅储澶ф枃浠?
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
            progressCallback?.call(
                processedFiles, totalFiles, '鎼滅储鏂囦欢: ${entity.path}');
          } catch (e) {
            // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
            continue;
          }
        } else if (entity is Directory) {
          try {
            search(entity.path);
          } catch (e) {
            // 璺宠繃鏃犳硶璁块棶鐨勭洰褰?
            continue;
          }
        }
      }
    }

    search(directoryPath);
    // 鎸夊ぇ灏忔帓搴忔枃浠?
    largeFiles.sort((a, b) => b.size.compareTo(a.size));
    return largeFiles;
  }

  // 鏌ユ壘閲嶅鏂囦欢
  // [directoryPath] 瑕佹壂鎻忕殑鐩綍璺緞
  // [progressCallback] 杩涘害鍥炶皟鍑芥暟
  Future<List<DuplicateFileGroup>> findDuplicateFiles(String directoryPath,
      {ProgressCallback? progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '鐩綍涓嶅瓨鍦?,',
        details: directoryPath,
        location: 'DiskAnalyzerService.findDuplicateFiles',
        solution: '璇锋鏌ョ洰褰曡矾寰勬槸鍚︽纭垨鏂囦欢绯荤粺鏉冮檺',
      );
    }
    // 鏀堕泦鎵€鏈夋枃浠?
    List<LargeFile> allFiles = [];
    int totalFiles = 0;
    int processedFiles = 0;
    // 缁熻鎬绘枃浠舵暟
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

    // 閫掑綊鎼滅储鏂囦欢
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
            progressCallback?.call(
                processedFiles, totalFiles, '鏀堕泦鏂囦欢: ${entity.path}');
          } catch (e) {
            // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
            continue;
          }
        } else if (entity is Directory) {
          try {
            searchFiles(entity.path);
          } catch (e) {
            // 璺宠繃鏃犳硶璁块棶鐨勭洰褰?
            continue;
          }
        }
      }
    }

    collectFiles(directoryPath);
    searchFiles(directoryPath);
    // 鎸夊ぇ灏忓垎缁勬枃浠?
    Map<int, List<LargeFile>> filesBySize = {};
    for (var file in allFiles) {
      if (file.size < 1024 * 1024) {
        // 璺宠繃灏忎簬1MB鐨勬枃浠?
        continue;
      }
      if (!filesBySize.containsKey(file.size)) {
        filesBySize[file.size] = [];
      }
      filesBySize[file.size]!.add(file);
    }
    // 鐢熸垚閲嶅鏂囦欢缁?
    List<DuplicateFileGroup> duplicateGroups = [];
    for (var entry in filesBySize.entries) {
      if (entry.value.length > 1) {
        duplicateGroups.add(DuplicateFileGroup(
          size: entry.key,
          hash: 'dummy-hash', // 鍚庣画灏嗗疄鐜扮湡瀹炴枃浠跺搱甯岃绠?
          files: entry.value,
        ));
      }
    }
    return duplicateGroups;
  }

  // 鍒嗘瀽鏂囦欢绫诲瀷鍒嗗竷
  // [directoryPath] 瑕佸垎鏋愮殑鐩綍璺緞
  // [progressCallback] 杩涘害鍥炶皟鍑芥暟
  Future<List<FileTypeDistribution>> analyzeFileTypes(String directoryPath,
      {ProgressCallback? progressCallback}) async {
    final directory = Directory(directoryPath);
    if (!directory.existsSync()) {
      throw CustomError(
        type: ErrorType.fileOperation,
        message: '鐩綍涓嶅瓨鍦?,',
        details: directoryPath,
        location: 'DiskAnalyzerService.analyzeFileTypes',
        solution: '璇锋鏌ョ洰褰曡矾寰勬槸鍚︽纭垨鏂囦欢绯荤粺鏉冮檺',
      );
    }
    // 鏂囦欢鎵╁睍鍚嶅埌绫诲瀷鍒嗙被鐨勬槧灏?
    Map<String, FileTypeCategory> extensionCategoryMap = {
      // 鏂囨。绫诲瀷
      'txt': FileTypeCategory.document,
      'doc': FileTypeCategory.document,
      'docx': FileTypeCategory.document,
      'pdf': FileTypeCategory.document,
      'xls': FileTypeCategory.document,
      'xlsx': FileTypeCategory.document,
      'ppt': FileTypeCategory.document,
      'pptx': FileTypeCategory.document,
      'md': FileTypeCategory.document,
      // 鍥剧墖绫诲瀷
      'jpg': FileTypeCategory.image,
      'jpeg': FileTypeCategory.image,
      'png': FileTypeCategory.image,
      'gif': FileTypeCategory.image,
      'bmp': FileTypeCategory.image,
      'svg': FileTypeCategory.image,
      // 瑙嗛绫诲瀷
      'mp4': FileTypeCategory.video,
      'avi': FileTypeCategory.video,
      'mov': FileTypeCategory.video,
      'wmv': FileTypeCategory.video,
      'flv': FileTypeCategory.video,
      // 闊抽绫诲瀷
      'mp3': FileTypeCategory.audio,
      'wav': FileTypeCategory.audio,
      'flac': FileTypeCategory.audio,
      'aac': FileTypeCategory.audio,
      // 鍘嬬缉鍖呯被鍨?
      'zip': FileTypeCategory.archive,
      'rar': FileTypeCategory.archive,
      '7z': FileTypeCategory.archive,
      'tar': FileTypeCategory.archive,
      'gz': FileTypeCategory.archive,
      // 鍙墽琛屾枃浠剁被鍨?
      'exe': FileTypeCategory.executable,
      'dll': FileTypeCategory.executable,
      'sys': FileTypeCategory.system,
    };
    Map<String, int> extensionSizeMap = {};
    Map<String, int> extensionCountMap = {};
    int totalFiles = 0;
    int processedFiles = 0;
    // 缁熻鎬绘枃浠舵暟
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

    // 閫掑綊鍒嗘瀽鏂囦欢绫诲瀷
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
                (extensionSizeMap[extension] ?? 0) + size;
            extensionCountMap[extension] =
                (extensionCountMap[extension] ?? 0) + 1;
            processedFiles++;
            // 璋冪敤杩涘害鍥炶皟
            progressCallback?.call(
                processedFiles, totalFiles, '鍒嗘瀽鏂囦欢: ${entity.path}');
          } catch (e) {
            // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
            continue;
          }
        } else if (entity is Directory) {
          try {
            analyze(entity.path);
          } catch (e) {
            // 璺宠繃鏃犳硶璁块棶鐨勭洰褰?
            continue;
          }
        }
      }
    }

    countFiles(directoryPath);
    analyze(directoryPath);
    // 鐢熸垚鏂囦欢绫诲瀷鍒嗗竷缁撴灉
    List<FileTypeDistribution> distributions = [];
    for (var entry in extensionSizeMap.entries) {
      final extension = entry.key;
      final category =
          extensionCategoryMap[extension] ?? FileTypeCategory.other;
      distributions.add(FileTypeDistribution(
        extension: extension,
        description: _getExtensionDescription(extension),
        totalSize: entry.value,
        count: extensionCountMap[extension] ?? 0,
        category: category,
      ));
    }
    // 鎸夊ぇ灏忔帓搴忔枃浠剁被鍨嬪垎甯?
    distributions.sort((a, b) => b.totalSize.compareTo(a.totalSize));
    return distributions;
  }

  // 鑾峰彇鏂囦欢鎵╁睍鍚嶇殑鎻忚堪
  // [extension] 鏂囦欢鎵╁睍鍚?
  String _getExtensionDescription(String extension) {
    Map<String, String> descriptionMap = {
      'txt': '鏂囨湰鏂囦欢',
      'doc': 'Word鏂囨。',
      'docx': 'Word鏂囨。',
      'pdf': 'PDF鏂囨。',
      'xls': 'Excel琛ㄦ牸',
      'xlsx': 'Excel琛ㄦ牸',
      'ppt': 'PowerPoint婕旂ず鏂囩',
      'pptx': 'PowerPoint婕旂ず鏂囩',
      'md': 'Markdown鏂囦欢',
      'jpg': 'JPEG鍥剧墖',
      'jpeg': 'JPEG鍥剧墖',
      'png': 'PNG鍥剧墖',
      'gif': 'GIF鍥剧墖',
      'bmp': 'BMP鍥剧墖',
      'svg': 'SVG鍥剧墖',
      'mp4': 'MP4瑙嗛',
      'avi': 'AVI瑙嗛',
      'mov': 'MOV瑙嗛',
      'mp3': 'MP3闊抽',
      'wav': 'WAV闊抽',
      'zip': 'ZIP鍘嬬缉鍖?,',
      'rar': 'RAR鍘嬬缉鍖?,',
      '7z': '7Z鍘嬬缉鍖?,',
      'exe': '鍙墽琛屾枃浠?,',
      'dll': '鍔ㄦ€侀摼鎺ュ簱鏂囦欢',
    };
    return descriptionMap[extension] ?? '鏈煡鏂囦欢绫诲瀷';
  }
}

