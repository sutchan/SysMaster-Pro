// 绯荤粺娓呯悊妯″潡瀹炵幇
// 鏂囦欢鐗堟湰: 1.0.15
// 鏇存柊鏃ユ湡: 2025-12-26
// 浣滆€? Sut
// 鍔熻兘: 绯荤粺娓呯悊妯″潡鐨勯潪Web骞冲彴瀹炵幇
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/system_cleanup.dart';
import '../modules/log_manager.dart';
import '../modules/system_cleanup.dart' as cleanup_abstract;

class SystemCleanupImpl extends cleanup_abstract.SystemCleanup {
  final LogManager _logManager = LogManager();
  final String _storagePath = 'data/cleanup';
  final List<CleanupHistory> _cleanupHistory = [];
  void Function(double)? _cleanupProgressCallback;

  SystemCleanupImpl() {
    _initializeStorage();
  }

  Future<void> _initializeStorage() async {
    try {
      final directory = Directory(_storagePath);
      if (!directory.existsSync()) {
        directory.createSync(recursive: true);
      }
      await _loadHistoryFromStorage();
    } catch (e) {
    }
  }

  Future<void> _loadHistoryFromStorage() async {
    try {
      final historyFile = File('$_storagePath/history.json');
      if (historyFile.existsSync()) {
        final content = await historyFile.readAsString();
        final jsonList = json.decode(content) as List<dynamic>;
        _cleanupHistory.clear();
        for (final json in jsonList) {
          final map = json as Map<String, dynamic>;
          _cleanupHistory.add(CleanupHistory(
            id: map['id'] as String,
            timestamp: DateTime.parse(map['timestamp'] as String),
            result: CleanupResult(
              fileCount: map['fileCount'] as int,
              freedSpace: map['freedSpace'] as int,
              successCount: map['successCount'] as int,
              failedCount: map['failedCount'] as int,
              cleanedTypes: _parseCleanedTypes(map['cleanedTypes'] as List<dynamic>),
              startTime: DateTime.now(),
              endTime: DateTime.now(),
              errors: [],
            ),
            mode: map['mode'] as String? ?? 'manual',
            isManual: map['isManual'] as bool? ?? true,
          ));
        }
      }
    } catch (e) {
    }
  }

  Future<void> _saveHistoryToStorage() async {
    try {
      final historyFile = File('$_storagePath/history.json');
      final jsonList = _cleanupHistory.map((history) {
        return {
          'id': history.id,
          'timestamp': history.timestamp.toIso8601String(),
          'mode': history.mode,
          'isManual': history.isManual,
          'fileCount': history.result.fileCount,
          'freedSpace': history.result.freedSpace,
          'successCount': history.result.successCount,
          'failedCount': history.result.failedCount,
          'cleanedTypes': history.result.cleanedTypes.map((t) => t.toString().split('.').last).toList(),
        };
      }).toList();
      await historyFile.writeAsString(json.encode(jsonList));
    } catch (e) {
    }
  }

  List<JunkType> _parseCleanedTypes(List<dynamic> types) {
    return types.map((t) {
      switch (t as String) {
        case 'temporaryFiles': return JunkType.temporaryFiles;
        case 'cacheFiles': return JunkType.cacheFiles;
        case 'logFiles': return JunkType.logFiles;
        case 'browserCache': return JunkType.browserCache;
        case 'windowsUpdateTemp': return JunkType.windowsUpdateTemp;
        case 'appTempFiles': return JunkType.appTempFiles;
        case 'diagnosticLogs': return JunkType.diagnosticLogs;
        case 'eventLogs': return JunkType.eventLogs;
        case 'downloadCache': return JunkType.downloadCache;
        default: return JunkType.temporaryFiles;
      }
    }).toList();
  }

  @override
  Future<List<JunkFile>> scanJunkFiles(List<JunkType> junkTypes) async {
    await _logManager.logInfo(
        '寮€濮嬫壂鎻忓瀮鍦炬枃浠讹紝绫诲瀷: $junkTypes', 'SystemCleanupImpl');
    final List<JunkFile> junkFiles = [];
    try {
      for (final type in junkTypes) {
        final files = await _scanJunkFilesByType(type);
        junkFiles.addAll(files);
      }
      await _logManager.logInfo(
          '鎵弿瀹屾垚锛屽彂鐜?${junkFiles.length} 涓瀮鍦炬枃浠?, 'SystemCleanupImpl');
      return junkFiles;
    } catch (e) {
      await _logManager.logError(
          '鎵弿鍨冨溇鏂囦欢澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanJunkFilesByType(JunkType type) async {
    final List<JunkFile> files = [];
    try {
      switch (type) {
        case JunkType.temporaryFiles:
          files.addAll(await _scanWindowsTempFiles());
          files.addAll(await _scanAppTempFiles());
          break;
        case JunkType.cacheFiles:
          files.addAll(await _scanCacheFiles());
          break;
        case JunkType.logFiles:
          files.addAll(await _scanLogFiles());
          files.addAll(await _scanDiagnosticLogs());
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
          break;
      }
      await _logManager.logInfo(
          '鎵弿 ${type.toString().split('.').last}: ${files.length} 涓枃浠?,
          'SystemCleanupImpl');
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿 $type 绫诲瀷鏂囦欢澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanWindowsTempFiles() async {
    final List<JunkFile> files = [];
    try {
      final tempPaths = [
        '${Platform.environment['WINDIR']}\\Temp',
        '${Platform.environment['TEMP']}\\',
      ];
      for (final tempPath in tempPaths) {
        final tempDir = Directory(tempPath);
        if (tempDir.existsSync()) {
          await for (final entity
              in tempDir.list(recursive: true, followLinks: false)) {
            if (entity is File) {
              try {
                final stat = await entity.stat();
                if (stat.modified.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
                  files.add(JunkFile(
                    path: entity.path,
                    name: entity.uri.pathSegments.last,
                    size: stat.size,
                    type: JunkType.temporaryFiles,
                    lastModified: stat.modified,
                  ));
                }
              } catch (e) {
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿Windows涓存椂鏂囦欢澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanCacheFiles() async {
    final List<JunkFile> files = [];
    try {
      final cachePaths = [
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Windows\\INetCache',
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Windows\\Explorer',
        '${Platform.environment['LOCALAPPDATA']}\\Temp\\Microsoft\\Diagnostics',
      ];
      for (final path in cachePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File) {
              try {
                final stat = await entity.stat();
                files.add(JunkFile(
                  path: entity.path,
                  name: entity.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.cacheFiles,
                  lastModified: stat.modified,
                ));
              } catch (e) {
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿缂撳瓨鏂囦欢澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanLogFiles() async {
    final List<JunkFile> files = [];
    try {
      final logPaths = [
        '${Platform.environment['WINDIR']}\\Logs',
        '${Platform.environment['PROGRAMDATA']}\\Microsoft\\Windows\\WER\\ReportArchive',
        '${Platform.environment['PROGRAMDATA']}\\Microsoft\\Windows\\WER\\ReportQueue',
      ];
      for (final path in logPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File && entity.path.toLowerCase().endsWith('.log')) {
              try {
                final stat = await entity.stat();
                files.add(JunkFile(
                  path: entity.path,
                  name: entity.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.logFiles,
                  lastModified: stat.modified,
                ));
              } catch (e) {
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿鏃ュ織鏂囦欢澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanBrowserCache() async {
    final List<JunkFile> files = [];
    try {
      final browserPaths = [
        '${Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Cache',
        '${Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Media Cache',
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Cache',
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Media Cache',
      ];
      for (final path in browserPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File) {
              try {
                final stat = await entity.stat();
                files.add(JunkFile(
                  path: entity.path,
                  name: entity.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.browserCache,
                  lastModified: stat.modified,
                ));
              } catch (e) {
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿娴忚鍣ㄧ紦瀛樺け璐? $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanWindowsUpdateTempFiles() async {
    final List<JunkFile> files = [];
    try {
      final updatePaths = [
        '${Platform.environment['WINDIR']}\\SoftwareDistribution\\Download',
      ];
      for (final path in updatePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File) {
              try {
                final stat = await entity.stat();
                files.add(JunkFile(
                  path: entity.path,
                  name: entity.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.windowsUpdateTemp,
                  lastModified: stat.modified,
                ));
              } catch (e) {
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿Windows鏇存柊涓存椂鏂囦欢澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanAppTempFiles() async {
    final List<JunkFile> files = [];
    try {
      final appTempPaths = [
        Platform.environment['TEMP'] ?? '',
        '${Platform.environment['LOCALAPPDATA']}\\Temp',
      ];
      for (final path in appTempPaths) {
        if (path.isNotEmpty) {
          final dir = Directory(path);
          if (dir.existsSync()) {
            await for (final entity in dir.list(recursive: true, followLinks: false)) {
              if (entity is File) {
                try {
                  final stat = await entity.stat();
                  files.add(JunkFile(
                    path: entity.path,
                    name: entity.uri.pathSegments.last,
                    size: stat.size,
                    type: JunkType.appTempFiles,
                    lastModified: stat.modified,
                  ));
                } catch (e) {
                }
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿搴旂敤绋嬪簭涓存椂鏂囦欢澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanDiagnosticLogs() async {
    final List<JunkFile> files = [];
    try {
      final diagPaths = [
        '${Platform.environment['WINDIR']}\\System32\\LogFiles',
        '${Platform.environment['PROGRAMDATA']}\\Microsoft\\Windows\\Diagnostics',
      ];
      for (final path in diagPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File &&
                (entity.path.toLowerCase().endsWith('.log') ||
                 entity.path.toLowerCase().endsWith('.dmp'))) {
              try {
                final stat = await entity.stat();
                files.add(JunkFile(
                  path: entity.path,
                  name: entity.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.diagnosticLogs,
                  lastModified: stat.modified,
                ));
              } catch (e) {
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿璇婃柇鏃ュ織澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanEventLogs() async {
    final List<JunkFile> files = [];
    try {
      final result = await Process.run(
        'wevtutil',
        ['el'],
        runInShell: true,
      );
      if (result.exitCode == 0) {
        final logNames = (result.stdout as String).split('\n')
            .where((line) => line.trim().isNotEmpty)
            .toList();
        for (final logName in logNames) {
          try {
            final logInfo = await Process.run(
              'wevtutil',
              ['gl', logName.trim()],
              runInShell: true,
            );
            if (logInfo.exitCode == 0) {
              final output = logInfo.stdout as String;
              for (final line in output.split('\n')) {
                if (line.trim().startsWith('File')) {
                  final path = line.split(':')[1].trim();
                  if (path.isNotEmpty && File(path).existsSync()) {
                    final stat = File(path).statSync();
                    files.add(JunkFile(
                      path: path,
                      name: logName.trim(),
                      size: stat.size,
                      type: JunkType.eventLogs,
                      lastModified: stat.modified,
                    ));
                  }
                  break;
                }
              }
            }
          } catch (e) {
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿浜嬩欢鏃ュ織澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanDownloadCache() async {
    final List<JunkFile> files = [];
    try {
      final downloadPaths = [
        '${Platform.environment['USERPROFILE']}\\Downloads',
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Windows\\INetCache\\Content.Outlook',
      ];
      for (final path in downloadPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File) {
              try {
                final stat = await entity.stat();
                final oldThreshold = DateTime.now().subtract(const Duration(days: 7));
                if (stat.modified.isBefore(oldThreshold)) {
                  files.add(JunkFile(
                    path: entity.path,
                    name: entity.uri.pathSegments.last,
                    size: stat.size,
                    type: JunkType.downloadCache,
                    lastModified: stat.modified,
                  ));
                }
              } catch (e) {
              }
            }
          }
        }
      }
      return files;
    } catch (e) {
      await _logManager.logError(
          '鎵弿涓嬭浇缂撳瓨澶辫触: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  @override
  Future<CleanupResult> cleanupJunkFiles(List<JunkFile> junkFiles) async {
    await _logManager.logInfo(
        '寮€濮嬫竻鐞?${junkFiles.length} 涓瀮鍦炬枃浠?, 'SystemCleanupImpl');
    final startTime = DateTime.now();
    int successCount = 0;
    int failedCount = 0;
    int freedSpace = 0;
    final cleanedTypes = <JunkType>{};
    final errors = <String>[];
    try {
      for (int i = 0; i < junkFiles.length; i++) {
        final junkFile = junkFiles[i];
        _cleanupProgressCallback?.call(i / junkFiles.length);
        try {
          final file = File(junkFile.path);
          if (await file.exists()) {
            final stat = await file.stat();
            await file.delete();
            successCount++;
            freedSpace += stat.size;
            cleanedTypes.add(junkFile.type);
          }
        } catch (e) {
          failedCount++;
          errors.add('鍒犻櫎鏂囦欢澶辫触 ${junkFile.path}: $e');
          await _logManager.logError(
              '鍒犻櫎鏂囦欢澶辫触 ${junkFile.path}: $e', 'SystemCleanupImpl');
        }
      }
      _cleanupProgressCallback?.call(1.0);
      final endTime = DateTime.now();
      final result = CleanupResult(
        fileCount: junkFiles.length,
        freedSpace: freedSpace,
        successCount: successCount,
        failedCount: failedCount,
        cleanedTypes: cleanedTypes.toList(),
        startTime: startTime,
        endTime: endTime,
        errors: errors,
      );
      await _logManager.logInfo(
          '娓呯悊瀹屾垚銆傛垚鍔? $successCount, 澶辫触: $failedCount, 閲婃斁绌洪棿: $freedSpace 瀛楄妭',
          'SystemCleanupImpl');
      final history = CleanupHistory(
        id: 'history_${DateTime.now().millisecondsSinceEpoch}',
        timestamp: DateTime.now(),
        result: result,
        mode: 'manual',
        isManual: true,
      );
      await saveCleanupHistory(history);
      return result;
    } catch (e) {
      final endTime = DateTime.now();
      await _logManager.logError('娓呯悊鍨冨溇鏂囦欢澶辫触: $e', 'SystemCleanupImpl');
      return CleanupResult(
        fileCount: junkFiles.length,
        freedSpace: 0,
        successCount: 0,
        failedCount: junkFiles.length,
        cleanedTypes: [],
        startTime: startTime,
        endTime: endTime,
        errors: ['娓呯悊鍨冨溇鏂囦欢閿欒: $e'],
      );
    }
  }

  @override
  Future<List<CleanupHistory>> getCleanupHistory() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return List<CleanupHistory>.from(_cleanupHistory);
  }

  @override
  Future<void> saveCleanupHistory(CleanupHistory history) async {
    _cleanupHistory.insert(0, history);
    if (_cleanupHistory.length > 100) {
      _cleanupHistory.removeRange(100, _cleanupHistory.length);
    }
    await _saveHistoryToStorage();
    await _logManager.logInfo(
        '淇濆瓨娓呯悊鍘嗗彶璁板綍: ${history.id}', 'SystemCleanupImpl');
  }

  @override
  void setProgressCallback(void Function(double) callback) {
    _cleanupProgressCallback = callback;
  }

  @override
  void dispose() {
    _logManager.logInfo('SystemCleanupImpl disposed', 'SystemCleanupImpl');
  }
}

