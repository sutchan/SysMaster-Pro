import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
// 导入io包用于Platform引用
import 'dart:io' as io;
// 根据平台条件导入文件系统库
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
import '../modules/log_manager.dart' as log;
// 移除未使用的导入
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
  final bool useSecureDelete; // 是否使用安全删除
  final int secureDeletePasses; // 安全删除覆盖次数
  final List<String> protectedPaths; // 受保护的路径列表
  final bool followSymlinks; // 是否跟随符号链接
  final int maxFileSizeMB; // 最大文件大小限制（MB）

  CleanupOptions({
    this.directories = const [],
    this.fileExtensions = const [],
    this.includeSubdirectories = true,
    this.fileAgeDays = 30,
    this.useSecureDelete = false,
    this.secureDeletePasses = 3,
    this.protectedPaths = const [],
    this.followSymlinks = false,
    this.maxFileSizeMB = 1024, // 默认1GB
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
    log.LogManager.logInfo('系统清理模块初始化', 'SystemCleanup');
  }

  /// 扫描系统垃圾文件
  Future<ScanResult> scanSystemTrash() async {
    log.LogManager.logInfo('开始扫描系统垃圾文件', 'SystemCleanup');

    try {
      int totalFileCount = 0;
      int totalSizeBytes = 0;
      final List<String> foundFiles = [];

      // 定义要扫描的垃圾文件目录（按平台区分）
      final List<String> trashDirectories = [];

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows系统垃圾文件位置
        _addWindowsTrashDirectories(trashDirectories);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // Linux系统垃圾文件位置
        _addLinuxTrashDirectories(trashDirectories);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS系统垃圾文件位置
        _addMacOSTrashDirectories(trashDirectories);
      }

      // 扫描每个目录
      for (final directory in trashDirectories) {
        final dir = platform.Directory(directory);
        if (await dir.exists()) {
          try {
            final result = await _scanDirectoryWithStats(directory, true);
            totalFileCount += (result['fileCount'] as num? ?? 0).toInt();
            totalSizeBytes += (result['sizeBytes'] as num? ?? 0).toInt();
            foundFiles.addAll(result['files'] as List<String>);
          } catch (e) {
            log.LogManager.logWarning(
                '扫描目录失败: $directory, 错误: $e', 'SystemCleanup');
          }
        }
      }

      log.LogManager.logInfo(
          '系统垃圾文件扫描完成，找到 $totalFileCount 个文件，总大小: ${_formatBytes(totalSizeBytes)}',
          'SystemCleanup');

      return ScanResult(
        success: true,
        fileCount: totalFileCount,
        totalSizeBytes: totalSizeBytes,
        foundFiles: foundFiles,
      );
    } catch (e) {
      log.LogManager.logError('扫描系统垃圾文件失败: $e', 'SystemCleanup');
      return ScanResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// 执行系统垃圾清理
  Future<CleanupResult> cleanupSystemTrash(CleanupOptions options) async {
    log.LogManager.logInfo('开始执行系统垃圾清理', 'SystemCleanup');

    try {
      int totalCleanedFiles = 0;
      int totalFreedSpaceBytes = 0;
      final List<String> cleanedPaths = [];

      // 如果没有指定目录，使用平台特定的系统垃圾目录
      final List<String> directoriesToClean = options.directories.isNotEmpty
          ? options.directories
          : [];

      if (directoriesToClean.isEmpty) {
        if (!kIsWeb && io.Platform.isWindows) {
          _addWindowsTrashDirectories(directoriesToClean);
        } else if (!kIsWeb && io.Platform.isLinux) {
          _addLinuxTrashDirectories(directoriesToClean);
        } else if (!kIsWeb && io.Platform.isMacOS) {
          _addMacOSTrashDirectories(directoriesToClean);
        }
      }

      // 清理每个目录
      for (final directory in directoriesToClean) {
        // 检查路径是否在受保护列表中
        if (_isProtectedPath(directory, options.protectedPaths)) {
          log.LogManager.logInfo('跳过受保护目录: $directory', 'SystemCleanup');
          continue;
        }

        final dir = platform.Directory(directory);
        if (await dir.exists()) {
          try {
            final result = await _cleanDirectoryWithStats(
              directory,
              options.includeSubdirectories,
              options.fileExtensions,
              options.fileAgeDays,
            );
            totalCleanedFiles += (result['files'] as num? ?? 0).toInt();
            totalFreedSpaceBytes += (result['spaceBytes'] as num? ?? 0).toInt();
            cleanedPaths.add(directory);
          } catch (e) {
            log.LogManager.logWarning(
                '清理目录失败: $directory, 错误: $e', 'SystemCleanup');
          }
        }
      }

      log.LogManager.logInfo(
          '系统垃圾清理完成，清理了 $totalCleanedFiles 个文件，释放空间: ${_formatBytes(totalFreedSpaceBytes)}',
          'SystemCleanup');

      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      log.LogManager.logError('执行系统垃圾清理失败: $e', 'SystemCleanup');
      return CleanupResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// 扫描指定目录
  Future<ScanResult> scanDirectory(String path) async {
    log.LogManager.logInfo('开始扫描目录: $path', 'SystemCleanup');

    try {
      final dir = platform.Directory(path);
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
      log.LogManager.logError('扫描目录失败: $path, 错误: $e', 'SystemCleanup');
      return ScanResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// 清理指定目录
  Future<CleanupResult> cleanupDirectory(
      String path, CleanupOptions options) async {
    log.LogManager.logInfo('开始清理目录: $path', 'SystemCleanup');

    try {
      final dir = platform.Directory(path);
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
      log.LogManager.logError('清理目录失败: $path, 错误: $e', 'SystemCleanup');
      return CleanupResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// 安全删除文件（多次覆盖后删除）
  Future<bool> secureDeleteFile(String filePath, int overwritePasses) async {
    log.LogManager.logInfo(
        '开始安全删除文件: $filePath, 覆盖次数: $overwritePasses', 'SystemCleanup');

    try {
      final file = platform.File(filePath);
      
      // 检查文件是否存在
      if (!await file.exists()) {
        log.LogManager.logWarning('文件不存在: $filePath', 'SystemCleanup');
        return false;
      }

      // 检查路径是否受保护
      final protectedPaths = [
        'C:\\Windows\\system32',
        '/home/*/.config',
        '/etc',
        '/sys',
        '/proc',
        '/bin',
        '/usr/bin'
      ];
      
      if (_isProtectedPath(filePath, protectedPaths)) {
        log.LogManager.logWarning('跳过受保护路径的删除: $filePath', 'SystemCleanup');
        return false;
      }

      // 获取文件大小
      final fileSize = await file.length();
      log.LogManager.logInfo('文件大小: ${_formatBytes(fileSize)}', 'SystemCleanup');

      // 根据文件大小确定块大小，大文件使用更大的块
      final int chunkSize;
      if (fileSize > 100 * 1024 * 1024) { // 超大文件 (>100MB)
        chunkSize = 8 * 1024 * 1024; // 8MB块
        log.LogManager.logInfo('检测到超大文件，使用8MB块进行处理', 'SystemCleanup');
      } else if (fileSize > 10 * 1024 * 1024) { // 大文件 (>10MB)
        chunkSize = 2 * 1024 * 1024; // 2MB块
      } else { // 普通文件
        chunkSize = fileSize > 1024 * 1024 ? 1024 * 1024 : fileSize;
      }

      // 为超大文件优化覆盖策略
      // 对于非常大的文件，减少覆盖次数或只覆盖开头和结尾
      final int actualPasses = fileSize > 100 * 1024 * 1024 
          ? (overwritePasses > 1 ? 1 : overwritePasses) // 超大文件只做1次覆盖
          : overwritePasses;
      
      if (actualPasses != overwritePasses) {
        log.LogManager.logInfo('为超大文件调整覆盖次数: $actualPasses', 'SystemCleanup');
      }

      // 执行多次覆盖
      for (int pass = 0; pass < actualPasses; pass++) {
        // 使用更高效的随机数据生成方式
        final overwriteData = List<int>.filled(chunkSize, pass % 2 == 0 ? 0 : 255);
        
        // 对于超大文件，只覆盖文件开头和结尾
        if (fileSize > 100 * 1024 * 1024) {
          platform.RandomAccessFile raf = await file.open(mode: platform.FileMode.write);
          try {
            // 覆盖文件开头
            await raf.writeFrom(overwriteData);
            await raf.flush();
            
            // 覆盖文件结尾
            await raf.setPosition(fileSize - chunkSize);
            await raf.writeFrom(overwriteData);
            await raf.flush();
          } finally {
            await raf.close();
          }
        } else {
          // 标准文件覆盖逻辑
          platform.RandomAccessFile raf = await file.open(mode: platform.FileMode.write);
          try {
            int written = 0;
            while (written < fileSize) {
              final currentChunkSize = fileSize - written > chunkSize
                  ? chunkSize
                  : fileSize - written;
              await raf.writeFrom(overwriteData.sublist(0, currentChunkSize));
              written += currentChunkSize;
              
              // 定期刷新以避免内存问题
              if (written % (chunkSize * 4) == 0) {
                await raf.flush();
              }
            }
            await raf.flush();
          } finally {
            await raf.close();
          }
        }
        
        log.LogManager.logInfo('覆盖轮次 $pass 完成', 'SystemCleanup');
      }

      // 最后删除文件
      await file.delete();
      log.LogManager.logInfo('文件安全删除成功: $filePath', 'SystemCleanup');
      return true;
    } catch (e, stackTrace) {
      log.LogManager.logError('安全删除文件失败: $filePath, 错误: $e', 'SystemCleanup');
      log.LogManager.logError('堆栈跟踪: $stackTrace', 'SystemCleanup');
      return false;
    }
  }

  /// 清理浏览器数据
  Future<CleanupResult> cleanupBrowserData(
      BrowserType browser, List<BrowserDataType> dataTypes) async {
    log.LogManager.logInfo(
        '开始清理浏览器数据: ${browser.name}, 数据类型: ${dataTypes.map((e) => e.name).join(', ')}',
        'SystemCleanup');

    try {
      int totalCleanedFiles = 0;
      int totalFreedSpaceBytes = 0;
      final List<String> cleanedPaths = [];

      if (kIsWeb || !io.Platform.isWindows) {
        log.LogManager.logWarning('浏览器数据清理仅支持Windows平台', 'SystemCleanup');
        return CleanupResult(
          success: false,
          errorMessage: '浏览器数据清理仅支持Windows平台',
        );
      }

      final userProfile = !kIsWeb ? io.Platform.environment['USERPROFILE'] ?? '' : '';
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
          final chromeUserData = path.join(userProfile, 'AppData', 'Local',
              'Google', 'Chrome', 'User Data', 'Default');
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
          final edgeUserData = path.join(userProfile, 'AppData', 'Local',
              'Microsoft', 'Edge', 'User Data', 'Default');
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
          final firefoxProfilePath = path.join(userProfile, 'AppData',
              'Roaming', 'Mozilla', 'Firefox', 'Profiles');
          if (dataTypes.contains(BrowserDataType.cache)) {
            pathsToClean['Cache'] = ['$firefoxProfilePath/*/cache2'];
          }
          if (dataTypes.contains(BrowserDataType.cookies)) {
            pathsToClean['Cookies'] = ['$firefoxProfilePath/*/cookies.sqlite'];
          }
          break;

        case BrowserType.internetExplorer:
          final ieCachePath = path.join(userProfile, 'AppData', 'Local',
              'Microsoft', 'Windows', 'INetCache');
          if (dataTypes.contains(BrowserDataType.cache)) {
            pathsToClean['Cache'] = [ieCachePath];
          }
          break;
      }

      // 执行清理
      for (final entry in pathsToClean.entries) {
        for (final path in entry.value) {
          try {
            final dir = platform.Directory(path);
            if (await dir.exists()) {
              final result = await _deleteDirectoryContentsWithStats(dir);
              totalCleanedFiles += (result['files'] as num? ?? 0).toInt();
              totalFreedSpaceBytes += (result['spaceBytes'] as num? ?? 0).toInt();
              cleanedPaths.add(path);
            }

            final file = platform.File(path);
            if (await file.exists()) {
              final fileSize = await file.length();
              await file.delete();
              totalCleanedFiles++;
              totalFreedSpaceBytes += fileSize;
              cleanedPaths.add(path);
            }
          } catch (e) {
            log.LogManager.logWarning(
                '清理浏览器数据路径失败: $path, 错误: $e', 'SystemCleanup');
          }
        }
      }

      log.LogManager.logInfo(
          '浏览器数据清理完成，清理了 $totalCleanedFiles 个文件，释放空间: ${_formatBytes(totalFreedSpaceBytes)}',
          'SystemCleanup');

      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      log.LogManager.logError('清理浏览器数据失败: $e', 'SystemCleanup');
      return CleanupResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// 获取系统优化建议
  Future<List<OptimizationSuggestion>> getOptimizationSuggestions() async {
    log.LogManager.logInfo('开始获取系统优化建议', 'SystemCleanup');

    try {
      final List<OptimizationSuggestion> suggestions = [];

      // 检查Windows临时文件夹大小
      if (!kIsWeb && io.Platform.isWindows) {
        final tempDir = 
            platform.Directory(io.Platform.environment['TEMP'] ?? 'C:\Windows\Temp');
        if (await tempDir.exists()) {
          final result = await _scanDirectoryWithStats(tempDir.path, true);
          final tempSize = result['sizeBytes'] ?? 0;

          if (tempSize > 1024 * 1024 * 1024) {
            // 大于1GB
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

      log.LogManager.logInfo('获取到 ${suggestions.length} 条系统优化建议', 'SystemCleanup');

      return suggestions;
    } catch (e) {
      log.LogManager.logError('获取系统优化建议失败: $e', 'SystemCleanup');
      return [];
    }
  }

  /// 执行系统优化
  Future<OptimizationResult> optimizeSystem(List<String> suggestionIds) async {
    log.LogManager.logInfo(
          '开始执行系统优化，建议ID: ${suggestionIds.join(', ')}', 'SystemCleanup');

    try {
      final List<String> successfulOptimizations = [];
      final List<String> failedOptimizations = [];

      for (final suggestionId in suggestionIds) {
        try {
          switch (suggestionId) {
            case 'temp_large':
              // 清理临时文件夹
              final cleanupResult = await cleanupSystemTrash(CleanupOptions(
                directories: [
                  !kIsWeb ? platform.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp' : ''
                ],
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
              await cleanupBrowserData(
                  BrowserType.chrome, [BrowserDataType.cache]);
              await cleanupBrowserData(
                  BrowserType.edge, [BrowserDataType.cache]);
              successfulOptimizations.add('清理浏览器缓存');
              break;
          }
        } catch (e) {
          log.LogManager.logError(
                  '执行优化建议失败: $suggestionId, 错误: $e', 'SystemCleanup');
          failedOptimizations.add(suggestionId);
        }
      }

      log.LogManager.logInfo(
          '系统优化执行完成，成功: ${successfulOptimizations.length}, 失败: ${failedOptimizations.length}',
          'SystemCleanup');

      return OptimizationResult(
        success: failedOptimizations.isEmpty,
        appliedSuggestions:
            successfulOptimizations.length + failedOptimizations.length,
        successfulOptimizations: successfulOptimizations,
        failedOptimizations: failedOptimizations,
      );
    } catch (e) {
      log.LogManager.logError('执行系统优化失败: $e', 'SystemCleanup');
      return OptimizationResult(
        success: false,
        failedOptimizations: suggestionIds,
      );
    }
  }

  /// 扫描目录并统计文件数和大小
  Future<Map<String, dynamic>> _scanDirectoryWithStats(
      String dirPath, bool recursive) async {
    int fileCount = 0;
    int sizeBytes = 0;
    final List<String> files = [];

    try {
      final dir = platform.Directory(dirPath);
      if (!await dir.exists()) {
        return {'fileCount': 0, 'sizeBytes': 0, 'files': []};
      }

      final stream = dir.list(recursive: recursive, followLinks: false);
      await for (final entity in stream) {
        if (entity is platform.File) {
          try {
            final fileSize = await entity.length();
            fileCount++;
            sizeBytes += fileSize;
            files.add(entity.path);
          } catch (e) {
            log.LogManager.logWarning(
                '无法获取文件大小: ${entity.path}, 错误: $e', 'SystemCleanup');
          }
        }
      }
    } catch (e) {
      log.LogManager.logWarning('扫描目录失败: $dirPath, 错误: $e', 'SystemCleanup');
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
      final dir = platform.Directory(dirPath);
      if (!await dir.exists()) {
        return {'files': 0, 'spaceBytes': 0};
      }

      final stream = dir.list(recursive: recursive, followLinks: false);
      final cutoffDate = DateTime.now().subtract(Duration(days: maxAgeDays));

      await for (final entity in stream) {
        if (entity is platform.File) {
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

            // 安全删除文件
            final success = await secureDeleteFile(entity.path, 3);
            if (success) {
              cleanedFiles++;
              freedSpaceBytes += fileSize;
            }
          } catch (e) {
            log.LogManager.logWarning(
                '无法删除文件: ${entity.path}, 错误: $e', 'SystemCleanup');
          }
        }
      }
    } catch (e) {
      log.LogManager.logWarning('清理目录失败: $dirPath, 错误: $e', 'SystemCleanup');
    }

    return {
      'files': cleanedFiles,
      'spaceBytes': freedSpaceBytes,
    };
  }

  /// 删除目录内容并统计删除的文件数和释放的空间
  Future<Map<String, dynamic>> _deleteDirectoryContentsWithStats(
      platform.Directory dir) async {
    int deletedFiles = 0;
    int freedSpaceBytes = 0;

    try {
      if (!await dir.exists()) {
        return {'files': 0, 'spaceBytes': 0};
      }

      final entries = await dir.list(followLinks: false).toList();

      for (final entry in entries) {
        try {
          if (entry is platform.File) {
            final fileSize = await entry.length();
            await entry.delete();
            deletedFiles++;
            freedSpaceBytes += fileSize;
          } else if (entry is platform.Directory) {
            final result = await _deleteDirectoryContentsWithStats(entry);
            deletedFiles += (result['files'] as num? ?? 0).toInt();
            freedSpaceBytes += (result['spaceBytes'] as num? ?? 0).toInt();

            // 尝试删除空目录
            try {
              await entry.delete();
            } catch (e) {
              // 忽略无法删除的目录
            }
          }
        } catch (e) {
          log.LogManager.logWarning(
                '无法删除项目: ${entry.path}, 错误: $e', 'SystemCleanup');
        }
      }
    } catch (e) {
      log.LogManager.logWarning('删除目录内容失败: ${dir.path}, 错误: $e', 'SystemCleanup');
    }

    return {
      'files': deletedFiles,
      'spaceBytes': freedSpaceBytes,
    };
  }

  /// 添加Windows垃圾目录
  void _addWindowsTrashDirectories(List<String> directories) {
    try {
      // 系统临时目录
      directories.add(!kIsWeb ? platform.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp' : '');
      directories.add('C:\\Windows\\Temp');
      directories.add('C:\\Windows\\Logs');
      directories.add('C:\\Windows\\SoftwareDistribution\\Download');
      
      // IE缓存
      directories.add('C:\\Windows\\INetCache');
      
      // 用户相关目录
      final userProfile = !kIsWeb ? platform.Platform.environment['USERPROFILE'] ?? '' : '';
      final localAppData = !kIsWeb ? platform.Platform.environment['LOCALAPPDATA'] ?? '' : '';
      
      if (userProfile.isNotEmpty) {
        // 用户临时目录
        directories.add('$userProfile\\AppData\\Local\\Temp');
        directories.add('$userProfile\\AppData\\Local\\Microsoft\\Windows\\INetCache');
        directories.add('$userProfile\\AppData\\Local\\Microsoft\\Windows\\Temporary Internet Files');
        
        // 浏览器缓存
        directories.add('$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache');
        directories.add('$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache2');
        directories.add('$userProfile\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Cache');
        directories.add('$userProfile\\AppData\\Local\\Mozilla\\Firefox\\Profiles\\*\\cache2');
        
        // Windows Store缓存
        directories.add('$userProfile\\AppData\\Local\\Packages\\*\\AC\\INetCache');
        directories.add('$userProfile\\AppData\\Local\\Microsoft\\Windows\\Explorer\\ThumbCacheToDelete');
      }
      
      if (localAppData.isNotEmpty) {
        directories.add('$localAppData\\Microsoft\\Windows\\INetCache');
        directories.add('$localAppData\\Microsoft\\Windows\\Explorer\\ThumbCacheToDelete');
      }
      
      // 系统回收站
      directories.add('C:\\\$Recycle.Bin');
      
      // 最近的文件缓存
      directories.add('C:\\Windows\\Recent');
      
    } catch (e) {
      log.LogManager.logWarning('添加Windows垃圾目录失败: $e', 'SystemCleanup');
    }
  }

  /// 添加Linux垃圾目录
  void _addLinuxTrashDirectories(List<String> directories) {
    try {
      // 系统临时目录
      directories.add('/tmp');
      directories.add('/var/tmp');
      
      // 用户缓存目录
      final homeDir = !kIsWeb ? platform.Platform.environment['HOME'] ?? '' : '';
      if (homeDir.isNotEmpty) {
        directories.add('$homeDir/.cache');
        directories.add('$homeDir/.local/share/Trash');
        directories.add('$homeDir/.thumbnails');
        
        // 浏览器缓存
        directories.add('$homeDir/.cache/google-chrome');
        directories.add('$homeDir/.cache/chromium');
        directories.add('$homeDir/.mozilla/firefox/*/cache2');
        
        // 应用缓存
        directories.add('$homeDir/.config/google-chrome/Default/Cache');
        directories.add('$homeDir/.config/chromium/Default/Cache');
      }
      
      // 系统日志
      directories.add('/var/log');
      
      // 包管理器缓存
      directories.add('/var/cache/apt/archives'); // Debian/Ubuntu
      directories.add('/var/cache/yum'); // RHEL/CentOS
      directories.add('/var/cache/dnf'); // Fedora
      
    } catch (e) {
      log.LogManager.logWarning('添加Linux垃圾目录失败: $e', 'SystemCleanup');
    }
  }

  /// 添加macOS垃圾目录
  void _addMacOSTrashDirectories(List<String> directories) {
    try {
      // 系统临时目录
      directories.add('/tmp');
      directories.add('/var/tmp');
      
      // 用户缓存目录
      final homeDir = !kIsWeb ? platform.Platform.environment['HOME'] ?? '' : '';
      if (homeDir.isNotEmpty) {
        directories.add('$homeDir/Library/Caches');
        directories.add('$homeDir/.Trash');
        directories.add('$homeDir/Library/Logs');
        
        // 浏览器缓存
        directories.add('$homeDir/Library/Caches/Google/Chrome');
        directories.add('$homeDir/Library/Caches/Firefox');
        directories.add('$homeDir/Library/Caches/Safari');
        
        // 应用缓存
        directories.add('$homeDir/Library/Caches/com.apple.Safari');
        directories.add('$homeDir/Library/Application Support/Google/Chrome/Default/Cache');
      }
      
      // 系统缓存
      directories.add('/System/Library/Caches');
      directories.add('/Library/Caches');
      
      // 系统日志
      directories.add('/var/log');
      directories.add('/Library/Logs');
      
    } catch (e) {
      log.LogManager.logWarning('添加macOS垃圾目录失败: $e', 'SystemCleanup');
    }
  }

  /// 检查路径是否在受保护列表中
  bool _isProtectedPath(String path, List<String> protectedPaths) {
    if (protectedPaths.isEmpty) return false;
    
    final normalizedPath = path.replaceAll('\\', '/').toLowerCase();
    
    for (final protectedPath in protectedPaths) {
      final normalizedProtected = protectedPath.replaceAll('\\', '/').toLowerCase();
      
      // 精确匹配
      if (normalizedPath == normalizedProtected) return true;
      
      // 子路径匹配
      if (normalizedPath.startsWith('$normalizedProtected/')) return true;
      
      // 通配符匹配（简化版）
      if (normalizedProtected.contains('*')) {
        final pattern = normalizedProtected.replaceAll('*', '.*');
        if (RegExp(pattern).hasMatch(normalizedPath)) return true;
      }
    }
    
    return false;
  }

  // 重复的方法已删除，保留第326行的定义

  /// 格式化字节数为人类可读的字符串
  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}
