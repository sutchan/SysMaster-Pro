// part of c_drive_cleaner_service.dart —— C盘扫描与用量查询 mixin。
part of 'c_drive_cleaner_service.dart';

/// 扫描与用量查询混入。
mixin CDriveScanMixin on CDriveCleanerServiceBase {
  /// 扫描 C 盘冗余文件
  Future<CDriveScanResult> scanCDrive() async {
    await _logManager.logInfo(
      'Starting C drive scan...',
      'CDriveCleanerService',
    );
    final startTime = DateTime.now();

    try {
      // 扫描各类冗余文件
      final tempFiles = await _scanner.scanTemporaryFiles();
      _cleanupProgressCallback?.call(0.1);

      final cacheFiles = await _scanner.scanCacheFiles();
      _cleanupProgressCallback?.call(0.2);

      final logFiles = await _scanner.scanLogFiles();
      _cleanupProgressCallback?.call(0.3);

      final browserCache = await _scanner.scanBrowserCache();
      _cleanupProgressCallback?.call(0.4);

      final windowsUpdateTemp = await _scanner.scanWindowsUpdateTemp();
      _cleanupProgressCallback?.call(0.5);

      final appTempFiles = await _scanner.scanAppTempFiles();
      _cleanupProgressCallback?.call(0.6);

      final largeFiles = await _analyzer.scanLargeFiles();
      _cleanupProgressCallback?.call(0.7);

      final duplicateFiles = await _analyzer.scanDuplicateFiles();
      _cleanupProgressCallback?.call(0.8);

      final recycleBinInfo = await _scanner.getRecycleBinInfo();
      _cleanupProgressCallback?.call(0.9);

      // 计算总大小
      final totalJunkSize =
          (tempFiles.fold(0, (sum, file) => sum + file.size) +
                  cacheFiles.fold(0, (sum, file) => sum + file.size) +
                  logFiles.fold(0, (sum, file) => sum + file.size) +
                  browserCache.fold(0, (sum, file) => sum + file.size) +
                  windowsUpdateTemp.fold(0, (sum, file) => sum + file.size) +
                  appTempFiles.fold(0, (sum, file) => sum + file.size))
              .toInt();

      final result = CDriveScanResult(
        tempFiles: tempFiles,
        cacheFiles: cacheFiles,
        logFiles: logFiles,
        browserCache: browserCache,
        windowsUpdateTemp: windowsUpdateTemp,
        appTempFiles: appTempFiles,
        largeFiles: largeFiles,
        duplicateFiles: duplicateFiles,
        recycleBinSize: recycleBinInfo.size,
        totalJunkSize: totalJunkSize,
        totalFiles:
            tempFiles.length +
            cacheFiles.length +
            logFiles.length +
            browserCache.length +
            windowsUpdateTemp.length +
            appTempFiles.length,
        scanTime: DateTime.now().difference(startTime),
      );

      await _logManager.logInfo(
        'C drive scan completed. Found ${result.totalFiles} files, ${result.totalJunkSize ~/ (1024 * 1024)} MB junk',
        'CDriveCleanerService',
      );
      _cleanupProgressCallback?.call(1.0);
      return result;
    } on Object catch (_) {
      await _logManager.logError(
        'Failed to scan C drive',
        'CDriveCleanerService',
      );
      return CDriveScanResult(
        tempFiles: [],
        cacheFiles: [],
        logFiles: [],
        browserCache: [],
        windowsUpdateTemp: [],
        appTempFiles: [],
        largeFiles: [],
        duplicateFiles: [],
        recycleBinSize: 0,
        totalJunkSize: 0,
        totalFiles: 0,
        scanTime: DateTime.now().difference(startTime),
      );
    }
  }

  // 获取 C 盘使用情况
  Future<DiskUsage> getCDriveUsage() async {
    try {
      // 使用安全的命令执行方式
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          'Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID = \'C:\'" | ForEach-Object { "Size=\$(\$_.Size)"; "FreeSpace=\$(\$_.FreeSpace)" }',
        ],
        timeout: const Duration(seconds: 10),
        runInShell: false,
      );

      if (result.exitCode == 0) {
        final output = result.stdout;
        final lines = output.split('\n');

        int totalSize = 0;
        int freeSpace = 0;

        for (final line in lines) {
          if (line.startsWith('Size=')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              totalSize = int.tryParse(parts[1].trim()) ?? 0;
            }
          } else if (line.startsWith('FreeSpace=')) {
            final parts = line.split('=');
            if (parts.length == 2) {
              freeSpace = int.tryParse(parts[1].trim()) ?? 0;
            }
          }
        }

        return DiskUsage(
          driveLetter: 'C:',
          totalSize: totalSize,
          usedSize: totalSize - freeSpace,
          freeSize: freeSpace,
        );
      }
    } on Object catch (_) {
      await _logManager.logError(
        'Failed to get C drive usage',
        'CDriveCleanerService',
      );
    }

    return DiskUsage(driveLetter: 'C:', totalSize: 0, usedSize: 0, freeSize: 0);
  }
}