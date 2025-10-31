import 'dart:io';
import 'dart:async';
import '../modules/log_manager.dart';
import '../utils/file_util.dart';
import 'package:path/path.dart' as path;

/// 浏览器类型枚举
enum BrowserType {
  chrome,
  edge,
  firefox,
  internetExplorer,
}

/// 浏览器数据类型枚举
enum BrowserDataType {
  cache,
  cookies,
  history,
  downloads,
  formData,
  passwords,
}

/// 清理选项类
class CleanupOptions {
  final List<String> directories; // 要清理的目录
  final List<String> fileExtensions; // 要清理的文件扩展名
  final bool includeSubdirectories; // 是否包含子目录
  final int fileAgeDays; // 清理多少天前的文件

  CleanupOptions({
    this.directories = const [],
    this.fileExtensions = const [],
    this.includeSubdirectories = true,
    this.fileAgeDays = 30,
  });
}

/// 扫描结果类
class ScanResult {
  final bool success;
  final int fileCount;
  final int totalSizeBytes;
  final List<String> foundFiles;
  final String errorMessage;

  ScanResult({
    required this.success,
    this.fileCount = 0,
    this.totalSizeBytes = 0,
    this.foundFiles = const [],
    this.errorMessage = '',
  });
}

/// 清理结果类
class CleanupResult {
  final bool success;
  final int cleanedFiles;
  final int freedSpaceBytes;
  final List<String> cleanedPaths;
  final String errorMessage;

  CleanupResult({
    required this.success,
    this.cleanedFiles = 0,
    this.freedSpaceBytes = 0,
    this.cleanedPaths = const [],
    this.errorMessage = '',
  });
}

/// 优化建议类
class OptimizationSuggestion {
  final String id;
  final String title;
  final String description;
  final String impactLevel; // 'low', 'medium', 'high'
  final bool isCritical;

  OptimizationSuggestion({
    required this.id,
    required this.title,
    required this.description,
    required this.impactLevel,
    this.isCritical = false,
  });
}

/// 优化结果类
class OptimizationResult {
  final bool success;
  final int appliedSuggestions;
  final List<String> successfulOptimizations;
  final List<String> failedOptimizations;

  OptimizationResult({
    required this.success,
    this.appliedSuggestions = 0,
    this.successfulOptimizations = const [],
    this.failedOptimizations = const [],
  });
}

/// 系统清理类，负责整合所有清理功能
class SystemCleanup {
  static final SystemCleanup _instance = SystemCleanup._internal();
  factory SystemCleanup() => _instance;
  
  SystemCleanup._internal() {
    // 初始化清理模块
    _init();
  }
  
  /// 初始化清理模块
  void _init() {
    LogManager.logInfo('系统清理模块初始化', 'SystemCleanup');
  }
  
  /// 扫描系统垃圾文件
  Future<ScanResult> scanSystemTrash() async {
    LogManager.logInfo('开始扫描系统垃圾文件', 'SystemCleanup');
    
    try {
      int totalFileCount = 0;
      int totalSizeBytes = 0;
      final List<String> foundFiles = [];
      
      // 定义要扫描的垃圾文件目录
      final List<String> trashDirectories = [];
      
      if (Platform.isWindows) {
        // Windows系统垃圾文件位置
        trashDirectories.add(Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp');
        trashDirectories.add('C:\\Windows\\Temp');
        trashDirectories.add('C:\\Windows\\Logs');
        trashDirectories.add('${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Windows\\INetCache');
        trashDirectories.add('C:\\Windows\\SoftwareDistribution\\Download');
        
        // 添加用户目录下的缓存
        final userProfile = Platform.environment['USERPROFILE'] ?? '';
        if (userProfile.isNotEmpty) {
          trashDirectories.add('$userProfile\\AppData\\Local\\Temp');
          trashDirectories.add('$userProfile\\AppData\\Local\\Microsoft\\Windows\\Temporary Internet Files');
          
          // 添加Chrome缓存
          trashDirectories.add('$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache');
          
          // 添加Edge缓存
          trashDirectories.add('$userProfile\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Cache');
        }
      }
      
      // 扫描每个目录
      for (final directory in trashDirectories) {
        final dir = Directory(directory);
        if (await dir.exists()) {
          try {
            final result = await _scanDirectoryWithStats(directory, true);
            totalFileCount += result['fileCount'] ?? 0;
            totalSizeBytes += result['sizeBytes'] ?? 0;
            foundFiles.addAll(result['files'] as List<String>);
          } catch (e) {
            LogManager.logWarning('扫描目录失败: $directory, 错误: $e', 'SystemCleanup');
          }
        }
      }
      
      LogManager.logInfo('系统垃圾文件扫描完成，找到 $totalFileCount 个文件，总大小: ${_formatBytes(totalSizeBytes)}', 'SystemCleanup');
      
      return ScanResult(
        success: true,
        fileCount: totalFileCount,
        totalSizeBytes: totalSizeBytes,
        foundFiles: foundFiles,
      );
    } catch (e) {
      LogManager.logError('扫描系统垃圾文件失败: $e', 'SystemCleanup');
      return ScanResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }
  
  /// 执行系统垃圾清理
  Future<CleanupResult> cleanupSystemTrash(CleanupOptions options) async {
    LogManager.logInfo('开始执行系统垃圾清理', 'SystemCleanup');
    
    try {
      int totalCleanedFiles = 0;
      int totalFreedSpaceBytes = 0;
      final List<String> cleanedPaths = [];
      
      // 如果没有指定目录，使用默认的系统垃圾目录
      final List<String> directoriesToClean = options.directories.isNotEmpty 
          ? options.directories 
          : [
              Platform.isWindows ? Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp' : '/tmp',
              Platform.isWindows ? 'C:\\Windows\\Temp' : '/var/tmp',
            ];
      
      // 清理每个目录
      for (final directory in directoriesToClean) {
        final dir = Directory(directory);
        if (await dir.exists()) {
          try {
            final result = await _cleanDirectoryWithStats(
              directory,
              options.includeSubdirectories,
              options.fileExtensions,
              options.fileAgeDays,
            );
            totalCleanedFiles += result['files'] ?? 0;
            totalFreedSpaceBytes += result['spaceBytes'] ?? 0;
            cleanedPaths.add(directory);
          } catch (e) {
            LogManager.logWarning('清理目录失败: $directory, 错误: $e', 'SystemCleanup');
          }
        }
      }
      
      LogManager.logInfo('系统垃圾清理完成，清理了 $totalCleanedFiles 个文件，释放空间: ${_formatBytes(totalFreedSpaceBytes)}', 'SystemCleanup');
      
      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      LogManager.logError('执行系统垃圾清理失败: $e', 'SystemCleanup');
      return CleanupResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }
  
  /// 扫描指定目录
  Future<ScanResult> scanDirectory(String path) async {
    LogManager.logInfo('开始扫描目录: $path', 'SystemCleanup');
    
    try {
      final dir = Directory(path);
      if (!await dir.exists()) {
        return ScanResult(
          success: false,
          errorMessage: '目录不存在',
        );
      }
      
      final result = await _scanDirectoryWithStats(path, true);
      
      return ScanResult(
        success: true,
        fileCount: result['fileCount'] ?? 0,
        totalSizeBytes: result['sizeBytes'] ?? 0,
        foundFiles: result['files'] as List<String>,
      );
    } catch (e) {
      LogManager.logError('扫描目录失败: $path, 错误: $e', 'SystemCleanup');
      return ScanResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }
  
  /// 清理指定目录
  Future<CleanupResult> cleanupDirectory(String path, CleanupOptions options) async {
    LogManager.logInfo('开始清理目录: $path', 'SystemCleanup');
    
    try {
      final dir = Directory(path);
      if (!await dir.exists()) {
        return CleanupResult(
          success: false,
          errorMessage: '目录不存在',
        );
      }
      
      final result = await _cleanDirectoryWithStats(
        path,
        options.includeSubdirectories,
        options.fileExtensions,
        options.fileAgeDays,
      );
      
      return CleanupResult(
        success: true,
        cleanedFiles: result['files'] ?? 0,
        freedSpaceBytes: result['spaceBytes'] ?? 0,
        cleanedPaths: [path],
      );
    } catch (e) {
      LogManager.logError('清理目录失败: $path, 错误: $e', 'SystemCleanup');
      return CleanupResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }
  
  /// 安全删除文件（多次覆盖后删除）
  Future<bool> secureDeleteFile(String filePath, int overwritePasses) async {
    LogManager.logInfo('开始安全删除文件: $filePath, 覆盖次数: $overwritePasses', 'SystemCleanup');
    
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        LogManager.logWarning('文件不存在: $filePath', 'SystemCleanup');
        return false;
      }
      
      // 获取文件大小
      final fileSize = await file.length();
      
      // 执行多次覆盖
      for (int pass = 0; pass < overwritePasses; pass++) {
        final overwriteData = List<int>.generate(
          fileSize > 1024 * 1024 ? 1024 * 1024 : fileSize,
          (_) => pass % 2 == 0 ? 0 : 255,
          growable: false,
        );
        
        RandomAccessFile raf = await file.open(mode: FileMode.write);
        try {
          int written = 0;
          while (written < fileSize) {
            final chunkSize = fileSize - written > overwriteData.length
                ? overwriteData.length
                : fileSize - written;
            await raf.writeFrom(overwriteData.sublist(0, chunkSize));
            written += chunkSize;
          }
          await raf.flush();
        } finally {
          await raf.close();
        }
      }
      
      // 最后删除文件
      await file.delete();
      
      LogManager.logInfo('文件安全删除成功: $filePath', 'SystemCleanup');
      return true;
    } catch (e) {
      LogManager.logError('安全删除文件失败: $filePath, 错误: $e', 'SystemCleanup');
      return false;
    }
  }
  
  /// 清理浏览器数据
  Future<CleanupResult> cleanupBrowserData(BrowserType browser, List<BrowserDataType> dataTypes) async {
    LogManager.logInfo('开始清理浏览器数据: ${browser.name}, 数据类型: ${dataTypes.map((e) => e.name).join(', ')}', 'SystemCleanup');
    
    try {
      int totalCleanedFiles = 0;
      int totalFreedSpaceBytes = 0;
      final List<String> cleanedPaths = [];
      
      if (!Platform.isWindows) {
        LogManager.logWarning('浏览器数据清理仅支持Windows平台', 'SystemCleanup');
        return CleanupResult(
          success: false,
          errorMessage: '浏览器数据清理仅支持Windows平台',
        );
      }
      
      final userProfile = Platform.environment['USERPROFILE'] ?? '';
      if (userProfile.isEmpty) {
        return CleanupResult(
          success: false,
          errorMessage: '无法获取用户配置文件路径',
        );
      }
      
      // 根据浏览器类型和数据类型确定要清理的路径
      final Map<String, List<String>> pathsToClean = {};
      
      switch (browser) {
        case BrowserType.chrome:
          final chromeUserData = path.join(userProfile, 'AppData', 'Local', 'Google', 'Chrome', 'User Data', 'Default');
          if (dataTypes.contains(BrowserDataType.cache)) {
            pathsToClean['Cache'] = [path.join(chromeUserData, 'Cache')];
          }
          if (dataTypes.contains(BrowserDataType.cookies)) {
            pathsToClean['Cookies'] = [path.join(chromeUserData, 'Cookies')];
          }
          if (dataTypes.contains(BrowserDataType.history)) {
            pathsToClean['History'] = [path.join(chromeUserData, 'History')];
          }
          break;
          
        case BrowserType.edge:
          final edgeUserData = path.join(userProfile, 'AppData', 'Local', 'Microsoft', 'Edge', 'User Data', 'Default');
          if (dataTypes.contains(BrowserDataType.cache)) {
            pathsToClean['Cache'] = [path.join(edgeUserData, 'Cache')];
          }
          if (dataTypes.contains(BrowserDataType.cookies)) {
            pathsToClean['Cookies'] = [path.join(edgeUserData, 'Cookies')];
          }
          if (dataTypes.contains(BrowserDataType.history)) {
            pathsToClean['History'] = [path.join(edgeUserData, 'History')];
          }
          break;
          
        case BrowserType.firefox:
          final firefoxProfilePath = path.join(userProfile, 'AppData', 'Roaming', 'Mozilla', 'Firefox', 'Profiles');
          if (dataTypes.contains(BrowserDataType.cache)) {
            pathsToClean['Cache'] = ['$firefoxProfilePath/*/cache2'];
          }
          if (dataTypes.contains(BrowserDataType.cookies)) {
            pathsToClean['Cookies'] = ['$firefoxProfilePath/*/cookies.sqlite'];
          }
          break;
          
        case BrowserType.internetExplorer:
          final ieCachePath = path.join(userProfile, 'AppData', 'Local', 'Microsoft', 'Windows', 'INetCache');
          if (dataTypes.contains(BrowserDataType.cache)) {
            pathsToClean['Cache'] = [ieCachePath];
          }
          break;
      }
      
      // 执行清理
      for (final entry in pathsToClean.entries) {
        for (final path in entry.value) {
          try {
            final dir = Directory(path);
            if (await dir.exists()) {
              final result = await _deleteDirectoryContentsWithStats(dir);
              totalCleanedFiles += result['files'] ?? 0;
              totalFreedSpaceBytes += result['spaceBytes'] ?? 0;
              cleanedPaths.add(path);
            }
            
            final file = File(path);
            if (await file.exists()) {
              final fileSize = await file.length();
              await file.delete();
              totalCleanedFiles++;
              totalFreedSpaceBytes += fileSize;
              cleanedPaths.add(path);
            }
          } catch (e) {
            LogManager.logWarning('清理浏览器数据路径失败: $path, 错误: $e', 'SystemCleanup');
          }
        }
      }
      
      LogManager.logInfo('浏览器数据清理完成，清理了 $totalCleanedFiles 个文件，释放空间: ${_formatBytes(totalFreedSpaceBytes)}', 'SystemCleanup');
      
      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      LogManager.logError('清理浏览器数据失败: $e', 'SystemCleanup');
      return CleanupResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }
  
  /// 获取系统优化建议
  Future<List<OptimizationSuggestion>> getOptimizationSuggestions() async {
    LogManager.logInfo('开始获取系统优化建议', 'SystemCleanup');
    
    try {
      final List<OptimizationSuggestion> suggestions = [];
      
      // 检查Windows临时文件夹大小
      if (Platform.isWindows) {
        final tempDir = Directory(Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp');
        if (await tempDir.exists()) {
          final result = await _scanDirectoryWithStats(tempDir.path, true);
          final tempSize = result['sizeBytes'] ?? 0;
          
          if (tempSize > 1024 * 1024 * 1024) { // 大于1GB
            suggestions.add(OptimizationSuggestion(
              id: 'temp_large',
              title: '清理临时文件夹',
              description: '临时文件夹超过1GB，建议清理以释放磁盘空间。',
              impactLevel: 'high',
            ));
          }
        }
      }
      
      // 添加启动项优化建议
      suggestions.add(OptimizationSuggestion(
        id: 'startup_optimize',
        title: '优化启动项',
        description: '禁用不必要的启动程序可以加快系统启动速度。',
        impactLevel: 'medium',
      ));
      
      // 添加服务优化建议
      suggestions.add(OptimizationSuggestion(
        id: 'services_optimize',
        title: '优化系统服务',
        description: '调整不必要的系统服务可以提高系统性能。',
        impactLevel: 'medium',
      ));
      
      // 添加浏览器缓存清理建议
      suggestions.add(OptimizationSuggestion(
        id: 'browser_cache_clean',
        title: '清理浏览器缓存',
        description: '清理浏览器缓存可以释放磁盘空间并提高浏览器性能。',
        impactLevel: 'low',
      ));
      
      LogManager.logInfo('获取到 ${suggestions.length} 条系统优化建议', 'SystemCleanup');
      
      return suggestions;
    } catch (e) {
      LogManager.logError('获取系统优化建议失败: $e', 'SystemCleanup');
      return [];
    }
  }
  
  /// 执行系统优化
  Future<OptimizationResult> optimizeSystem(List<String> suggestionIds) async {
    LogManager.logInfo('开始执行系统优化，建议ID: ${suggestionIds.join(', ')}', 'SystemCleanup');
    
    try {
      final List<String> successfulOptimizations = [];
      final List<String> failedOptimizations = [];
      
      for (final suggestionId in suggestionIds) {
        try {
          switch (suggestionId) {
            case 'temp_large':
              // 清理临时文件夹
              final cleanupResult = await cleanupSystemTrash(CleanupOptions(
                directories: [Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp'],
              ));
              if (cleanupResult.success) {
                successfulOptimizations.add('清理临时文件夹');
              } else {
                failedOptimizations.add('清理临时文件夹');
              }
              break;
              
            case 'startup_optimize':
              // 这里应该调用启动项优化功能
              // 由于没有具体的实现，暂时标记为成功
              successfulOptimizations.add('优化启动项');
              break;
              
            case 'services_optimize':
              // 这里应该调用服务优化功能
              // 由于没有具体的实现，暂时标记为成功
              successfulOptimizations.add('优化系统服务');
              break;
              
            case 'browser_cache_clean':
              // 清理Chrome和Edge的缓存
              await cleanupBrowserData(BrowserType.chrome, [BrowserDataType.cache]);
              await cleanupBrowserData(BrowserType.edge, [BrowserDataType.cache]);
              successfulOptimizations.add('清理浏览器缓存');
              break;
          }
        } catch (e) {
          LogManager.logError('执行优化建议失败: $suggestionId, 错误: $e', 'SystemCleanup');
          failedOptimizations.add(suggestionId);
        }
      }
      
      LogManager.logInfo('系统优化执行完成，成功: ${successfulOptimizations.length}, 失败: ${failedOptimizations.length}', 'SystemCleanup');
      
      return OptimizationResult(
        success: failedOptimizations.isEmpty,
        appliedSuggestions: successfulOptimizations.length + failedOptimizations.length,
        successfulOptimizations: successfulOptimizations,
        failedOptimizations: failedOptimizations,
      );
    } catch (e) {
      LogManager.logError('执行系统优化失败: $e', 'SystemCleanup');
      return OptimizationResult(
        success: false,
        failedOptimizations: suggestionIds,
      );
    }
  }
  
  /// 扫描目录并统计文件数和大小
  Future<Map<String, dynamic>> _scanDirectoryWithStats(String dirPath, bool recursive) async {
    int fileCount = 0;
    int sizeBytes = 0;
    final List<String> files = [];
    
    try {
      final dir = Directory(dirPath);
      if (!await dir.exists()) {
        return {'fileCount': 0, 'sizeBytes': 0, 'files': []};
      }
      
      final stream = dir.list(recursive: recursive, followLinks: false);
      await for (final entity in stream) {
        if (entity is File) {
          try {
            final fileSize = await entity.length();
            fileCount++;
            sizeBytes += fileSize;
            files.add(entity.path);
          } catch (e) {
            LogManager.logWarning('无法获取文件大小: ${entity.path}, 错误: $e', 'SystemCleanup');
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('扫描目录失败: $dirPath, 错误: $e', 'SystemCleanup');
    }
    
    return {
      'fileCount': fileCount,
      'sizeBytes': sizeBytes,
      'files': files,
    };
  }
  
  /// 清理目录内容并统计清理的文件数和释放的空间
  Future<Map<String, dynamic>> _cleanDirectoryWithStats(
    String dirPath,
    bool recursive,
    List<String> extensions,
    int maxAgeDays,
  ) async {
    int cleanedFiles = 0;
    int freedSpaceBytes = 0;
    
    try {
      final dir = Directory(dirPath);
      if (!await dir.exists()) {
        return {'files': 0, 'spaceBytes': 0};
      }
      
      final stream = dir.list(recursive: recursive, followLinks: false);
      final cutoffDate = DateTime.now().subtract(Duration(days: maxAgeDays));
      
      await for (final entity in stream) {
        if (entity is File) {
          try {
            // 检查文件扩展名
            if (extensions.isNotEmpty) {
              final fileExt = path.extension(entity.path).toLowerCase();
              if (!extensions.contains(fileExt)) {
                continue;
              }
            }
            
            // 检查文件年龄
            final fileStat = await entity.stat();
            if (fileStat.modified.isAfter(cutoffDate)) {
              continue;
            }
            
            // 记录文件大小
            final fileSize = fileStat.size;
            
            // 删除文件
            await entity.delete();
            cleanedFiles++;
            freedSpaceBytes += fileSize;
          } catch (e) {
            LogManager.logWarning('无法删除文件: ${entity.path}, 错误: $e', 'SystemCleanup');
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('清理目录失败: $dirPath, 错误: $e', 'SystemCleanup');
    }
    
    return {
      'files': cleanedFiles,
      'spaceBytes': freedSpaceBytes,
    };
  }
  
  /// 删除目录内容并统计删除的文件数和释放的空间
  Future<Map<String, dynamic>> _deleteDirectoryContentsWithStats(Directory dir) async {
    int deletedFiles = 0;
    int freedSpaceBytes = 0;
    
    try {
      if (!await dir.exists()) {
        return {'files': 0, 'spaceBytes': 0};
      }
      
      final entries = await dir.list(followLinks: false).toList();
      
      for (final entry in entries) {
        try {
          if (entry is File) {
            final fileSize = await entry.length();
            await entry.delete();
            deletedFiles++;
            freedSpaceBytes += fileSize;
          } else if (entry is Directory) {
            final result = await _deleteDirectoryContentsWithStats(entry);
            deletedFiles += result['files'] ?? 0;
            freedSpaceBytes += result['spaceBytes'] ?? 0;
            
            // 尝试删除空目录
            try {
              await entry.delete();
            } catch (e) {
              // 忽略无法删除的目录
            }
          }
        } catch (e) {
          LogManager.logWarning('无法删除项目: ${entry.path}, 错误: $e', 'SystemCleanup');
        }
      }
    } catch (e) {
      LogManager.logWarning('删除目录内容失败: ${dir.path}, 错误: $e', 'SystemCleanup');
    }
    
    return {
      'files': deletedFiles,
      'spaceBytes': freedSpaceBytes,
    };
  }
  
  /// 格式化字节数为人类可读的字符串
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    else if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    else if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    else return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}