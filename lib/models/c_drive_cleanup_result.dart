// C盘清理·结果模型：清理执行结果。
part of 'c_drive_cleanup.dart';

class CDriveCleanResult with ValueEquality {
  final bool cleanTempFiles;
  final bool cleanCacheFiles;
  final bool cleanLogFiles;
  final bool cleanBrowserCache;
  final bool cleanWindowsUpdateTemp;
  final bool cleanAppTempFiles;
  final bool cleanLargeFiles;
  final bool cleanDuplicateFiles;
  final bool cleanRecycleBin;
  final List<JunkFile> tempFiles;
  final List<JunkFile> cacheFiles;
  final List<JunkFile> logFiles;
  final List<JunkFile> browserCache;
  final List<JunkFile> windowsUpdateTemp;
  final List<JunkFile> appTempFiles;
  final List<LargeFile> largeFiles;
  final List<DuplicateFileGroup> duplicateFiles;
  final List<String> selectedFiles;

  CDriveCleanResult({
    required this.cleanTempFiles,
    required this.cleanCacheFiles,
    required this.cleanLogFiles,
    required this.cleanBrowserCache,
    required this.cleanWindowsUpdateTemp,
    required this.cleanAppTempFiles,
    required this.cleanLargeFiles,
    required this.cleanDuplicateFiles,
    required this.cleanRecycleBin,
    required this.tempFiles,
    required this.cacheFiles,
    required this.logFiles,
    required this.browserCache,
    required this.windowsUpdateTemp,
    required this.appTempFiles,
    required this.largeFiles,
    required this.duplicateFiles,
    required this.selectedFiles,
  });

  @override
  List<Object?> get props => [
    cleanTempFiles,
    cleanCacheFiles,
    cleanLogFiles,
    cleanBrowserCache,
    cleanWindowsUpdateTemp,
    cleanAppTempFiles,
    cleanLargeFiles,
    cleanDuplicateFiles,
    cleanRecycleBin,
    tempFiles,
    cacheFiles,
    logFiles,
    browserCache,
    windowsUpdateTemp,
    appTempFiles,
    largeFiles,
    duplicateFiles,
    selectedFiles,
  ];
}
