import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';

import '../modules/log_manager.dart' as log;
import '../modules/memory_cleaner.dart' show OperationCanceledError;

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
      throw OperationCanceledError('操作已取消');
    }
  }

  /// 清理系统垃圾文件
  Future<Map<String, int>> cleanupSystemTrash(CleanupOptions options) async {
    try {
      // 重置取消状态
      resetCanceledState();
      final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0};

      // 清理临时文件
      if (options.includeTemporaryFiles) {
        _checkIfCanceled();
        final tempResult = await _cleanTemporaryFiles();
        result['deleted'] = (result['deleted'] as int) + (tempResult['deleted'] as int);
        result['skipped'] = (result['skipped'] as int) + (tempResult['skipped'] as int);
        result['freedSpace'] = (result['freedSpace'] as int) + (tempResult['freedSpace'] as int);
      }

      // 清理浏览器缓存
      if (options.includeBrowserCache) {
        _checkIfCanceled();
        final browserResult = await _cleanBrowserCache();
        result['deleted'] = (result['deleted'] as int) + (browserResult['deleted'] as int);
        result['skipped'] = (result['skipped'] as int) + (browserResult['skipped'] as int);
        result['freedSpace'] = (result['freedSpace'] as int) + (browserResult['freedSpace'] as int);
      }

      // 清理应用缓存
      if (options.includeApplicationCache) {
        _checkIfCanceled();
        final appResult = await _cleanApplicationCache();
        result['deleted'] = (result['deleted'] as int) + (appResult['deleted'] as int);
        result['skipped'] = (result['skipped'] as int) + (appResult['skipped'] as int);
        result['freedSpace'] = (result['freedSpace'] as int) + (appResult['freedSpace'] as int);
      }

      // 清理指定目录
      if (options.directories.isNotEmpty) {
        _checkIfCanceled();
        final dirResult = await _cleanDirectories(options.directories);
        result['deleted'] = (result['deleted'] as int) + (dirResult['deleted'] as int);
        result['skipped'] = (result['skipped'] as int) + (dirResult['skipped'] as int);
        result['freedSpace'] = (result['freedSpace'] as int) + (dirResult['freedSpace'] as int);
      }

      final freedSpace = result['freedSpace'] as int;
      final freedSpaceMB = freedSpace / (1024 * 1024);
      log.LogManager.logInfo('系统清理完成: 删除${result['deleted']}个文件，跳过${result['skipped']}个文件，释放${freedSpaceMB.toStringAsFixed(2)}MB空间', 'SystemOptimizerUtil');
      return result;
    } catch (e) {
      log.LogManager.logError('系统清理失败: $e', 'SystemOptimizerUtil');
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
    }
  }

  /// 清理指定目录列表
  Future<Map<String, int>> _cleanDirectories(List<String> directoryPaths) async {
    final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
    
    for (final dirPath in directoryPaths) {
      _checkIfCanceled();
      final dirResult = await _cleanDirectory(dirPath);
      result['deleted'] = (result['deleted'] as int) + (dirResult['deleted'] as int);
      result['skipped'] = (result['skipped'] as int) + (dirResult['skipped'] as int);
      result['freedSpace'] = (result['freedSpace'] as int) + (dirResult['freedSpace'] as int);
    }
    
    return result;
  }

  /// 清理单个目录
  Future<Map<String, int>> _cleanDirectory(String dirPath) async {
    final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
    
    try {
      _checkIfCanceled();
      final dir = Directory(dirPath);
      if (!await dir.exists()) {
        return result;
      }
      
      final entities = await dir.list(recursive: true).toList();
      
      // 在处理大量文件前先检查是否已取消
      _checkIfCanceled();
      
      // 添加计数器，每处理一定数量的文件就检查一次取消状态
      int processedCount = 0;
      const checkInterval = 50; // 每处理50个文件检查一次
      
      for (final entity in entities) {
        // 每处理checkInterval个文件检查一次取消状态
        if (processedCount > 0 && processedCount % checkInterval == 0) {
          _checkIfCanceled();
        }
        processedCount++;
        try {
          if (entity is File) {
            final stat = await entity.stat();
            if (stat.mode & 0x0200 > 0) {
              await entity.delete();
              result['deleted'] = (result['deleted'] as int) + 1;
              result['freedSpace'] = (result['freedSpace'] as int) + stat.size;
            } else {
              result['skipped'] = (result['skipped'] as int) + 1;
            }
          } else if (entity is Directory) {
            // 递归清理子目录前先检查是否已取消
            _checkIfCanceled();
            final subDirResult = await _cleanDirectory(entity.path);
            result['deleted'] = (result['deleted'] as int) + (subDirResult['deleted'] as int);
            result['skipped'] = (result['skipped'] as int) + (subDirResult['skipped'] as int);
            result['freedSpace'] = (result['freedSpace'] as int) + (subDirResult['freedSpace'] as int);
            
            // 删除空目录
            try {
              final subEntities = await entity.list().toList();
              if (subEntities.isEmpty) {
                await entity.delete();
              }
            } catch (e) {
              // 忽略删除空目录的错误
            }
          }
        } catch (e) {
          log.LogManager.logWarning('处理文件/目录失败: ${entity.path}, 错误: $e', 'SystemOptimizerUtil');
          result['skipped'] = (result['skipped'] as int) + 1;
        }
      }
    } catch (e) {
      log.LogManager.logWarning('清理目录失败: $dirPath, 错误: $e', 'SystemOptimizerUtil');
    }
    
    return result;
  }

  /// 清理临时文件
  Future<Map<String, int>> _cleanTemporaryFiles() async {
    final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
    final tempFiles = await _findTempFiles();
    
    for (final file in tempFiles) {
      try {
        final fileSize = await _getFileSize(file);
        await File(file).delete();
        result['deleted'] = (result['deleted'] as int) + 1;
        result['freedSpace'] = (result['freedSpace'] as int) + fileSize;
      } catch (e) {
        log.LogManager.logWarning('删除临时文件失败: $file - $e', 'SystemOptimizerUtil');
        result['skipped'] = (result['skipped'] as int) + 1;
      }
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
  Future<Map<String, int>> _cleanBrowserCache() async {
    final cachePaths = <String>[];
    
    if (kIsWeb || Platform.isAndroid || Platform.isIOS) {
      // 移动平台和Web平台暂不实现浏览器缓存清理
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
    }
    
    try {
      if (Platform.isWindows) {
        // Chrome缓存路径
        final chromeCachePath = '${Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Cache';
        cachePaths.add(chromeCachePath);
        
        // Firefox缓存路径
        final firefoxCachePath = '${Platform.environment['LOCALAPPDATA']}\\Mozilla\\Firefox\\Profiles';
        if (Directory(firefoxCachePath).existsSync()) {
          cachePaths.add(firefoxCachePath);
        }
        
        // Edge缓存路径
        final edgeCachePath = '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Cache';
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
      
      // 清理找到的缓存目录
      final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
      for (final cachePath in cachePaths) {
        // 检查是否已取消
        _checkIfCanceled();
        
        if (Directory(cachePath).existsSync()) {
          final dirResult = await _cleanDirectory(cachePath);
          result['deleted'] = (result['deleted'] as int) + (dirResult['deleted'] as int);
          result['skipped'] = (result['skipped'] as int) + (dirResult['skipped'] as int);
          result['freedSpace'] = (result['freedSpace'] as int) + (dirResult['freedSpace'] as int);
        }
      }
      
      return result;
    } catch (e) {
      log.LogManager.logError('清理浏览器缓存失败: $e', 'SystemOptimizerUtil');
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
    }
  }

  /// 清理应用缓存
  Future<Map<String, int>> _cleanApplicationCache() async {
    final appCachePaths = <String>[];
    
    if (kIsWeb || Platform.isAndroid || Platform.isIOS) {
      // 移动平台和Web平台暂不实现应用缓存清理
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
    }
    
    try {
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
      
      // 清理找到的应用缓存目录
      final result = {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
      for (final cachePath in appCachePaths) {
        // 检查是否已取消
        _checkIfCanceled();
        
        if (Directory(cachePath).existsSync()) {
          final dirResult = await _cleanDirectory(cachePath);
          result['deleted'] = (result['deleted'] as int) + (dirResult['deleted'] as int);
          result['skipped'] = (result['skipped'] as int) + (dirResult['skipped'] as int);
          result['freedSpace'] = (result['freedSpace'] as int) + (dirResult['freedSpace'] as int);
        }
      }
      
      return result;
    } catch (e) {
      log.LogManager.logError('清理应用缓存失败: $e', 'SystemOptimizerUtil');
      return {'deleted': 0, 'skipped': 0, 'freedSpace': 0};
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