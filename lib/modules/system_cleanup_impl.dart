// 系统清理模块实现
// 文件版本: 1.0.15
// 更新日期: 2026-01-10 00:00
// 作者: Sut
// 功能: 系统清理模块的非Web平台实现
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
    } catch (e) {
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
    } catch (e) {
      await _logManager.logError(
          '扫描 $type 类型文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanWindowsTempFiles() async {
    final List<JunkFile> files = [];
    try {
      final tempPaths = [
        '${Platform.environment['WINDIR']}\Temp',
        '${Platform.environment['TEMP']}\',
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
          '扫描Windows临时文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanCacheFiles() async {
    final List<JunkFile> files = [];
    try {
      final cachePaths = [
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Windows\INetCache',
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Windows\Explorer',
        '${Platform.environment['LOCALAPPDATA']}\Temp\Microsoft\Diagnostics',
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
          '扫描缓存文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanLogFiles() async {
    final List<JunkFile> files = [];
    try {
      final logPaths = [
        '${Platform.environment['WINDIR']}\Logs',
        '${Platform.environment['PROGRAMDATA']}\Microsoft\Windows\WER\ReportArchive',
        '${Platform.environment['PROGRAMDATA']}\Microsoft\Windows\WER\ReportQueue',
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
          '扫描日志文件失败: $e', 'SystemCleanupImpl');
      return [];
    }
  }

  Future<List<JunkFile>> _scanBrowserCache() async {
    final List<JunkFile> files = [];
    try {
      final browserPaths = [
        '${Platform.environment['LOCALAPPDATA']}\Google\Chrome\User Data\Default\Cache',
        '${Platform.environment['LOCALAPPDATA']}\Google\Chrome\User Data\Default\Media Cache',
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Edge\User Data\Default\Cache',
        '${Platform.environment['LOCALAPPDATA']}\Microsoft\Edge\User Data\Default\Media Cache',
      ];
      for (final path in browserPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final entity in dir.list(recursive: true, followLinks: false)) {
            if (entity is File) {
              try {
                final stat = await entity.stat();
                files.add(JunkFile(
                  path: entity.path