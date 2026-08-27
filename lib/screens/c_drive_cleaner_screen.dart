// lib/screens/c_drive_cleaner_screen.dart v1.8.52
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/services/file/c_drive_cleaner_service.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class CDriveCleanerScreen extends StatefulWidget {
  const CDriveCleanerScreen({super.key});

  @override
  State<CDriveCleanerScreen> createState() => _CDriveCleanerScreenState();
}

class _CDriveCleanerScreenState extends State<CDriveCleanerScreen> {
  final CDriveCleanerService _cleanerService = CDriveCleanerService();

  // 状态
  bool _isScanning = false;
  bool _isCleaning = false;
  double _scanProgress = 0.0;
  double _cleanProgress = 0.0;
  CDriveScanResult? _scanResult;
  CDriveCleanupResult? _cleanupResult;
  DiskUsage? _cDriveUsage;
  Timer? _scanProgressTimer;

  // 清理选项
  bool _cleanTempFiles = true;
  bool _cleanCacheFiles = true;
  bool _cleanLogFiles = true;
  bool _cleanBrowserCache = true;
  bool _cleanWindowsUpdateTemp = true;
  bool _cleanAppTempFiles = true;
  bool _cleanLargeFiles = false;
  bool _cleanDuplicateFiles = false;
  bool _emptyRecycleBin = true;

  // 选中的大文件
  final List<LargeFile> _selectedLargeFiles = [];

  // 选中的重复文件组
  final List<DuplicateFileGroup> _selectedDuplicateFiles = [];

  @override
  void initState() {
    super.initState();
    _initializeService();
    _getCDriveUsage();
  }

  // 初始化服务
  Future<void> _initializeService() async {
    await _cleanerService.initialize();
    _cleanerService.setProgressCallback((progress) {
      setState(() {
        _cleanProgress = progress;
      });
    });
  }

  // 获取 C 盘使用情况
  Future<void> _getCDriveUsage() async {
    final usage = await _cleanerService.getCDriveUsage();
    if (!mounted) return;
    setState(() {
      _cDriveUsage = usage;
    });
  }

  // 开始扫描
  Future<void> _startScan() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanResult = null;
      _cleanupResult = null;
    });

    // 模拟扫描进度（存为字段以便 dispose 时取消，避免 Timer 泄漏）
    _scanProgressTimer?.cancel();
    _scanProgressTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _scanProgress += 0.1;
        if (_scanProgress >= 1.0) {
          _scanProgress = 1.0;
          timer.cancel();
        }
      });
    });

    try {
      final result = await _cleanerService.scanCDrive();
      if (!mounted) return;
      setState(() {
        _scanResult = result;
      });
    } on Exception catch (_) {
      if (!mounted) return;
      SysToast.show(
        context,
        l10n.scanCDriveFailed('详情见日志'),
        type: SysToastType.error,
      );
    } finally {
      _scanProgressTimer?.cancel();
      _scanProgressTimer = null;
      if (mounted) {
        setState(() {
          _isScanning = false;
          _scanProgress = 1.0;
        });
      }
    }
  }

  // 开始清理
  Future<void> _startCleanup() async {
    final l10n = AppLocalizations.of(context)!;
    if (_scanResult == null) {
      SysToast.show(context, l10n.pleaseScanFirst, type: SysToastType.error);
      return;
    }

    setState(() {
      _isCleaning = true;
      _cleanProgress = 0.0;
      _cleanupResult = null;
    });

    try {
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
        windowsUpdateTemp: _cleanWindowsUpdateTemp
            ? _scanResult!.windowsUpdateTemp
            : [],
        appTempFiles: _cleanAppTempFiles ? _scanResult!.appTempFiles : [],
        largeFiles: _cleanLargeFiles ? _selectedLargeFiles : [],
        duplicateFiles: _cleanDuplicateFiles ? _selectedDuplicateFiles : [],
      );

      final result = await _cleanerService.cleanupCDrive(options);
      if (!mounted) return;
      setState(() {
        _cleanupResult = result;
      });

      // 更新 C 盘使用情况
      await _getCDriveUsage();

      // 显示清理结果
      if (!mounted) return;
      SysToast.show(
        context,
        l10n.cleanupComplete(result.freedSpaceString),
        type: SysToastType.success,
      );
    } on Exception catch (_) {
      if (!mounted) return;
      SysToast.show(
        context,
        l10n.cleanupFailed('详情见日志'),
        type: SysToastType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCleaning = false;
        });
      }
    }
  }

  // 格式化文件大小
  String _formatFileSize(int size) {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(2)} KB';
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  // 显示大文件选择对话框
  void _showLargeFilesDialog() {
    final l10n = AppLocalizations.of(context)!;
    if (_scanResult?.largeFiles.isEmpty ?? true) {
      SysToast.show(context, l10n.noLargeFiles, type: SysToastType.error);
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.selectLargeFiles),
          content: SizedBox(
            width: 600,
            height: 400,
            child: ListView.builder(
              itemCount: _scanResult!.largeFiles.length,
              itemBuilder: (context, index) {
                final file = _scanResult!.largeFiles[index];
                final isSelected = _selectedLargeFiles.contains(file);

                return CheckboxListTile(
                  title: Text(file.name),
                  subtitle: Text(
                    '${_formatFileSize(file.size)} - ${file.path}',
                  ),
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selectedLargeFiles.add(file);
                      } else {
                        _selectedLargeFiles.remove(file);
                      }
                    });
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.confirm),
            ),
          ],
        );
      },
    );
  }

  // 显示重复文件选择对话框
  void _showDuplicateFilesDialog() {
    final l10n = AppLocalizations.of(context)!;
    if (_scanResult?.duplicateFiles.isEmpty ?? true) {
      SysToast.show(context, l10n.noDuplicateFiles, type: SysToastType.error);
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.selectDuplicateFiles),
          content: SizedBox(
            width: 600,
            height: 400,
            child: ListView.builder(
              itemCount: _scanResult!.duplicateFiles.length,
              itemBuilder: (context, index) {
                final group = _scanResult!.duplicateFiles[index];
                final isSelected = _selectedDuplicateFiles.contains(group);

                return ExpansionTile(
                  title: Text(
                    '${l10n.fileGroupTitle(index + 1)} (${l10n.fileCount(group.files.length)}, ${_formatFileSize(group.size)})',
                  ),
                  subtitle: Text('${l10n.hashValue}${group.hash}'),
                  children: [
                    ...group.files.map((file) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 4.0,
                        ),
                        child: Text('${file.name} - ${file.path}'),
                      );
                    }),
                  ],
                  leading: Checkbox(
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selectedDuplicateFiles.add(group);
                        } else {
                          _selectedDuplicateFiles.remove(group);
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.confirm),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _scanProgressTimer?.cancel();
    _scanProgressTimer = null;
    _cleanerService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: const Key('screen-c-drive-cleaner'),
      appBar: AppBar(
        title: Text(l10n.cDriveCleaner),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // C 盘使用情况
              _buildCDriveUsageSection(),

              const SizedBox(height: 20),

              // 扫描按钮
              _buildScanSection(),

              const SizedBox(height: 20),

              // 扫描结果
              if (_scanResult != null) _buildScanResultsSection(),

              const SizedBox(height: 20),

              // 清理选项
              if (_scanResult != null) _buildCleanupOptionsSection(),

              const SizedBox(height: 20),

              // 清理按钮
              if (_scanResult != null) _buildCleanupSection(),

              const SizedBox(height: 20),

              // 清理结果
              if (_cleanupResult != null) _buildCleanupResultsSection(),
            ],
          ),
        ),
      ),
    );
  }

  // C 盘使用情况
  Widget _buildCDriveUsageSection() {
    final l10n = AppLocalizations.of(context)!;
    if (_cDriveUsage == null) {
      return const Center(child: SysSkeleton());
    }

    final usedPercentage = _cDriveUsage!.totalSize > 0
        ? (_cDriveUsage!.usedSize / _cDriveUsage!.totalSize) * 100
        : 0;

    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              identifier: 'c_drive_usage_title',
              child: Text(
                l10n.cDriveUsage,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 24,
              child: Semantics(
                identifier: 'c_drive_usage_bar',
                child: SysProgress(value: usedPercentage / 100),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${l10n.used}: ${_formatFileSize(_cDriveUsage!.usedSize)}',
                ),
                Text(
                  '${l10n.free}: ${_formatFileSize(_cDriveUsage!.freeSize)}',
                ),
                Text(
                  '${l10n.total}: ${_formatFileSize(_cDriveUsage!.totalSize)}',
                ),
              ],
            ),
            Text('${l10n.usageRate}${usedPercentage.toStringAsFixed(1)}%'),
          ],
        ),
      ),
    );
  }

  // 扫描部分
  Widget _buildScanSection() {
    final l10n = AppLocalizations.of(context)!;
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.scanCDrive,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(l10n.scanDescription),
            const SizedBox(height: 20),
            if (_isScanning)
              Column(
                children: [
                  Semantics(
                    identifier: 'c_drive_scan_progress',
                    child: SysProgress(value: _scanProgress),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${l10n.scanning}${(_scanProgress * 100).toStringAsFixed(0)}%',
                  ),
                ],
              )
            else
              Center(
                child: SysButton(
                  onPressed: _startScan,
                  leadingIcon: const Icon(Icons.search),
                  label: l10n.startScanCDrive,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 扫描结果
  Widget _buildScanResultsSection() {
    final l10n = AppLocalizations.of(context)!;
    final result = _scanResult!;

    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.scanResults,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // 总览
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard(l10n.totalFiles, '${result.totalFiles}'),
                _buildStatCard(
                  l10n.releasableSpace,
                  _formatFileSize(result.totalJunkSize),
                ),
                _buildStatCard(l10n.scanTime, '${result.scanTime.inSeconds}'),
              ],
            ),

            const SizedBox(height: 20),

            // 详细分类
            Text(
              l10n.fileCategories,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            _buildFileCategory(
              l10n.tempFiles,
              result.tempFilesSize,
              result.tempFiles.length,
            ),
            _buildFileCategory(
              l10n.cacheFiles,
              result.cacheFilesSize,
              result.cacheFiles.length,
            ),
            _buildFileCategory(
              l10n.logFiles,
              result.logFilesSize,
              result.logFiles.length,
            ),
            _buildFileCategory(
              l10n.browserCache,
              result.browserCacheSize,
              result.browserCache.length,
            ),
            _buildFileCategory(
              l10n.windowsUpdateTemp,
              result.windowsUpdateTempSize,
              result.windowsUpdateTemp.length,
            ),
            _buildFileCategory(
              l10n.appTempFiles,
              result.appTempFilesSize,
              result.appTempFiles.length,
            ),
            _buildFileCategory(
              l10n.largeFilesLabel,
              result.largeFilesSize,
              result.largeFiles.length,
            ),
            _buildFileCategory(
              l10n.duplicateFilesLabel,
              result.duplicateFilesSize,
              result.duplicateFiles.length,
            ),
            _buildFileCategory(l10n.recycleBin, result.recycleBinSize, 0),
          ],
        ),
      ),
    );
  }

  // 统计卡片
  Widget _buildStatCard(String title, String value) {
    final cs = Theme.of(context).colorScheme;
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: TextStyle(color: cs.primary, fontSize: 13)),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 文件分类项
  Widget _buildFileCategory(String name, int size, int count) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name),
          Text('${_formatFileSize(size)} (${l10n.fileCount(count)})'),
        ],
      ),
    );
  }

  // 清理选项
  Widget _buildCleanupOptionsSection() {
    final l10n = AppLocalizations.of(context)!;
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.cleanupOptions,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            CheckboxListTile(
              title: Text(l10n.cleanTempFiles),
              value: _cleanTempFiles,
              onChanged: (value) => setState(() => _cleanTempFiles = value!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanCacheFiles),
              value: _cleanCacheFiles,
              onChanged: (value) => setState(() => _cleanCacheFiles = value!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanLogFiles),
              value: _cleanLogFiles,
              onChanged: (value) => setState(() => _cleanLogFiles = value!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanBrowserCache),
              value: _cleanBrowserCache,
              onChanged: (value) => setState(() => _cleanBrowserCache = value!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanWindowsUpdateTemp),
              value: _cleanWindowsUpdateTemp,
              onChanged: (value) =>
                  setState(() => _cleanWindowsUpdateTemp = value!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanAppTempFiles),
              value: _cleanAppTempFiles,
              onChanged: (value) => setState(() => _cleanAppTempFiles = value!),
            ),
            CheckboxListTile(
              title: Text(l10n.cleanLargeFiles),
              value: _cleanLargeFiles,
              onChanged: (value) {
                setState(() => _cleanLargeFiles = value!);
                if (value == true) {
                  _showLargeFilesDialog();
                }
              },
            ),
            CheckboxListTile(
              title: Text(l10n.cleanDuplicateFiles),
              value: _cleanDuplicateFiles,
              onChanged: (value) {
                setState(() => _cleanDuplicateFiles = value!);
                if (value == true) {
                  _showDuplicateFilesDialog();
                }
              },
            ),
            CheckboxListTile(
              title: Text(l10n.emptyRecycleBin),
              value: _emptyRecycleBin,
              onChanged: (value) => setState(() => _emptyRecycleBin = value!),
            ),
          ],
        ),
      ),
    );
  }

  // 清理部分
  Widget _buildCleanupSection() {
    final l10n = AppLocalizations.of(context)!;
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.executeCleanup,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(l10n.clickToStartCleanup),
            const SizedBox(height: 20),

            if (_isCleaning)
              Column(
                children: [
                  Semantics(
                    identifier: 'c_drive_cleanup_progress',
                    child: SysProgress(value: _cleanProgress),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${l10n.cleaning}${(_cleanProgress * 100).toStringAsFixed(0)}%',
                  ),
                ],
              )
            else
              Center(
                child: SysButton(
                  onPressed: _startCleanup,
                  leadingIcon: const Icon(Icons.delete),
                  label: l10n.startCleanup,
                  variant: SysButtonVariant.destructive,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 清理结果
  Widget _buildCleanupResultsSection() {
    final l10n = AppLocalizations.of(context)!;
    final result = _cleanupResult!;

    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.cleanupResult,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard(l10n.freedSpace, result.freedSpaceString),
                _buildStatCard(
                  l10n.cleanedCount,
                  '${result.totalFilesCleaned}',
                ),
                _buildStatCard(
                  l10n.cleanupTimeLabel,
                  '${result.cleanupTime.inSeconds}',
                ),
              ],
            ),

            if (result.totalFailed > 0)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  l10n.failedFiles(result.totalFailed),
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            if (result.errors.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ExpansionTile(
                  title: Text(
                    l10n.errorDetails,
                    style: const TextStyle(color: Colors.red),
                  ),
                  children: result.errors.map((error) => Text(error)).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
