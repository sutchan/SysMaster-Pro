// C盘扫描器·核心扫描组：临时文件/缓存/日志扫描。
part of 'c_drive_scanner.dart';

mixin CDriveScannerScanMixin {
  // 宿主类字段（part 同库私有可见；由 CDriveScanner 的 final 字段实现）
  LogManager get _logManager;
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
              } on Object catch (_) {
                // 跳过无法访问的文件
                continue;
              }
            }
          }
        }
      }
      return files;
    } on Object catch (e, st) {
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
              } on Object catch (_) {
                continue;
              }
            }
          }
        }
      }
      return files;
    } on Object catch (e, st) {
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
              } on Object catch (_) {
                continue;
              }
            }
          }
        }
      }
      return files;
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to scan log files: $e',
        'CDriveScanner',
        st,
      );
      return [];
    }
  }

  // 扫描浏览器缓存
}
