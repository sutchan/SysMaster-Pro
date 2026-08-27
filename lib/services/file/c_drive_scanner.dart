// lib/services/file/c_drive_scanner.dart v1.8.52

import 'dart:async';
import 'dart:io';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/models/disk_info.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

// C盘扫描器类
class CDriveScanner {
  final LogManager _logManager;

  CDriveScanner(this._logManager);

  // 扫描临时文件
  Future<List<JunkFile>> scanTemporaryFiles() async {
    final List<JunkFile> files = [];
    try {
      // Windows 临时文件夹
      final tempPaths = [
        '${Platform.environment['WINDIR']}\\Temp',
        Platform.environment['TEMP'] ?? '',
        '${Platform.environment['LOCALAPPDATA']}\\Temp',
      ];

      for (final path in tempPaths) {
        if (path.isEmpty) continue;
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (file is File) {
              try {
                final stat = await file.stat();
                // 只清理30天前的文件
                if (stat.modified.isBefore(
                  DateTime.now().subtract(Duration(days: 30)),
                )) {
                  files.add(
                    JunkFile(
                      path: file.path,
                      name: file.uri.pathSegments.last,
                      size: stat.size,
                      type: JunkType.temporaryFiles,
                      lastModified: stat.modified,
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
      }
      return files;
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to scan temporary files: $e',
        'CDriveScanner',
        st,
      );
      return [];
    }
  }

  // 扫描缓存文件
  Future<List<JunkFile>> scanCacheFiles() async {
    final List<JunkFile> files = [];
    try {
      // 常见缓存目录
      final cachePaths = [
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Windows\\INetCache',
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Windows\\Explorer',
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Windows\\Caches',
      ];

      for (final path in cachePaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (file is File) {
              try {
                final stat = await file.stat();
                files.add(
                  JunkFile(
                    path: file.path,
                    name: file.uri.pathSegments.last,
                    size: stat.size,
                    type: JunkType.cacheFiles,
                    lastModified: stat.modified,
                  ),
                );
              } on Exception catch (_) {
                continue;
              }
            }
          }
        }
      }
      return files;
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to scan cache files: $e',
        'CDriveScanner',
        st,
      );
      return [];
    }
  }

  // 扫描日志文件
  Future<List<JunkFile>> scanLogFiles() async {
    final List<JunkFile> files = [];
    try {
      // 常见日志目录
      final logPaths = [
        '${Platform.environment['WINDIR']}\\Logs',
        '${Platform.environment['PROGRAMDATA']}\\Microsoft\\Windows\\WER\\ReportArchive',
        '${Platform.environment['WINDIR']}\\System32\\LogFiles',
      ];

      for (final path in logPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (file is File && file.path.toLowerCase().endsWith('.log')) {
              try {
                final stat = await file.stat();
                // 只清理7天前的日志
                if (stat.modified.isBefore(
                  DateTime.now().subtract(Duration(days: 7)),
                )) {
                  files.add(
                    JunkFile(
                      path: file.path,
                      name: file.uri.pathSegments.last,
                      size: stat.size,
                      type: JunkType.logFiles,
                      lastModified: stat.modified,
                    ),
                  );
                }
              } on Exception catch (_) {
                continue;
              }
            }
          }
        }
      }
      return files;
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to scan log files: $e',
        'CDriveScanner',
        st,
      );
      return [];
    }
  }

  // 扫描浏览器缓存
  Future<List<JunkFile>> scanBrowserCache() async {
    final List<JunkFile> files = [];
    try {
      // 常见浏览器缓存目录
      final browserPaths = [
        '${Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Cache',
        '${Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Cache',
        '${Platform.environment['APPDATA']}\\Mozilla\\Firefox\\Profiles',
      ];

      for (final path in browserPaths) {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await for (final file in dir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (file is File) {
              try {
                final stat = await file.stat();
                files.add(
                  JunkFile(
                    path: file.path,
                    name: file.uri.pathSegments.last,
                    size: stat.size,
                    type: JunkType.browserCache,
                    lastModified: stat.modified,
                  ),
                );
              } on Exception catch (_) {
                continue;
              }
            }
          }
        }
      }
      return files;
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to scan browser cache: $e',
        'CDriveScanner',
        st,
      );
      return [];
    }
  }

  // 扫描Windows更新临时文件
  Future<List<JunkFile>> scanWindowsUpdateTemp() async {
    final List<JunkFile> files = [];
    try {
      // Windows更新临时文件目录
      final updatePath =
          '${Platform.environment['WINDIR']}\\SoftwareDistribution\\Download';
      final dir = Directory(updatePath);
      if (dir.existsSync()) {
        await for (final file in dir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (file is File) {
            try {
              final stat = await file.stat();
              files.add(
                JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.windowsUpdateTemp,
                  lastModified: stat.modified,
                ),
              );
            } on Exception catch (_) {
              continue;
            }
          }
        }
      }
      return files;
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to scan Windows update temp: $e',
        'CDriveScanner',
        st,
      );
      return [];
    }
  }

  // 扫描应用临时文件
  Future<List<JunkFile>> scanAppTempFiles() async {
    final List<JunkFile> files = [];
    try {
      // 应用临时文件目录
      final appTempPath = '${Platform.environment['LOCALAPPDATA']}\\Temp';
      final dir = Directory(appTempPath);
      if (dir.existsSync()) {
        await for (final file in dir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (file is File) {
            try {
              final stat = await file.stat();
              files.add(
                JunkFile(
                  path: file.path,
                  name: file.uri.pathSegments.last,
                  size: stat.size,
                  type: JunkType.appTempFiles,
                  lastModified: stat.modified,
                ),
              );
            } on Exception catch (_) {
              continue;
            }
          }
        }
      }
      return files;
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to scan app temp files: $e',
        'CDriveScanner',
        st,
      );
      return [];
    }
  }

  // 获取回收站信息
  Future<RecycleBinInfo> getRecycleBinInfo() async {
    try {
      // 使用PowerShell命令获取回收站大小
      final result = await CommandExecutor.run(
        'powershell.exe',
        [
          '-Command',
          '(New-Object -ComObject Shell.Application).NameSpace(0x000a).Self.InvokeVerb("Properties").GetFolder.Size',
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      if (result.exitCode == 0) {
        // 解析结果（预留：后续可解析 stdout 得到回收站大小）
        return RecycleBinInfo(size: 0);
      } else {
        return RecycleBinInfo(size: 0);
      }
    } on Exception catch (e, st) {
      await _logManager.logError(
        'Failed to get recycle bin info: $e',
        'CDriveScanner',
        st,
      );
      return RecycleBinInfo(size: 0);
    }
  }
}
