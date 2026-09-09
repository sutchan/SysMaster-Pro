// part of system_cleaner_scanners.dart —— 系统级垃圾文件扫描实现。
part of 'system_cleaner_scanners.dart';

/// 系统级垃圾文件扫描混入（Windows 临时文件、更新缓存、事件日志）。
mixin SystemCleanerScannersSystemMixin on SystemCleanerScannersBase {
  /// 扫描 Windows 临时文件（%WINDIR%\Temp）。
  Future<List<JunkFile>> scanWindowsTempFiles() {
    return _collectFiles(
      ['${Platform.environment['WINDIR']}\\Temp'],
      JunkType.temporaryFiles,
    );
  }

  /// 扫描 Windows 更新临时文件（SoftwareDistribution/Download）。
  Future<List<JunkFile>> scanWindowsUpdateTempFiles() {
    return _collectFiles(
      ['${Platform.environment['WINDIR']}/SoftwareDistribution/Download'],
      JunkType.windowsUpdateTemp,
    );
  }

  /// 扫描 Windows 事件日志（仅 .evtx/.evt 文件）。
  Future<List<JunkFile>> scanEventLogs() {
    return _collectFiles(
      ['${Platform.environment['WINDIR']}/System32/winevt/Logs'],
      JunkType.eventLogs,
      suffixMatch: {'.evtx', '.evt'},
    );
  }
}