// 磁盘分析·文件操作组：删除文件/目录（回收站软删除）与生命周期。
part of 'disk_space_analyzer.dart';

mixin DiskSpaceAnalyzerDeleteMixin {
  // 宿主类字段（part 同库私有可见；由 DiskSpaceAnalyzer 的 final 字段实现）
  LogManager get _logManager;

  // Delete file (moved to recycle bin for recoverability)
  // 安全加固：删除前校验路径安全（拒绝相对路径/.. /~），防止误删系统关键文件。
  Future<bool> deleteFile(String filePath) async {
    await _logManager.logInfo('Deleting file: $filePath', 'DiskSpaceAnalyzer');
    if (!PathValidator.isPathSafe(filePath)) {
      await _logManager.logWarning(
        '拒绝删除不安全的路径: $filePath',
        'DiskSpaceAnalyzer',
      );
      return false;
    }
    try {
      final file = File(filePath);
      if (file.existsSync()) {
        final moved = await CommandExecutor.sendToRecycleBin(filePath);
        if (moved) {
          await _logManager.logInfo(
            'File moved to recycle bin',
            'DiskSpaceAnalyzer',
          );
          return true;
        } else {
          await _logManager.logWarning(
            'Failed to move file to recycle bin: $filePath',
            'DiskSpaceAnalyzer',
          );
          return false;
        }
      } else {
        await _logManager.logInfo(
          'File not found: $filePath',
          'DiskSpaceAnalyzer',
        );
        return false;
      }
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to delete file: $e',
        'DiskSpaceAnalyzer',
      );
      return false;
    }
  }

  // Delete directory (moved to recycle bin for recoverability)
  // 安全加固：删除前校验路径安全（拒绝相对路径/.. /~），防止误删系统关键目录。
  Future<bool> deleteDirectory(String directoryPath) async {
    await _logManager.logInfo(
      'Deleting directory: $directoryPath',
      'DiskSpaceAnalyzer',
    );
    if (!PathValidator.isPathSafe(directoryPath)) {
      await _logManager.logWarning(
        '拒绝删除不安全的目录: $directoryPath',
        'DiskSpaceAnalyzer',
      );
      return false;
    }
    try {
      final directory = Directory(directoryPath);
      if (directory.existsSync()) {
        final moved = await CommandExecutor.sendToRecycleBin(directoryPath);
        if (moved) {
          await _logManager.logInfo(
            'Directory moved to recycle bin',
            'DiskSpaceAnalyzer',
          );
          return true;
        } else {
          await _logManager.logWarning(
            'Failed to move directory to recycle bin: $directoryPath',
            'DiskSpaceAnalyzer',
          );
          return false;
        }
      } else {
        await _logManager.logInfo(
          'Directory not found: $directoryPath',
          'DiskSpaceAnalyzer',
        );
        return false;
      }
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to delete directory: $e',
        'DiskSpaceAnalyzer',
      );
      return false;
    }
  }

  // Close the disk space analyzer
  Future<void> close() async {
    await _logManager.logInfo(
      'Closing disk space analyzer...',
      'DiskSpaceAnalyzer',
    );
    await _logManager.logInfo(
      'Disk space analyzer closed successfully',
      'DiskSpaceAnalyzer',
    );
  }
}
