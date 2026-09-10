import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/services/file/c_drive_cleaner_service.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

// C 盘清理状态管理（与 ProcessManagerProvider 等保持一致的 provider 模式）。
//
// 代码审查改进（对照 docs/code_review/standard.md）：
// - §1 依赖注入：CDriveCleanerService 通过构造函数注入（默认取既有单例）。
// - §5 状态形状：用显式状态字段统一管理扫描/清理进度与结果，替代散落的布尔标志。
// - §11 文案集中：错误提示仅在 UI 层通过 AppLocalizations 展示，provider 仅暴露
//   语义化错误标识，避免硬编码中文串。
// UI（c_drive_cleaner_screen.dart）仅消费 getter 与动作方法，保持兼容。
class CDriveCleanerProvider extends ChangeNotifier {
  CDriveCleanerProvider({CDriveCleanerService? service, LogManager? logManager})
      : _service = service ?? CDriveCleanerService(),
        _logManager = logManager ?? LogManager();

  final CDriveCleanerService _service;
  final LogManager _logManager;

  bool _isScanning = false;
  bool _isCleaning = false;
  double _scanProgress = 0.0;
  double _cleanProgress = 0.0;
  CDriveScanResult? _scanResult;
  CDriveCleanupResult? _cleanupResult;
  DiskUsage? _cDriveUsage;
  Timer? _scanProgressTimer;

  bool _cleanTempFiles = true;
  bool _cleanCacheFiles = true;
  bool _cleanLogFiles = true;
  bool _cleanBrowserCache = true;
  bool _cleanWindowsUpdateTemp = true;
  bool _cleanAppTempFiles = true;
  bool _cleanLargeFiles = false;
  bool _cleanDuplicateFiles = false;
  bool _emptyRecycleBin = true;

  final List<LargeFile> _selectedLargeFiles = [];
  final List<DuplicateFileGroup> _selectedDuplicateFiles = [];

  bool get isScanning => _isScanning;
  bool get isCleaning => _isCleaning;
  double get scanProgress => _scanProgress;
  double get cleanProgress => _cleanProgress;
  CDriveScanResult? get scanResult => _scanResult;
  CDriveCleanupResult? get cleanupResult => _cleanupResult;
  DiskUsage? get cDriveUsage => _cDriveUsage;

  bool get cleanTempFiles => _cleanTempFiles;
  bool get cleanCacheFiles => _cleanCacheFiles;
  bool get cleanLogFiles => _cleanLogFiles;
  bool get cleanBrowserCache => _cleanBrowserCache;
  bool get cleanWindowsUpdateTemp => _cleanWindowsUpdateTemp;
  bool get cleanAppTempFiles => _cleanAppTempFiles;
  bool get cleanLargeFiles => _cleanLargeFiles;
  bool get cleanDuplicateFiles => _cleanDuplicateFiles;
  bool get emptyRecycleBin => _emptyRecycleBin;

  List<LargeFile> get selectedLargeFiles => _selectedLargeFiles;
  List<DuplicateFileGroup> get selectedDuplicateFiles => _selectedDuplicateFiles;

  Future<void> initialize() async {
    await _service.initialize();
    _service.setProgressCallback((progress) {
      _cleanProgress = progress;
      notifyListeners();
    });
  }

  Future<void> refreshUsage() async {
    final usage = await _service.getCDriveUsage();
    _cDriveUsage = usage;
    notifyListeners();
  }

  Future<bool> startScan() async {
    _isScanning = true;
    _scanProgress = 0.0;
    _scanResult = null;
    _cleanupResult = null;
    notifyListeners();

    _scanProgressTimer?.cancel();
    _scanProgressTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _scanProgress += 0.1;
      if (_scanProgress >= 1.0) {
        _scanProgress = 1.0;
        timer.cancel();
      }
      notifyListeners();
    });

    try {
      _scanResult = await _service.scanCDrive();
      return true;
    } on Object catch (e, st) {
      _logOpError('startScan failed', st);
      return false;
    } finally {
      _scanProgressTimer?.cancel();
      _scanProgressTimer = null;
      _isScanning = false;
      _scanProgress = 1.0;
      notifyListeners();
    }
  }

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

  @override
  void dispose() {
    _scanProgressTimer?.cancel();
    _scanProgressTimer = null;
    // 关键：_service 是全局单例，进度回调闭包持有本 provider。
    // 若不清除，provider 销毁后单例仍会在清理进度上报时
    // 对已销毁的 ChangeNotifier 调用 notifyListeners()。
    _service.clearProgressCallback();
    _service.close();
    super.dispose();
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
