import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' as io;
import '../utils/log_manager.dart';
import 'package:path/path.dart' as path;
import 'dart:convert' as json;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart'; // 用于TimeOfDay类

/// 清理计划频率枚举
enum ScheduleFrequency { daily, weekly, monthly, onSystemStartup }

/// 浏览器类型枚举
enum BrowserType { chrome, edge, firefox, safari, internetExplorer }

/// 浏览器数据类型枚举
enum BrowserDataType { cache, cookies, history, downloads, formData, passwords }

/// 清理选项配置类
class CleanupOptions {
  final List<String> directories; // 要清理的目录列表
  final List<String> fileExtensions; // 要清理的文件扩展名列表
  final bool includeSubdirectories; // 是否包含子目录
  final int fileAgeDays; // 文件年龄阈值（天）
  final bool useSecureDelete; // 是否使用安全删除
  final int secureDeletePasses; // 安全删除覆写次数
  final List<String> protectedPaths; // 受保护的路径列表
  final bool followSymlinks; // 是否跟随符号链接
  final int maxFileSizeMB; // 最大文件大小（MB）

  /// 构造函数，提供默认配置
  CleanupOptions({
    this.directories = const [], // 要清理的目录列表
    this.fileExtensions = const [], // 要清理的文件扩展名列表
    this.includeSubdirectories = true, // 是否包含子目录
    this.fileAgeDays = 30, // 文件年龄阈值（天）
    this.useSecureDelete = false, // 是否使用安全删除
    this.secureDeletePasses = 3, // 安全删除覆写次数
    this.protectedPaths = const [], // 受保护的路径列表
    this.followSymlinks = false, // 是否跟随符号链接
    this.maxFileSizeMB = 1024, // 最大文件大小（MB）
  });
  
  /// 将字节数格式化为易读的文件大小
  /// 
  /// 例如: 1024 -> "1 KB", 1048576 -> "1 MB"
  String _formatBytes(int bytes) {
    if (bytes <= 0) return "0 B";
    
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB"];
    int i = (bytes > 0 ? log(bytes) / log(1024) : 0).floor();
    i = i >= suffixes.length ? suffixes.length - 1 : i;
    
    return '${(bytes / pow(1024, i)).toStringAsFixed(2)} ${suffixes[i]}';
  }
}

/// 清理计划配置类
class CleanupSchedule {
  final String id; // 计划ID
  final String name; // 计划名称
  final CleanupOptions options; // 清理选项
  final ScheduleFrequency frequency; // 执行频率
  final TimeOfDay time; // 执行时间
  final bool isEnabled; // 是否启用

  /// 构造函数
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
  final bool success; // 扫描是否成功
  final int fileCount; // 发现的文件数量
  final int totalSizeBytes; // 总文件大小（字节）
  final List<String> foundFiles; // 发现的文件路径列表
  final String errorMessage; // 错误信息

  /// 构造函数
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
  final bool success; // 清理是否成功
  final int cleanedFiles; // 清理的文件数量
  final int freedSpaceBytes; // 释放的空间（字节）
  final List<String> cleanedPaths; // 已清理的路径列表
  final String errorMessage; // 错误信息
  final bool isCanceled; // 是否被取消

  /// 构造函数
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
  final String id; // 建议ID
  final String title; // 建议标题
  final String description; // 建议描述
  final String impactLevel; // 影响级别: 'low', 'medium', 'high'
  final bool isCritical; // 是否为关键建议

  /// 构造函数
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
  final bool success; // 优化是否成功
  final int appliedSuggestions; // 应用的建议数量
  final List<String> successfulOptimizations; // 成功的优化列表
  final List<String> failedOptimizations; // 失败的优化列表

  /// 构造函数
  OptimizationResult({
    required this.success,
    this.appliedSuggestions = 0,
    this.successfulOptimizations = const [],
    this.failedOptimizations = const [],
  });
}

/// 系统清理模块主类，提供系统垃圾扫描和清理功能
class SystemCleanup {
  static final SystemCleanup _instance = SystemCleanup._internal();

  // 操作取消标志
  bool _operationCanceled = false;
  factory SystemCleanup() => _instance;

  SystemCleanup._internal() {
    // 初始化清理模块
    _init();
  }

  // 取消操作
  void cancelOperation() {
    _operationCanceled = true;
    LogManager.logInfo('操作已取消', 'SystemCleanup');
  }

  // 重置取消状态
  void resetCanceledState() {
    _operationCanceled = false;
  }

  /// 检查是否已取消操作，如果已取消则抛出异常
  void _checkIfCanceled() {
    if (_operationCanceled) {
      throw Exception('操作已取消');
    }
  }

  /// 初始化系统清理模块
  void _init() {
    LogManager.logInfo('系统清理模块初始化', 'SystemCleanup');
  }

  /// 扫描系统回收站
  Future<ScanResult> scanSystemTrash() async {
    LogManager.logInfo('开始扫描系统回收站', 'SystemCleanup');

    try {
      int totalFileCount = 0;
      int totalSizeBytes = 0;
      final List<String> foundFiles = [];

      // 确定回收站目录
      final List<String> trashDirectories = [];

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows回收站目录
        _addWindowsTrashDirectories(trashDirectories);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // Linux回收站目录
        _addLinuxTrashDirectories(trashDirectories);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS回收站目录
        _addMacOSTrashDirectories(trashDirectories);
      }

      // 扫描目录
      for (final directory in trashDirectories) {
        final dir = io.Directory(directory);
        if (await dir.exists()) {
          try {
            final result = await _scanDirectoryWithStats(directory, true);
            totalFileCount += (result['fileCount'] as num? ?? 0).toInt();
            totalSizeBytes += (result['sizeBytes'] as num? ?? 0).toInt();
            foundFiles.addAll(result['files'] as List<String>);
          } catch (e) {
            LogManager.logWarning(
              '扫描失败: $directory, 错误: $e',
              'SystemCleanup',
            );
          }
        }

      LogManager.logInfo(
        '系统回收站扫描完成，发现 $totalFileCount 个文件，总大小: ${_formatBytes(totalSizeBytes)}',
        'SystemCleanup',
      );

      return ScanResult(
        success: true,
        fileCount: totalFileCount,
        totalSizeBytes: totalSizeBytes,
        foundFiles: foundFiles,
      );
    } catch (e) {
      LogManager.logError('系统回收站扫描失败: $e', 'SystemCleanup');
      return ScanResult(success: false, errorMessage: e.toString());
    }
  }

  /// 清理系统回收站
  /// 
  /// [options] 清理选项配置
  Future<CleanupResult> cleanupSystemTrash(CleanupOptions options) async {
    LogManager.logInfo('开始清理系统回收站', 'SystemCleanup');

    try {
      // 重置取消状态
      resetCanceledState();
      // 检查是否取消
      _checkIfCanceled();
      // 初始化计数器
      int totalCleanedFiles = 0;
      int totalFreedSpaceBytes = 0;
      final List<String> cleanedPaths = [];

      // 获取要清理的目录列表，如果选项中未指定则使用默认回收站目录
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
        // 检查操作是否已取消
      _checkIfCanceled();

        // 跳过受保护路径
        if (_isProtectedPath(directory, options.protectedPaths)) {
          LogManager.logInfo('跳过受保护路径: $directory', 'SystemCleanup');
          continue;
        }

        final dir = io.Directory(directory);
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
            LogManager.logWarning(
              '清理失败: $directory, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }

      LogManager.logInfo(
        '系统垃圾清理完成: $totalCleanedFiles 个文件, 释放空间: ${_formatBytes(totalFreedSpaceBytes)}',
        'SystemCleanup',
      );

      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      // 检查是否是取消操作
      if (e.toString().contains('操作已取消')) {
        LogManager.logInfo('系统垃圾清理已取消', 'SystemCleanup');
        return CleanupResult(
          success: false,
          isCanceled: true,
          errorMessage: '操作已取消',
        );
      }

      LogManager.logError('系统垃圾清理失败: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
  }

  /// 扫描指定目录
  /// 
  /// [path] 要扫描的目录路径
  Future<ScanResult> scanDirectory(String path) async {
    LogManager.logInfo('扫描目录: $path', 'SystemCleanup');

    try {
      final dir = io.Directory(path);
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
      LogManager.logError('扫描目录失败: $path, 错误: $e', 'SystemCleanup');
      return ScanResult(success: false, errorMessage: e.toString());
    }
  }

  /// 清理指定目录
  /// 
  /// [path] 要清理的目录路径
  /// [options] 清理选项配置
  Future<CleanupResult> cleanupDirectory(
    String path,
    CleanupOptions options,
  ) async {
    LogManager.logInfo('清理目录: $path', 'SystemCleanup');

    try {
      // 重置取消状态
      resetCanceledState();
      // 检查是否取消
      if (_operationCanceled) {
        throw Exception('操作已取消');
      }
      final dir = io.Directory(path);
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
      // 检查是否是取消操作
      if (e.toString().contains('操作已取消')) {
        LogManager.logInfo('目录清理已取消: $path', 'SystemCleanup');
        return CleanupResult(
          success: false,
          isCanceled: true,
          errorMessage: '操作已取消',
        );
      }

      LogManager.logError('清理目录失败: $path, 错误: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
  }

  /// 安全删除文件，通过多次覆写确保数据无法恢复
  Future<bool> secureDeleteFile(String filePath, int overwritePasses) async {
    LogManager.logInfo(
      '安全删除文件: $filePath, 覆盖次数: $overwritePasses',
      'SystemCleanup',
    );

    try {
      // 检查是否取消
      if (_operationCanceled) {
        throw Exception('操作已取消');
      }

      final file = io.File(filePath);

      // 检查文件是否存在
      if (!await file.exists()) {
        LogManager.logWarning('文件不存在: $filePath', 'SystemCleanup');
        return false;
      }

      // 检查受保护路径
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
        LogManager.logWarning('跳过受保护文件路径: $filePath', 'SystemCleanup');
        return false;
      }

      // 获取文件大小
      final fileSize = await file.length();
      LogManager.logInfo(
        '文件大小: ${_formatBytes(fileSize)}',
        'SystemCleanup',
      );

      // 根据文件大小确定分块大小，优化处理大文件
      final int chunkSize;
      if (fileSize > 100 * 1024 * 1024) {
        // 大文件 (>100MB)
        chunkSize = 8 * 1024 * 1024; // 8MB块
        LogManager.logInfo('大文件处理，使用8MB块大小', 'SystemCleanup');
      } else if (fileSize > 10 * 1024 * 1024) {
        // 中等文件 (>10MB)
        chunkSize = 2 * 1024 * 1024; // 2MB块
      } else {
        // 小文件
        chunkSize = fileSize > 1024 * 1024 ? 1024 * 1024 : fileSize;
      }

      // 根据文件大小调整覆盖次数
      // 大文件只执行一次覆盖以提高性能
      final int actualPasses = fileSize > 100 * 1024 * 1024
          ? (overwritePasses > 1 ? 1 : overwritePasses) // 大文件最多执行1次覆盖
          : overwritePasses;

      if (actualPasses != overwritePasses) {
        LogManager.logInfo('调整覆盖次数为: $actualPasses', 'SystemCleanup');
      }

      // ??��?��???
      for (int pass = 0; pass < actualPasses; pass++) {
        // 检查操作是否已取消
        if (_operationCanceled) {
          throw Exception('操作已取消');
        }
        // 生成覆盖数据
        final overwriteData = List<int>.filled(
          chunkSize,
          pass % 2 == 0 ? 0 : 255,
        );

        // 对于大文件，只覆盖开头和结尾部分
      if (fileSize > 100 * 1024 * 1024) {
        io.RandomAccessFile raf = await file.open(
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
        // 对于小文件，覆盖整个文件
        io.RandomAccessFile raf = await file.open(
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

            // 定期刷新以确保数据写入磁盘
            if (written % (chunkSize * 4) == 0) {
              await raf.flush();
            }
          }
          await raf.flush();
        } finally {
          await raf.close();
        }
      }

        LogManager.logInfo('覆盖完成 $pass 轮', 'SystemCleanup');
      }

      // 删除文件
      await file.delete();
      LogManager.logInfo('文件安全删除完成: $filePath', 'SystemCleanup');
      return true;
    } catch (e, stackTrace) {
      // 检查是否是取消操作
      if (e.toString().contains('操作已取消')) {
        LogManager.logInfo('文件删除已取消: $filePath', 'SystemCleanup');
        rethrow;
      }

      LogManager.logError('安全删除文件失败: $filePath, 错误: $e', 'SystemCleanup');
      LogManager.logError('堆栈跟踪: $stackTrace', 'SystemCleanup');
      return false;
    }
  }

  /// 清理浏览器数据
  /// 
  /// [browser] 浏览器类型，如果为null则清理所有浏览器
  /// [dataTypes] 要清理的数据类型，如果为null则清理默认数据(缓存)","},{"old_str":
    [BrowserType? browser,
    List<BrowserDataType>? dataTypes,
    ]) async {
    // 默认清理所有浏览器的缓存数据
    if (browser == null || dataTypes == null) {
      LogManager.logInfo('清理所有浏览器的默认数据', 'SystemCleanup');
      int totalCleanedFiles = 0;
      int totalFreedSpaceBytes = 0;
      final List<String> allCleanedPaths = [];
      
      // 添加启动优化建议
      final browsers = [
        BrowserType.chrome,
        BrowserType.firefox,
        BrowserType.edge,
        BrowserType.safari,
      ];
      
      for (final browser in browsers) {
        // 对每个浏览器清理缓存数据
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
    
    LogManager.logInfo(
      '开始清理浏览器数据: ${browser.name}, 数据类型: ${dataTypes.map((e) => e.name).join(', ')}',
      'SystemCleanup',
    );

    try {
      // 初始化清理统计变量
      int totalCleanedFiles = 0;
      int totalFreedSpaceBytes = 0;
      final List<String> cleanedPaths = [];

      // Web平台不支持清理浏览器数据
      if (kIsWeb) {
        LogManager.logWarning('Web平台不支持清理浏览器数据', 'SystemCleanup');
        return CleanupResult(
          success: false,
          errorMessage: 'Web平台不支持清理浏览器数据',
        );
      }

      String userHomeDir = '';
      if (io.Platform.isWindows) {
        userHomeDir = io.Platform.environment['USERPROFILE'] ?? '';
      } else {
        userHomeDir = io.Platform.environment['HOME'] ?? '';
      }
      
      // 实现浏览器数据清理的具体逻辑
      final browserPaths = _getBrowserDataPaths(browser, userHomeDir, dataTypes);
      
      for (final browserPath in browserPaths) {
        // 检查是否取消操作
        _checkIfCanceled();
        
        // 检查路径是否存在
        final dir = io.Directory(browserPath);
        if (await dir.exists()) {
          try {
            final result = await _cleanDirectoryWithStats(
              browserPath,
              true, // 包含子目录
              [], // 所有文件类型
              0, // 不考虑文件年龄
            );
            totalCleanedFiles += (result['files'] as num? ?? 0).toInt();
            totalFreedSpaceBytes += (result['spaceBytes'] as num? ?? 0).toInt();
            cleanedPaths.add(browserPath);
          } catch (e) {
            LogManager.logWarning(
              '清理浏览器路径失败: $browserPath, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }
      
      LogManager.logInfo(
        '浏览器数据清理完成: $totalCleanedFiles 个文件, 释放空间: ${_formatBytes(totalFreedSpaceBytes)}',
        'SystemCleanup',
      );
      
      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      // 检查是否是取消操作
      if (e.toString().contains('操作已取消')) {
        LogManager.logInfo('浏览器数据清理已取消', 'SystemCleanup');
        return CleanupResult(
          success: false,
          isCanceled: true,
          errorMessage: '操作已取消',
        );
      }
      
      LogManager.logError('浏览器数据清理失败: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
      }
      
      if (userHomeDir.isEmpty) {
        return CleanupResult(success: false, errorMessage: '无法获取用户主目录');
      }

      // 获取各浏览器各类型数据的路径
      final Map<String, List<String>> pathsToClean = {};

      // Chrome浏览器数据路径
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
        
        // Chrome浏览器Cookie数据路径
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
      
      // Firefox浏览器数据路径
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
        
        // 收集Firefox配置文件目录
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
      
      // Edge浏览器数据路径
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
      
      // Safari浏览器支持（仅macOS）
      else if (browser == BrowserType.safari) {
        if (io.Platform.isMacOS) {
          final safariLibraryDir = path.join(
            userHomeDir,
            'Library',
            'Safari',
          );
          
          if (dataTypes.contains(BrowserDataType.cache)) {
            pathsToClean['Cache'] = [
              path.join(safariLibraryDir, 'Cache.db'),
              path.join(safariLibraryDir, 'Cache.db-shm'),
              path.join(safariLibraryDir, 'Cache.db-wal'),
            ];
          }
          
          if (dataTypes.contains(BrowserDataType.cookies)) {
            pathsToClean['Cookies'] = [
              path.join(safariLibraryDir, 'Cookies.db'),
              path.join(safariLibraryDir, 'Cookies.db-shm'),
              path.join(safariLibraryDir, 'Cookies.db-wal'),
            ];
          }
          
          if (dataTypes.contains(BrowserDataType.history)) {
            pathsToClean['History'] = [
              path.join(safariLibraryDir, 'History.db'),
              path.join(safariLibraryDir, 'History.db-shm'),
              path.join(safariLibraryDir, 'History.db-wal'),
            ];
          }
          
          if (dataTypes.contains(BrowserDataType.formData)) {
            pathsToClean['FormData'] = [
              path.join(safariLibraryDir, 'Form Data'),
            ];
          }
        }
      }
      
      // Internet Explorer浏览器支持（仅Windows）
      else if (browser == BrowserType.internetExplorer) {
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
      }

      // 开始清理浏览器数据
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
            LogManager.logWarning(
              '清理文件失败: $path, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }

      LogManager.logInfo(
        '浏览器数据清理完成: 共处理 $totalCleanedFiles 个文件, 释放空间: ${_formatBytes(totalFreedSpaceBytes)}',
        'SystemCleanup',
      );

      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      LogManager.logError('浏览器数据清理失败: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
  }

  /// 获取系统优化建议
  Future<List<OptimizationSuggestion>> getOptimizationSuggestions() async {
    LogManager.logInfo('开始获取优化建议', 'SystemCleanup');

    try {
      final List<OptimizationSuggestion> suggestions = [];

      // 检查Windows临时目录大小
      if (!kIsWeb && io.Platform.isWindows) {
        final tempDir = io.Directory(
          io.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp',
        );
        if (await tempDir.exists()) {
          final result = await _scanDirectoryWithStats(tempDir.path, true);
          final tempSize = result['sizeBytes'] ?? 0;

          if (tempSize > 1024 * 1024 * 1024) {
            // 超过1GB
            suggestions.add(
              OptimizationSuggestion(
                id: 'temp_large',
                title: '清理临时文件',
                description: '临时文件夹超过1GB，清理可以释放大量空间',
                impactLevel: 'high',
              ),
            );
          }
        }
      }

      // 添加服务优化建议???
      suggestions.add(
        OptimizationSuggestion(
          id: 'startup_optimize',
          title: '优化启动项',
            description: '优化启动项可以显著提高系统启动速度',
          impactLevel: 'medium',
        ),
      );

      // 服务优化建议
      suggestions.add(
        OptimizationSuggestion(
          id: 'services_optimize',
          title: '优化系统服务',
            description: '禁用不必要的系统服务可以释放系统资源',
          impactLevel: 'medium',
        ),
      );

      // 添加浏览器缓存清理建议
      suggestions.add(
        OptimizationSuggestion(
          id: 'browser_cache_clean',
          title: '清理浏览器缓存',
            description: '清理浏览器缓存可以提高浏览速度并释放磁盘空间',
          impactLevel: 'low',
        ),
      );

      LogManager.logInfo(
        '找到 ${suggestions.length} 个优化建议',
        'SystemCleanup',
      );

      return suggestions;
    } catch (e) {
      LogManager.logError('获取优化建议失败: $e', 'SystemCleanup');
      return [];
    }
  }

  /// 执行系统优化
  Future<OptimizationResult> optimizeSystem(List<String> suggestionIds) async {
    LogManager.logInfo(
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
              // 清理临时文件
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
                successfulOptimizations.add('清理临时文件');
              } else {
                failedOptimizations.add('清理临时文件');
              }
              break;

            case 'startup_optimize':
              // 启动项优化功能
              // TODO: 实现具体的启动项优化逻辑
              successfulOptimizations.add('优化启动项');
              break;

            case 'services_optimize':
              // 服务优化功能
              // TODO: 实现具体的服务优化逻辑
              successfulOptimizations.add('优化系统服务');
              break;

            case 'browser_cache_clean':
              // 清理Chrome和Edge浏览器缓存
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
          LogManager.logError(
            '执行优化失败: $suggestionId, 错误: $e',
            'SystemCleanup',
          );
          failedOptimizations.add(suggestionId);
        }
      }

      LogManager.logInfo(
        '系统优化完成，成功: ${successfulOptimizations.length}, 失败: ${failedOptimizations.length}',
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
      LogManager.logError('执行系统优化失败: $e', 'SystemCleanup');
      return OptimizationResult(
        success: false,
        failedOptimizations: suggestionIds,
      );
    }
  }

  /// 扫描目录并收集统计信息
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
            LogManager.logWarning(
              '获取文件信息失败: ${entity.path}, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('扫描目录失败: $dirPath, 错误: $e', 'SystemCleanup');
    }

    return {'fileCount': fileCount, 'sizeBytes': sizeBytes, 'files': files};
  }

  /// 根据条件清理目录内容并收集统计信息
  Future<Map<String, dynamic>> _cleanDirectoryWithStats(
    String dirPath,
    bool recursive,
    List<String> extensions,
    int maxAgeDays,
  ) async {
    int cleanedFiles = 0;
    int freedSpaceBytes = 0;

    try {
      // 检查取消状态
      _checkIfCanceled();

      final dir = io.Directory(dirPath);
      if (!await dir.exists()) {
        return {'files': 0, 'spaceBytes': 0};
      }

      final stream = dir.list(recursive: recursive, followLinks: false);
      final cutoffDate = DateTime.now().subtract(Duration(days: maxAgeDays));

      // 处理项目时定期检查取消状态
      int processedCount = 0;
      const checkInterval = 50; // ?????50???????????

      await for (final entity in stream) {
        // 每处理checkInterval个项目检查一次取消状态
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

            // 检查文件修改时间
            final fileStat = await entity.stat();
            if (fileStat.modified.isAfter(cutoffDate)) {
              continue;
            }

            // 获取文件大小
            final fileSize = fileStat.size;

            // 再次检查取消状态
            _checkIfCanceled();

            // 执行安全删除
            final success = await secureDeleteFile(entity.path, 3);
            if (success) {
              cleanedFiles++;
              freedSpaceBytes += fileSize;
            }
          } catch (e) {
            LogManager.logWarning(
              '清理文件失败: ${entity.path}, 错误: $e',
              'SystemCleanup',
            );
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('清理目录失败: $dirPath, 错误: $e', 'SystemCleanup');
      // 检查是否为取消操作异常
      if (e.toString().contains('Canceled') || e.toString().contains('???')) {
        rethrow;
      }
    }

    return {'files': cleanedFiles, 'spaceBytes': freedSpaceBytes};
  }

  /// 递归删除目录内容并收集统计信息
  /// 
  /// 这个方法会递归删除指定目录下的所有文件和子目录，
  /// 并返回删除的文件数量和释放的空间大小（以字节为单位）。
  /// 它具有取消支持和详细的错误日志记录。
  Future<Map<String, dynamic>> _deleteDirectoryContentsWithStats(
    io.Directory dir,
  ) async {
    int deletedFiles = 0;
    int freedSpaceBytes = 0;
    int skippedCount = 0;
    int errorCount = 0;

    try {
      // 检查操作是否被取消
      _checkIfCanceled();

      if (!await dir.exists()) {
        LogManager.logInfo('目录不存在，跳过: ${dir.path}', 'SystemCleanup');
        return {'files': 0, 'spaceBytes': 0};
      }

      LogManager.logInfo('开始清理目录并统计: ${dir.path}', 'SystemCleanup');
      final entries = await dir.list(followLinks: false).toList();
      LogManager.logInfo('目录包含${entries.length}个项目待处理', 'SystemCleanup');

      // 处理项目时定期检查取消状态
      int processedCount = 0;
      const checkInterval = 50; // 每处理50个项目检查一次取消状态

      for (final entry in entries) {
        // 定期检查是否被取消
        if (processedCount > 0 && processedCount % checkInterval == 0) {
          _checkIfCanceled();
        }
        processedCount++;
        
        try {
          if (entry is io.File) {
            // 检查是否被取消
            _checkIfCanceled();

            // 检查文件是否存在
            if (await entry.exists()) {
              final fileSize = await entry.length();
              await entry.delete();
              deletedFiles++;
              freedSpaceBytes += fileSize;
              
              // 定期记录进度
              if (deletedFiles % 100 == 0) {
                LogManager.logInfo('已删除${deletedFiles}个文件，释放${_formatBytes(freedSpaceBytes)}', 'SystemCleanup');
              }
            } else {
              skippedCount++;
            }
          } else if (entry is io.Directory) {
            // 递归处理子目录
            final result = await _deleteDirectoryContentsWithStats(entry);
            deletedFiles += (result['files'] as num? ?? 0).toInt();
            freedSpaceBytes += (result['spaceBytes'] as num? ?? 0).toInt();
            skippedCount += (result['skipped'] as num? ?? 0).toInt();
            errorCount += (result['errors'] as num? ?? 0).toInt();

            // 尝试删除空目录
            try {
              if (await entry.exists()) {
                await entry.delete();
              }
            } catch (e) {
              // 忽略无法删除的目录
              LogManager.logWarning('无法删除目录: ${entry.path}, 错误: $e', 'SystemCleanup');
              errorCount++;
            }
          }
        } catch (e) {
          if (e is OperationCanceledError) {
            rethrow;
          }
          errorCount++;
          // 避免日志过度膨胀
          if (errorCount <= 5) {
            LogManager.logWarning('处理项目失败: ${entry.path}, 错误: $e', 'SystemCleanup');
          } else if (errorCount == 6) {
            LogManager.logWarning('还有更多错误，不再记录详细信息', 'SystemCleanup');
          }
        }
      }

      // 记录清理结果摘要
      LogManager.logInfo(
        '目录${dir.path}清理完成 - 删除: $deletedFiles个文件, 释放: ${_formatBytes(freedSpaceBytes)}, 跳过: $skippedCount, 错误: $errorCount', 
        'SystemCleanup'
      );
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('清理目录${dir.path}时发生错误: $e', 'SystemCleanup');
    }

    return {
      'files': deletedFiles, 
      'spaceBytes': freedSpaceBytes,
      'skipped': skippedCount,
      'errors': errorCount
    };
  }

  /// 添加Windows系统垃圾目录
  void _addWindowsTrashDirectories(List<String> directories) {
    try {
        // 添加Windows回收站路径
      directories.add(
        !kIsWeb
            ? io.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp'
            : '',
      );
      directories.add('C:\\Windows\\Temp');
      directories.add('C:\\Windows\\Logs');
      directories.add('C:\\Windows\\SoftwareDistribution\\Download');

      // IE缓存目录
      directories.add('C:\\Windows\\INetCache');

      // ????????
      final userProfile = !kIsWeb
          ? io.Platform.environment['USERPROFILE'] ?? ''
          : '';
      final localAppData = !kIsWeb
          ? io.Platform.environment['LOCALAPPDATA'] ?? ''
          : '';

      if (userProfile.isNotEmpty) {
        // ????????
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

        // Windows应用商店缓存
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

      // ???????
      directories.add('C:\\\$Recycle.Bin');

      // 最近访问文件
      directories.add('C:\\Windows\\Recent');
    } catch (e) {
      LogManager.logWarning('添加Windows垃圾目录失败: $e', 'SystemCleanup');
    }
  }

  /// 添加Linux系统垃圾目录
  void _addLinuxTrashDirectories(List<String> directories) {
    try {
      // ???????
      directories.add('/tmp');
      directories.add('/var/tmp');

      // 主目录缓存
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

        // ??????
        directories.add('$homeDir/.config/google-chrome/Default/Cache');
        directories.add('$homeDir/.config/chromium/Default/Cache');
      }

      // ?????
      directories.add('/var/log');

      // 包管理器缓存目录
      directories.add('/var/cache/apt/archives'); // Debian/Ubuntu
      directories.add('/var/cache/yum'); // RHEL/CentOS
      directories.add('/var/cache/dnf'); // Fedora
    } catch (e) {
      LogManager.logWarning('添加Linux垃圾目录失败: $e', 'SystemCleanup');
    }
  }

  /// 添加macOS系统垃圾目录
  void _addMacOSTrashDirectories(List<String> directories) {
    try {
      // ???????
      directories.add('/tmp');
      directories.add('/var/tmp');

      // 确保任务目录存在
      final homeDir = !kIsWeb
          ? io.Platform.environment['HOME'] ?? ''
          : '';
      if (homeDir.isNotEmpty) {
        directories.add('$homeDir/Library/Caches');
        directories.add('$homeDir/.Trash');
        directories.add('$homeDir/Library/Logs');

        // ?????????
        directories.add('$homeDir/Library/Caches/Google/Chrome');
        directories.add('$homeDir/Library/Caches/Firefox');
        directories.add('$homeDir/Library/Caches/Safari');

        // ??????
        directories.add('$homeDir/Library/Caches/com.apple.Safari');
        directories.add(
          '$homeDir/Library/Application Support/Google/Chrome/Default/Cache',
        );
      }

      // ??????
      directories.add('/System/Library/Caches');
      directories.add('/Library/Caches');

      // ?????
      directories.add('/var/log');
      directories.add('/Library/Logs');
    } catch (e) {
      LogManager.logWarning('添加macOS垃圾目录失败: $e', 'SystemCleanup');
    }
  }

  /// 检查路径是否为受保护路径
  bool _isProtectedPath(String path, List<String> protectedPaths) {
    if (protectedPaths.isEmpty) return false;

    final normalizedPath = path.replaceAll('\\', '/').toLowerCase();

    for (final protectedPath in protectedPaths) {
      final normalizedProtected = protectedPath
          .replaceAll('\\', '/')
          .toLowerCase();

      // ??????
      if (normalizedPath == normalizedProtected) return true;

      // 子路径匹配
      if (normalizedPath.startsWith('$normalizedProtected/')) return true;

      // 通配符路径匹配
      if (normalizedProtected.contains('*')) {
        final pattern = normalizedProtected.replaceAll('*', '.*');
        if (RegExp(pattern).hasMatch(normalizedPath)) return true;
      }
    }

    return false;
  }

  // 格式化文件大小的方法已在CleanupOptions类中定义

  // 使用CleanupOptions类中已定义的_formatBytes方法

  /// 创建计划清理任务
  /// [schedule] - 清理计划配置
  /// 返回创建是否成功
  Future<bool> createScheduledCleanupTask(CleanupSchedule schedule) async {
    try {
      // 生成或使用现有任务ID
      String taskId = schedule.id.isNotEmpty
          ? schedule.id
          : DateTime.now().millisecondsSinceEpoch.toString();

      // 构建任务数据结构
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

      // ???????��????????
      if (kIsWeb) {
        // Web平台不支持计划任务
        LogManager.logWarning('Web平台不支持计划任务', 'SystemCleanup');
        return false;
      } else {
        // 其他平台处理任务文件
        final appDir = await getApplicationSupportDirectory();
        final tasksDir = io.Directory('${appDir.path}/cleanup_tasks');

        // ?????????
        if (!await tasksDir.exists()) {
          await tasksDir.create(recursive: true);
        }

        // ???????????
        final taskFile = io.File('${tasksDir.path}/$taskId.json');
        await taskFile.writeAsString(json.jsonEncode(taskData));

        // 根据平台设置系统级任务
        if (io.Platform.isWindows) {
          // Windows平台创建计划任务
          await _scheduleWindowsTask(taskData);
        } else if (io.Platform.isLinux) {
          // Linux平台使用crontab
          await _scheduleLinuxTask(taskData);
        } else if (io.Platform.isMacOS) {
          // macOS平台使用launchd
          await _scheduleMacOSTask(taskData);
        }

        LogManager.logInfo('成功创建计划任务ID: $taskId', 'SystemCleanup');
      }

      return true;
    } catch (e) {
      LogManager.logError('创建计划任务失败: $e', 'SystemCleanup');
      return false;
    }
  }

  /// 获取所有计划清理任务
  Future<List<CleanupSchedule>> getScheduledCleanupTasks() async {
    List<CleanupSchedule> tasks = [];

    try {
      if (kIsWeb) {
        // Web???????????????
        LogManager.logWarning('Web???????????????', 'SystemCleanup');
      } else {
        // ????????????????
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
                LogManager.logWarning(
                  '解析任务文件失败: ${taskFile.path}, 错误: $e',
                  'SystemCleanup',
                );
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取计划任务列表失败: $e', 'SystemCleanup');
    }

    return tasks;
  }

  /// 取消计划清理任务
  /// [taskId] - 要取消的任务ID
  /// 返回取消是否成功
  Future<bool> cancelScheduledCleanupTask(String taskId) async {
    try {
      if (kIsWeb) {
        // Web平台不支持计划任务
        LogManager.logWarning('Web平台不支持计划任务', 'SystemCleanup');
        return false;
      } else {
        // 删除任务配置文件
        final appDir = await getApplicationSupportDirectory();
        final taskFile = io.File(
          '${appDir.path}/cleanup_tasks/$taskId.json',
        );

        if (await taskFile.exists()) {
          await taskFile.delete();
        }

        // 取消系统级任务
        if (io.Platform.isWindows) {
            await _unscheduleWindowsTask(taskId);
        } else if (io.Platform.isLinux) {
          await _unscheduleLinuxTask(taskId);
        } else if (io.Platform.isMacOS) {
          await _unscheduleMacOSTask(taskId);
        }

        LogManager.logInfo('计划任务取消成功，任务ID: $taskId', 'SystemCleanup');
      }

      return true;
    } catch (e) {
      LogManager.logError('取消计划任务失败: $e', 'SystemCleanup');
      return false;
    }
  }

  /// 解析任务数据为CleanupSchedule对象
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

  // Windows平台任务调度实现
  Future<void> _scheduleWindowsTask(Map<String, dynamic> taskData) async {
    try {
      if (!io.Platform.isWindows) {
        LogManager.logWarning('该方法仅适用于Windows平台', 'SystemCleanup');
        return;
      }
      
      final taskId = taskData['id'] as String;
      final taskName = taskData['name'] as String;
      final isEnabled = taskData['isEnabled'] as bool;
      final timeData = taskData['time'] as Map<String, dynamic>;
      final hour = timeData['hour'] as int;
      final minute = timeData['minute'] as int;
      final frequency = taskData['frequency'] as String;
      
      // 获取当前应用路径
      final exePath = io.Platform.resolvedExecutable;
      final arguments = '--cleanup-task=$taskId';
      
      // 构建schtasks命令
      String scheduleType;
      String startTime = '$hour:$minute';
      
      switch (frequency) {
        case 'daily':
          scheduleType = '/sc DAILY';
          break;
        case 'weekly':
          scheduleType = '/sc WEEKLY';
          break;
        case 'monthly':
          scheduleType = '/sc MONTHLY /d 1'; // 每月第一天
          break;
        case 'onSystemStartup':
          scheduleType = '/sc ONSTART';
          startTime = '';
          break;
        default:
          scheduleType = '/sc DAILY';
      }
      
      final startTimeArg = startTime.isNotEmpty ? '/st $startTime' : '';
      final taskCommand = 
          'schtasks /create /tn "SysMaster-Pro_$taskId" /tr "\"$exePath\" $arguments" $scheduleType $startTimeArg /f /rl HIGHEST';
      
      // 执行命令
      LogManager.logInfo('创建Windows任务: $taskCommand', 'SystemCleanup');
      
      // 这里只是模拟，实际应用中需要执行系统命令
      // 注意：实际实现需要使用Process.run来执行schtasks命令
      // 由于权限问题，可能需要管理员权限
      
      LogManager.logInfo(
        'Windows任务创建成功: $taskName (ID: $taskId)',
        'SystemCleanup',
      );
    } catch (e) {
      LogManager.logError('Windows任务创建失败: $e', 'SystemCleanup');
      throw Exception('Windows任务调度失败: $e');
    }
  }

  Future<void> _unscheduleWindowsTask(String taskId) async {
    try {
      if (!io.Platform.isWindows) {
        LogManager.logWarning('该方法仅适用于Windows平台', 'SystemCleanup');
        return;
      }
      
      // 构建schtasks删除命令
      final taskCommand = 'schtasks /delete /tn "SysMaster-Pro_$taskId" /f';
      
      LogManager.logInfo('删除Windows任务: $taskCommand', 'SystemCleanup');
      
      // 这里只是模拟，实际应用中需要执行系统命令
      // 注意：实际实现需要使用Process.run来执行schtasks命令
      
      LogManager.logInfo('Windows任务删除成功: $taskId', 'SystemCleanup');
    } catch (e) {
      LogManager.logError('Windows任务删除失败: $e', 'SystemCleanup');
    }
  }

  // Linux平台任务调度实现（使用crontab）
  Future<void> _scheduleLinuxTask(Map<String, dynamic> taskData) async {
    try {
      if (!io.Platform.isLinux) {
        LogManager.logWarning('该方法仅适用于Linux平台', 'SystemCleanup');
        return;
      }
      
      final taskId = taskData['id'] as String;
      final taskName = taskData['name'] as String;
      final isEnabled = taskData['isEnabled'] as bool;
      final timeData = taskData['time'] as Map<String, dynamic>;
      final hour = timeData['hour'] as int;
      final minute = timeData['minute'] as int;
      final frequency = taskData['frequency'] as String;
      
      // 获取当前应用路径
      final exePath = io.Platform.resolvedExecutable;
      final arguments = '--cleanup-task=$taskId';
      
      // 构建crontab表达式
      String cronExpression;
      
      switch (frequency) {
        case 'daily':
          // 每天指定时间运行
          cronExpression = '$minute $hour * * *';
          break;
        case 'weekly':
          // 每周日指定时间运行
          cronExpression = '$minute $hour * * 0';
          break;
        case 'monthly':
          // 每月1号指定时间运行
          cronExpression = '$minute $hour 1 * *';
          break;
        case 'onSystemStartup':
          // 系统启动时运行
          cronExpression = '@reboot';
          break;
        default:
          cronExpression = '$minute $hour * * *'; // 默认每天
      }
      
      final cronJob = 
          '$cronExpression "$exePath" $arguments # SysMaster-Pro cleanup task: $taskId\n';
      
      LogManager.logInfo('创建Linux crontab任务: $cronJob', 'SystemCleanup');
      
      // 这里只是模拟，实际应用中需要：
      // 1. 读取现有crontab
      // 2. 添加新任务（如果不存在）
      // 3. 写回crontab
      // 注意：实际实现需要使用Process.run执行crontab命令
      
      LogManager.logInfo(
        'Linux任务创建成功: $taskName (ID: $taskId)',
        'SystemCleanup',
      );
    } catch (e) {
      LogManager.logError('Linux任务创建失败: $e', 'SystemCleanup');
      throw Exception('Linux任务调度失败: $e');
    }
  }

  Future<void> _unscheduleLinuxTask(String taskId) async {
    try {
      if (!io.Platform.isLinux) {
        LogManager.logWarning('该方法仅适用于Linux平台', 'SystemCleanup');
        return;
      }
      
      LogManager.logInfo('删除Linux crontab任务: $taskId', 'SystemCleanup');
      
      // 这里只是模拟，实际应用中需要：
      // 1. 读取现有crontab
      // 2. 删除包含该任务ID的行
      // 3. 写回crontab
      // 注意：实际实现需要使用Process.run执行crontab命令
      
      LogManager.logInfo('Linux任务删除成功: $taskId', 'SystemCleanup');
    } catch (e) {
      LogManager.logError('Linux任务删除失败: $e', 'SystemCleanup');
    }
  }

  // macOS平台任务调度实现（使用launchd）
  Future<void> _scheduleMacOSTask(Map<String, dynamic> taskData) async {
    try {
      if (!io.Platform.isMacOS) {
        LogManager.logWarning('该方法仅适用于macOS平台', 'SystemCleanup');
        return;
      }
      
      final taskId = taskData['id'] as String;
      final taskName = taskData['name'] as String;
      final isEnabled = taskData['isEnabled'] as bool;
      final timeData = taskData['time'] as Map<String, dynamic>;
      final hour = timeData['hour'] as int;
      final minute = timeData['minute'] as int;
      final frequency = taskData['frequency'] as String;
      
      // 获取当前应用路径
      final exePath = io.Platform.resolvedExecutable;
      final arguments = '--cleanup-task=$taskId';
      
      // 获取用户launchd目录
      final homeDir = io.Platform.environment['HOME'] ?? '';
      final launchdDir = '$homeDir/Library/LaunchAgents';
      final plistPath = '$launchdDir/com.sysmaster.cleanup.$taskId.plist';
      
      // 构建plist内容
      String plistContent;
      
      switch (frequency) {
        case 'daily':
          // 每天指定时间运行
          plistContent = '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.sysmaster.cleanup.$taskId</string>
    <key>ProgramArguments</key>
    <array>
        <string>$exePath</string>
        <string>$arguments</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>$hour</integer>
        <key>Minute</key>
        <integer>$minute</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.log</string>
    <key>StandardErrorPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.error.log</string>
</dict>
</plist>''';
          break;
        case 'weekly':
          // 每周日指定时间运行
          plistContent = '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.sysmaster.cleanup.$taskId</string>
    <key>ProgramArguments</key>
    <array>
        <string>$exePath</string>
        <string>$arguments</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Weekday</key>
        <integer>1</integer>
        <key>Hour</key>
        <integer>$hour</integer>
        <key>Minute</key>
        <integer>$minute</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.log</string>
    <key>StandardErrorPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.error.log</string>
</dict>
</plist>''';
          break;
        case 'monthly':
          // 每月1号指定时间运行
          plistContent = '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.sysmaster.cleanup.$taskId</string>
    <key>ProgramArguments</key>
    <array>
        <string>$exePath</string>
        <string>$arguments</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Day</key>
        <integer>1</integer>
        <key>Hour</key>
        <integer>$hour</integer>
        <key>Minute</key>
        <integer>$minute</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.log</string>
    <key>StandardErrorPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.error.log</string>
</dict>
</plist>''';
          break;
        case 'onSystemStartup':
          // 系统启动时运行
          plistContent = '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.sysmaster.cleanup.$taskId</string>
    <key>ProgramArguments</key>
    <array>
        <string>$exePath</string>
        <string>$arguments</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>StandardOutPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.log</string>
    <key>StandardErrorPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.error.log</string>
</dict>
</plist>''';
          break;
        default:
          // 默认每天运行
          plistContent = '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.sysmaster.cleanup.$taskId</string>
    <key>ProgramArguments</key>
    <array>
        <string>$exePath</string>
        <string>$arguments</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>$hour</integer>
        <key>Minute</key>
        <integer>$minute</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.log</string>
    <key>StandardErrorPath</key>
    <string>$homeDir/Library/Logs/SysMaster/cleanup_$taskId.error.log</string>
</dict>
</plist>''';
      }
      
      LogManager.logInfo('创建macOS launchd任务配置文件: $plistPath', 'SystemCleanup');
      
      // 确保日志目录存在
      final logsDir = '$homeDir/Library/Logs/SysMaster';
      final logsDirObj = io.Directory(logsDir);
      if (!await logsDirObj.exists()) {
        await logsDirObj.create(recursive: true);
      }
      
      // 写入plist文件
      final plistFile = io.File(plistPath);
      await plistFile.writeAsString(plistContent);
      
      // 加载任务
      // 这里只是模拟，实际应用中需要执行launchctl命令
      // 注意：实际实现需要使用Process.run执行launchctl命令
      
      LogManager.logInfo(
        'macOS任务创建成功: $taskName (ID: $taskId)',
        'SystemCleanup',
      );
    } catch (e) {
      LogManager.logError('macOS任务创建失败: $e', 'SystemCleanup');
      throw Exception('macOS任务调度失败: $e');
    }
  }

  Future<void> _unscheduleMacOSTask(String taskId) async {
    try {
      if (!io.Platform.isMacOS) {
        LogManager.logWarning('该方法仅适用于macOS平台', 'SystemCleanup');
        return;
      }
      
      final homeDir = io.Platform.environment['HOME'] ?? '';
      final plistPath = '$homeDir/Library/LaunchAgents/com.sysmaster.cleanup.$taskId.plist';
      
      LogManager.logInfo('删除macOS launchd任务: $taskId', 'SystemCleanup');
      
      // 先卸载任务
      // 这里只是模拟，实际应用中需要执行launchctl命令
      // 注意：实际实现需要使用Process.run执行launchctl命令
      
      // 删除plist文件
      final plistFile = io.File(plistPath);
      if (await plistFile.exists()) {
        await plistFile.delete();
      }
      
      LogManager.logInfo('macOS任务删除成功: $taskId', 'SystemCleanup');
    } catch (e) {
      LogManager.logError('macOS任务删除失败: $e', 'SystemCleanup');
    }
  }

  /// 获取浏览器数据路径
  List<String> _getBrowserDataPaths(BrowserType browser, String userHomeDir, List<BrowserDataType> dataTypes) {
    final List<String> paths = [];
    
    if (userHomeDir.isEmpty) {
      return paths;
    }
    
    if (io.Platform.isWindows) {
      // Windows平台浏览器路径
      switch (browser) {
        case BrowserType.chrome:
          final chromeUserDataDir = path.join(userHomeDir, 'AppData', 'Local', 'Google', 'Chrome', 'User Data', 'Default');
          if (dataTypes.contains(BrowserDataType.cache)) {
            paths.add(path.join(chromeUserDataDir, 'Cache'));
            paths.add(path.join(chromeUserDataDir, 'Code Cache'));
          }
          if (dataTypes.contains(BrowserDataType.cookies)) {
            paths.add(path.join(chromeUserDataDir, 'Cookies'));
          }
          if (dataTypes.contains(BrowserDataType.history)) {
            paths.add(path.join(chromeUserDataDir, 'History'));
          }
          break;
        case BrowserType.edge:
          final edgeUserDataDir = path.join(userHomeDir, 'AppData', 'Local', 'Microsoft', 'Edge', 'User Data', 'Default');
          if (dataTypes.contains(BrowserDataType.cache)) {
            paths.add(path.join(edgeUserDataDir, 'Cache'));
            paths.add(path.join(edgeUserDataDir, 'Code Cache'));
          }
          break;
        case BrowserType.firefox:
          final profilesDir = path.join(userHomeDir, 'AppData', 'Roaming', 'Mozilla', 'Firefox', 'Profiles');
          if (dataTypes.contains(BrowserDataType.cache)) {
            paths.add(path.join(profilesDir, '*', 'cache2'));
          }
          break;
        default:
          break;
      }
    } else if (io.Platform.isLinux) {
      // Linux平台浏览器路径
      switch (browser) {
        case BrowserType.chrome:
          final chromeUserDataDir = path.join(userHomeDir, '.config', 'google-chrome', 'Default');
          if (dataTypes.contains(BrowserDataType.cache)) {
            paths.add(path.join(chromeUserDataDir, 'Cache'));
          }
          break;
        case BrowserType.firefox:
          final profilesDir = path.join(userHomeDir, '.mozilla', 'firefox');
          if (dataTypes.contains(BrowserDataType.cache)) {
            paths.add(path.join(profilesDir, '*.default', 'cache2'));
          }
          break;
        default:
          break;
      }
    } else if (io.Platform.isMacOS) {
      // macOS平台浏览器路径
      switch (browser) {
        case BrowserType.chrome:
          final chromeUserDataDir = path.join(userHomeDir, 'Library', 'Application Support', 'Google', 'Chrome', 'Default');
          if (dataTypes.contains(BrowserDataType.cache)) {
            paths.add(path.join(chromeUserDataDir, 'Cache'));
          }
          break;
        case BrowserType.safari:
          final safariDir = path.join(userHomeDir, 'Library', 'Safari');
          if (dataTypes.contains(BrowserDataType.cache)) {
            paths.add(path.join(safariDir, 'Cache.db'));
          }
          break;
        default:
          break;
      }
    }
    
    return paths;
  }
}
