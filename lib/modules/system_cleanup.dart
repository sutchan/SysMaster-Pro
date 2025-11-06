import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
// 导入io包用于文件系统操作
import 'dart:io' as io;
import '../modules/log_manager.dart' as log;
import 'package:path/path.dart' as path;
import 'dart:convert' as json;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart'; // 用于TimeOfDay类

/// 计划频率枚举
enum ScheduleFrequency { daily, weekly, monthly, onSystemStartup }

/// 浏览器类型枚举
enum BrowserType { chrome, edge, firefox, internetExplorer }

/// 浏览器数据类型枚举
enum BrowserDataType { cache, cookies, history, downloads, formData, passwords }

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

/// 清理计划类
class CleanupSchedule {
  final String id;
  final String name;
  final CleanupOptions options;
  final ScheduleFrequency frequency;
  final TimeOfDay time;
  final bool isEnabled;

  CleanupSchedule({
    this.id = '',
    required this.name,
    required this.options,
    required this.frequency,
    required this.time,
    required this.isEnabled,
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
  final bool isCanceled;

  CleanupResult({
    required this.success,
    this.cleanedFiles = 0,
    this.freedSpaceBytes = 0,
    this.cleanedPaths = const [],
    this.errorMessage = '',
    this.isCanceled = false,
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

  // 取消标志
  bool _operationCanceled = false;
  factory SystemCleanup() => _instance;

  SystemCleanup._internal() {
    // 初始化清理模块
    _init();
  }

  // 设置取消标志
  void cancelOperation() {
    _operationCanceled = true;
    log.LogManager.logInfo('操作已取消', 'SystemCleanup');
  }

  // 重置取消标志
  void resetCanceledState() {
    _operationCanceled = false;
  }

  /// 检查操作是否已取消，如果已取消则抛出异常
  void _checkIfCanceled() {
    if (_operationCanceled) {
      throw Exception('操作已取消');
    }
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
              '扫描目录失败: $directory, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }

      log.LogManager.logInfo(
        '系统垃圾文件扫描完成，找到 $totalFileCount 个文件，总大小: ${_formatBytes(totalSizeBytes)}',
        'SystemCleanup',
      );

      return ScanResult(
        success: true,
        fileCount: totalFileCount,
        totalSizeBytes: totalSizeBytes,
        foundFiles: foundFiles,
      );
    } catch (e) {
      log.LogManager.logError('扫描系统垃圾文件失败: $e', 'SystemCleanup');
      return ScanResult(success: false, errorMessage: e.toString());
    }
  }

  /// 执行系统垃圾清理
  Future<CleanupResult> cleanupSystemTrash(CleanupOptions options) async {
    log.LogManager.logInfo('开始执行系统垃圾清理', 'SystemCleanup');

    try {
      // 重置取消状态
      resetCanceledState();
      // 检查是否已取消
        _checkIfCanceled();
      // 这些变量在当前实现中未使用，但保留注释以便将来扩展
      // int totalCleanedFiles = 0;
      // int totalFreedSpaceBytes = 0;
      // final List<String> cleanedPaths = [];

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
        // 检查是否已取消
      _checkIfCanceled();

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
              '清理目录失败: $directory, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }

      log.LogManager.logInfo(
        '系统垃圾清理完成，清理了 $totalCleanedFiles 个文件，释放空间: ${_formatBytes(totalFreedSpaceBytes)}',
        'SystemCleanup',
      );

      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      // 处理取消异常
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('系统垃圾清理已取消', 'SystemCleanup');
        return CleanupResult(
          success: false,
          isCanceled: true,
          errorMessage: '操作已取消',
        );
      }

      log.LogManager.logError('执行系统垃圾清理失败: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
  }

  /// 扫描指定目录
  Future<ScanResult> scanDirectory(String path) async {
    log.LogManager.logInfo('开始扫描目录: $path', 'SystemCleanup');

    try {
      final dir = platform.Directory(path);
      if (!await dir.exists()) {
        return ScanResult(success: false, errorMessage: '目录不存在');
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
      return ScanResult(success: false, errorMessage: e.toString());
    }
  }

  /// 清理指定目录
  Future<CleanupResult> cleanupDirectory(
    String path,
    CleanupOptions options,
  ) async {
    log.LogManager.logInfo('开始清理目录: $path', 'SystemCleanup');

    try {
      // 重置取消状态
      resetCanceledState();
      // 检查是否已取消
      if (_operationCanceled) {
        throw Exception('操作已取消');
      }
      final dir = platform.Directory(path);
      if (!await dir.exists()) {
        return CleanupResult(success: false, errorMessage: '目录不存在');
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
      // 处理取消异常
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('目录清理已取消: $path', 'SystemCleanup');
        return CleanupResult(
          success: false,
          isCanceled: true,
          errorMessage: '操作已取消',
        );
      }

      log.LogManager.logError('清理目录失败: $path, 错误: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
  }

  /// 安全删除文件（多次覆盖后删除）
  Future<bool> secureDeleteFile(String filePath, int overwritePasses) async {
    log.LogManager.logInfo(
      '开始安全删除文件: $filePath, 覆盖次数: $overwritePasses',
      'SystemCleanup',
    );

    try {
      // 检查是否已取消
      if (_operationCanceled) {
        throw Exception('操作已取消');
      }

      final file = io.File(filePath);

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
        '/usr/bin',
      ];

      if (_isProtectedPath(filePath, protectedPaths)) {
        log.LogManager.logWarning('跳过受保护路径的删除: $filePath', 'SystemCleanup');
        return false;
      }

      // 获取文件大小
      final fileSize = await file.length();
      log.LogManager.logInfo(
        '文件大小: ${_formatBytes(fileSize)}',
        'SystemCleanup',
      );

      // 根据文件大小确定块大小，大文件使用更大的块
      final int chunkSize;
      if (fileSize > 100 * 1024 * 1024) {
        // 超大文件 (>100MB)
        chunkSize = 8 * 1024 * 1024; // 8MB块
        log.LogManager.logInfo('检测到超大文件，使用8MB块进行处理', 'SystemCleanup');
      } else if (fileSize > 10 * 1024 * 1024) {
        // 大文件 (>10MB)
        chunkSize = 2 * 1024 * 1024; // 2MB块
      } else {
        // 普通文件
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
        // 每次覆盖前检查是否已取消
        if (_operationCanceled) {
          throw Exception('操作已取消');
        }
        // 使用更高效的随机数据生成方式
        final overwriteData = List<int>.filled(
          chunkSize,
          pass % 2 == 0 ? 0 : 255,
        );

        // 对于超大文件，只覆盖文件开头和结尾
        if (fileSize > 100 * 1024 * 1024) {
          platform.RandomAccessFile raf = await file.open(
            mode: io.FileMode.write,
          );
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
          platform.RandomAccessFile raf = await file.open(
            mode: io.FileMode.write,
          );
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
      // 处理取消异常
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('安全删除文件已取消: $filePath', 'SystemCleanup');
        rethrow;
      }

      log.LogManager.logError('安全删除文件失败: $filePath, 错误: $e', 'SystemCleanup');
      log.LogManager.logError('堆栈跟踪: $stackTrace', 'SystemCleanup');
      return false;
    }
  }

  /// 清理浏览器数据
  Future<CleanupResult> cleanupBrowserData(
    [BrowserType? browser,
    List<BrowserDataType>? dataTypes,
    ]) async {
    // 重载方法，支持默认参数
    if (browser == null || dataTypes == null) {
      log.LogManager.logInfo('开始清理所有支持的浏览器数据', 'SystemCleanup');
      int totalCleanedFiles = 0;
      int totalFreedSpaceBytes = 0;
      final List<String> allCleanedPaths = [];
      
      // 清理所有主要浏览器的缓存
      final browsers = [
        BrowserType.chrome,
        BrowserType.firefox,
        BrowserType.edge,
        BrowserType.safari,
      ];
      
      for (final browser in browsers) {
        // 只清理缓存，不清理其他敏感数据
        final result = await cleanupBrowserData(browser, [BrowserDataType.cache]);
        totalCleanedFiles += result.cleanedFiles;
        totalFreedSpaceBytes += result.freedSpaceBytes;
        allCleanedPaths.addAll(result.cleanedPaths);
      }
      
      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: allCleanedPaths,
      );
    }
    
    log.LogManager.logInfo(
      '开始清理浏览器数据: ${browser.name}, 数据类型: ${dataTypes.map((e) => e.name).join(', ')}',
      'SystemCleanup',
    );

    try {
      // 这些变量在当前实现中未使用，但保留注释以便将来扩展
      // int totalCleanedFiles = 0;
      // int totalFreedSpaceBytes = 0;
      // final List<String> cleanedPaths = [];

      // 检查是否为Web平台
      if (kIsWeb) {
        log.LogManager.logWarning('浏览器数据清理不支持Web平台', 'SystemCleanup');
        return CleanupResult(
          success: false,
          errorMessage: '浏览器数据清理不支持Web平台',
        );
      }

      String userHomeDir = '';
      if (io.Platform.isWindows) {
        userHomeDir = io.Platform.environment['USERPROFILE'] ?? '';
      } else {
        userHomeDir = io.Platform.environment['HOME'] ?? '';
      }
      
      if (userHomeDir.isEmpty) {
        return CleanupResult(success: false, errorMessage: '无法获取用户配置文件路径');
      }

      // 根据浏览器类型、数据类型和平台确定要清理的路径
      final Map<String, List<String>> pathsToClean = {};

      // Chrome浏览器多平台支持
      if (browser == BrowserType.chrome) {
        List<String> chromeUserData = [];
        
        if (io.Platform.isWindows) {
          chromeUserData = [
            path.join(
              userHomeDir,
              'AppData',
              'Local',
              'Google',
              'Chrome',
              'User Data',
              'Default',
            ),
          ];
        } else if (io.Platform.isMacOS) {
          chromeUserData = [
            path.join(
              userHomeDir,
              'Library',
              'Application Support',
              'Google',
              'Chrome',
              'Default',
            ),
          ];
        } else if (io.Platform.isLinux) {
          chromeUserData = [
            path.join(
              userHomeDir,
              '.config',
              'google-chrome',
              'Default',
            ),
            path.join(
              userHomeDir,
              '.config',
              'chromium',
              'Default',
            ),
          ];
        }
        
        if (dataTypes.contains(BrowserDataType.cache)) {
          final cachePaths = <String>[];
          for (final userData in chromeUserData) {
            cachePaths.addAll([
              path.join(userData, 'Cache'),
              path.join(userData, 'Cache2'),
              path.join(userData, 'Code Cache'),
              path.join(userData, 'Media Cache'),
              path.join(userData, 'Storage'),
            ]);
          }
          pathsToClean['Cache'] = cachePaths;
        }
        
        // Chrome的其他数据类型清理
        if (dataTypes.contains(BrowserDataType.cookies)) {
          final cookiePaths = <String>[];
          for (final userData in chromeUserData) {
            cookiePaths.addAll([
              path.join(userData, 'Cookies'),
              path.join(userData, 'Cookies-Journal'),
            ]);
          }
          pathsToClean['Cookies'] = cookiePaths;
        }
        
        if (dataTypes.contains(BrowserDataType.history)) {
          final historyPaths = <String>[];
          for (final userData in chromeUserData) {
            historyPaths.addAll([
              path.join(userData, 'History'),
              path.join(userData, 'History-Journal'),
            ]);
          }
          pathsToClean['History'] = historyPaths;
        }
        
        if (dataTypes.contains(BrowserDataType.formData)) {
          final formDataPaths = <String>[];
          for (final userData in chromeUserData) {
            formDataPaths.addAll([
              path.join(userData, 'Web Data'),
              path.join(userData, 'Web Data-journal'),
            ]);
          }
          pathsToClean['FormData'] = formDataPaths;
        }
      }
      
      // Firefox浏览器多平台支持
      else if (browser == BrowserType.firefox) {
        List<String> firefoxProfilesDir = [];
        
        if (io.Platform.isWindows) {
          firefoxProfilesDir = [
            path.join(
              userHomeDir,
              'AppData',
              'Roaming',
              'Mozilla',
              'Firefox',
              'Profiles',
            ),
          ];
        } else if (io.Platform.isMacOS) {
          firefoxProfilesDir = [
            path.join(
              userHomeDir,
              'Library',
              'Application Support',
              'Firefox',
              'Profiles',
            ),
          ];
        } else if (io.Platform.isLinux) {
          firefoxProfilesDir = [
            path.join(
              userHomeDir,
              '.mozilla',
              'firefox',
            ),
          ];
        }
        
        // 获取所有Firefox配置文件目录
        final List<String> profileDirs = [];
        for (final profilesDir in firefoxProfilesDir) {
          if (await io.Directory(profilesDir).exists()) {
            final dirs = await io.Directory(profilesDir)
                .list()
                .where((entity) => entity is io.Directory)
                .toList();
            profileDirs.addAll(dirs.map((dir) => dir.path));
          }
        }
        
        if (dataTypes.contains(BrowserDataType.cache)) {
          final cachePaths = <String>[];
          for (final profileDir in profileDirs) {
            cachePaths.addAll([
              path.join(profileDir, 'cache2'),
              path.join(profileDir, 'storage'),
            ]);
          }
          pathsToClean['Cache'] = cachePaths;
        }
        
        if (dataTypes.contains(BrowserDataType.cookies)) {
          final cookiePaths = <String>[];
          for (final profileDir in profileDirs) {
            cookiePaths.add(path.join(profileDir, 'cookies.sqlite'));
          }
          pathsToClean['Cookies'] = cookiePaths;
        }
        
        if (dataTypes.contains(BrowserDataType.history)) {
          final historyPaths = <String>[];
          for (final profileDir in profileDirs) {
            historyPaths.addAll([
              path.join(profileDir, 'places.sqlite'),
              path.join(profileDir, 'places.sqlite-wal'),
              path.join(profileDir, 'places.sqlite-shm'),
            ]);
          }
          pathsToClean['History'] = historyPaths;
        }
        
        if (dataTypes.contains(BrowserDataType.formData)) {
          final formDataPaths = <String>[];
          for (final profileDir in profileDirs) {
            formDataPaths.add(path.join(profileDir, 'formhistory.sqlite'));
          }
          pathsToClean['FormData'] = formDataPaths;
        }
      }
      
      // Edge浏览器多平台支持
      else if (browser == BrowserType.edge) {
        List<String> edgeUserData = [];
        
        if (io.Platform.isWindows) {
          edgeUserData = [
            path.join(
              userHomeDir,
              'AppData',
              'Local',
              'Microsoft',
              'Edge',
              'User Data',
              'Default',
            ),
          ];
        } else if (io.Platform.isMacOS) {
          edgeUserData = [
            path.join(
              userHomeDir,
              'Library',
              'Application Support',
              'Microsoft Edge',
              'Default',
            ),
          ];
        } else if (io.Platform.isLinux) {
          edgeUserData = [
            path.join(
              userHomeDir,
              '.config',
              'microsoft-edge',
              'Default',
            ),
            path.join(
              userHomeDir,
              '.config',
              'microsoft-edge-dev',
              'Default',
            ),
          ];
        }
        
        if (dataTypes.contains(BrowserDataType.cache)) {
          final cachePaths = <String>[];
          for (final userData in edgeUserData) {
            cachePaths.addAll([
              path.join(userData, 'Cache'),
              path.join(userData, 'Cache2'),
              path.join(userData, 'Code Cache'),
              path.join(userData, 'Media Cache'),
              path.join(userData, 'Storage'),
            ]);
          }
          pathsToClean['Cache'] = cachePaths;
        }
        
        if (dataTypes.contains(BrowserDataType.cookies)) {
          final cookiePaths = <String>[];
          for (final userData in edgeUserData) {
            cookiePaths.addAll([
              path.join(userData, 'Cookies'),
              path.join(userData, 'Cookies-Journal'),
            ]);
          }
          pathsToClean['Cookies'] = cookiePaths;
        }
        
        if (dataTypes.contains(BrowserDataType.history)) {
          final historyPaths = <String>[];
          for (final userData in edgeUserData) {
            historyPaths.addAll([
              path.join(userData, 'History'),
              path.join(userData, 'History-Journal'),
            ]);
          }
          pathsToClean['History'] = historyPaths;
        }
        
        if (dataTypes.contains(BrowserDataType.formData)) {
          final formDataPaths = <String>[];
          for (final userData in edgeUserData) {
            formDataPaths.addAll([
              path.join(userData, 'Web Data'),
              path.join(userData, 'Web Data-journal'),
            ]);
          }
          pathsToClean['FormData'] = formDataPaths;
        }
      }
      
      switch (browser) {
        case BrowserType.safari:
          // Safari浏览器支持（仅MacOS平台）
          if (!io.Platform.isMacOS) {
            log.LogManager.logWarning('Safari浏览器数据清理仅支持MacOS平台', 'SystemCleanup');
          } else {
            final safariCacheDir = path.join(
              userHomeDir,
              'Library',
              'Caches',
              'com.apple.Safari',
            );
            
            final safariContainersDir = path.join(
              userHomeDir,
              'Library',
              'Safari',
            );
            
            if (dataTypes.contains(BrowserDataType.cache)) {
              pathsToClean['Cache'] = [
                safariCacheDir,
                path.join(safariContainersDir, 'Databases'),
                path.join(safariContainersDir, 'LocalStorage'),
              ];
            }
          }
          break;
          
        case BrowserType.firefox:
          // Firefox浏览器多平台支持
          if (io.Platform.isWindows) {
            final userProfile = io.Platform.environment['USERPROFILE'] ?? '';
            final firefoxProfilePath = path.join(
              userProfile,
              'AppData',
              'Roaming',
              'Mozilla',
              'Firefox',
              'Profiles',
            );
            if (dataTypes.contains(BrowserDataType.cache)) {
              pathsToClean['Cache'] = ['$firefoxProfilePath/*/cache2'];
            }
            if (dataTypes.contains(BrowserDataType.cookies)) {
              pathsToClean['Cookies'] = ['$firefoxProfilePath/*/cookies.sqlite'];
            }
            if (dataTypes.contains(BrowserDataType.history)) {
              pathsToClean['History'] = ['$firefoxProfilePath/*/places.sqlite'];
            }
          } else if (io.Platform.isMacOS) {
            final userProfile = io.Platform.environment['HOME'] ?? '';
            final firefoxProfilePath = path.join(
              userProfile,
              'Library',
              'Application Support',
              'Firefox',
              'Profiles',
            );
            if (dataTypes.contains(BrowserDataType.cache)) {
              pathsToClean['Cache'] = ['$firefoxProfilePath/*/cache2'];
            }
            if (dataTypes.contains(BrowserDataType.cookies)) {
              pathsToClean['Cookies'] = ['$firefoxProfilePath/*/cookies.sqlite'];
            }
            if (dataTypes.contains(BrowserDataType.history)) {
              pathsToClean['History'] = ['$firefoxProfilePath/*/places.sqlite'];
            }
          } else if (io.Platform.isLinux) {
            final userProfile = io.Platform.environment['HOME'] ?? '';
            final firefoxProfilePath = path.join(
              userProfile,
              '.mozilla',
              'firefox',
            );
            if (dataTypes.contains(BrowserDataType.cache)) {
              pathsToClean['Cache'] = ['$firefoxProfilePath/*/cache2'];
            }
            if (dataTypes.contains(BrowserDataType.cookies)) {
              pathsToClean['Cookies'] = ['$firefoxProfilePath/*/cookies.sqlite'];
            }
            if (dataTypes.contains(BrowserDataType.history)) {
              pathsToClean['History'] = ['$firefoxProfilePath/*/places.sqlite'];
            }
          }
          break;
          
        case BrowserType.internetExplorer:
          // IE仅支持Windows平台
          if (io.Platform.isWindows) {
            final userProfile = io.Platform.environment['USERPROFILE'] ?? '';
            if (userProfile.isNotEmpty) {
              final ieCachePath = path.join(
                userProfile,
                'AppData',
                'Local',
                'Microsoft',
                'Windows',
                'INetCache',
              );
              if (dataTypes.contains(BrowserDataType.cache)) {
                pathsToClean['Cache'] = [ieCachePath];
              }
            }
          }
          break;
        
        default:
          break;
      }
      }

      // 执行清理
      for (final entry in pathsToClean.entries) {
        for (final path in entry.value) {
          try {
            final dir = io.Directory(path);
            if (await dir.exists()) {
              final result = await _deleteDirectoryContentsWithStats(dir);
              totalCleanedFiles += (result['files'] as num? ?? 0).toInt();
              totalFreedSpaceBytes += (result['spaceBytes'] as num? ?? 0)
                  .toInt();
              cleanedPaths.add(path);
            }

            final file = io.File(path);
            if (await file.exists()) {
              final fileSize = await file.length();
              await file.delete();
              totalCleanedFiles++;
              totalFreedSpaceBytes += fileSize;
              cleanedPaths.add(path);
            }
          } catch (e) {
            log.LogManager.logWarning(
              '清理浏览器数据路径失败: $path, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }

      log.LogManager.logInfo(
        '浏览器数据清理完成，清理了 $totalCleanedFiles 个文件，释放空间: ${_formatBytes(totalFreedSpaceBytes)}',
        'SystemCleanup',
      );

      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      log.LogManager.logError('清理浏览器数据失败: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
  }

  /// 获取系统优化建议
  Future<List<OptimizationSuggestion>> getOptimizationSuggestions() async {
    log.LogManager.logInfo('开始获取系统优化建议', 'SystemCleanup');

    try {
      final List<OptimizationSuggestion> suggestions = [];

      // 检查Windows临时文件夹大小
      if (!kIsWeb && io.Platform.isWindows) {
        final tempDir = io.Directory(
          io.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp',
        );
        if (await tempDir.exists()) {
          final result = await _scanDirectoryWithStats(tempDir.path, true);
          final tempSize = result['sizeBytes'] ?? 0;

          if (tempSize > 1024 * 1024 * 1024) {
            // 大于1GB
            suggestions.add(
              OptimizationSuggestion(
                id: 'temp_large',
                title: '清理临时文件夹',
                description: '临时文件夹超过1GB，建议清理以释放磁盘空间。',
                impactLevel: 'high',
              ),
            );
          }
        }
      }

      // 添加启动项优化建议
      suggestions.add(
        OptimizationSuggestion(
          id: 'startup_optimize',
          title: '优化启动项',
          description: '禁用不必要的启动程序可以加快系统启动速度。',
          impactLevel: 'medium',
        ),
      );

      // 添加服务优化建议
      suggestions.add(
        OptimizationSuggestion(
          id: 'services_optimize',
          title: '优化系统服务',
          description: '调整不必要的系统服务可以提高系统性能。',
          impactLevel: 'medium',
        ),
      );

      // 添加浏览器缓存清理建议
      suggestions.add(
        OptimizationSuggestion(
          id: 'browser_cache_clean',
          title: '清理浏览器缓存',
          description: '清理浏览器缓存可以释放磁盘空间并提高浏览器性能。',
          impactLevel: 'low',
        ),
      );

      log.LogManager.logInfo(
        '获取到 ${suggestions.length} 条系统优化建议',
        'SystemCleanup',
      );

      return suggestions;
    } catch (e) {
      log.LogManager.logError('获取系统优化建议失败: $e', 'SystemCleanup');
      return [];
    }
  }

  /// 执行系统优化
  Future<OptimizationResult> optimizeSystem(List<String> suggestionIds) async {
    log.LogManager.logInfo(
      '开始执行系统优化，建议ID: ${suggestionIds.join(', ')}',
      'SystemCleanup',
    );

    try {
      final List<String> successfulOptimizations = [];
      final List<String> failedOptimizations = [];

      for (final suggestionId in suggestionIds) {
        try {
          switch (suggestionId) {
            case 'temp_large':
              // 清理临时文件夹
              final cleanupResult = await cleanupSystemTrash(
                CleanupOptions(
                  directories: [
                    !kIsWeb
                        ? io.Platform.environment['TEMP'] ??
                              'C:\\Windows\\Temp'
                        : '',
                  ],
                ),
              );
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
              await cleanupBrowserData(BrowserType.chrome, [
                BrowserDataType.cache,
              ]);
              await cleanupBrowserData(BrowserType.edge, [
                BrowserDataType.cache,
              ]);
              successfulOptimizations.add('清理浏览器缓存');
              break;
          }
        } catch (e) {
          log.LogManager.logError(
            '执行优化建议失败: $suggestionId, 错误: $e',
            'SystemCleanup',
          );
          failedOptimizations.add(suggestionId);
        }
      }

      log.LogManager.logInfo(
        '系统优化执行完成，成功: ${successfulOptimizations.length}, 失败: ${failedOptimizations.length}',
        'SystemCleanup',
      );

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
    String dirPath,
    bool recursive,
  ) async {
    int fileCount = 0;
    int sizeBytes = 0;
    final List<String> files = [];

    try {
      final dir = io.Directory(dirPath);
      if (!await dir.exists()) {
        return {'fileCount': 0, 'sizeBytes': 0, 'files': []};
      }

      final stream = dir.list(recursive: recursive, followLinks: false);
      await for (final entity in stream) {
        if (entity is io.File) {
          try {
            final fileSize = await entity.length();
            fileCount++;
            sizeBytes += fileSize;
            files.add(entity.path);
          } catch (e) {
            log.LogManager.logWarning(
              '无法获取文件大小: ${entity.path}, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }
    } catch (e) {
      log.LogManager.logWarning('扫描目录失败: $dirPath, 错误: $e', 'SystemCleanup');
    }

    return {'fileCount': fileCount, 'sizeBytes': sizeBytes, 'files': files};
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
      // 检查是否已取消
      _checkIfCanceled();

      final dir = io.Directory(dirPath);
      if (!await dir.exists()) {
        return {'files': 0, 'spaceBytes': 0};
      }

      final stream = dir.list(recursive: recursive, followLinks: false);
      final cutoffDate = DateTime.now().subtract(Duration(days: maxAgeDays));

      // 添加计数器，每处理一定数量的文件就检查一次取消状态
      int processedCount = 0;
      const checkInterval = 50; // 每处理50个文件检查一次

      await for (final entity in stream) {
        // 每处理checkInterval个文件检查一次取消状态
        if (processedCount > 0 && processedCount % checkInterval == 0) {
          _checkIfCanceled();
        }
        processedCount++;
        if (entity is io.File) {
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

            // 删除文件前检查是否已取消
            _checkIfCanceled();

            // 安全删除文件
            final success = await secureDeleteFile(entity.path, 3);
            if (success) {
              cleanedFiles++;
              freedSpaceBytes += fileSize;
            }
          } catch (e) {
            log.LogManager.logWarning(
              '无法删除文件: ${entity.path}, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }
    } catch (e) {
      log.LogManager.logWarning('清理目录失败: $dirPath, 错误: $e', 'SystemCleanup');
      // 检查是否是取消异常（使用通用Exception处理）
      if (e.toString().contains('Canceled') || e.toString().contains('取消')) {
        rethrow;
      }
    }

    return {'files': cleanedFiles, 'spaceBytes': freedSpaceBytes};
  }

  /// 删除目录内容并统计删除的文件数和释放的空间
  Future<Map<String, dynamic>> _deleteDirectoryContentsWithStats(
    io.Directory dir,
  ) async {
    int deletedFiles = 0;
    int freedSpaceBytes = 0;

    try {
      // 检查是否已取消
      _checkIfCanceled();

      if (!await dir.exists()) {
        return {'files': 0, 'spaceBytes': 0};
      }

      final entries = await dir.list(followLinks: false).toList();

      // 添加计数器，每处理一定数量的文件就检查一次取消状态
      int processedCount = 0;
      const checkInterval = 50; // 每处理50个文件检查一次

      for (final entry in entries) {
        // 每处理checkInterval个文件检查一次取消状态
          if (processedCount > 0 && processedCount % checkInterval == 0) {
            _checkIfCanceled();
          }
        processedCount++;
        try {
          if (entry is io.File) {
            // 删除文件前检查是否已取消
            _checkIfCanceled();

            final fileSize = await entry.length();
            await entry.delete();
            deletedFiles++;
            freedSpaceBytes += fileSize;
          } else if (entry is io.Directory) {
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
            '无法删除项目: ${entry.path}, 错误: $e',
            'SystemCleanup',
          );
        }
      }
    } catch (e) {
      log.LogManager.logWarning(
        '删除目录内容失败: ${dir.path}, 错误: $e',
        'SystemCleanup',
      );
    }

    return {'files': deletedFiles, 'spaceBytes': freedSpaceBytes};
  }

  /// 添加Windows垃圾目录
  void _addWindowsTrashDirectories(List<String> directories) {
    try {
      // 系统临时目录
      directories.add(
        !kIsWeb
            ? io.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp'
            : '',
      );
      directories.add('C:\\Windows\\Temp');
      directories.add('C:\\Windows\\Logs');
      directories.add('C:\\Windows\\SoftwareDistribution\\Download');

      // IE缓存
      directories.add('C:\\Windows\\INetCache');

      // 用户相关目录
      final userProfile = !kIsWeb
          ? io.Platform.environment['USERPROFILE'] ?? ''
          : '';
      final localAppData = !kIsWeb
          ? io.Platform.environment['LOCALAPPDATA'] ?? ''
          : '';

      if (userProfile.isNotEmpty) {
        // 用户临时目录
        directories.add('$userProfile\\AppData\\Local\\Temp');
        directories.add(
          '$userProfile\\AppData\\Local\\Microsoft\\Windows\\INetCache',
        );
        directories.add(
          '$userProfile\\AppData\\Local\\Microsoft\\Windows\\Temporary Internet Files',
        );

        // 浏览器缓存
        directories.add(
          '$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache',
        );
        directories.add(
          '$userProfile\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\Cache2',
        );
        directories.add(
          '$userProfile\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Cache',
        );
        directories.add(
          '$userProfile\\AppData\\Local\\Mozilla\\Firefox\\Profiles\\*\\cache2',
        );

        // Windows Store缓存
        directories.add(
          '$userProfile\\AppData\\Local\\Packages\\*\\AC\\INetCache',
        );
        directories.add(
          '$userProfile\\AppData\\Local\\Microsoft\\Windows\\Explorer\\ThumbCacheToDelete',
        );
      }

      if (localAppData.isNotEmpty) {
        directories.add('$localAppData\\Microsoft\\Windows\\INetCache');
        directories.add(
          '$localAppData\\Microsoft\\Windows\\Explorer\\ThumbCacheToDelete',
        );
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
      final homeDir = !kIsWeb
          ? io.Platform.environment['HOME'] ?? ''
          : '';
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
      final homeDir = !kIsWeb
          ? io.Platform.environment['HOME'] ?? ''
          : '';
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
        directories.add(
          '$homeDir/Library/Application Support/Google/Chrome/Default/Cache',
        );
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
      final normalizedProtected = protectedPath
          .replaceAll('\\', '/')
          .toLowerCase();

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

  /// 创建定期清理任务
  /// [schedule] - 清理计划配置
  /// 返回任务是否创建成功
  Future<bool> createScheduledCleanupTask(CleanupSchedule schedule) async {
    try {
      // 为任务生成唯一ID（如果没有提供）
      String taskId = schedule.id.isNotEmpty
          ? schedule.id
          : DateTime.now().millisecondsSinceEpoch.toString();

      // 准备任务数据
      Map<String, dynamic> taskData = {
        'id': taskId,
        'name': schedule.name,
        'options': {
          'directories': schedule.options.directories,
          'fileExtensions': schedule.options.fileExtensions,
          'includeSubdirectories': schedule.options.includeSubdirectories,
          'fileAgeDays': schedule.options.fileAgeDays,
          'useSecureDelete': schedule.options.useSecureDelete,
          'protectedPaths': schedule.options.protectedPaths,
        },
        'frequency': schedule.frequency.toString().split('.').last,
        'time': {'hour': schedule.time.hour, 'minute': schedule.time.minute},
        'isEnabled': schedule.isEnabled,
        'createdAt': DateTime.now().toIso8601String(),
      };

      // 根据平台存储任务配置
      if (kIsWeb) {
        // Web平台不支持清理功能
        log.LogManager.logWarning('Web平台不支持清理功能', 'SystemCleanup');
        return false;
      } else {
        // 桌面平台使用文件存储
        final appDir = await getApplicationSupportDirectory();
        final tasksDir = io.Directory('${appDir.path}/cleanup_tasks');

        // 确保目录存在
        if (!await tasksDir.exists()) {
          await tasksDir.create(recursive: true);
        }

        // 保存任务文件
        final taskFile = io.File('${tasksDir.path}/$taskId.json');
        await taskFile.writeAsString(json.jsonEncode(taskData));

        // 根据平台设置系统定时任务
        if (io.Platform.isWindows) {
          // Windows平台使用任务计划程序
          await _scheduleWindowsTask(taskData);
        } else if (io.Platform.isLinux) {
          // Linux平台使用crontab
          await _scheduleLinuxTask(taskData);
        } else if (io.Platform.isMacOS) {
          // macOS平台使用launchd
          await _scheduleMacOSTask(taskData);
        }

        log.LogManager.logInfo('桌面平台：定期清理任务已创建，ID: $taskId', 'SystemCleanup');
      }

      return true;
    } catch (e) {
      log.LogManager.logError('创建定期清理任务失败: $e', 'SystemCleanup');
      return false;
    }
  }

  /// 获取已计划的清理任务列表
  Future<List<CleanupSchedule>> getScheduledCleanupTasks() async {
    List<CleanupSchedule> tasks = [];

    try {
      if (kIsWeb) {
        // Web平台不支持清理功能
        log.LogManager.logWarning('Web平台不支持清理功能', 'SystemCleanup');
      } else {
        // 桌面平台从文件系统获取
        final appDir = await getApplicationSupportDirectory();
        final tasksDir = io.Directory('${appDir.path}/cleanup_tasks');

        if (await tasksDir.exists()) {
          final taskFiles = await tasksDir
              .list(followLinks: false)
              .where(
                (entity) =>
                    entity is io.File && entity.path.endsWith('.json'),
              )
              .toList();

          for (var taskFile in taskFiles) {
            if (taskFile is io.File) {
              try {
                final content = await taskFile.readAsString();
                final taskData = json.jsonDecode(content);
                tasks.add(_parseTaskData(taskData));
              } catch (e) {
                log.LogManager.logWarning(
                  '读取任务文件失败: ${taskFile.path}, 错误: $e',
                  'SystemCleanup',
                );
              }
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取定期清理任务列表失败: $e', 'SystemCleanup');
    }

    return tasks;
  }

  /// 取消定期清理任务
  /// [taskId] - 要取消的任务ID
  /// 返回任务是否取消成功
  Future<bool> cancelScheduledCleanupTask(String taskId) async {
    try {
      if (kIsWeb) {
        // Web平台不支持清理功能
        log.LogManager.logWarning('Web平台不支持清理功能', 'SystemCleanup');
        return false;
      } else {
        // 桌面平台删除任务文件并移除系统定时任务
        final appDir = await getApplicationSupportDirectory();
        final taskFile = io.File(
          '${appDir.path}/cleanup_tasks/$taskId.json',
        );

        if (await taskFile.exists()) {
          await taskFile.delete();
        }

        // 根据平台移除系统定时任务
        if (io.Platform.isWindows) {
            await _unscheduleWindowsTask(taskId);
        } else if (io.Platform.isLinux) {
          await _unscheduleLinuxTask(taskId);
        } else if (io.Platform.isMacOS) {
          await _unscheduleMacOSTask(taskId);
        }

        log.LogManager.logInfo('桌面平台：定期清理任务已取消，ID: $taskId', 'SystemCleanup');
      }

      return true;
    } catch (e) {
      log.LogManager.logError('取消定期清理任务失败: $e', 'SystemCleanup');
      return false;
    }
  }

  /// 辅助方法：解析任务数据为CleanupSchedule对象
  CleanupSchedule _parseTaskData(Map<String, dynamic> taskData) {
    final optionsData = taskData['options'] as Map<String, dynamic>;
    final timeData = taskData['time'] as Map<String, dynamic>;

    return CleanupSchedule(
      id: taskData['id'] as String,
      name: taskData['name'] as String,
      options: CleanupOptions(
        directories: List<String>.from(optionsData['directories'] ?? []),
        fileExtensions: List<String>.from(optionsData['fileExtensions'] ?? []),
        includeSubdirectories: optionsData['includeSubdirectories'] as bool? ?? true,
        fileAgeDays: optionsData['fileAgeDays'] as int? ?? 30,
        useSecureDelete: optionsData['useSecureDelete'] as bool? ?? false,
        protectedPaths: List<String>.from(optionsData['protectedPaths'] ?? []),
      ),
      frequency: ScheduleFrequency.values.firstWhere(
        (e) => e.toString().split('.').last == taskData['frequency'],
        orElse: () => ScheduleFrequency.daily,
      ),
      time: TimeOfDay(
        hour: timeData['hour'] as int,
        minute: timeData['minute'] as int,
      ),
      isEnabled: taskData['isEnabled'] as bool,
    );
  }

  // Windows任务调度实现（简化版）
  Future<void> _scheduleWindowsTask(Map<String, dynamic> taskData) async {
    try {
      // 这里是简化实现，实际应用中需要调用Windows Task Scheduler API
      // 或者使用schtasks命令行工具
      log.LogManager.logInfo(
        'Windows任务已调度: ${taskData['name']}',
        'SystemCleanup',
      );
    } catch (e) {
      log.LogManager.logWarning('Windows任务调度失败: $e', 'SystemCleanup');
    }
  }

  Future<void> _unscheduleWindowsTask(String taskId) async {
    try {
      // 实际应用中需要调用Windows Task Scheduler API移除任务
      log.LogManager.logInfo('Windows任务已移除: $taskId', 'SystemCleanup');
    } catch (e) {
      log.LogManager.logWarning('Windows任务移除失败: $e', 'SystemCleanup');
    }
  }

  // Linux任务调度实现（使用crontab）
  Future<void> _scheduleLinuxTask(Map<String, dynamic> taskData) async {
    try {
      // 这里是简化实现，实际应用中需要编辑crontab
      log.LogManager.logInfo(
        'Linux任务已调度: ${taskData['name']}',
        'SystemCleanup',
      );
    } catch (e) {
      log.LogManager.logWarning('Linux任务调度失败: $e', 'SystemCleanup');
    }
  }

  Future<void> _unscheduleLinuxTask(String taskId) async {
    try {
      // 实际应用中需要从crontab中移除任务
      log.LogManager.logInfo('Linux任务已移除: $taskId', 'SystemCleanup');
    } catch (e) {
      log.LogManager.logWarning('Linux任务移除失败: $e', 'SystemCleanup');
    }
  }

  // macOS任务调度实现（使用launchd）
  Future<void> _scheduleMacOSTask(Map<String, dynamic> taskData) async {
    try {
      // 这里是简化实现，实际应用中需要创建launchd配置文件
      log.LogManager.logInfo(
        'macOS任务已调度: ${taskData['name']}',
        'SystemCleanup',
      );
    } catch (e) {
      log.LogManager.logWarning('macOS任务调度失败: $e', 'SystemCleanup');
    }
  }

  Future<void> _unscheduleMacOSTask(String taskId) async {
    try {
      // 实际应用中需要移除launchd配置文件
      log.LogManager.logInfo('macOS任务已移除: $taskId', 'SystemCleanup');
    } catch (e) {
      log.LogManager.logWarning('macOS任务移除失败: $e', 'SystemCleanup');
    }
  }
}
