// lib/modules/system_cleanup_impl.dart v1.6.3
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/system_cleanup.dart';
import '../modules/log_manager.dart';
import '../utils/command_executor.dart';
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
    } catch (e, stackTrace) {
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
    } catch (e, stackTrace) {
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
    } catch (e, stackTrace) {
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
        '开始扫描垃圾文件，类型: $junkTypes', 'SystemCleanupImpl');
    final List<JunkFile> junkFiles = [];
    try {
      for (final type in junkTypes) {
        final files = await _scanJunkFilesByType(type);
        junkFiles.addAll(files);
      }
      await _logManager.logInfo(
          '扫描完成，发现 ${junkFiles.length} 个垃圾文件', 'SystemCleanupImpl');
      return junkFiles;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描垃圾文件失败: $e', 'SystemCleanupImpl');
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
          '扫描 ${type.toString().split('.').last}: ${files.length} 个文件',
          'SystemCleanupImpl');
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描 $type 类型文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanWindowsTempFiles() async {
    final List<JunkFile> files = [];
    try {
      final tempPaths = [
        Platform.environment['WINDIR'] != null ? '${Platform.environment['WINDIR']}Temp' : '',
        Platform.environment['TEMP'] ?? '',
      ];
      for (final tempPath in tempPaths) {
        if (tempPath.isNotEmpty) {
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
                } catch (e, stackTrace) {
                }
              }
            }
          }
        }
      }
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描Windows临时文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanCacheFiles() async {
    final List<JunkFile> files = [];
    try {
      final localAppData = Platform.environment['LOCALAPPDATA'];
      if (localAppData != null) {
        final cachePaths = [
          '${localAppData}MicrosoftWindowsINetCache',
          '${localAppData}MicrosoftWindowsExplorer',
          '${localAppData}TempMicrosoftDiagnostics',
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
                } catch (e, stackTrace) {
                }
              }
            }
          }
        }
      }
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描缓存文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanLogFiles() async {
    final List<JunkFile> files = [];
    try {
      final windir = Platform.environment['WINDIR'];
      final programData = Platform.environment['PROGRAMDATA'];
      if (windir != null && programData != null) {
        final logPaths = [
          '${windir}Logs',
          '${programData}MicrosoftWindowsWERReportArchive',
          '${programData}MicrosoftWindowsWERReportQueue',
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
                } catch (e, stackTrace) {
                }
              }
            }
          }
        }
      }
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描日志文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanBrowserCache() async {
    final List<JunkFile> files = [];
    try {
      final localAppData = Platform.environment['LOCALAPPDATA'];
      if (localAppData != null) {
        final browserPaths = [
          '${localAppData}GoogleChromeUser DataDefaultCache',
          '${localAppData}GoogleChromeUser DataDefaultMedia Cache',
          '${localAppData}MicrosoftEdgeUser DataDefaultCache',
          '${localAppData}MicrosoftEdgeUser DataDefaultMedia Cache',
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
                } catch (e, stackTrace) {
                }
              }
            }
          }
        }
      }
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描浏览器缓存失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanWindowsUpdateTempFiles() async {
    final List<JunkFile> files = [];
    try {
      final windir = Platform.environment['WINDIR'];
      if (windir != null) {
        final updatePaths = [
          '${windir}SoftwareDistributionDownload',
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
                } catch (e, stackTrace) {
                }
              }
            }
          }
        }
      }
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描Windows更新临时文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanAppTempFiles() async {
    final List<JunkFile> files = [];
    try {
      final temp = Platform.environment['TEMP'];
      final localAppData = Platform.environment['LOCALAPPDATA'];
      final appTempPaths = <String>[];
      if (temp != null) appTempPaths.add(temp);
      if (localAppData != null) appTempPaths.add('${localAppData}Temp');

      for (final path in appTempPaths) {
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
              } catch (e, stackTrace) {
              }
            }
          }
        }
      }
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描应用程序临时文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanDiagnosticLogs() async {
    final List<JunkFile> files = [];
    try {
      final windir = Platform.environment['WINDIR'];
      final programData = Platform.environment['PROGRAMDATA'];
      if (windir != null && programData != null) {
        final diagPaths = [
          '${windir}System32LogFiles',
          '${programData}MicrosoftWindowsDiagnostics',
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
                } catch (e, stackTrace) {
                }
              }
            }
          }
        }
      }
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描诊断日志失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanEventLogs() async {
    final List<JunkFile> files = [];
    try {
      final result = await CommandExecutor.run(
        'wevtutil',
        ['el'],
        runInShell: false,
      );
      if (result.exitCode == 0) {
        final logNames = (result.stdout as String).split('\n')
            .where((line) => line.trim().isNotEmpty)
            .toList();
        for (final logName in logNames) {
          try {
            final logInfo = await CommandExecutor.run(
              'wevtutil',
              ['gl', logName.trim()],
              runInShell: false,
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
          } catch (e, stackTrace) {
          }
        }
      }
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描事件日志失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanDownloadCache() async {
    final List<JunkFile> files = [];
    try {
      final userProfile = Platform.environment['USERPROFILE'];
      final localAppData = Platform.environment['LOCALAPPDATA'];
      final downloadPaths = <String>[];
      if (userProfile != null) downloadPaths.add('${userProfile}Downloads');
      if (localAppData != null) downloadPaths.add('${localAppData}MicrosoftWindowsINetCacheContent.Outlook');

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
              } catch (e, stackTrace) {
              }
            }
          }
        }
      }
      return files;
    } catch (e, stackTrace) {
      await _logManager.logError(
          '扫描下载缓存失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  @override
  Future<CleanupResult> cleanupJunkFiles(List<JunkFile> junkFiles) async {
    await _logManager.logInfo(
        '开始清理 ${junkFiles.length} 个垃圾文件', 'SystemCleanupImpl');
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
            // 移入回收站（可恢复），而非永久删除
            final moved = await CommandExecutor.sendToRecycleBin(junkFile.path);
            if (moved) {
              successCount++;
              freedSpace += stat.size;
              cleanedTypes.add(junkFile.type);
            } else {
              failedCount++;
              errors.add('删除文件失败 ${junkFile.path}: 移入回收站失败');
              await _logManager.logError(
                  '删除文件失败 ${junkFile.path}: 移入回收站失败', 'SystemCleanupImpl');
            }
          }
        } catch (e, stackTrace) {
          failedCount++;
          errors.add('删除文件失败 ${junkFile.path}: $e');
          await _logManager.logError(
              '删除文件失败 ${junkFile.path}: $e', 'SystemCleanupImpl');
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
          '清理完成。成功: $successCount, 失败: $failedCount, 释放空间: $freedSpace 字节',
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
    } catch (e, stackTrace) {
      final endTime = DateTime.now();
      await _logManager.logError('清理垃圾文件失败: $e', 'SystemCleanupImpl');
      return CleanupResult(
        fileCount: junkFiles.length,
        freedSpace: 0,
        successCount: 0,
        failedCount: junkFiles.length,
        cleanedTypes: [],
        startTime: startTime,
        endTime: endTime,
        errors: ['清理垃圾文件错误: $e'],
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
        '保存清理历史记录: ${history.id}', 'SystemCleanupImpl');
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
