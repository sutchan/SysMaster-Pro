// C盘扫描器·扩展扫描组：浏览器缓存/系统更新/应用临时文件扫描。
part of 'c_drive_scanner.dart';

mixin CDriveScannerCacheMixin {
  // 宿主类字段（part 同库私有可见；由 CDriveScanner 的 final 字段实现）
  LogManager get _logManager;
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
            } on Object catch (_) {
              continue;
            }
          }
        }
      }
      return files;
    } on Object catch (e, st) {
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
            } on Object catch (_) {
              continue;
            }
          }
        }
      }
      return files;
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to scan app temp files: $e',
        'CDriveScanner',
        st,
      );
      return [];
    }
  }
}
