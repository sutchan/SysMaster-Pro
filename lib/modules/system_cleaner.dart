// 绯荤粺娓呯悊妯″潡
// 鏂囦欢鐗堟湰: 1.0.13
// 鏇存柊鏃ユ湡: 2025-12-18
// 浣滆€? Sut
// 鍔熻兘: 娓呯悊绯荤粺鍨冨溇鏂囦欢鍜屼紭鍖栫鐩樼┖闂?
import 'dart:async';
import 'dart:io';
import '../models/system_cleanup.dart';
import '../utils/custom_error.dart';
import '../modules/log_manager.dart';

// 绯荤粺娓呯悊鏈嶅姟绫?
class SystemCleaner {
  // 鍗曚緥妯″紡瀹炵幇
  static final SystemCleaner _instance = SystemCleaner._internal();
  factory SystemCleaner() => _instance;
  SystemCleaner._internal();
  // 鏃ュ織绠＄悊鍣ㄥ疄渚?
  final LogManager _logManager = LogManager();
  // 娓呯悊杩涘害鍥炶皟
  void Function(double)? _cleanupProgressCallback;
  // 鍒濆鍖栫郴缁熸竻鐞嗘ā鍧?
  Future<void> initialize() async {
    await _logManager.logInfo(
        'Initializing system cleaner...', 'SystemCleaner');
    await _logManager.logInfo(
        'System cleaner initialized successfully', 'SystemCleaner');
  }

  // 璁剧疆娓呯悊杩涘害鍥炶皟
  void setProgressCallback(void Function(double) callback) {
    _cleanupProgressCallback = callback;
  }

  // 鎵弿鍨冨溇鏂囦欢
  Future<List<JunkFile>> scanJunkFiles(List<JunkType> junkTypes) async {
    await _logManager.logInfo(
        'Starting junk file scan with types: $junkTypes', 'SystemCleaner');
    final List<JunkFile> junkFiles = [];
    try {
      // 鏍规嵁鍨冨溇绫诲瀷鎵弿鏂囦欢
      for (final type in junkTypes) {
        final files = await _scanJunkFilesByType(type);
        junkFiles.addAll(files);
      }
      await _logManager.logInfo(
          'Junk file scan completed. Found ${junkFiles.length} files.',
          'SystemCleaner');
      return junkFiles;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan junk files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鎸夌被鍨嬫壂鎻忓瀮鍦炬枃浠?
  Future<List<JunkFile>> _scanJunkFilesByType(JunkType type) async {
    final List<JunkFile> files = [];
    try {
      switch (type) {
        case JunkType.temporaryFiles:
          files.addAll(await _scanWindowsTempFiles());
          break;
        case JunkType.cacheFiles:
          files.addAll(await _scanCacheFiles());
          break;
        case JunkType.logFiles:
          files.addAll(await _scanLogFiles());
          break;
        case JunkType.browserCache:
          files.addAll(await _scanBrowserCache());
          break;
        case JunkType.windowsUpdateTemp:
          files.addAll(await _scanWindowsUpdateTempFiles());
          break;
        case JunkType.appTempFiles:
          files.addAll(await _scanAppTempFiles());
          break;
        case JunkType.diagnosticLogs:
          files.addAll(await _scanDiagnosticLogs());
          break;
        case JunkType.eventLogs:
          files.addAll(await _scanEventLogs());
          break;
        case JunkType.downloadCache:
          files.addAll(await _scanDownloadCache());
          break;
        case JunkType.recycleBin:
          // 鍥炴敹绔欐竻鐞嗛渶瑕佺壒娈婂鐞?
          break;
      }
      await _logManager.logInfo(
          'Scanned ${files.length} $type files', 'SystemCleaner');
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan $type files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 閹靛伎Windows娑撳瓨妞傛枃浠舵径
  Future<List<JunkFile>> _scanWindowsTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // Windows涓存椂鏂囦欢璺緞
      final tempPath = '${Platform.environment['WINDIR']}\\Temp';
      final tempDir = Directory(tempPath);
      if (tempDir.existsSync()) {
        await for (final file
            in tempDir.list(recursive: true, followLinks: false)) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(JunkFile(
                path: file.path,
                name: file.uri.pathSegments.last,
                size: fileStat.size,
                type: JunkType.temporaryFiles,
                lastModified: fileStat.modified,
              ));
            } catch (e) {
              // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
              continue;
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan Windows temp files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鎵弿缂撳瓨鏂囦欢
  Future<List<JunkFile>> _scanCacheFiles() async {
    final List<JunkFile> files = [];
    try {
      // 鎵弿甯哥敤缂撳瓨鐩綍
      final commonCachePaths = [
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/INetCache',
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/Explorer',
      ];
      for (final path in commonCachePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file
              in dir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final fileStat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.cacheFiles,
                  lastModified: fileStat.modified,
                ));
              } catch (e) {
                // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan cache files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鎵弿鏃ュ織鏂囦欢
  Future<List<JunkFile>> _scanLogFiles() async {
    final List<JunkFile> files = [];
    try {
      // 鎵弿甯哥敤鏃ュ織鐩綍
      final commonLogPaths = [
        '${Platform.environment['WINDIR']}/Logs',
        '${Platform.environment['PROGRAMDATA']}/Microsoft/Windows/WER/ReportArchive',
      ];
      for (final path in commonLogPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file
              in dir.list(recursive: true, followLinks: false)) {
            if (file is File && file.path.toLowerCase().endsWith('.log')) {
              try {
                final fileStat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.logFiles,
                  lastModified: fileStat.modified,
                ));
              } catch (e) {
                // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan log files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鎵弿娴忚鍣ㄧ紦瀛?
  Future<List<JunkFile>> _scanBrowserCache() async {
    final List<JunkFile> files = [];
    try {
      // 鎵弿甯哥敤娴忚鍣ㄧ紦瀛樼洰褰?
      final browserCachePaths = [
        // Chrome缂撳瓨
        '${Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Cache',
        // Edge缂撳瓨
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Cache',
        // Firefox缂撳瓨
        '${Platform.environment['LOCALAPPDATA']}\\Mozilla\\Firefox\\Profiles',
      ];
      for (final path in browserCachePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file
              in dir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final fileStat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.browserCache,
                  lastModified: fileStat.modified,
                ));
              } catch (e) {
                // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan browser cache: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鎵弿绯荤粺鏇存柊涓存椂鏂囦欢
  Future<List<JunkFile>> _scanWindowsUpdateTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // Windows鏇存柊娑撳瓨妞傛枃浠舵径
      final updateTempPath =
          '${Platform.environment['WINDIR']}/SoftwareDistribution/Download';
      final updateTempDir = Directory(updateTempPath);
      if (updateTempDir.existsSync()) {
        await for (final file
            in updateTempDir.list(recursive: true, followLinks: false)) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(JunkFile(
                path: file.path,
                name: file.uri.pathSegments.last,
                size: fileStat.size,
                type: JunkType.windowsUpdateTemp,
                lastModified: fileStat.modified,
              ));
            } catch (e) {
              // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
              continue;
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan Windows update temp files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 閹靛伎搴旂敤缁嬪绨稉瀛樻鏂囦欢
  Future<List<JunkFile>> _scanAppTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // 搴旂敤绋嬪簭涓存椂鏂囦欢璺緞
      final appTempPath = Platform.environment['TEMP'] ?? '';
      if (appTempPath.isNotEmpty) {
        final appTempDir = Directory(appTempPath);
        if (appTempDir.existsSync()) {
          await for (final file
              in appTempDir.list(recursive: true, followLinks: false)) {
            if (file is File) {
              try {
                final fileStat = await file.stat();
                files.add(JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.appTempFiles,
                  lastModified: fileStat.modified,
                ));
              } catch (e) {
                // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
                continue;
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan app temp files: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鎵弿璇婃柇鏃ュ織
  Future<List<JunkFile>> _scanDiagnosticLogs() async {
    final List<JunkFile> files = [];
    try {
      // 璇婃柇鏃ュ織璺緞
      final diagLogPath = '${Platform.environment['WINDIR']}/System32/LogFiles';
      final diagLogDir = Directory(diagLogPath);
      if (diagLogDir.existsSync()) {
        await for (final file
            in diagLogDir.list(recursive: true, followLinks: false)) {
          if (file is File && file.path.toLowerCase().endsWith('.log')) {
            try {
              final fileStat = await file.stat();
              files.add(JunkFile(
                path: file.path,
                name: file.uri.pathSegments.last,
                size: fileStat.size,
                type: JunkType.diagnosticLogs,
                lastModified: fileStat.modified,
              ));
            } catch (e) {
              // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
              continue;
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan diagnostic logs: $e', 'SystemCleaner');
      return [];
    }
  }

  // 閹靛伎浜嬩欢閺冪箶
  Future<List<JunkFile>> _scanEventLogs() async {
    // 浜嬩欢鏃ュ織闇€瑕侀€氳繃Windows API璁块棶锛岃繖閲岃繑鍥炵┖鍒楄〃
    return [];
  }

  // 鎵弿涓嬭浇缂撳瓨
  Future<List<JunkFile>> _scanDownloadCache() async {
    final List<JunkFile> files = [];
    try {
      // 涓嬭浇缂撳瓨璺緞
      final downloadCachePath =
          '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/INetCache';
      final downloadCacheDir = Directory(downloadCachePath);
      if (downloadCacheDir.existsSync()) {
        await for (final file
            in downloadCacheDir.list(recursive: true, followLinks: false)) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(JunkFile(
                path: file.path,
                name: file.uri.pathSegments.last,
                size: fileStat.size,
                type: JunkType.downloadCache,
                lastModified: fileStat.modified,
              ));
            } catch (e) {
              // 璺宠繃鏃犳硶璁块棶鐨勬枃浠?
              continue;
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          'Failed to scan download cache: $e', 'SystemCleaner');
      return [];
    }
  }

  // 娓呯悊鍨冨溇鏂囦欢
  Future<CleanupResult> cleanupJunkFiles(List<JunkFile> junkFiles) async {
    await _logManager.logInfo(
        'Starting cleanup of ${junkFiles.length} junk files', 'SystemCleaner');
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    int freedSpace = 0;
    final errors = <String>[];
    // 鑾峰彇娓呯悊鐨勬枃浠剁被鍨?
    final cleanedTypes = junkFiles.map((file) => file.type).toSet().toList();
    try {
      for (var i = 0; i < junkFiles.length; i++) {
        final file = junkFiles[i];
        // 鏇存柊杩涘害
        final progress = (i + 1) / junkFiles.length;
        _cleanupProgressCallback?.call(progress);
        try {
          if (file.isDeletable) {
            final fileObj = File(file.path);
            if (fileObj.existsSync()) {
              final fileStat = await fileObj.stat();
              await fileObj.delete();
              freedSpace += fileStat.size;
              successCount++;
              await _logManager.logInfo(
                  'Deleted file: ${file.path}', 'SystemCleaner');
            }
          }
        } catch (e) {
          failedCount++;
          errors.add('Failed to delete ${file.path}: $e');
          await _logManager.logError(
              'Failed to delete ${file.path}: $e', 'SystemCleaner');
        }
      }
      final endTime = DateTime.now();
      final result = CleanupResult(
        fileCount: junkFiles.length,
        freedSpace: freedSpace,
        successCount: successCount,
        failedCount: failedCount,
        cleanedTypes: cleanedTypes,
        startTime: startTime,
        endTime: endTime,
        errors: errors,
      );
      await _logManager.logInfo('Cleanup completed: $result', 'SystemCleaner');
      return result;
    } catch (e) {
      await _logManager.logError(
          'Failed to cleanup junk files: $e', 'SystemCleaner');
      return CleanupResult(
        fileCount: junkFiles.length,
        freedSpace: freedSpace,
        successCount: successCount,
        failedCount: failedCount,
        cleanedTypes: cleanedTypes,
        startTime: startTime,
        endTime: DateTime.now(),
        errors: [...errors, 'Cleanup failed with error: $e'],
      );
    }
  }

  // 娓呯┖閸ョ偞鏁圭粩
  Future<CleanupResult> emptyRecycleBin() async {
    await _logManager.logInfo('Emptying recycle bin...', 'SystemCleaner');
    final startTime = DateTime.now();
    try {
      // 浣跨敤PowerShell鍛戒护娓呯┖鍥炴敹绔?
      final result = await Process.run(
        'powershell.exe',
        ['-Command', 'Clear-RecycleBin -Force -ErrorAction SilentlyContinue'],
        runInShell: true,
      );
      final endTime = DateTime.now();
      if (result.exitCode == 0) {
        await _logManager.logInfo(
            'Recycle bin emptied successfully', 'SystemCleaner');
        return CleanupResult(
          fileCount: 0, // 閺冪姵纭堕懢宄板絿閸忚渹缍嬫枃浠堕弫浼村櫤
          freedSpace: 0, // 閺冪姵纭堕懢宄板絿閸忚渹缍嬮噴鏀剧粚娲？
          successCount: 1,
          failedCount: 0,
          cleanedTypes: [JunkType.recycleBin],
          startTime: startTime,
          endTime: endTime,
          errors: [],
        );
      } else {
        await _logManager.logError(
            'Failed to empty recycle bin: ${result.stderr}', 'SystemCleaner');
        return CleanupResult(
          fileCount: 0,
          freedSpace: 0,
          successCount: 0,
          failedCount: 1,
          cleanedTypes: [JunkType.recycleBin],
          startTime: startTime,
          endTime: endTime,
          errors: ['Failed to empty recycle bin: ${result.stderr}'],
        );
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to empty recycle bin: $e', 'SystemCleaner');
      return CleanupResult(
        fileCount: 0,
        freedSpace: 0,
        successCount: 0,
        failedCount: 1,
        cleanedTypes: [JunkType.recycleBin],
        startTime: startTime,
        endTime: DateTime.now(),
        errors: ['Failed to empty recycle bin: $e'],
      );
    }
  }

  // 閼惧嘲褰囩鐩樹娇鐢ㄩ幆鍛枌
  Future<DiskUsage> getDiskUsage(String driveLetter) async {
    await _logManager.logInfo(
        'Getting disk usage for $driveLetter', 'SystemCleaner');
    try {
      final result = await Process.run(
        'wmic',
        [
          'logicaldisk',
          'where',
          'DeviceID="$driveLetter"',
          'get',
          'Size,FreeSpace',
          '/format:list'
        ],
        runInShell: true,
      );
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        final data = <String, int>{};
        for (final line in lines) {
          final parts = line.split('=');
          if (parts.length == 2) {
            final key = parts[0].trim();
            final value = int.tryParse(parts[1].trim()) ?? 0;
            data[key] = value;
          }
        }
        final totalSize = data['Size'] ?? 0;
        final freeSize = data['FreeSpace'] ?? 0;
        final usedSize = totalSize - freeSize;
        return DiskUsage(
          driveLetter: driveLetter,
          totalSize: totalSize,
          usedSize: usedSize,
          freeSize: freeSize,
        );
      } else {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '鑾峰彇纾佺洏浣跨敤鎯呭喌澶辫触',
          details: result.stderr,
          location: 'SystemCleaner.getDiskUsage',
          solution: '璇锋鏌ョ郴缁烝PI鏉冮檺鎴栫鐩樿繛鎺?,
        );
      }
    } catch (e) {
      await _logManager.logError(
          'Failed to get disk usage for $driveLetter: $e', 'SystemCleaner');
      return DiskUsage(
        driveLetter: driveLetter,
        totalSize: 0,
        usedSize: 0,
        freeSize: 0,
      );
    }
  }

  // 鏌ユ壘澶ф枃浠?
  Future<List<LargeFile>> findLargeFiles(String driveLetter,
      {int minSizeBytes = 100000000}) async {
    await _logManager.logInfo(
        'Finding large files on $driveLetter with min size: $minSizeBytes',
        'SystemCleaner');
    final List<LargeFile> largeFiles = [];
    try {
      // 浣跨敤PowerShell閸涙垝鎶ら弻澹樻径鏋冩禒
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Get-ChildItem -Path "$driveLetter" -Recurse -File -ErrorAction SilentlyContinue | Where-Object { \$_.Length -gt $minSizeBytes } | Select-Object FullName,Name,Length,LastWriteTime | Format-List'
        ],
        runInShell: true,
      );
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final fileBlocks = output.split('\n\n');
        for (final block in fileBlocks) {
          if (block.trim().isEmpty) continue;
          final lines = block.split('\n');
          final fileData = <String, String>{};
          for (final line in lines) {
            final parts = line.split(':');
            if (parts.length > 1) {
              final key = parts[0].trim();
              final value = parts.sublist(1).join(':').trim();
              fileData[key] = value;
            }
          }
          final path = fileData['FullName'] ?? '';
          final name = fileData['Name'] ?? '';
          final sizeStr = fileData['Length'] ?? '0';
          final lastWriteTimeStr = fileData['LastWriteTime'] ?? '';
          if (path.isNotEmpty && name.isNotEmpty) {
            final size = int.tryParse(sizeStr) ?? 0;
            final lastWriteTime =
                DateTime.tryParse(lastWriteTimeStr) ?? DateTime.now();
            // 鑾峰彇鏂囦欢绫诲瀷
            final fileExtension = path.split('.').last.toLowerCase();
            largeFiles.add(LargeFile(
              path: path,
              name: name,
              size: size,
              modifiedTime: lastWriteTime,
              fileType: fileExtension,
            ));
          }
        }
      }
      await _logManager.logInfo(
          'Found ${largeFiles.length} large files on $driveLetter',
          'SystemCleaner');
      return largeFiles;
    } catch (e) {
      await _logManager.logError(
          'Failed to find large files on $driveLetter: $e', 'SystemCleaner');
      return [];
    }
  }

  // 鍏抽棴绯荤粺娓呯悊妯″潡
  Future<void> close() async {
    await _logManager.logInfo('Closing system cleaner...', 'SystemCleaner');
    await _logManager.logInfo(
        'System cleaner closed successfully', 'SystemCleaner');
  }
}

