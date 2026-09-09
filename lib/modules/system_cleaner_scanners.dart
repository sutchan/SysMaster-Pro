// 系统清理扫描器（瘦壳）：共享目录扫描助手与日志下沉到基类，
// 各类型扫描方法按类别拆分为多个 part mixin 分片（part 共享同一 library）。
import 'dart:async';
import 'dart:io';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

part 'system_cleaner_scanners_system_mixin.dart';
part 'system_cleaner_scanners_user_mixin.dart';

/// 系统清理扫描器共享基础：日志管理器与目录扫描助手。
class SystemCleanerScannersBase {
  /// 日志管理器实例。
  final LogManager _logManager;

  SystemCleanerScannersBase(this._logManager);

  /// 在 [basePaths] 下收集指定类型的垃圾文件。
  ///
  /// [recursive] 是否递归子目录；[suffixMatch] 仅收集后缀匹配的文件；
  /// [minAgeDays] 大于 0 时仅收集修改时间超过该天数的文件。
  Future<List<JunkFile>> _collectFiles(
    List<String> basePaths,
    JunkType type, {
    bool recursive = true,
    Set<String>? suffixMatch,
    int minAgeDays = 0,
  }) async {
    final files = <JunkFile>[];
    for (final path in basePaths) {
      final dir = Directory(path);
      if (!dir.existsSync()) continue;
      try {
        await for (final entry in dir.list(
          recursive: recursive,
          followLinks: false,
        )) {
          if (entry is! File) continue;
          if (suffixMatch != null) {
            final lower = entry.path.toLowerCase();
            if (!suffixMatch.any((s) => lower.endsWith(s))) continue;
          }
          try {
            final fileStat = await entry.stat();
            if (minAgeDays > 0 &&
                DateTime.now().difference(fileStat.modified).inDays <=
                    minAgeDays) {
              continue;
            }
            files.add(
              JunkFile(
                path: entry.path,
                name: entry.uri.pathSegments.last,
                size: fileStat.size,
                type: type,
                lastModified: fileStat.modified,
              ),
            );
          } on Object catch (_) {
            // 跳过无法访问的文件
            continue;
          }
        }
      } on Object catch (_) {
        // 目录遍历失败时跳过
        continue;
      }
    }
    return files;
  }
}

/// 系统清理扫描器服务类。
///
/// 声明两个 part mixin：系统级扫描（临时文件/更新缓存/事件日志）与
/// 用户级扫描（缓存/日志/浏览器数据/下载缓存）。各类型分派逻辑集中在
/// [scanJunkFilesByType]，recycleBin 由优化器单独处理。
class SystemCleanerScanners extends SystemCleanerScannersBase
    with SystemCleanerScannersSystemMixin,
        SystemCleanerScannersUserMixin {
  SystemCleanerScanners(LogManager logManager) : super(logManager);

  /// 按垃圾类型扫描文件并返回结果。
  ///
  /// [JunkType.recycleBin] 需要特殊处理，此处不返回文件。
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
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to scan $type files: $e',
        'SystemCleanerScanners',
      );
      return [];
    }
  }
}