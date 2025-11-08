import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:isolate';
import 'package:logging/logging.dart' as log;
import 'package:flutter/foundation.dart';

import '../modules/log_manager.dart' as log;
// 暂时注释掉不存在的导入，使用本地类型

/// 清理选项类
class CleanupOptions {
  final List<String> directories;
  final List<String> fileExtensions;
  final bool includeTemporaryFiles;
  final bool includeBrowserCache;
  final bool includeApplicationCache;
  final bool includeLogFiles;
  final bool includeEmptyDirectories;
  final bool includeRecycleBin;
  final bool includeOldUpdates;

  CleanupOptions({
    this.directories = const [],
    this.fileExtensions = const [],
    this.includeTemporaryFiles = true,
    this.includeBrowserCache = true,
    this.includeApplicationCache = true,
    this.includeLogFiles = true,
    this.includeEmptyDirectories = true,
    this.includeRecycleBin = true,
    this.includeOldUpdates = true,
  });
}

/// 系统优化工具类，提供系统清理、优化和信息收集功能
class SystemOptimizerUtil {
  // 单例实例
  static final SystemOptimizerUtil _instance = SystemOptimizerUtil._internal();
  
  // 取消状态标志
  bool _operationCanceled = false;
  
  // 私有构造函数
  SystemOptimizerUtil._internal();
  
  // 获取单例实例
  static SystemOptimizerUtil get instance => _instance;
  
  /// 初始化系统优化工具
  static void initialize() {
    log.LogManager.logInfo('系统优化工具初始化', 'SystemOptimizerUtil');
    // 初始化代码
  }
  
  /// 检查操作是否已被取消
  bool get isOperationCanceled => _operationCanceled;

  /// 取消当前正在执行的操作
  void cancelOperation() {
    _operationCanceled = true;
    log.LogManager.logInfo('系统优化操作已取消', 'SystemOptimizerUtil');
  }
  
  /// 重置取消状态
  void resetCanceledState() {
    _operationCanceled = false;
  }
  
  /// 检查操作是否已被取消，如果已取消则抛出异常
  void _checkIfCanceled() {
    if (_operationCanceled) {
      resetCanceledState(); // 重置状态，以便下次操作
      throw Exception('Operation canceled');
    }
  }

  /// 清理系统垃圾文件
  /// 
  /// 根据提供的选项执行系统清理操作，包括：
  /// - 清理临时文件
  /// - 清理浏览器缓存
  /// - 清理应用缓存
  /// - 清理指定目录
  /// 
  /// 返回一个包含清理结果统计的映射，包括：
  /// - deleted: 删除的文件数量
  /// - skipped: 跳过的文件/目录数量
  /// - errors: 处理过程中发生的错误数量
  /// - freedSpace: 释放的磁盘空间（字节）
  Future<Map<String, int>> cleanupSystemTrash(CleanupOptions options) async {
    try {
      // 重置取消状态
      resetCanceledState();
      final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 0};
      
      log.LogManager.logInfo('开始系统垃圾文件清理', 'SystemOptimizerUtil');
      log.LogManager.logDebug('清理选项: 临时文件=${options.includeTemporaryFiles}, ' +
          '浏览器缓存=${options.includeBrowserCache}, ' +
          '应用缓存=${options.includeApplicationCache}, ' +
          '指定目录=${options.directories.length}', 'SystemOptimizerUtil');

      // 清理临时文件
      if (options.includeTemporaryFiles) {
        _checkIfCanceled();
        log.LogManager.logInfo('开始清理临时文件', 'SystemOptimizerUtil');
        try {
          final tempResult = await _cleanTemporaryFiles();
          result['deleted'] = (result['deleted'] as int) + (tempResult['deleted'] as int);
          result['skipped'] = (result['skipped'] as int) + (tempResult['skipped'] as int);
          result['freedSpace'] = (result['freedSpace'] as int) + (tempResult['freedSpace'] as int);
          result['errors'] = (result['errors'] as int) + (tempResult['errors'] as int? ?? 0);
          log.LogManager.logInfo('临时文件清理完成: 删除${tempResult['deleted']}个文件', 'SystemOptimizerUtil');
        } catch (e) {
          log.LogManager.logWarning('临时文件清理失败: $e', 'SystemOptimizerUtil');
          result['errors'] = (result['errors'] as int) + 1;
        }
      }

      // 清理浏览器缓存
      if (options.includeBrowserCache) {
        _checkIfCanceled();
        log.LogManager.logInfo('开始清理浏览器缓存', 'SystemOptimizerUtil');
        try {
          final browserResult = await _cleanBrowserCache();
          result['deleted'] = (result['deleted'] as int) + (browserResult['deleted'] as int);
          result['skipped'] = (result['skipped'] as int) + (browserResult['skipped'] as int);
          result['freedSpace'] = (result['freedSpace'] as int) + (browserResult['freedSpace'] as int);
          result['errors'] = (result['errors'] as int) + (browserResult['errors'] as int? ?? 0);
          log.LogManager.logInfo('浏览器缓存清理完成: 删除${browserResult['deleted']}个文件', 'SystemOptimizerUtil');
        } catch (e) {
          log.LogManager.logWarning('浏览器缓存清理失败: $e', 'SystemOptimizerUtil');
          result['errors'] = (result['errors'] as int) + 1;
        }
      }

      // 清理应用缓存
      if (options.includeApplicationCache) {
        _checkIfCanceled();
        log.LogManager.logInfo('开始清理应用缓存', 'SystemOptimizerUtil');
        try {
          final appResult = await _cleanApplicationCache();
          result['deleted'] = (result['deleted'] as int) + (appResult['deleted'] as int);
          result['skipped'] = (result['skipped'] as int) + (appResult['skipped'] as int);
          result['freedSpace'] = (result['freedSpace'] as int) + (appResult['freedSpace'] as int);
          result['errors'] = (result['errors'] as int) + (appResult['errors'] as int? ?? 0);
          log.LogManager.logInfo('应用缓存清理完成: 删除${appResult['deleted']}个文件', 'SystemOptimizerUtil');
        } catch (e) {
          log.LogManager.logWarning('应用缓存清理失败: $e', 'SystemOptimizerUtil');
          result['errors'] = (result['errors'] as int) + 1;
        }
      }

      // 清理指定目录
      if (options.directories.isNotEmpty) {
        _checkIfCanceled();
        log.LogManager.logInfo('开始清理${options.directories.length}个指定目录', 'SystemOptimizerUtil');
        try {
          final dirResult = await _cleanDirectories(options.directories);
          result['deleted'] = (result['deleted'] as int) + (dirResult['deleted'] as int);
          result['skipped'] = (result['skipped'] as int) + (dirResult['skipped'] as int);
          result['freedSpace'] = (result['freedSpace'] as int) + (dirResult['freedSpace'] as int);
          result['errors'] = (result['errors'] as int) + (dirResult['errors'] as int? ?? 0);
          log.LogManager.logInfo('指定目录清理完成: 删除${dirResult['deleted']}个文件', 'SystemOptimizerUtil');
        } catch (e) {
          log.LogManager.logWarning('指定目录清理失败: $e', 'SystemOptimizerUtil');
          result['errors'] = (result['errors'] as int) + 1;
        }
      }

      // 计算和格式化释放的空间
      final freedSpace = result['freedSpace'] as int;
      final freedSpaceMB = freedSpace / (1024 * 1024);
      final freedSpaceGB = freedSpace / (1024 * 1024 * 1024);
      
      // 根据空间大小选择合适的单位显示
      final spaceInfo = freedSpaceGB >= 1.0
          ? '释放${freedSpaceGB.toStringAsFixed(2)}GB空间'
          : '释放${freedSpaceMB.toStringAsFixed(2)}MB空间';
      
      // 记录详细的清理结果摘要
      log.LogManager.logInfo(
          '系统清理完成: 删除${result['deleted']}个文件，跳过${result['skipped']}个项目，' +
          '错误${result['errors']}个，$spaceInfo', 
          'SystemOptimizerUtil');
      
      return result;
    } catch (e) {
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('系统清理操作被用户取消', 'SystemOptimizerUtil');
        rethrow;
      }
      log.LogManager.logError('系统清理失败: $e', 'SystemOptimizerUtil');
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 1};
    }
  }

  /// 清理指定目录列表
  /// 
  /// 递归清理多个目录中的文件，合并所有目录的清理结果
  /// 
  /// 返回一个包含清理结果统计的映射，包括：
  /// - deleted: 删除的文件数量
  /// - skipped: 跳过的文件/目录数量
  /// - errors: 处理过程中发生的错误数量
  /// - freedSpace: 释放的磁盘空间（字节）
  Future<Map<String, int>> _cleanDirectories(List<String> directoryPaths) async {
    final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 0};
    
    log.LogManager.logInfo('开始清理${directoryPaths.length}个指定目录', 'SystemOptimizerUtil');
    log.LogManager.logDebug('目录列表: $directoryPaths', 'SystemOptimizerUtil');
    
    int processedDirs = 0;
    
    for (final dirPath in directoryPaths) {
      _checkIfCanceled();
      processedDirs++;
      
      log.LogManager.logInfo('清理目录 ($processedDirs/${directoryPaths.length}): $dirPath', 'SystemOptimizerUtil');
      
      try {
        final dirResult = await _cleanDirectory(dirPath);
        result['deleted'] = (result['deleted'] as int) + (dirResult['deleted'] as int);
        result['skipped'] = (result['skipped'] as int) + (dirResult['skipped'] as int);
        result['freedSpace'] = (result['freedSpace'] as int) + (dirResult['freedSpace'] as int);
        result['errors'] = (result['errors'] as int) + (dirResult['errors'] as int? ?? 0);
        
        log.LogManager.logDebug('目录清理结果: $dirPath - ' +
            '删除${dirResult['deleted']}个文件, 跳过${dirResult['skipped']}个项目, ' +
            '错误${dirResult['errors']}个', 'SystemOptimizerUtil');
      } catch (e) {
        if (e is OperationCanceledError) {
          log.LogManager.logInfo('目录清理操作被用户取消: $dirPath', 'SystemOptimizerUtil');
          rethrow;
        }
        log.LogManager.logError('清理目录失败: $dirPath, 错误: $e', 'SystemOptimizerUtil');
        result['errors'] = (result['errors'] as int) + 1;
      }
    }
    
    log.LogManager.logInfo('所有目录清理完成: 删除${result['deleted']}个文件，跳过${result['skipped']}个项目，' +
        '错误${result['errors']}个，释放${(result['freedSpace'] as int)/(1024*1024).toStringAsFixed(2)}MB空间', 'SystemOptimizerUtil');
    
    return result;
  }

  /// 清理单个目录
  /// 
  /// 递归清理指定目录中的文件，同时统计删除的文件数量和释放的空间。
  /// 处理流程：
  /// 1. 检查操作是否被取消
  /// 2. 验证目录是否存在
  /// 3. 递归遍历目录内容
  /// 4. 处理文件：检查权限并删除
  /// 5. 处理子目录：递归清理并删除空目录
  /// 6. 记录清理进度和结果
  Future<Map<String, int>> _cleanDirectory(String dirPath) async {
    final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 0};
    
    try {
      _checkIfCanceled();
      final dir = Directory(dirPath);
      
      if (!await dir.exists()) {
        log.LogManager.logInfo('目录不存在，跳过清理: $dirPath', 'SystemOptimizerUtil');
        return result;
      }
      
      log.LogManager.logInfo('开始清理目录: $dirPath', 'SystemOptimizerUtil');
      
      // 首先获取目录中所有实体
      final entities = await dir.list(recursive: true).toList();
      log.LogManager.logDebug('发现 ${entities.length} 个文件/目录需要处理', 'SystemOptimizerUtil');
      
      // 在处理大量文件前先检查是否已取消
      _checkIfCanceled();
      
      // 添加计数器，每处理一定数量的文件就检查一次取消状态并记录进度
      int processedCount = 0;
      const checkInterval = 50; // 每处理50个文件检查一次
      const progressLogInterval = 100; // 每处理100个文件记录一次进度
      
      for (final entity in entities) {
        // 每处理checkInterval个文件检查一次取消状态
        if (processedCount > 0 && processedCount % checkInterval == 0) {
          _checkIfCanceled();
        }
        
        // 记录进度日志
        if (processedCount > 0 && processedCount % progressLogInterval == 0) {
          log.LogManager.logInfo('处理进度: $processedCount/${entities.length} 个项目', 'SystemOptimizerUtil');
        }
        
        processedCount++;
        
        try {
          if (entity is File) {
            final stat = await entity.stat();
            
            // 检查是否有写权限
            if (stat.mode & 0x0200 > 0) {
              try {
                await entity.delete();
                result['deleted'] = (result['deleted'] as int) + 1;
                result['freedSpace'] = (result['freedSpace'] as int) + stat.size;
              } catch (e) {
                // 即使有权限，删除仍可能失败
                log.LogManager.logWarning('删除文件失败: ${entity.path}, 错误: $e', 'SystemOptimizerUtil');
                result['errors'] = (result['errors'] as int) + 1;
                result['skipped'] = (result['skipped'] as int) + 1;
              }
            } else {
              log.LogManager.logDebug('没有写权限，跳过文件: ${entity.path}', 'SystemOptimizerUtil');
              result['skipped'] = (result['skipped'] as int) + 1;
            }
          } else if (entity is Directory) {
            // 递归清理子目录前先检查是否已取消
            _checkIfCanceled();
            
            log.LogManager.logDebug('递归清理子目录: ${entity.path}', 'SystemOptimizerUtil');
            final subDirResult = await _cleanDirectory(entity.path);
            
            // 合并统计结果
            result['deleted'] = (result['deleted'] as int) + (subDirResult['deleted'] as int);
            result['skipped'] = (result['skipped'] as int) + (subDirResult['skipped'] as int);
            result['freedSpace'] = (result['freedSpace'] as int) + (subDirResult['freedSpace'] as int);
            result['errors'] = (result['errors'] as int) + (subDirResult['errors'] as int ?? 0);
            
            // 删除空目录
            try {
              final subEntities = await entity.list().toList();
              if (subEntities.isEmpty) {
                await entity.delete();
                log.LogManager.logInfo('删除空目录: ${entity.path}', 'SystemOptimizerUtil');
              }
            } catch (e) {
              log.LogManager.logWarning('无法删除空目录: ${entity.path}, 错误: $e', 'SystemOptimizerUtil');
            }
          }
        } catch (e) {
          // 限制错误日志数量，避免日志过大
          if ((result['errors'] as int) < 100) { // 最多记录100个错误
            log.LogManager.logWarning('处理文件/目录失败: ${entity.path}, 错误: $e', 'SystemOptimizerUtil');
          }
          result['errors'] = (result['errors'] as int) + 1;
          result['skipped'] = (result['skipped'] as int) + 1;
        }
      }
      
      // 记录清理结果摘要
      final freedSpaceMB = (result['freedSpace'] as int) / (1024 * 1024);
      log.LogManager.logInfo(
        '目录清理完成: $dirPath - 删除 ${result['deleted']} 个文件, 跳过 ${result['skipped']} 个项目, ' +
        '错误 ${result['errors']} 个, 释放 ${freedSpaceMB.toStringAsFixed(2)} MB 空间',
        'SystemOptimizerUtil'
      );
    } catch (e) {
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('目录清理操作被用户取消: $dirPath', 'SystemOptimizerUtil');
        rethrow;
      }
      log.LogManager.logError('清理目录失败: $dirPath, 错误: $e', 'SystemOptimizerUtil');
      result['errors'] = (result['errors'] as int) + 1;
    }
    
    return result;
  }

  /// 清理临时文件
  /// 
  /// 清理系统中的临时文件，包括缓存文件、临时目录等
  /// 
  /// 返回一个包含清理结果统计的映射，包括：
  /// - deleted: 删除的文件数量
  /// - skipped: 跳过的文件数量
  /// - errors: 处理过程中发生的错误数量
  /// - freedSpace: 释放的磁盘空间（字节）
  Future<Map<String, int>> _cleanTemporaryFiles() async {
    final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 0};
    
    log.LogManager.logInfo('开始清理临时文件', 'SystemOptimizerUtil');
    
    try {
      _checkIfCanceled();
      final tempFiles = await _findTempFiles();
      
      log.LogManager.logInfo('找到${tempFiles.length}个临时文件待清理', 'SystemOptimizerUtil');
      
      int processedFiles = 0;
      for (final file in tempFiles) {
        _checkIfCanceled();
        processedFiles++;
        
        if (processedFiles % 100 == 0) {
          log.LogManager.logInfo('正在清理临时文件 ($processedFiles/${tempFiles.length})', 'SystemOptimizerUtil');
        }
        
        try {
          final fileSize = await _getFileSize(file);
          await File(file).delete();
          result['deleted'] = (result['deleted'] as int) + 1;
          result['freedSpace'] = (result['freedSpace'] as int) + fileSize;
        } on FileSystemException catch (e) {
          // 区分不同类型的文件系统异常
          if (e.osError?.errorCode == 5) { // 访问被拒绝
            log.LogManager.logWarning('无法访问临时文件(权限问题): $file', 'SystemOptimizerUtil');
            result['skipped'] = (result['skipped'] as int) + 1;
          } else {
            log.LogManager.logWarning('删除临时文件失败: $file - $e', 'SystemOptimizerUtil');
            result['errors'] = (result['errors'] as int) + 1;
          }
        } catch (e) {
          log.LogManager.logWarning('删除临时文件异常: $file - $e', 'SystemOptimizerUtil');
          result['errors'] = (result['errors'] as int) + 1;
        }
      }
      
      // 计算和格式化释放的空间
      final freedSpaceMB = (result['freedSpace'] as int) / (1024 * 1024);
      log.LogManager.logInfo('临时文件清理完成: 删除${result['deleted']}个文件，跳过${result['skipped']}个文件，' +
          '错误${result['errors']}个，释放${freedSpaceMB.toStringAsFixed(2)}MB空间', 'SystemOptimizerUtil');
    } catch (e) {
      if (e is OperationCanceledError) {
        log.LogManager.logInfo('临时文件清理操作被用户取消', 'SystemOptimizerUtil');
        rethrow;
      }
      log.LogManager.logError('临时文件清理过程出错: $e', 'SystemOptimizerUtil');
      result['errors'] = (result['errors'] as int) + 1;
    }
    
    return result;
  }

  /// 查找临时文件
  Future<List<String>> _findTempFiles() async {
    final tempFiles = <String>[];
    
    try {
      if (Platform.isWindows) {
        // Windows临时文件路径
        final tempDirs = [
          Directory(Platform.environment['TEMP'] ?? ''),
          Directory(Platform.environment['TMP'] ?? ''),
          Directory('C:\\Windows\\Temp'),
        ];
        
        for (final dir in tempDirs) {
          if (await dir.exists()) {
            final files = await _getFilesInDirectory(dir, recursive: true);
            tempFiles.addAll(files);
          }
        }
      } else if (Platform.isLinux) {
        // Linux临时文件路径
        final tempDir = Directory('/tmp');
        if (await tempDir.exists()) {
          final files = await _getFilesInDirectory(tempDir, recursive: true);
          tempFiles.addAll(files);
        }
      } else if (Platform.isMacOS) {
        // macOS临时文件路径
        final tempDirs = [
          Directory('/tmp'),
          Directory('/private/tmp'),
          Directory('${Platform.environment['HOME']}/Library/Caches/TemporaryItems'),
        ];
        
        for (final dir in tempDirs) {
          if (await dir.exists()) {
            final files = await _getFilesInDirectory(dir, recursive: true);
            tempFiles.addAll(files);
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('查找临时文件失败: $e', 'SystemOptimizerUtil');
    }
    
    return tempFiles;
  }

  /// 获取目录中的所有文件
  Future<List<String>> _getFilesInDirectory(Directory dir, {bool recursive = false}) async {
    final files = <String>[];
    
    try {
      final entities = await dir.list(recursive: recursive).toList();
      for (final entity in entities) {
        if (entity is File) {
          files.add(entity.path);
        }
      }
    } catch (e) {
      log.LogManager.logWarning('获取目录文件失败: ${dir.path}, 错误: $e', 'SystemOptimizerUtil');
    }
    
    return files;
  }

  /// 获取文件大小
  Future<int> _getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final stat = await file.stat();
        return stat.size;
      }
    } catch (e) {
      log.LogManager.logWarning('获取文件大小失败: $filePath, 错误: $e', 'SystemOptimizerUtil');
    }
    return 0;
  }

  /// 清理浏览器缓存
  /// 
  /// 根据不同操作系统获取Chrome、Firefox和Edge等主流浏览器的缓存路径，并对其进行清理。
  /// 返回统计信息，包括删除的文件数、跳过的文件数、释放的空间以及发生的错误数。
  Future<Map<String, int>> _cleanBrowserCache() async {
    final cachePaths = <String>[];
    
    // 移动平台和Web平台暂不实现浏览器缓存清理
    if (kIsWeb || Platform.isAndroid || Platform.isIOS) {
      log.LogManager.logInfo('当前平台不支持浏览器缓存清理', 'SystemOptimizerUtil');
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 0};
    }
    
    try {
      log.LogManager.logInfo('开始清理浏览器缓存', 'SystemOptimizerUtil');
      
      if (Platform.isWindows) {
        // Chrome缓存路径
        final chromeCachePath = '${Platform.environment['LOCALAPPDATA']}\Google\Chrome\User Data\Default\Cache';
        cachePaths.add(chromeCachePath);
        
        // Firefox缓存路径
        final firefoxCachePath = '${Platform.environment['LOCALAPPDATA']}\Mozilla\Firefox\Profiles';
        if (Directory(firefoxCachePath).existsSync()) {
          cachePaths.add(firefoxCachePath);
        }
        
        // Edge缓存路径
        final edgeCachePath = '${Platform.environment['LOCALAPPDATA']}\Microsoft\Edge\User Data\Default\Cache';
        cachePaths.add(edgeCachePath);
      } else if (Platform.isLinux) {
        // Linux浏览器缓存路径
        final homeDir = Platform.environment['HOME'] ?? '';
        cachePaths.addAll([
          '$homeDir/.cache/google-chrome/Default/Cache',
          '$homeDir/.cache/mozilla/firefox',
          '$homeDir/.cache/microsoft-edge/Default/Cache',
        ]);
      } else if (Platform.isMacOS) {
        // macOS浏览器缓存路径
        final homeDir = Platform.environment['HOME'] ?? '';
        cachePaths.addAll([
          '$homeDir/Library/Caches/Google/Chrome/Default/Cache',
          '$homeDir/Library/Caches/Firefox/Profiles',
          '$homeDir/Library/Caches/Microsoft Edge/Default/Cache',
        ]);
      }
      
      log.LogManager.logDebug('找到浏览器缓存路径: $cachePaths', 'SystemOptimizerUtil');
      
      // 清理找到的缓存目录
      final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 0};
      for (int i = 0; i < cachePaths.length; i++) {
        final cachePath = cachePaths[i];
        
        // 检查是否已取消
        _checkIfCanceled();
        
        log.LogManager.logDebug('处理第 ${i+1}/${cachePaths.length} 个浏览器缓存路径: $cachePath', 'SystemOptimizerUtil');
        
        if (Directory(cachePath).existsSync()) {
          try {
            final dirResult = await _cleanDirectory(cachePath);
            result['deleted'] = (result['deleted'] as int) + (dirResult['deleted'] as int);
            result['skipped'] = (result['skipped'] as int) + (dirResult['skipped'] as int);
            result['freedSpace'] = (result['freedSpace'] as int) + (dirResult['freedSpace'] as int);
            result['errors'] = (result['errors'] as int) + (dirResult['errors'] ?? 0);
          } catch (e) {
            log.LogManager.logError('清理浏览器缓存目录 $cachePath 时出错: $e', 'SystemOptimizerUtil');
            result['errors'] = (result['errors'] as int) + 1;
          }
        } else {
          log.LogManager.logInfo('浏览器缓存目录不存在: $cachePath', 'SystemOptimizerUtil');
        }
      }
      
      // 格式化释放空间为人类可读格式
      final freedSpaceFormatted = _formatFileSize(result['freedSpace'] as int);
      log.LogManager.logInfo('浏览器缓存清理完成，删除 ${result['deleted']} 个文件，跳过 ${result['skipped']} 个文件，释放空间 $freedSpaceFormatted，发生 ${result['errors']} 个错误', 'SystemOptimizerUtil');
      
      return result;
    } on OperationCanceledError catch (e) {
      log.LogManager.logInfo('浏览器缓存清理已取消', 'SystemOptimizerUtil');
      rethrow; // 重新抛出取消操作异常，以便上层处理
    } catch (e) {
      log.LogManager.logError('清理浏览器缓存失败: $e', 'SystemOptimizerUtil');
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 1};
    }
  }

  /// 清理应用缓存
  /// 
  /// 根据不同操作系统获取常见应用的缓存路径，并对其进行清理。
  /// 返回统计信息，包括删除的文件数、跳过的文件数、释放的空间以及发生的错误数。
  Future<Map<String, int>> _cleanApplicationCache() async {
    final appCachePaths = <String>[];
    
    // 移动平台和Web平台暂不实现应用缓存清理
    if (kIsWeb || Platform.isAndroid || Platform.isIOS) {
      log.LogManager.logInfo('当前平台不支持应用缓存清理', 'SystemOptimizerUtil');
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 0};
    }
    
    try {
      log.LogManager.logInfo('开始清理应用缓存', 'SystemOptimizerUtil');
      
      if (Platform.isWindows) {
        // Windows应用缓存路径
        final localAppData = Platform.environment['LOCALAPPDATA'] ?? '';
        appCachePaths.addAll([
          '$localAppData\\Temp',
          '$localAppData\\Microsoft\\Windows\\INetCache',
          '$localAppData\\Microsoft\\Windows\\Caches',
        ]);
      } else if (Platform.isLinux) {
        // Linux应用缓存路径
        final homeDir = Platform.environment['HOME'] ?? '';
        appCachePaths.addAll([
          '$homeDir/.cache',
        ]);
      } else if (Platform.isMacOS) {
        // macOS应用缓存路径
        final homeDir = Platform.environment['HOME'] ?? '';
        appCachePaths.addAll([
          '$homeDir/Library/Caches',
        ]);
      }
      
      log.LogManager.logDebug('找到应用缓存路径: $appCachePaths', 'SystemOptimizerUtil');
      
      // 清理找到的应用缓存目录
      final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 0};
      for (int i = 0; i < appCachePaths.length; i++) {
        final cachePath = appCachePaths[i];
        
        // 检查是否已取消
        _checkIfCanceled();
        
        log.LogManager.logDebug('处理第 ${i+1}/${appCachePaths.length} 个应用缓存路径: $cachePath', 'SystemOptimizerUtil');
        
        if (Directory(cachePath).existsSync()) {
          try {
            final dirResult = await _cleanDirectory(cachePath);
            result['deleted'] = (result['deleted'] as int) + (dirResult['deleted'] as int);
            result['skipped'] = (result['skipped'] as int) + (dirResult['skipped'] as int);
            result['freedSpace'] = (result['freedSpace'] as int) + (dirResult['freedSpace'] as int);
            result['errors'] = (result['errors'] as int) + (dirResult['errors'] ?? 0);
          } catch (e) {
            log.LogManager.logError('清理应用缓存目录 $cachePath 时出错: $e', 'SystemOptimizerUtil');
            result['errors'] = (result['errors'] as int) + 1;
          }
        } else {
          log.LogManager.logInfo('应用缓存目录不存在: $cachePath', 'SystemOptimizerUtil');
        }
      }
      
      // 格式化释放空间为人类可读格式
      final freedSpaceFormatted = _formatFileSize(result['freedSpace'] as int);
      log.LogManager.logInfo('应用缓存清理完成，删除 ${result['deleted']} 个文件，跳过 ${result['skipped']} 个文件，释放空间 $freedSpaceFormatted，发生 ${result['errors']} 个错误', 'SystemOptimizerUtil');
      
      return result;
    } on OperationCanceledError catch (e) {
      log.LogManager.logInfo('应用缓存清理已取消', 'SystemOptimizerUtil');
      rethrow; // 重新抛出取消操作异常，以便上层处理
    } catch (e) {
      log.LogManager.logError('清理应用缓存失败: $e', 'SystemOptimizerUtil');
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0, 'errors': 1};
    }
  }
  
  /// 将字节数格式化为人类可读的文件大小
  /// 
  /// 根据大小自动选择合适的单位（B, KB, MB, GB, TB）
  String _formatFileSize(int bytes) {
    if (bytes == 0) return '0 B';
    
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final index = (log(bytes) / log(1024)).floor();
    
    // 确保索引在有效范围内
    final safeIndex = index < suffixes.length ? index : suffixes.length - 1;
    
    final size = bytes / pow(1024, safeIndex);
    
    // 根据大小选择合适的精度
    if (safeIndex == 0) {
      return '${size.toStringAsFixed(0)} ${suffixes[safeIndex]}';
    } else if (size < 10) {
      return '${size.toStringAsFixed(2)} ${suffixes[safeIndex]}';
    } else if (size < 100) {
      return '${size.toStringAsFixed(1)} ${suffixes[safeIndex]}';
    } else {
      return '${size.toStringAsFixed(0)} ${suffixes[safeIndex]}';
    }
  }

  /// 获取磁盘信息
  Future<List<Map<String, dynamic>>> getDiskInfo() async {
    final diskInfo = <Map<String, dynamic>>[];
    
    try {
      if (Platform.isWindows) {
        // Windows磁盘信息获取
        final result = await Process.run('wmic', ['logicaldisk', 'get', 'Caption,Size,FreeSpace']);
        final output = result.stdout.toString();
        
        final lines = output.split('\n');
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 3) {
              final driveLetter = parts[0];
              final size = int.tryParse(parts[1]) ?? 0;
              final freeSpace = int.tryParse(parts[2]) ?? 0;
              final usedSpace = size - freeSpace;
              
              diskInfo.add({
                'drive': driveLetter,
                'total': size,
                'used': usedSpace,
                'free': freeSpace,
                'usagePercent': size > 0 ? (usedSpace / size * 100) : 0,
              });
            }
          }
        }
      } else if (Platform.isLinux) {
        // Linux磁盘信息获取
        final result = await Process.run('df', ['-h']);
        final output = result.stdout.toString();
        
        final lines = output.split('\n');
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty && line.startsWith('/dev/')) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 6) {
              final mountPoint = parts[5];
              final sizeGB = _parseSizeToBytes(parts[1]);
              final usedGB = _parseSizeToBytes(parts[2]);
              final freeGB = _parseSizeToBytes(parts[3]);
              final usagePercent = int.tryParse(parts[4].replaceAll('%', '')) ?? 0;
              
              diskInfo.add({
                'drive': mountPoint,
                'total': sizeGB,
                'used': usedGB,
                'free': freeGB,
                'usagePercent': usagePercent.toDouble(),
              });
            }
          }
        }
      } else if (Platform.isMacOS) {
        // macOS磁盘信息获取
        final result = await Process.run('df', ['-h']);
        final output = result.stdout.toString();
        
        final lines = output.split('\n');
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty && line.startsWith('/dev/')) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 6) {
              final mountPoint = parts[8];
              final sizeGB = _parseSizeToBytes(parts[1]);
              final usedGB = _parseSizeToBytes(parts[2]);
              final freeGB = _parseSizeToBytes(parts[3]);
              final usagePercent = int.tryParse(parts[4].replaceAll('%', '')) ?? 0;
              
              diskInfo.add({
                'drive': mountPoint,
                'total': sizeGB,
                'used': usedGB,
                'free': freeGB,
                'usagePercent': usagePercent.toDouble(),
              });
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取磁盘信息失败: $e', 'SystemOptimizerUtil');
    }
    
    return diskInfo;
  }

  /// 解析大小字符串为字节数
  int _parseSizeToBytes(String sizeStr) {
    try {
      final lastChar = sizeStr[sizeStr.length - 1];
      final numberPart = double.tryParse(sizeStr.substring(0, sizeStr.length - 1)) ?? 0;
      
      switch (lastChar) {
        case 'G':
        case 'g':
          return (numberPart * 1024 * 1024 * 1024).toInt();
        case 'M':
        case 'm':
          return (numberPart * 1024 * 1024).toInt();
        case 'K':
        case 'k':
          return (numberPart * 1024).toInt();
        default:
          return numberPart.toInt();
      }
    } catch (e) {
      log.LogManager.logWarning('解析大小失败: $sizeStr', 'SystemOptimizerUtil');
      return 0;
    }
  }

  /// 获取内存使用情况
  Future<double> getMemoryUsage() async {
    try {
      if (Platform.isWindows) {
        // Windows内存使用情况获取
        final result = await Process.run('wmic', ['OS', 'get', 'TotalVisibleMemorySize,FreePhysicalMemory']);
        final output = result.stdout.toString();
        
        final lines = output.split('\n');
        BigInt? totalMemory;
        BigInt? freeMemory;
        
        for (final line in lines) {
          if (line.contains('TotalVisibleMemorySize')) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 2) {
              totalMemory = BigInt.tryParse(parts[1]);
            }
          } else if (line.contains('FreePhysicalMemory')) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 2) {
              freeMemory = BigInt.tryParse(parts[1]);
            }
          }
        }
        
        if (totalMemory != null && freeMemory != null && totalMemory > BigInt.zero) {
          final usedMemory = totalMemory - freeMemory;
          return (usedMemory / totalMemory * 100).toDouble();
        }
      } else if (Platform.isLinux) {
        return _getLinuxMemoryInfo();
      } else if (Platform.isMacOS) {
        return _getMacOSMemoryInfo();
      }
    } catch (e) {
      log.LogManager.logError('获取内存使用情况失败: $e', 'SystemOptimizerUtil');
    }
    
    return 0;
  }

  /// 获取Linux内存信息
  Future<double> _getLinuxMemoryInfo() async {
    try {
      final result = await Process.run('free', ['-m']);
      final output = result.stdout.toString();
      
      final lines = output.split('\n');
      for (final line in lines) {
        if (line.startsWith('Mem:')) {
          final parts = line.split(RegExp(r'\s+'));
          if (parts.length >= 3) {
            final totalMemory = double.tryParse(parts[1]) ?? 0;
            final usedMemory = double.tryParse(parts[2]) ?? 0;
            
            return (usedMemory / totalMemory) * 100;
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取Linux内存信息失败: $e', 'SystemOptimizerUtil');
    }
    
    return 0;
  }

  /// 获取macOS内存信息
  Future<double> _getMacOSMemoryInfo() async {
    try {
      final result = await Process.run('vm_stat', []);
      final output = result.stdout.toString();
      
      // macOS vm_stat输出的是页面数，需要转换为字节
      // 通常页面大小为4KB
      const pageSize = 4096;
      
      final lines = output.split('\n');
      int activePages = 0;
      int inactivePages = 0;
      int wiredPages = 0;
      int totalPages = 0;
      
      for (final line in lines) {
        if (line.contains('Pages active:')) {
          activePages = int.tryParse(line.split(':')[1].trim()) ?? 0;
        } else if (line.contains('Pages inactive:')) {
          inactivePages = int.tryParse(line.split(':')[1].trim()) ?? 0;
        } else if (line.contains('Pages wired down:')) {
          wiredPages = int.tryParse(line.split(':')[1].trim()) ?? 0;
        }
      }
      
      // 计算总页数 (简化版本，实际可能需要更复杂的计算)
      final usedPages = activePages + inactivePages + wiredPages;
      
      // 获取总内存大小（简化版本）
      final memoryInfoResult = await Process.run('sysctl', ['hw.memsize']);
      final memoryInfoOutput = memoryInfoResult.stdout.toString();
      final totalMemoryBytes = int.tryParse(memoryInfoOutput.split(':')[1].trim()) ?? 0;
      totalPages = totalMemoryBytes ~/ pageSize;
      
      return totalPages > 0 ? (usedPages / totalPages * 100) : 0;
    } catch (e) {
      log.LogManager.logError('获取macOS内存信息失败: $e', 'SystemOptimizerUtil');
      return 0;
    }
  }

  /// 获取CPU使用率
  Future<double> getCpuUsage() async {
    try {
      if (Platform.isWindows) {
        // Windows CPU使用率获取
        final result = await Process.run('wmic', ['cpu', 'get', 'LoadPercentage']);
        final output = result.stdout.toString();
        
        final lines = output.split('\n');
        for (final line in lines) {
          final trimmedLine = line.trim();
          if (int.tryParse(trimmedLine) != null) {
            return double.tryParse(trimmedLine) ?? 0;
          }
        }
      } else if (Platform.isLinux || Platform.isMacOS) {
        // Linux/macOS CPU使用率获取（简化版本）
        // 实际应用中可能需要更复杂的实现来获取准确的CPU使用率
        final result = await Process.run('top', ['-l', '1', '-n', '0']);
        final output = result.stdout.toString();
        
        // 查找CPU使用率行
        final lines = output.split('\n');
        for (final line in lines) {
          if (line.contains('CPU usage:')) {
            final cpuUsageMatch = RegExp(r'CPU usage:\s+(\d+)\.% user').firstMatch(line);
            if (cpuUsageMatch != null && cpuUsageMatch.groupCount >= 1) {
              return double.tryParse(cpuUsageMatch.group(1)!) ?? 0;
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取CPU使用率失败: $e', 'SystemOptimizerUtil');
    }
    
    return 0;
  }

  /// 优化系统内存
  Future<int> optimizeMemory({bool aggressiveMode = false}) async {
    int freedMemoryBytes = 0;
    
    try {
      if (Platform.isWindows) {
        // Windows内存优化
        // 运行内置的内存优化命令
        await Process.run('rundll32.exe', ['advapi32.dll,ProcessIdleTasks']);
        // 估计释放的内存
        freedMemoryBytes = aggressiveMode ? 200 * 1024 * 1024 : 50 * 1024 * 1024;
      } else if (Platform.isLinux) {
        // Linux内存优化
        try {
          // 清理页面缓存
          await Process.run('sync', []);
          await Process.run('sh', ['-c', 'echo 3 > /proc/sys/vm/drop_caches']);
          // 估计释放的内存
          freedMemoryBytes = aggressiveMode ? 300 * 1024 * 1024 : 100 * 1024 * 1024;
        } catch (e) {
          log.LogManager.logWarning('Linux内存优化需要root权限: $e', 'SystemOptimizerUtil');
          freedMemoryBytes = 0;
        }
      } else if (Platform.isMacOS) {
        // macOS内存优化
        try {
          // 使用purge命令清理内存
          await Process.run('purge', []);
          // 估计释放的内存
          freedMemoryBytes = aggressiveMode ? 300 * 1024 * 1024 : 50 * 1024 * 1024;
        } catch (e) {
          log.LogManager.logWarning('macOS内存优化失败: $e', 'SystemOptimizerUtil');
        }
      }
      
      final freedMemoryMB = (freedMemoryBytes / (1024 * 1024)).toStringAsFixed(2);
      log.LogManager.logInfo('内存优化完成，估计释放了$freedMemoryMB MB', 'SystemOptimizerUtil');
      return freedMemoryBytes;
    } catch (e) {
      log.LogManager.logError('内存优化失败: $e', 'SystemOptimizerUtil');
      return 0;
    }
  }

  /// 获取启动项列表
  Future<List<Map<String, String>>> getStartupItems() async {
    final startupItems = <Map<String, String>>[];
    
    try {
      if (Platform.isWindows) {
        // Windows启动项获取
        // 注册表启动项
        final regKeys = [
          'HKLM\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run',
          'HKCU\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run',
        ];
        
        for (final regKey in regKeys) {
          try {
            final result = await Process.run('reg', ['query', regKey]);
            final output = result.stdout.toString();
            
            final lines = output.split('\n');
            for (final line in lines) {
              if (line.contains('REG_SZ')) {
                final parts = line.split(RegExp(r'\s+REG_SZ\s+'));
                if (parts.length >= 2) {
                  startupItems.add({
                    'name': parts[0].trim(),
                    'path': parts[1].trim(),
                    'source': regKey,
                  });
                }
              }
            }
          } catch (e) {
            log.LogManager.logWarning('读取注册表启动项失败: $regKey - $e', 'SystemOptimizerUtil');
          }
        }
        
        // 启动文件夹启动项
        final startupFolder = '${Platform.environment['APPDATA']}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup';
        try {
          final dir = Directory(startupFolder);
          if (await dir.exists()) {
            final entities = await dir.list().toList();
            for (final entity in entities) {
              if (entity is File) {
                startupItems.add({
                  'name': entity.path.split(Platform.pathSeparator).last,
                  'path': entity.path,
                  'source': 'Startup Folder',
                });
              }
            }
          }
        } catch (e) {
          log.LogManager.logWarning('读取启动文件夹失败: $e', 'SystemOptimizerUtil');
        }
      } else if (Platform.isLinux) {
        // Linux启动项获取
        final autostartDirs = [
          '${Platform.environment['HOME']}/.config/autostart',
          '/etc/xdg/autostart',
        ];
        
        for (final autostartDir in autostartDirs) {
          try {
            final dir = Directory(autostartDir);
            if (await dir.exists()) {
              final entities = await dir.list().toList();
              for (final entity in entities) {
                if (entity is File && entity.path.endsWith('.desktop')) {
                  startupItems.add({
                    'name': entity.path.split(Platform.pathSeparator).last,
                    'path': entity.path,
                    'source': autostartDir,
                  });
                }
              }
            }
          } catch (e) {
            log.LogManager.logWarning('读取Linux启动项失败: $autostartDir - $e', 'SystemOptimizerUtil');
          }
        }
      } else if (Platform.isMacOS) {
        // macOS启动项获取
        final loginItemsPath = '${Platform.environment['HOME']}/Library/LaunchAgents';
        try {
          final dir = Directory(loginItemsPath);
          if (await dir.exists()) {
            final entities = await dir.list().toList();
            for (final entity in entities) {
              if (entity is File) {
                startupItems.add({
                  'name': entity.path.split(Platform.pathSeparator).last,
                  'path': entity.path,
                  'source': loginItemsPath,
                });
              }
            }
          }
        } catch (e) {
          log.LogManager.logWarning('读取macOS启动项失败: $e', 'SystemOptimizerUtil');
        }
      }
    } catch (e) {
      log.LogManager.logError('获取启动项列表失败: $e', 'SystemOptimizerUtil');
    }
    
    return startupItems;
  }

  /// 禁用启动项
  Future<List<String>> disableStartupItems(List<String> itemNames) async {
    final disabledItems = <String>[];
    
    try {
      if (Platform.isWindows) {
        for (final itemName in itemNames) {
          bool foundAndDisabled = false;
          
          // 尝试在注册表中禁用
          final regKeys = [
            'HKLM\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run',
            'HKCU\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run',
          ];
          
          for (final regKey in regKeys) {
            try {
              final result = await Process.run('reg', ['delete', regKey, '/v', itemName, '/f']);
              if (result.exitCode == 0) {
                disabledItems.add(itemName);
                foundAndDisabled = true;
                break;
              }
            } catch (e) {
              // 继续尝试其他注册表项
            }
          }
          
          // 尝试在启动文件夹中删除
          if (!foundAndDisabled) {
            final startupFolder = '${Platform.environment['APPDATA']}\\Microsoft\\Windows\\Start Menu\\Programs\\Startup';
            final itemPath = '$startupFolder\\$itemName';
            
            final file = File(itemPath);
            if (await file.exists()) {
              await file.delete();
              disabledItems.add(itemName);
            }
          }
        }
      } else if (Platform.isLinux) {
        // Linux启动项禁用
        for (final itemName in itemNames) {
          final autostartDirs = [
            '${Platform.environment['HOME']}/.config/autostart',
            '/etc/xdg/autostart',
          ];
          
          for (final autostartDir in autostartDirs) {
            final filePath = '$autostartDir/$itemName';
            final file = File(filePath);
            if (await file.exists()) {
              try {
                // 通过修改.desktop文件的Hidden属性来禁用
                final content = await file.readAsString();
                final newContent = content.replaceFirst(
                  'Hidden=false',
                  'Hidden=true',
                );
                // 如果没有Hidden行，添加它
                if (newContent == content) {
                  await file.writeAsString('$content\nHidden=true');
                } else {
                  await file.writeAsString(newContent);
                }
                disabledItems.add(itemName);
                break;
              } catch (e) {
                log.LogManager.logWarning('禁用Linux启动项失败: $filePath - $e', 'SystemOptimizerUtil');
              }
            }
          }
        }
      } else if (Platform.isMacOS) {
        // macOS启动项禁用（简化版本）
        for (final itemName in itemNames) {
          final loginItemsPath = '${Platform.environment['HOME']}/Library/LaunchAgents/$itemName';
          final file = File(loginItemsPath);
          if (await file.exists()) {
            try {
              // 移动文件到备份目录
              final backupDir = Directory('${Platform.environment['HOME']}/Library/LaunchAgents.bak');
              if (!await backupDir.exists()) {
                await backupDir.create();
              }
              await file.rename('${backupDir.path}/$itemName');
              disabledItems.add(itemName);
            } catch (e) {
              log.LogManager.logWarning('禁用macOS启动项失败: $loginItemsPath - $e', 'SystemOptimizerUtil');
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logWarning('禁用启动项失败: $e', 'SystemOptimizerUtil');
    }
    
    return disabledItems;
  }

  /// 获取系统服务列表
  Future<List<Map<String, dynamic>>> getSystemServices() async {
    final services = <Map<String, dynamic>>[];
    
    try {
      if (Platform.isWindows) {
        // Windows服务获取
        final result = await Process.run('sc', ['query', 'state= all']);
        final output = result.stdout.toString();
        
        final lines = output.split('\n');
        Map<String, dynamic>? currentService;
        
        for (final line in lines) {
          if (line.startsWith('SERVICE_NAME:')) {
            // 开始一个新的服务
            if (currentService != null) {
              services.add(currentService);
            }
            currentService = {
              'name': line.substring('SERVICE_NAME:'.length).trim(),
              'displayName': '',
              'status': '',
              'startType': '',
            };
          } else if (line.startsWith('DISPLAY_NAME:')) {
            currentService?['displayName'] = line.substring('DISPLAY_NAME:'.length).trim();
          } else if (line.startsWith('        STATE')) {
            final parts = line.split(':');
            if (parts.length >= 2) {
              currentService?['status'] = parts[1].trim();
            }
          }
        }
        
        // 添加最后一个服务
        if (currentService != null) {
          services.add(currentService);
        }
      } else if (Platform.isLinux) {
        // Linux服务获取（使用systemctl）
        try {
          final result = await Process.run('systemctl', ['list-units', '--type=service', '--all']);
          final output = result.stdout.toString();
          
          final lines = output.split('\n');
          for (int i = 1; i < lines.length; i++) {
            final line = lines[i].trim();
            if (line.isNotEmpty && !line.startsWith('-')) {
              final parts = line.split(RegExp(r'\s+'));
              if (parts.length >= 3) {
                services.add({
                  'name': parts[0],
                  'status': parts[2],
                  'description': line.substring(parts[0].length + parts[1].length + parts[2].length).trim(),
                });
              }
            }
          }
        } catch (e) {
          log.LogManager.logWarning('使用systemctl获取Linux服务失败: $e', 'SystemOptimizerUtil');
          // 尝试使用service命令
          try {
            final result = await Process.run('service', ['--status-all']);
            final output = result.stdout.toString();
            
            final lines = output.split('\n');
            for (final line in lines) {
              if (line.isNotEmpty) {
                final status = line.substring(0, 4).trim();
                final name = line.substring(4).trim();
                services.add({
                  'name': name,
                  'status': status == '+' ? 'running' : 'stopped',
                });
              }
            }
          } catch (serviceError) {
            log.LogManager.logError('获取Linux服务失败: $serviceError', 'SystemOptimizerUtil');
          }
        }
      } else if (Platform.isMacOS) {
        // macOS服务获取（launchctl）
        final result = await Process.run('launchctl', ['list']);
        final output = result.stdout.toString();
        
        final lines = output.split('\n');
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 3) {
              services.add({
                'pid': parts[0],
                'status': parts[1],
                'name': parts[2],
              });
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取系统服务列表失败: $e', 'SystemOptimizerUtil');
    }
    
    return services;
  }

  /// 停止系统服务
  Future<bool> stopSystemService(String serviceName) async {
    try {
      if (Platform.isWindows) {
        final result = await Process.run('sc', ['stop', serviceName]);
        return result.exitCode == 0;
      } else if (Platform.isLinux) {
        try {
          final result = await Process.run('sudo', ['systemctl', 'stop', serviceName]);
          return result.exitCode == 0;
        } catch (e) {
          // 尝试使用service命令
          final result = await Process.run('sudo', ['service', serviceName, 'stop']);
          return result.exitCode == 0;
        }
      } else if (Platform.isMacOS) {
        final result = await Process.run('sudo', ['launchctl', 'stop', serviceName]);
        return result.exitCode == 0;
      }
    } catch (e) {
      log.LogManager.logWarning('停止系统服务失败: $serviceName - $e', 'SystemOptimizerUtil');
    }
    return false;
  }

  /// 获取系统摘要信息
  Future<Map<String, dynamic>> getSystemSummary() async {
    try {
      final diskInfo = await getDiskInfo();
      final memoryUsage = await getMemoryUsage();
      final cpuUsage = await getCpuUsage();
      
      // 计算总磁盘空间和使用情况
      BigInt totalDiskSpace = BigInt.zero;
      BigInt usedDiskSpace = BigInt.zero;
      
      for (final disk in diskInfo) {
        totalDiskSpace += BigInt.from(disk['total'] as int);
        usedDiskSpace += BigInt.from(disk['used'] as int);
      }
      
      final diskUsagePercent = totalDiskSpace > BigInt.zero 
          ? (usedDiskSpace / totalDiskSpace * 100).toDouble() 
          : 0.0;
      
      return {
        'diskInfo': diskInfo,
        'diskUsagePercent': diskUsagePercent,
        'memoryUsage': memoryUsage,
        'cpuUsage': cpuUsage,
        'totalDiskSpace': totalDiskSpace.toString(),
        'usedDiskSpace': usedDiskSpace.toString(),
      };
    } catch (e) {
      log.LogManager.logError('获取系统摘要信息失败: $e', 'SystemOptimizerUtil');
      return {
        'diskInfo': [],
        'diskUsagePercent': 0.0,
        'memoryUsage': 0.0,
        'cpuUsage': 0.0,
        'totalDiskSpace': '0',
        'usedDiskSpace': '0',
      };
    }
  }
}