// part of system_cleaner_scanners.dart —— 用户级垃圾文件扫描实现。
part of 'system_cleaner_scanners.dart';

/// 用户级垃圾文件扫描混入（缓存/日志/浏览器数据/下载缓存等）。
mixin SystemCleanerScannersUserMixin on SystemCleanerScannersBase {
  /// 扫描常用缓存目录（Internet 缓存与资源管理器缓存）。
  Future<List<JunkFile>> scanCacheFiles() {
    return _collectFiles(
      [
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/INetCache',
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Windows/Explorer',
      ],
      JunkType.cacheFiles,
    );
  }

  /// 扫描系统与应用日志目录（仅 .log 文件）。
  Future<List<JunkFile>> scanLogFiles() {
    return _collectFiles(
      [
        '${Platform.environment['WINDIR']}/Logs',
        '${Platform.environment['PROGRAMDATA']}/Microsoft/Windows/WER/ReportArchive',
      ],
      JunkType.logFiles,
      suffixMatch: {'.log'},
    );
  }

  /// 扫描常见浏览器缓存目录（Chrome / Edge / Firefox）。
  Future<List<JunkFile>> scanBrowserCache() {
    return _collectFiles(
      [
        '${Platform.environment['LOCALAPPDATA']}/Google/Chrome/User Data/Default/Cache',
        '${Platform.environment['LOCALAPPDATA']}/Microsoft/Edge/User Data/Default/Cache',
        '${Platform.environment['APPDATA']}/Mozilla/Firefox/Profiles',
      ],
      JunkType.browserCache,
    );
  }

  /// 扫描应用临时目录（%LOCALAPPDATA%\Temp）。
  Future<List<JunkFile>> scanAppTempFiles() {
    return _collectFiles(
      ['${Platform.environment['LOCALAPPDATA']}/Temp'],
      JunkType.appTempFiles,
    );
  }

  /// 扫描 Windows 错误报告诊断日志（WER ReportQueue）。
  Future<List<JunkFile>> scanDiagnosticLogs() {
    return _collectFiles(
      [
        '${Platform.environment['PROGRAMDATA']}/Microsoft/Windows/WER/ReportQueue',
      ],
      JunkType.diagnosticLogs,
    );
  }

  /// 扫描下载目录中超过 30 天的文件。
  Future<List<JunkFile>> scanDownloadCache() {
    return _collectFiles(
      ['${Platform.environment['USERPROFILE']}/Downloads'],
      JunkType.downloadCache,
      recursive: false,
      minAgeDays: 30,
    );
  }
}