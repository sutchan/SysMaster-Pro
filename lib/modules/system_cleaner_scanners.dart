// lib/modules/system_cleaner_scanners.dart v1.8.52

import 'dart:async';
import 'dart:io';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

// 系统清理扫描器类
class SystemCleanerScanners {
  final LogManager _logManager;

  SystemCleanerScanners(this._logManager);

  // 按类型扫描垃圾文件
  Future<List<JunkFile>> scanJunkFilesByType(JunkType type) async {
    final List<JunkFile> files = [];
    try {
      switch (type) {
        case JunkType.temporaryFiles:
          files.addAll(await scanWindowsTempFiles());
          break;
        case JunkType.cacheFiles:
          files.addAll(await scanCacheFiles());
          break;
        case JunkType.logFiles:
          files.addAll(await scanLogFiles());
          break;
        case JunkType.browserCache:
          files.addAll(await scanBrowserCache());
          break;
        case JunkType.windowsUpdateTemp:
          files.addAll(await scanWindowsUpdateTempFiles());
          break;
        case JunkType.appTempFiles:
          files.addAll(await scanAppTempFiles());
          break;
        case JunkType.diagnosticLogs:
          files.addAll(await scanDiagnosticLogs());
          break;
        case JunkType.eventLogs:
          files.addAll(await scanEventLogs());
          break;
        case JunkType.downloadCache:
          files.addAll(await scanDownloadCache());
          break;
        case JunkType.recycleBin:
          // 回收站清理需要特殊处理
          break;
      }
      await _logManager.logInfo(
        'Scanned ${files.length} $type files',
        'SystemCleanerScanners',
      );
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan $type files: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }

  // 扫描Windows临时文件夹
  Future<List<JunkFile>> scanWindowsTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // Windows临时文件路径
      final tempPath = '${Platform.environment['WINDIR']}\\Temp';
      final tempDir = Directory(tempPath);
      if (tempDir.existsSync()) {
        await for (final file in tempDir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(
                JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.temporaryFiles,
                  lastModified: fileStat.modified,
                ),
              );
            } on Exception catch (_) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan Windows temp files: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }

  // 扫描缓存文件
  Future<List<JunkFile>> scanCacheFiles() async {
    final List<JunkFile> files = [];
    try {
      // 扫描常用缓存目录
      final commonCachePaths = [
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/INetCache',
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/Explorer',
      ];
      for (final path in commonCachePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (file is File) {
              try {
                final fileStat = await file.stat();
                files.add(
                  JunkFile(
                    path: file.path,
                    name: file.uri.pathSegments.last,
                    size: fileStat.size,
                    type: JunkType.cacheFiles,
                    lastModified: fileStat.modified,
                  ),
                );
              } on Exception catch (_) {
                // 跳过无法访问的文件
                continue;
              }
            }
          }
        }
      }
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan cache files: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }

  // 扫描日志文件
  Future<List<JunkFile>> scanLogFiles() async {
    final List<JunkFile> files = [];
    try {
      // 扫描常用日志目录
      final commonLogPaths = [
        '${Platform.environment['WINDIR']}/Logs',
        '${Platform.environment['PROGRAMDATA']}/Microsoft/Windows/WER/ReportArchive',
      ];
      for (final path in commonLogPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (file is File && file.path.toLowerCase().endsWith('.log')) {
              try {
                final fileStat = await file.stat();
                files.add(
                  JunkFile(
                    path: file.path,
                    name: file.uri.pathSegments.last,
                    size: fileStat.size,
                    type: JunkType.logFiles,
                    lastModified: fileStat.modified,
                  ),
                );
              } on Exception catch (_) {
                // 跳过无法访问的文件
                continue;
              }
            }
          }
        }
      }
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan log files: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }

  // 扫描浏览器缓存
  Future<List<JunkFile>> scanBrowserCache() async {
    final List<JunkFile> files = [];
    try {
      // 扫描常用浏览器缓存目录
      final browserCachePaths = [
        '${Platform.environment['LOCALAPPDATA']}/Google/Chrome/User Data/Default/Cache',
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Edge/User Data/Default/Cache',
        '${Platform.environment['APPDATA']}/Mozilla/Firefox/Profiles',
      ];
      for (final path in browserCachePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (file is File) {
              try {
                final fileStat = await file.stat();
                files.add(
                  JunkFile(
                    path: file.path,
                    name: file.uri.pathSegments.last,
                    size: fileStat.size,
                    type: JunkType.browserCache,
                    lastModified: fileStat.modified,
                  ),
                );
              } on Exception catch (_) {
                // 跳过无法访问的文件
                continue;
              }
            }
          }
        }
      }
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan browser cache: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }

  // 扫描Windows更新临时文件
  Future<List<JunkFile>> scanWindowsUpdateTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // Windows更新临时文件路径
      final updateTempPath =
          '${Platform.environment['WINDIR']}/SoftwareDistribution/Download';
      final updateTempDir = Directory(updateTempPath);
      if (updateTempDir.existsSync()) {
        await for (final file in updateTempDir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(
                JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.windowsUpdateTemp,
                  lastModified: fileStat.modified,
                ),
              );
            } on Exception catch (_) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan Windows update temp files: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }

  // 扫描应用临时文件
  Future<List<JunkFile>> scanAppTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // 应用临时文件路径
      final appTempPath = '${Platform.environment['LOCALAPPDATA']}/Temp';
      final appTempDir = Directory(appTempPath);
      if (appTempDir.existsSync()) {
        await for (final file in appTempDir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(
                JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.appTempFiles,
                  lastModified: fileStat.modified,
                ),
              );
            } on Exception catch (_) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan app temp files: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }

  // 扫描诊断日志
  Future<List<JunkFile>> scanDiagnosticLogs() async {
    final List<JunkFile> files = [];
    try {
      // 诊断日志路径
      final diagnosticLogPath =
          '${Platform.environment['PROGRAMDATA']}/Microsoft/Windows/WER/ReportQueue';
      final diagnosticLogDir = Directory(diagnosticLogPath);
      if (diagnosticLogDir.existsSync()) {
        await for (final file in diagnosticLogDir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              files.add(
                JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.diagnosticLogs,
                  lastModified: fileStat.modified,
                ),
              );
            } on Exception catch (_) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan diagnostic logs: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }

  // 扫描事件日志
  Future<List<JunkFile>> scanEventLogs() async {
    final List<JunkFile> files = [];
    try {
      // 事件日志路径
      final eventLogPath =
          '${Platform.environment['WINDIR']}/System32/winevt/Logs';
      final eventLogDir = Directory(eventLogPath);
      if (eventLogDir.existsSync()) {
        await for (final file in eventLogDir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (file is File &&
              (file.path.toLowerCase().endsWith('.evtx') ||
                  file.path.toLowerCase().endsWith('.evt'))) {
            try {
              final fileStat = await file.stat();
              files.add(
                JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: fileStat.size,
                  type: JunkType.eventLogs,
                  lastModified: fileStat.modified,
                ),
              );
            } on Exception catch (_) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan event logs: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }

  // 扫描下载缓存
  Future<List<JunkFile>> scanDownloadCache() async {
    final List<JunkFile> files = [];
    try {
      // 下载目录
      final downloadPath = '${Platform.environment['USERPROFILE']}/Downloads';
      final downloadDir = Directory(downloadPath);
      if (downloadDir.existsSync()) {
        await for (final file in downloadDir.list(
          recursive: false,
          followLinks: false,
        )) {
          if (file is File) {
            try {
              final fileStat = await file.stat();
              // 只添加超过30天的文件
              if (DateTime.now().difference(fileStat.modified).inDays > 30) {
                files.add(
                  JunkFile(
                    path: file.path,
                    name: file.uri.pathSegments.last,
                    size: fileStat.size,
                    type: JunkType.downloadCache,
                    lastModified: fileStat.modified,
                  ),
                );
              }
            } on Exception catch (_) {
              // 跳过无法访问的文件
              continue;
            }
          }
        }
      }
      return files;
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to scan download cache: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }
}
