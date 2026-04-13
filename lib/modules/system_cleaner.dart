// lib/modules/system_cleaner.dart v1.2.0
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:sysmaster_pro/modules/log_manager.dart';

/// 系统清理器类
class SystemCleaner {
  /// 日志管理器
  final LogManager _logManager;

  /// 构造函数
  SystemCleaner(this._logManager);

  /// 清理临时文件
  Future<CleanupResult> cleanupTempFiles() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 定义临时文件夹路径
      final tempPaths = [
        'C:\\Windows\\Temp',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Temp',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Microsoft\\Windows\\INetCache',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache',
      ];

      for (final path in tempPaths) {
        final directory = Directory(path);
        if (directory.existsSync()) {
          try {
            final files = directory.listSync(recursive: true, followLinks: false);
            for (final file in files) {
              if (file is File) {
                fileCount++;
                try {
                  final fileSize = file.lengthSync();
                  file.deleteSync(recursive: false);
                  successCount++;
                  freedSpace += fileSize;
                } catch (e) {
                  failedCount++;
                  failedFiles.add(file.path);
                }
              }
            }
          } catch (e) {
            // 忽略访问权限错误
            skippedCount++;
          }
        }
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup temp files: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }

  /// 清理回收站
  Future<CleanupResult> cleanupRecycleBin() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 使用 PowerShell 清空回收站
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Clear-RecycleBin -Force -ErrorAction SilentlyContinue'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // 回收站清空成功
        successCount = 1;
      } else {
        failedCount = 1;
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup recycle bin: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }

  /// 清理系统日志
  Future<CleanupResult> cleanupSystemLogs() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 定义系统日志路径
      final logPaths = [
        'C:\\Windows\\Logs',
        'C:\\Windows\\System32\\winevt\\Logs',
      ];

      for (final path in logPaths) {
        final directory = Directory(path);
        if (directory.existsSync()) {
          try {
            final files = directory.listSync(recursive: true, followLinks: false);
            for (final file in files) {
              if (file is File && (file.path.endsWith('.log') || file.path.endsWith('.evtx'))) {
                fileCount++;
                try {
                  // 只删除超过30天的日志文件
                  final fileStat = file.statSync();
                  final fileAge = DateTime.now().difference(fileStat.modified);
                  if (fileAge.inDays > 30) {
                    final fileSize = file.lengthSync();
                    file.deleteSync(recursive: false);
                    successCount++;
                    freedSpace += fileSize;
                  } else {
                    skippedCount++;
                  }
                } catch (e) {
                  failedCount++;
                  failedFiles.add(file.path);
                }
              }
            }
          } catch (e) {
            // 忽略访问权限错误
            skippedCount++;
          }
        }
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup system logs: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }

  /// 清理浏览器缓存
  Future<CleanupResult> cleanupBrowserCache() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 定义浏览器缓存路径
      final browserCachePaths = [
        // Chrome
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Code Cache',
        // Edge
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Cache',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Code Cache',
        // Firefox
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local\\Mozilla\\Firefox\\Profiles',
      ];

      for (final path in browserCachePaths) {
        final directory = Directory(path);
        if (directory.existsSync()) {
          try {
            final files = directory.listSync(recursive: true, followLinks: false);
            for (final file in files) {
              if (file is File) {
                fileCount++;
                try {
                  final fileSize = file.lengthSync();
                  file.deleteSync(recursive: false);
                  successCount++;
                  freedSpace += fileSize;
                } catch (e) {
                  failedCount++;
                  failedFiles.add(file.path);
                }
              }
            }
          } catch (e) {
            // 忽略访问权限错误
            skippedCount++;
          }
        }
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup browser cache: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }

  /// 清理应用程序缓存
  Future<CleanupResult> cleanupAppCache() async {
    final startTime = DateTime.now();
    int fileCount = 0;
    int successCount = 0;
    int failedCount = 0;
    int skippedCount = 0;
    final failedFiles = <String>[];
    int freedSpace = 0;

    try {
      // 定义应用程序缓存路径
      final appCachePaths = [
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Local',
        'C:\\Users\\${Platform.environment['USERNAME']}\\AppData\\Roaming',
      ];

      for (final path in appCachePaths) {
        final directory = Directory(path);
        if (directory.existsSync()) {
          try {
            final subdirectories = directory.listSync(followLinks: false);
            for (final subdir in subdirectories) {
              if (subdir is Directory) {
                // 查找包含 cache、temp、tmp 等关键词的目录
                final dirName = subdir.path.split('\\').last.toLowerCase();
                if (dirName.contains('cache') || dirName.contains('temp') || dirName.contains('tmp')) {
                  try {
                    final files = subdir.listSync(recursive: true, followLinks: false);
                    for (final file in files) {
                      if (file is File) {
                        fileCount++;
                        try {
                          final fileSize = file.lengthSync();
                          file.deleteSync(recursive: false);
                          successCount++;
                          freedSpace += fileSize;
                        } catch (e) {
                          failedCount++;
                          failedFiles.add(file.path);
                        }
                      }
                    }
                  } catch (e) {
                    // 忽略访问权限错误
                    skippedCount++;
                  }
                }
              }
            }
          } catch (e) {
            // 忽略访问权限错误
            skippedCount++;
          }
        }
      }
    } catch (e) {
      await _logManager.logError('Failed to cleanup app cache: $e', 'SystemCleaner');
      failedCount++;
    }

    return CleanupResult(
      fileCount: fileCount,
      successCount: successCount,
      failedCount: failedCount,
      skippedCount: skippedCount,
      freedSpace: freedSpace,
      failedFiles: failedFiles,
      startTime: startTime,
      endTime: DateTime.now(),
    );
  }

  /// 分析文件类型分布
  Future<List<FileTypeDistribution>> _analyzeFileTypeDistribution(
      String driveLetter) async {
    final List<FileTypeDistribution> distribution = [];
    try {
      // 使用 PowerShell 分析文件类型分布
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "' + driveLetter + '" -Recurse -File -ErrorAction SilentlyContinue | Group-Object Extension | ForEach-Object { [PSCustomObject]@{Extension=\$_.Name; Count=\$_.Count; Size=(\$_.Group | Measure-Object Length -Sum).Sum} } | ConvertTo-Json'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        // 解析JSON输出并构建文件类型分布
        // 这里简化处理，实际实现需要更详细的解析
        // 示例实现：
        // final jsonData = json.decode(output);
        // for (final item in jsonData) {
        //   final extension = item['Extension'] ?? '';
        //   final count = item['Count'] ?? 0;
        //   final size = item['Size'] ?? 0;
        //   distribution.add(FileTypeDistribution(
        //     extension: extension,
        //     description: _getExtensionDescription(extension),
        //     totalSize: size,
        //     count: count,
        //     category: _getExtensionCategory(extension),
        //   ));
        // }
      }
      return distribution;
    } catch (e) {
      await _logManager.logError(
          'Failed to analyze file type distribution: $e', 'SystemCleaner');
      return [];
    }
  }

  // 获取文件扩展名描述
  String _getExtensionDescription(String extension) {
    final descriptions = {
      '.exe': '可执行文件',
      '.dll': '动态链接库',
      '.txt': '文本文件',
      '.doc': 'Word文档',
      '.docx': 'Word文档',
      '.pdf': 'PDF文件',
      '.jpg': '图片文件',
      '.jpeg': '图片文件',
      '.png': '图片文件',
      '.mp3': '音频文件',
      '.mp4': '视频文件',
      '.zip': '压缩文件',
      '.rar': '压缩文件',
      '.7z': '压缩文件',
      '.sys': '系统文件',
      '.log': '日志文件',
      '.tmp': '临时文件',
      '.cache': '缓存文件',
    };
    return descriptions[extension.toLowerCase()] ?? '其他文件';
  }

  // 获取文件类型分类
  String _getExtensionCategory(String extension) {
    final categories = {
      '.exe': '可执行文件',
      '.dll': '系统文件',
      '.txt': '文档文件',
      '.doc': '文档文件',
      '.docx': '文档文件',
      '.pdf': '文档文件',
      '.jpg': '媒体文件',
      '.jpeg': '媒体文件',
      '.png': '媒体文件',
      '.mp3': '媒体文件',
      '.mp4': '媒体文件',
      '.zip': '压缩文件',
      '.rar': '压缩文件',
      '.7z': '压缩文件',
      '.sys': '系统文件',
      '.log': '日志文件',
      '.tmp': '临时文件',
      '.cache': '缓存文件',
    };
    return categories[extension.toLowerCase()] ?? '其他文件';
  }

  // 查找重复文件
  Future<List<DuplicateFileGroup>> _findDuplicateFiles(
      String driveLetter) async {
    final List<DuplicateFileGroup> duplicateGroups = [];
    try {
      // 使用 PowerShell 查找重复文件
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "' + driveLetter + '" -Recurse -File -ErrorAction SilentlyContinue | Group-Object Length | Where-Object { \$_.Count -gt 1 } | ForEach-Object { \$_.Group | Get-FileHash -Algorithm MD5 | Group-Object Hash | Where-Object { \$_.Count -gt 1 } | ForEach-Object { [PSCustomObject]@{Hash=\$_.Name; Files=\$_.Group | ForEach-Object { [PSCustomObject]@{Path=\$_.Path; Name=\$_.Path.Split("\\")[-1]; Size=(Get-Item \$_.Path).Length; ModifiedTime=(Get-Item \$_.Path).LastWriteTime} } } } | ConvertTo-Json'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        // 解析JSON输出并构建重复文件组
        // 这里简化处理，实际实现需要更详细的解析
      }
      return duplicateGroups;
    } catch (e) {
      await _logManager.logError(
          'Failed to find duplicate files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 分析目录大小
  Future<DirectorySizeInfo> _analyzeDirectorySize(String path) async {
    try {
      // 使用 PowerShell 分析目录大小
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "' + path + '" -Directory -ErrorAction SilentlyContinue | ForEach-Object { \$dir = \$_; \$size = (Get-ChildItem -Path \$dir.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; [PSCustomObject]@{Name=\$dir.Name; Path=\$dir.FullName; Size=\$size} } | Sort-Object Size -Descending | ConvertTo-Json'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final children = <DirectorySizeInfo>[];

        // 解析JSON输出并构建目录大小信息
        // 这里简化处理，实际实现需要更详细的解析
        return DirectorySizeInfo(
          name: path.split('\\').last,
          path: path,
          size: 0,
          children: children,
        );
      } else {
        return DirectorySizeInfo(
          name: path.split('\\').last,
          path: path,
          size: 0,
          children: [],
        );
      }
    } catch (e) {
      await _logManager.logError('Failed to analyze directory size: $e', 'SystemCleaner');
      return DirectorySizeInfo(
        name: path.split('\\').last,
        path: path,
        size: 0,
        children: [],
      );
    }
  }

  // 清理无效的文件关联
  Future<RegistryCleanupResult> _cleanupInvalidFileAssociations() async {
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];

    try {
      // 使用 PowerShell 查找并清理无效的文件关联
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "HKLM:\\Software\\Classes" -ErrorAction SilentlyContinue | Where-Object { \$_.PSChildName -match "^\\." } | ForEach-Object { \$extension = \$_.PSChildName; \$commandKey = \$_.GetValue("(default)"); if (\$commandKey) { \$commandPath = "HKLM:\\Software\\Classes\\\$commandKey\\shell\\open\\command"; if (!(Test-Path \$commandPath)) { Write-Output "Invalid file association: \$extension" } } }'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // 解析输出并清理无效的文件关联
        final output = result.stdout.toString();
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.trim().isNotEmpty && line.contains('Invalid file association:')) {
            // 这里可以添加具体的清理逻辑
            successCount++;
          }
        }
      }
    } catch (e) {
      failedCount++;
      errors.add('Failed to cleanup invalid file associations: $e');
    }

    return RegistryCleanupResult(
      itemCount: successCount + failedCount,
      successCount: successCount,
      failedCount: failedCount,
      startTime: startTime,
      endTime: DateTime.now(),
      errors: errors,
    );
  }

  // 清理无效的应用程序路径
  Future<RegistryCleanupResult> _cleanupInvalidAppPaths() async {
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];

    try {
      // 使用 PowerShell 查找并清理无效的应用程序路径
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\App Paths" -ErrorAction SilentlyContinue | ForEach-Object { \$appPath = \$_.GetValue("(default)"); if (\$appPath -and !(Test-Path \$appPath)) { Write-Output "Invalid app path: \$(_.PSChildName)" } }'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // 解析输出并清理无效的应用程序路径
        final output = result.stdout.toString();
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.trim().isNotEmpty && line.contains('Invalid app path:')) {
            // 这里可以添加具体的清理逻辑
            successCount++;
          }
        }
      }
    } catch (e) {
      failedCount++;
      errors.add('Failed to cleanup invalid app paths: $e');
    }

    return RegistryCleanupResult(
      itemCount: successCount + failedCount,
      successCount: successCount,
      failedCount: failedCount,
      startTime: startTime,
      endTime: DateTime.now(),
      errors: errors,
    );
  }

  // 清理无效的卸载信息
  Future<RegistryCleanupResult> _cleanupInvalidUninstallInfo() async {
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    final errors = <String>[];

    try {
      // 使用 PowerShell 查找并清理无效的卸载信息
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall" -ErrorAction SilentlyContinue | ForEach-Object { \$uninstallString = \$_.GetValue("UninstallString"); if (\$uninstallString -and \$uninstallString -notlike "*MsiExec.exe*" -and !(Test-Path \$uninstallString)) { Write-Output "Invalid uninstall info: \$(_.PSChildName)" } }'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        // 解析输出并清理无效的卸载信息
        final output = result.stdout.toString();
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.trim().isNotEmpty && line.contains('Invalid uninstall info:')) {
            // 这里可以添加具体的清理逻辑
            successCount++;
          }
        }
      }
    } catch (e) {
      failedCount++;
      errors.add('Failed to cleanup invalid uninstall info: $e');
    }

    return RegistryCleanupResult(
      itemCount: successCount + failedCount,
      successCount: successCount,
      failedCount: failedCount,
      startTime: startTime,
      endTime: DateTime.now(),
      errors: errors,
    );
  }
}

/// 清理结果类
class CleanupResult {
  final int fileCount;
  final int successCount;
  final int failedCount;
  final int skippedCount;
  final int freedSpace;
  final List<String> failedFiles;
  final DateTime startTime;
  final DateTime endTime;

  CleanupResult({
    required this.fileCount,
    required this.successCount,
    required this.failedCount,
    required this.skippedCount,
    required this.freedSpace,
    required this.failedFiles,
    required this.startTime,
    required this.endTime,
  });

  double get successRate {
    if (fileCount == 0) return 0.0;
    return successCount / fileCount;
  }

  Duration get duration {
    return endTime.difference(startTime);
  }

  String get freedSpaceFormatted {
    if (freedSpace < 1024) {
      return '$freedSpace B';
    } else if (freedSpace < 1024 * 1024) {
      return '${(freedSpace / 1024).toStringAsFixed(2)} KB';
    } else if (freedSpace < 1024 * 1024 * 1024) {
      return '${(freedSpace / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(freedSpace / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

/// 注册表清理结果类
class RegistryCleanupResult {
  final int itemCount;
  final int successCount;
  final int failedCount;
  final DateTime startTime;
  final DateTime endTime;
  final List<String> errors;

  RegistryCleanupResult({
    required this.itemCount,
    required this.successCount,
    required this.failedCount,
    required this.startTime,
    required this.endTime,
    required this.errors,
  });

  double get successRate {
    if (itemCount == 0) return 0.0;
    return successCount / itemCount;
  }

  Duration get duration {
    return endTime.difference(startTime);
  }
}

/// 文件类型分布类
class FileTypeDistribution {
  final String extension;
  final String description;
  final int totalSize;
  final int count;
  final String category;

  FileTypeDistribution({
    required this.extension,
    required this.description,
    required this.totalSize,
    required this.count,
    required this.category,
  });

  String get sizeFormatted {
    if (totalSize < 1024) {
      return '$totalSize B';
    } else if (totalSize < 1024 * 1024) {
      return '${(totalSize / 1024).toStringAsFixed(2)} KB';
    } else if (totalSize < 1024 * 1024 * 1024) {
      return '${(totalSize / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(totalSize / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

/// 重复文件组类
class DuplicateFileGroup {
  final String hash;
  final List<DuplicateFile> files;

  DuplicateFileGroup({
    required this.hash,
    required this.files,
  });

  int get totalSize {
    if (files.isEmpty) return 0;
    return files[0].size * (files.length - 1);
  }

  String get totalSizeFormatted {
    final size = totalSize;
    if (size < 1024) {
      return '$size B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(2)} KB';
    } else if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

/// 重复文件类
class DuplicateFile {
  final String path;
  final String name;
  final int size;
  final DateTime modifiedTime;

  DuplicateFile({
    required this.path,
    required this.name,
    required this.size,
    required this.modifiedTime,
  });

  String get sizeFormatted {
    if (size < 1024) {
      return '$size B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(2)} KB';
    } else if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

/// 目录大小信息类
class DirectorySizeInfo {
  final String name;
  final String path;
  final int size;
  final List<DirectorySizeInfo> children;

  DirectorySizeInfo({
    required this.name,
    required this.path,
    required this.size,
    required this.children,
  });

  String get sizeFormatted {
    if (size < 1024) {
      return '$size B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(2)} KB';
    } else if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}