import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/services/file/c_drive_cleaner_service.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

part 'c_drive_cleaner_provider_clean.dart';

// C 盘清理状态管理（与 ProcessManagerProvider 等保持一致的 provider 模式）。
//
// 代码审查改进（对照 docs/code_review/standard.md）：
// - §1 依赖注入：CDriveCleanerService 通过构造函数注入（默认取既有单例）。
// - §5 状态形状：用显式状态字段统一管理扫描/清理进度与结果，替代散落的布尔标志。
// - §11 文案集中：错误提示仅在 UI 层通过 AppLocalizations 展示，provider 仅暴露
//   语义化错误标识，避免硬编码中文串。
// UI（c_drive_cleaner_screen.dart）仅消费 getter 与动作方法，保持兼容。
class CDriveCleanerProvider extends ChangeNotifier with CDriveCleanerProviderClean {
  CDriveCleanerProvider({CDriveCleanerService? service, LogManager? logManager})
      : _service = service ?? CDriveCleanerService(),
        _logManager = logManager ?? LogManager();

  @override
  final CDriveCleanerService _service;
  @override
  final LogManager _logManager;

  bool _isScanning = false;
  bool _isCleaning = false;
  double _scanProgress = 0.0;
  double _cleanProgress = 0.0;
  @override
  CDriveScanResult? _scanResult;
  CDriveCleanupResult? _cleanupResult;
  DiskUsage? _cDriveUsage;
  Timer? _scanProgressTimer;

  @override
  bool _cleanTempFiles = true;
  @override
  bool _cleanCacheFiles = true;
  @override
  bool _cleanLogFiles = true;
  @override
  bool _cleanBrowserCache = true;
  @override
  bool _cleanWindowsUpdateTemp = true;
  @override
  bool _cleanAppTempFiles = true;
  @override
  bool _cleanLargeFiles = false;
  @override
  bool _cleanDuplicateFiles = false;
  @override
  bool _emptyRecycleBin = true;

  @override
  final List<LargeFile> _selectedLargeFiles = [];
  @override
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

  List<LargeFile> get selectedLargeFiles => List.unmodifiable(_selectedLargeFiles);
  List<DuplicateFileGroup> get selectedDuplicateFiles => List.unmodifiable(_selectedDuplicateFiles);

  Future<void> initialize() async {
    await _service.initialize();
    _service.setProgressCallback((progress) {
      _cleanProgress = progress;
      notifyListeners();
    });
  }

  @override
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
}
