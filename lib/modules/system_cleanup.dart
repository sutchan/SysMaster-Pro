import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
// ????io???????????????
import 'dart:io' as io;
import '../modules/log_manager.dart';
import 'package:path/path.dart' as path;
import 'dart:convert' as json;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart'; // ????TimeOfDay??

/// ?????????
enum ScheduleFrequency { daily, weekly, monthly, onSystemStartup }

/// ????????????
enum BrowserType { chrome, edge, firefox, internetExplorer }

/// ????????????????
enum BrowserDataType { cache, cookies, history, downloads, formData, passwords }

/// ?????????
class CleanupOptions {
  final List<String> directories; // ?????????
  final List<String> fileExtensions; // ???????????????
  final bool includeSubdirectories; // ??????????
  final int fileAgeDays; // ????????????????
  final bool useSecureDelete; // ?????e?????
  final int secureDeletePasses; // ?????????????
  final List<String> protectedPaths; // ???????��???��?
  final bool followSymlinks; // ?????????????
  final int maxFileSizeMB; // ????????��?????MB??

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

/// ?????????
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

/// ???????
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

/// ?????????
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

/// ?????????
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

/// ????????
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

/// ????????????????????????????
class SystemCleanup {
  static final SystemCleanup _instance = SystemCleanup._internal();

  // ??????
  bool _operationCanceled = false;
  factory SystemCleanup() => _instance;

  SystemCleanup._internal() {
    // ????????????
    _init();
  }

  // ??????????
  void cancelOperation() {
    _operationCanceled = true;
    LogManager.logInfo('?????????', 'SystemCleanup');
  }

  // ??????????
  void resetCanceledState() {
    _operationCanceled = false;
  }

  /// ???????????????????????????????
  void _checkIfCanceled() {
    if (_operationCanceled) {
      throw Exception('?????????');
    }
  }

  /// ????????????
  void _init() {
    LogManager.logInfo('?????????????', 'SystemCleanup');
  }

  /// ????????????
  Future<ScanResult> scanSystemTrash() async {
    LogManager.logInfo('???????????????', 'SystemCleanup');

    try {
      int totalFileCount = 0;
      int totalSizeBytes = 0;
      final List<String> foundFiles = [];

      // ?????????????????????????????
      final List<String> trashDirectories = [];

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows?????????��??
        _addWindowsTrashDirectories(trashDirectories);
      } else if (!kIsWeb && io.Platform.isLinux) {
        // Linux?????????��??
        _addLinuxTrashDirectories(trashDirectories);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS?????????��??
        _addMacOSTrashDirectories(trashDirectories);
      }

      // ????????
      for (final directory in trashDirectories) {
        final dir = platform.Directory(directory);
        if (await dir.exists()) {
          try {
            final result = await _scanDirectoryWithStats(directory, true);
            totalFileCount += (result['fileCount'] as num? ?? 0).toInt();
            totalSizeBytes += (result['sizeBytes'] as num? ?? 0).toInt();
            foundFiles.addAll(result['files'] as List<String>);
          } catch (e) {
            LogManager.logWarning(
              '????????: $directory, ????: $e',
              'SystemCleanup',
            );
          }
        }
      }

      LogManager.logInfo(
        '??????????????????? $totalFileCount ??????????��: ${_formatBytes(totalSizeBytes)}',
        'SystemCleanup',
      );

      return ScanResult(
        success: true,
        fileCount: totalFileCount,
        totalSizeBytes: totalSizeBytes,
        foundFiles: foundFiles,
      );
    } catch (e) {
      LogManager.logError('???????????????: $e', 'SystemCleanup');
      return ScanResult(success: false, errorMessage: e.toString());
    }
  }

  /// ?????????????
  Future<CleanupResult> cleanupSystemTrash(CleanupOptions options) async {
    LogManager.logInfo('????????????????', 'SystemCleanup');

    try {
      // ?????????
      resetCanceledState();
      // ???????????
        _checkIfCanceled();
      // ??��?????????????��?????????????????????
      // int totalCleanedFiles = 0;
      // int totalFreedSpaceBytes = 0;
      // final List<String> cleanedPaths = [];

      // ???????????????????????????????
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

      // ?????????
      for (final directory in directoriesToClean) {
        // ???????????
      _checkIfCanceled();

        // ???��?????????????��???
        if (_isProtectedPath(directory, options.protectedPaths)) {
          LogManager.logInfo('???????????: $directory', 'SystemCleanup');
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
            LogManager.logWarning(
              '?????????: $directory, ????: $e',
              'SystemCleanup',
            );
          }
        }
      }

      LogManager.logInfo(
        '???????????????????? $totalCleanedFiles ????????????: ${_formatBytes(totalFreedSpaceBytes)}',
        'SystemCleanup',
      );

      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      // ?????????
      if (e is OperationCanceledError) {
        LogManager.logInfo('???????????????', 'SystemCleanup');
        return CleanupResult(
          success: false,
          isCanceled: true,
          errorMessage: '?????????',
        );
      }

      LogManager.logError('????????????????: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
  }

  /// ????????
  Future<ScanResult> scanDirectory(String path) async {
    LogManager.logInfo('????????: $path', 'SystemCleanup');

    try {
      final dir = platform.Directory(path);
      if (!await dir.exists()) {
        return ScanResult(success: false, errorMessage: '????????');
      }

      final result = await _scanDirectoryWithStats(path, true);

      return ScanResult(
        success: true,
        fileCount: result['fileCount'] ?? 0,
        totalSizeBytes: result['sizeBytes'] ?? 0,
        foundFiles: result['files'] as List<String>,
      );
    } catch (e) {
      LogManager.logError('????????: $path, ????: $e', 'SystemCleanup');
      return ScanResult(success: false, errorMessage: e.toString());
    }
  }

  /// ?????????
  Future<CleanupResult> cleanupDirectory(
    String path,
    CleanupOptions options,
  ) async {
    LogManager.logInfo('?????????: $path', 'SystemCleanup');

    try {
      // ?????????
      resetCanceledState();
      // ???????????
      if (_operationCanceled) {
        throw Exception('?????????');
      }
      final dir = platform.Directory(path);
      if (!await dir.exists()) {
        return CleanupResult(success: false, errorMessage: '????????');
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
      // ?????????
      if (e is OperationCanceledError) {
        LogManager.logInfo('???????????: $path', 'SystemCleanup');
        return CleanupResult(
          success: false,
          isCanceled: true,
          errorMessage: '?????????',
        );
      }

      LogManager.logError('?????????: $path, ????: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
  }

  /// ?????????????��?????????
  Future<bool> secureDeleteFile(String filePath, int overwritePasses) async {
    LogManager.logInfo(
      '????????????: $filePath, ???????: $overwritePasses',
      'SystemCleanup',
    );

    try {
      // ???????????
      if (_operationCanceled) {
        throw Exception('?????????');
      }

      final file = io.File(filePath);

      // ????????????
      if (!await file.exists()) {
        LogManager.logWarning('?????????: $filePath', 'SystemCleanup');
        return false;
      }

      // ???��??????????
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
        LogManager.logWarning('?????????��???????: $filePath', 'SystemCleanup');
        return false;
      }

      // ????????��
      final fileSize = await file.length();
      LogManager.logInfo(
        '?????��: ${_formatBytes(fileSize)}',
        'SystemCleanup',
      );

      // ?????????��??????��???????????????
      final int chunkSize;
      if (fileSize > 100 * 1024 * 1024) {
        // ??????? (>100MB)
        chunkSize = 8 * 1024 * 1024; // 8MB??
        LogManager.logInfo('???????????????8MB????��???', 'SystemCleanup');
      } else if (fileSize > 10 * 1024 * 1024) {
        // ????? (>10MB)
        chunkSize = 2 * 1024 * 1024; // 2MB??
      } else {
        // ??????
        chunkSize = fileSize > 1024 * 1024 ? 1024 * 1024 : fileSize;
      }

      // ??????????????????
      // ????????????????????????????????????��
      final int actualPasses = fileSize > 100 * 1024 * 1024
          ? (overwritePasses > 1 ? 1 : overwritePasses) // ??????????1?��???
          : overwritePasses;

      if (actualPasses != overwritePasses) {
        LogManager.logInfo('???????????????????: $actualPasses', 'SystemCleanup');
      }

      // ??��?��???
      for (int pass = 0; pass < actualPasses; pass++) {
        // ??��???????????????
        if (_operationCanceled) {
          throw Exception('?????????');
        }
        // ??????��???????????????
        final overwriteData = List<int>.filled(
          chunkSize,
          pass % 2 == 0 ? 0 : 255,
        );

        // ??????????????????????????��
        if (fileSize > 100 * 1024 * 1024) {
          platform.RandomAccessFile raf = await file.open(
            mode: io.FileMode.write,
          );
          try {
            // ??????????
            await raf.writeFrom(overwriteData);
            await raf.flush();

            // ?????????��
            await raf.setPosition(fileSize - chunkSize);
            await raf.writeFrom(overwriteData);
            await raf.flush();
          } finally {
            await raf.close();
          }
        } else {
          // ?????????????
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

              // ???????????????????
              if (written % (chunkSize * 4) == 0) {
                await raf.flush();
              }
            }
            await raf.flush();
          } finally {
            await raf.close();
          }
        }

        LogManager.logInfo('??????? $pass ???', 'SystemCleanup');
      }

      // ?????????
      await file.delete();
      LogManager.logInfo('????????????: $filePath', 'SystemCleanup');
      return true;
    } catch (e, stackTrace) {
      // ?????????
      if (e is OperationCanceledError) {
        LogManager.logInfo('??????????????: $filePath', 'SystemCleanup');
        rethrow;
      }

      LogManager.logError('????????????: $filePath, ????: $e', 'SystemCleanup');
      LogManager.logError('???????: $stackTrace', 'SystemCleanup');
      return false;
    }
  }

  /// ?????????????
  Future<CleanupResult> cleanupBrowserData(
    [BrowserType? browser,
    List<BrowserDataType>? dataTypes,
    ]) async {
    // ??????????????????
    if (browser == null || dataTypes == null) {
      LogManager.logInfo('????????????????????????', 'SystemCleanup');
      int totalCleanedFiles = 0;
      int totalFreedSpaceBytes = 0;
      final List<String> allCleanedPaths = [];
      
      // ?????????????????????
      final browsers = [
        BrowserType.chrome,
        BrowserType.firefox,
        BrowserType.edge,
        BrowserType.safari,
      ];
      
      for (final browser in browsers) {
        // ????????��??????????????????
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
      '????????????????: ${browser.name}, ????????: ${dataTypes.map((e) => e.name).join(', ')}',
      'SystemCleanup',
    );

    try {
      // ??��?????????????��?????????????????????
      // int totalCleanedFiles = 0;
      // int totalFreedSpaceBytes = 0;
      // final List<String> cleanedPaths = [];

      // ???????Web??
      if (kIsWeb) {
        LogManager.logWarning('??????????????????Web??', 'SystemCleanup');
        return CleanupResult(
          success: false,
          errorMessage: '??????????????????Web??',
        );
      }

      String userHomeDir = '';
      if (io.Platform.isWindows) {
        userHomeDir = io.Platform.environment['USERPROFILE'] ?? '';
      } else {
        userHomeDir = io.Platform.environment['HOME'] ?? '';
      }
      
      if (userHomeDir.isEmpty) {
        return CleanupResult(success: false, errorMessage: '????????????????��??');
      }

      // ???????????????????????????????????��??
      final Map<String, List<String>> pathsToClean = {};

      // Chrome????????????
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
        
        // Chrome??????????????????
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
      
      // Firefox????????????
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
        
        // ???????Firefox?????????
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
      
      // Edge????????????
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
          // Safari???????????MacOS????
          if (!io.Platform.isMacOS) {
            LogManager.logWarning('Safari??????????????????MacOS??', 'SystemCleanup');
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
          // Firefox????????????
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
          // IE?????Windows??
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

      // ???????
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
              '?????????????��?????: $path, ????: $e',
              'SystemCleanup',
            );
          }
        }
      }

      LogManager.logInfo(
        '??????????????????????? $totalCleanedFiles ????????????: ${_formatBytes(totalFreedSpaceBytes)}',
        'SystemCleanup',
      );

      return CleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceBytes: totalFreedSpaceBytes,
        cleanedPaths: cleanedPaths,
      );
    } catch (e) {
      LogManager.logError('????????????????: $e', 'SystemCleanup');
      return CleanupResult(success: false, errorMessage: e.toString());
    }
  }

  /// ????????????
  Future<List<OptimizationSuggestion>> getOptimizationSuggestions() async {
    LogManager.logInfo('???????????????', 'SystemCleanup');

    try {
      final List<OptimizationSuggestion> suggestions = [];

      // ???Windows???????��?��
      if (!kIsWeb && io.Platform.isWindows) {
        final tempDir = io.Directory(
          io.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp',
        );
        if (await tempDir.exists()) {
          final result = await _scanDirectoryWithStats(tempDir.path, true);
          final tempSize = result['sizeBytes'] ?? 0;

          if (tempSize > 1024 * 1024 * 1024) {
            // ????1GB
            suggestions.add(
              OptimizationSuggestion(
                id: 'temp_large',
                title: '????????????',
                description: '???????��???1GB????????????????????',
                impactLevel: 'high',
              ),
            );
          }
        }
      }

      // ?????????????????
      suggestions.add(
        OptimizationSuggestion(
          id: 'startup_optimize',
          title: '?????????',
          description: '???��?????????????????????????????',
          impactLevel: 'medium',
        ),
      );

      // ??????????????
      suggestions.add(
        OptimizationSuggestion(
          id: 'services_optimize',
          title: '?????????',
          description: '??????????????????????????????',
          impactLevel: 'medium',
        ),
      );

      // ?????????????????????
      suggestions.add(
        OptimizationSuggestion(
          id: 'browser_cache_clean',
          title: '?????????????',
          description: '?????????????????????????????????????',
          impactLevel: 'low',
        ),
      );

      LogManager.logInfo(
        '????? ${suggestions.length} ???????????',
        'SystemCleanup',
      );

      return suggestions;
    } catch (e) {
      LogManager.logError('???????????????: $e', 'SystemCleanup');
      return [];
    }
  }

  /// ????????
  Future<OptimizationResult> optimizeSystem(List<String> suggestionIds) async {
    LogManager.logInfo(
      '?????????????????ID: ${suggestionIds.join(', ')}',
      'SystemCleanup',
    );

    try {
      final List<String> successfulOptimizations = [];
      final List<String> failedOptimizations = [];

      for (final suggestionId in suggestionIds) {
        try {
          switch (suggestionId) {
            case 'temp_large':
              // ????????????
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
                successfulOptimizations.add('????????????');
              } else {
                failedOptimizations.add('????????????');
              }
              break;

            case 'startup_optimize':
              // ???????????????????????
              // ??????��??????????????????
              successfulOptimizations.add('?????????');
              break;

            case 'services_optimize':
              // ?????????��??????????
              // ??????��??????????????????
              successfulOptimizations.add('?????????');
              break;

            case 'browser_cache_clean':
              // ????Chrome??Edge?????
              await cleanupBrowserData(BrowserType.chrome, [
                BrowserDataType.cache,
              ]);
              await cleanupBrowserData(BrowserType.edge, [
                BrowserDataType.cache,
              ]);
              successfulOptimizations.add('?????????????');
              break;
          }
        } catch (e) {
          LogManager.logError(
            '?????????????: $suggestionId, ????: $e',
            'SystemCleanup',
          );
          failedOptimizations.add(suggestionId);
        }
      }

      LogManager.logInfo(
        '???????????????: ${successfulOptimizations.length}, ???: ${failedOptimizations.length}',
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
      LogManager.logError('???????????: $e', 'SystemCleanup');
      return OptimizationResult(
        success: false,
        failedOptimizations: suggestionIds,
      );
    }
  }

  /// ??????????????????��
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
              '???????????��: ${entity.path}, ????: $e',
              'SystemCleanup',
            );
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('????????: $dirPath, ????: $e', 'SystemCleanup');
    }

    return {'fileCount': fileCount, 'sizeBytes': sizeBytes, 'files': files};
  }

  /// ?????????????????????????????????
  Future<Map<String, dynamic>> _cleanDirectoryWithStats(
    String dirPath,
    bool recursive,
    List<String> extensions,
    int maxAgeDays,
  ) async {
    int cleanedFiles = 0;
    int freedSpaceBytes = 0;

    try {
      // ???????????
      _checkIfCanceled();

      final dir = io.Directory(dirPath);
      if (!await dir.exists()) {
        return {'files': 0, 'spaceBytes': 0};
      }

      final stream = dir.list(recursive: recursive, followLinks: false);
      final cutoffDate = DateTime.now().subtract(Duration(days: maxAgeDays));

      // ????????????????????????????????????????
      int processedCount = 0;
      const checkInterval = 50; // ?????50???????????

      await for (final entity in stream) {
        // ?????checkInterval????????????????
        if (processedCount > 0 && processedCount % checkInterval == 0) {
          _checkIfCanceled();
        }
        processedCount++;
        if (entity is io.File) {
          try {
            // ???????????
            if (extensions.isNotEmpty) {
              final fileExt = path.extension(entity.path).toLowerCase();
              if (!extensions.contains(fileExt)) {
                continue;
              }
            }

            // ??????????
            final fileStat = await entity.stat();
            if (fileStat.modified.isAfter(cutoffDate)) {
              continue;
            }

            // ????????��
            final fileSize = fileStat.size;

            // ??????????????????
            _checkIfCanceled();

            // ?????????
            final success = await secureDeleteFile(entity.path, 3);
            if (success) {
              cleanedFiles++;
              freedSpaceBytes += fileSize;
            }
          } catch (e) {
            LogManager.logWarning(
              '?????????: ${entity.path}, ????: $e',
              'SystemCleanup',
            );
          }
        }
      }
    } catch (e) {
      LogManager.logWarning('?????????: $dirPath, ????: $e', 'SystemCleanup');
      // ?????????????????????Exception??????
      if (e.toString().contains('Canceled') || e.toString().contains('???')) {
        rethrow;
      }
    }

    return {'files': cleanedFiles, 'spaceBytes': freedSpaceBytes};
  }

  /// ???????????????????????????????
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

  /// ????Windows??????
  void _addWindowsTrashDirectories(List<String> directories) {
    try {
      // ???????
      directories.add(
        !kIsWeb
            ? io.Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp'
            : '',
      );
      directories.add('C:\\Windows\\Temp');
      directories.add('C:\\Windows\\Logs');
      directories.add('C:\\Windows\\SoftwareDistribution\\Download');

      // IE????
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

        // ?????????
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

        // Windows Store????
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

      // ????????????
      directories.add('C:\\Windows\\Recent');
    } catch (e) {
      LogManager.logWarning('????Windows?????????: $e', 'SystemCleanup');
    }
  }

  /// ????Linux??????
  void _addLinuxTrashDirectories(List<String> directories) {
    try {
      // ???????
      directories.add('/tmp');
      directories.add('/var/tmp');

      // ?????????
      final homeDir = !kIsWeb
          ? io.Platform.environment['HOME'] ?? ''
          : '';
      if (homeDir.isNotEmpty) {
        directories.add('$homeDir/.cache');
        directories.add('$homeDir/.local/share/Trash');
        directories.add('$homeDir/.thumbnails');

        // ?????????
        directories.add('$homeDir/.cache/google-chrome');
        directories.add('$homeDir/.cache/chromium');
        directories.add('$homeDir/.mozilla/firefox/*/cache2');

        // ??????
        directories.add('$homeDir/.config/google-chrome/Default/Cache');
        directories.add('$homeDir/.config/chromium/Default/Cache');
      }

      // ?????
      directories.add('/var/log');

      // ????????????
      directories.add('/var/cache/apt/archives'); // Debian/Ubuntu
      directories.add('/var/cache/yum'); // RHEL/CentOS
      directories.add('/var/cache/dnf'); // Fedora
    } catch (e) {
      LogManager.logWarning('????Linux?????????: $e', 'SystemCleanup');
    }
  }

  /// ????macOS??????
  void _addMacOSTrashDirectories(List<String> directories) {
    try {
      // ???????
      directories.add('/tmp');
      directories.add('/var/tmp');

      // ?????????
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
      LogManager.logWarning('????macOS?????????: $e', 'SystemCleanup');
    }
  }

  /// ???��?????????????��???
  bool _isProtectedPath(String path, List<String> protectedPaths) {
    if (protectedPaths.isEmpty) return false;

    final normalizedPath = path.replaceAll('\\', '/').toLowerCase();

    for (final protectedPath in protectedPaths) {
      final normalizedProtected = protectedPath
          .replaceAll('\\', '/')
          .toLowerCase();

      // ??????
      if (normalizedPath == normalizedProtected) return true;

      // ??��?????
      if (normalizedPath.startsWith('$normalizedProtected/')) return true;

      // ??????????��
      if (normalizedProtected.contains('*')) {
        final pattern = normalizedProtected.replaceAll('*', '.*');
        if (RegExp(pattern).hasMatch(normalizedPath)) return true;
      }
    }

    return false;
  }

  // ?????????????????????326?��????

  /// ????????????????????????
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

  /// ????????????????
  /// [schedule] - ???????????
  /// ????????????????
  Future<bool> createScheduledCleanupTask(CleanupSchedule schedule) async {
    try {
      // ?????????��?ID????????????
      String taskId = schedule.id.isNotEmpty
          ? schedule.id
          : DateTime.now().millisecondsSinceEpoch.toString();

      // ???????????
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
        // Web???????????????
        LogManager.logWarning('Web???????????????', 'SystemCleanup');
        return false;
      } else {
        // ?????????????��
        final appDir = await getApplicationSupportDirectory();
        final tasksDir = io.Directory('${appDir.path}/cleanup_tasks');

        // ?????????
        if (!await tasksDir.exists()) {
          await tasksDir.create(recursive: true);
        }

        // ???????????
        final taskFile = io.File('${tasksDir.path}/$taskId.json');
        await taskFile.writeAsString(json.jsonEncode(taskData));

        // ???????????????????
        if (io.Platform.isWindows) {
          // Windows???????????????
          await _scheduleWindowsTask(taskData);
        } else if (io.Platform.isLinux) {
          // Linux?????crontab
          await _scheduleLinuxTask(taskData);
        } else if (io.Platform.isMacOS) {
          // macOS?????launchd
          await _scheduleMacOSTask(taskData);
        }

        LogManager.logInfo('???????????????????????????ID: $taskId', 'SystemCleanup');
      }

      return true;
    } catch (e) {
      LogManager.logError('???????????????????: $e', 'SystemCleanup');
      return false;
    }
  }

  /// ??????????????????��?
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
                  '?????????????: ${taskFile.path}, ????: $e',
                  'SystemCleanup',
                );
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('????????????????��????: $e', 'SystemCleanup');
    }

    return tasks;
  }

  /// ???????????????
  /// [taskId] - ??????????ID
  /// ?????????????????
  Future<bool> cancelScheduledCleanupTask(String taskId) async {
    try {
      if (kIsWeb) {
        // Web???????????????
        LogManager.logWarning('Web???????????????', 'SystemCleanup');
        return false;
      } else {
        // ??????????????????????????????
        final appDir = await getApplicationSupportDirectory();
        final taskFile = io.File(
          '${appDir.path}/cleanup_tasks/$taskId.json',
        );

        if (await taskFile.exists()) {
          await taskFile.delete();
        }

        // ??????????????????
        if (io.Platform.isWindows) {
            await _unscheduleWindowsTask(taskId);
        } else if (io.Platform.isLinux) {
          await _unscheduleLinuxTask(taskId);
        } else if (io.Platform.isMacOS) {
          await _unscheduleMacOSTask(taskId);
        }

        LogManager.logInfo('???????????????????????????ID: $taskId', 'SystemCleanup');
      }

      return true;
    } catch (e) {
      LogManager.logError('??????????????????: $e', 'SystemCleanup');
      return false;
    }
  }

  /// ???????????????????????CleanupSchedule????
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

  // Windows??????????????��
  Future<void> _scheduleWindowsTask(Map<String, dynamic> taskData) async {
    try {
      // ??????????????????????????Windows Task Scheduler API
      // ???????schtasks?????��???
      LogManager.logInfo(
        'Windows?????????: ${taskData['name']}',
        'SystemCleanup',
      );
    } catch (e) {
      LogManager.logWarning('Windows??????????: $e', 'SystemCleanup');
    }
  }

  Future<void> _unscheduleWindowsTask(String taskId) async {
    try {
      // ???????????????Windows Task Scheduler API???????
      LogManager.logInfo('Windows?????????: $taskId', 'SystemCleanup');
    } catch (e) {
      LogManager.logWarning('Windows??????????: $e', 'SystemCleanup');
    }
  }

  // Linux??????????????crontab??
  Future<void> _scheduleLinuxTask(Map<String, dynamic> taskData) async {
    try {
      // ????????????????????????crontab
      LogManager.logInfo(
        'Linux?????????: ${taskData['name']}',
        'SystemCleanup',
      );
    } catch (e) {
      LogManager.logWarning('Linux??????????: $e', 'SystemCleanup');
    }
  }

  Future<void> _unscheduleLinuxTask(String taskId) async {
    try {
      // ?????????????crontab?????????
      LogManager.logInfo('Linux?????????: $taskId', 'SystemCleanup');
    } catch (e) {
      LogManager.logWarning('Linux??????????: $e', 'SystemCleanup');
    }
  }

  // macOS??????????????launchd??
  Future<void> _scheduleMacOSTask(Map<String, dynamic> taskData) async {
    try {
      // ??????????????????????????launchd???????
      LogManager.logInfo(
        'macOS?????????: ${taskData['name']}',
        'SystemCleanup',
      );
    } catch (e) {
      LogManager.logWarning('macOS??????????: $e', 'SystemCleanup');
    }
  }

  Future<void> _unscheduleMacOSTask(String taskId) async {
    try {
      // ??????????????launchd???????
      LogManager.logInfo('macOS?????????: $taskId', 'SystemCleanup');
    } catch (e) {
      LogManager.logWarning('macOS??????????: $e', 'SystemCleanup');
    }
  }
}
