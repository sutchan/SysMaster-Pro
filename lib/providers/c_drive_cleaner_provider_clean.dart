// C盘清理 Provider·清理执行组：清理流程与选项枚举。
part of 'c_drive_cleaner_provider.dart';

mixin CDriveCleanerProviderClean on ChangeNotifier {
  // 宿主类字段（part 同库私有可见；由宿主类的 final 字段实现）
  CDriveCleanerService get _service;
  LogManager get _logManager;
  bool get _isCleaning;
  set _isCleaning(bool value);
  double get _cleanProgress;
  set _cleanProgress(double value);
  CDriveScanResult? get _scanResult;
  set _scanResult(CDriveScanResult? value);
  CDriveCleanupResult? get _cleanupResult;
  set _cleanupResult(CDriveCleanupResult? value);
  bool get _cleanTempFiles;
  set _cleanTempFiles(bool value);
  bool get _cleanCacheFiles;
  set _cleanCacheFiles(bool value);
  bool get _cleanLogFiles;
  set _cleanLogFiles(bool value);
  bool get _cleanBrowserCache;
  set _cleanBrowserCache(bool value);
  bool get _cleanWindowsUpdateTemp;
  set _cleanWindowsUpdateTemp(bool value);
  bool get _cleanAppTempFiles;
  set _cleanAppTempFiles(bool value);
  bool get _cleanLargeFiles;
  set _cleanLargeFiles(bool value);
  bool get _cleanDuplicateFiles;
  set _cleanDuplicateFiles(bool value);
  bool get _emptyRecycleBin;
  set _emptyRecycleBin(bool value);
  List<LargeFile> get _selectedLargeFiles;
  List<DuplicateFileGroup> get _selectedDuplicateFiles;

  Future<void> refreshUsage();

  Future<bool> startCleanup() async {
    if (_scanResult == null) return false;
    _isCleaning = true;
    _cleanProgress = 0.0;
    _cleanupResult = null;
    notifyListeners();

    final options = CDriveCleanupOptions(
      cleanTempFiles: _cleanTempFiles,
      cleanCacheFiles: _cleanCacheFiles,
      cleanLogFiles: _cleanLogFiles,
      cleanBrowserCache: _cleanBrowserCache,
      cleanWindowsUpdateTemp: _cleanWindowsUpdateTemp,
      cleanAppTempFiles: _cleanAppTempFiles,
      cleanLargeFiles: _cleanLargeFiles,
      cleanDuplicateFiles: _cleanDuplicateFiles,
      emptyRecycleBin: _emptyRecycleBin,
      tempFiles: _cleanTempFiles ? _scanResult!.tempFiles : [],
      cacheFiles: _cleanCacheFiles ? _scanResult!.cacheFiles : [],
      logFiles: _cleanLogFiles ? _scanResult!.logFiles : [],
      browserCache: _cleanBrowserCache ? _scanResult!.browserCache : [],
      windowsUpdateTemp: _cleanWindowsUpdateTemp ? _scanResult!.windowsUpdateTemp : [],
      appTempFiles: _cleanAppTempFiles ? _scanResult!.appTempFiles : [],
      largeFiles: _cleanLargeFiles ? _selectedLargeFiles : [],
      duplicateFiles: _cleanDuplicateFiles ? _selectedDuplicateFiles : [],
    );

    try {
      _cleanupResult = await _service.cleanupCDrive(options);
      await refreshUsage();
      return true;
    } on Object catch (e, st) {
      _logOpError('startCleanup failed', st);
      return false;
    } finally {
      _isCleaning = false;
      notifyListeners();
    }
  }

  void setCleanOption(CDriveCleanOption option, bool value) {
    switch (option) {
      case CDriveCleanOption.tempFiles:
        _cleanTempFiles = value;
      case CDriveCleanOption.cacheFiles:
        _cleanCacheFiles = value;
      case CDriveCleanOption.logFiles:
        _cleanLogFiles = value;
      case CDriveCleanOption.browserCache:
        _cleanBrowserCache = value;
      case CDriveCleanOption.windowsUpdateTemp:
        _cleanWindowsUpdateTemp = value;
      case CDriveCleanOption.appTempFiles:
        _cleanAppTempFiles = value;
      case CDriveCleanOption.largeFiles:
        _cleanLargeFiles = value;
      case CDriveCleanOption.duplicateFiles:
        _cleanDuplicateFiles = value;
      case CDriveCleanOption.recycleBin:
        _emptyRecycleBin = value;
    }
    notifyListeners();
  }

  void setLargeFileSelected(LargeFile file, bool selected) {
    if (selected) {
      if (!_selectedLargeFiles.contains(file)) _selectedLargeFiles.add(file);
    } else {
      _selectedLargeFiles.remove(file);
    }
    notifyListeners();
  }

  void setDuplicateFileSelected(DuplicateFileGroup group, bool selected) {
    if (selected) {
      if (!_selectedDuplicateFiles.contains(group)) {
        _selectedDuplicateFiles.add(group);
      }
    } else {
      _selectedDuplicateFiles.remove(group);
    }
    notifyListeners();
  }


  void _logOpError(String label, StackTrace st) {
    unawaited(_logManager.logError(label, 'CDriveCleanerProvider', st));
  }
}

enum CDriveCleanOption {
  tempFiles,
  cacheFiles,
  logFiles,
  browserCache,
  windowsUpdateTemp,
  appTempFiles,
  largeFiles,
  duplicateFiles,
  recycleBin,
}
