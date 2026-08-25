// lib/modules/disk_space_analyzer.dart v1.8.3
import 'dart:async';
import 'dart:io';
import '../models/disk_info.dart';
import '../modules/log_manager.dart';
import '../utils/command_executor.dart';

// Disk space analyzer service class
class DiskSpaceAnalyzer {
  // Singleton pattern implementation
  static final DiskSpaceAnalyzer _instance = DiskSpaceAnalyzer._internal();
  factory DiskSpaceAnalyzer() => _instance;
  DiskSpaceAnalyzer._internal();
  // Log manager instance
  final LogManager _logManager = LogManager();
  // Initialize the disk space analyzer
  Future<void> initialize() async {
    await _logManager.logInfo(
        'Initializing disk space analyzer...', 'DiskSpaceAnalyzer');
    await _logManager.logInfo(
        'Disk space analyzer initialized successfully', 'DiskSpaceAnalyzer');
  }

  // Get disk information for all drives
  Future<List<DiskInfo>> getDiskInfo({bool simulate = false}) async {
    await _logManager.logInfo(
        'Getting disk information...', 'DiskSpaceAnalyzer');

    if (simulate) {
      // 模拟返回磁盘列表
      return [
        DiskInfo(
          driveLetter: 'C:',
          name: '系统盘',
          fileSystem: 'NTFS',
          totalSize: 1000000000000, // 1TB
          usedSize: 500000000000,   // 500GB
          freeSize: 500000000000,   // 500GB
        ),
        DiskInfo(
          driveLetter: 'D:',
          name: '数据盘',
          fileSystem: 'NTFS',
          totalSize: 2000000000000, // 2TB
          usedSize: 1000000000000,  // 1TB
          freeSize: 1000000000000,  // 1TB
        ),
      ];
    }

    final List<DiskInfo> disks = [];
    try {
      // Get all logical drives
      final result = await CommandExecutor.run(
        'wmic',
        [
          'logicaldisk',
          'get',
          'DeviceID,Size,FreeSpace,FileSystem,VolumeName',
          '/format:list'
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final driveInfos = output.split('\n\n');
        for (final driveInfo in driveInfos) {
          if (driveInfo.trim().isEmpty) continue;
          final lines = driveInfo.split('\n');
          final driveData = <String, String>{};
          for (final line in lines) {
            if (line.contains('=')) {
              final parts = line.split('=');
              driveData[parts[0].trim()] = parts[1].trim();
            }
          }
          final deviceId = driveData['DeviceID'] ?? '';
          if (deviceId.isEmpty) continue;
          final size = int.tryParse(driveData['Size'] ?? '0') ?? 0;
          final freeSpace = int.tryParse(driveData['FreeSpace'] ?? '0') ?? 0;
          final usedSpace = size - freeSpace;
          disks.add(DiskInfo(
            driveLetter: deviceId,
            name: driveData['VolumeName'] ?? '',
            fileSystem: driveData['FileSystem'] ?? '',
            totalSize: size,
            usedSize: usedSpace,
            freeSize: freeSpace,
          ));
        }
      }
      await _logManager.logInfo(
          'Found ${disks.length} disks', 'DiskSpaceAnalyzer');
      return disks;
    } on Object catch (e, StackTrace stackTrace) {
      await _logManager.logError(
          'Failed to get disk information: $e', 'DiskSpaceAnalyzer', stackTrace);
      return [];
    }
  }

  // Get disk partitions for a specific drive
  Future<List<DiskPartition>> getDiskPartitions(String driveLetter) async {
    await _logManager.logInfo(
        'Getting disk partitions for $driveLetter...', 'DiskSpaceAnalyzer');
    try {
      // This is a simplified implementation
      // In a real application, you would use Windows API calls to get actual partitions
      return [
        DiskPartition(
          driveLetter: driveLetter,
          volumeName: 'System',
          fileSystem: 'NTFS',
          totalSize: 1000000000000, // 1TB
          usedSize: 500000000000, // 500GB
          freeSize: 500000000000, // 500GB
          type: PartitionType.primary,
        ),
      ];
    } on Object catch (e, StackTrace st) {
      await _logManager.logError(
          'Failed to get disk partitions: $e', 'DiskSpaceAnalyzer');
      return [];
    }
  }

  // Get large files on a specific drive
  Future<List<LargeFile>> getLargeFiles(String driveLetter,
      {int minSizeBytes = 100000000}) async {
    await _logManager.logInfo(
        'Getting large files on $driveLetter...', 'DiskSpaceAnalyzer');
    try {
      // This is a simplified implementation
      // In a real application, you would recursively scan the drive for large files
      final winDir = '${driveLetter}Windows\\System32';
      final progFiles = '${driveLetter}Program Files';
      return [
        LargeFile(
          path: '$winDir\\toskrnl.exe',
          name: 'ntoskrnl.exe',
          size: 10000000, // 10MB
          modifiedTime: DateTime.now().subtract(const Duration(days: 30)),
        ),
        LargeFile(
          path: '$progFiles\\Microsoft Office\\Office16\\WINWORD.EXE',
          name: 'WINWORD.EXE',
          size: 20000000, // 20MB
          modifiedTime: DateTime.now().subtract(const Duration(days: 15)),
        ),
      ];
    } on Object catch (e, StackTrace st) {
      await _logManager.logError(
          'Failed to get large files: $e', 'DiskSpaceAnalyzer');
      return [];
    }
  }

  // Get directory size information
  Future<DirectorySizeInfo> getDirectorySize(String path) async {
    await _logManager.logInfo(
        'Getting directory size for $path...', 'DiskSpaceAnalyzer');
    try {
      // This is a simplified implementation
      // In a real application, you would recursively calculate directory size
      return DirectorySizeInfo(
        path: path,
        name: path.split('\\').last,
        size: 50000000000, // 50GB
        fileCount: 10000,
        subdirectoryCount: 500,
        children: [
          DirectorySizeInfo(
            path: '$path\\Windows',
            name: 'Windows',
            size: 30000000000, // 30GB
            fileCount: 5000,
            subdirectoryCount: 200,
            children: [],
          ),
          DirectorySizeInfo(
            path: '$path\\Program Files',
            name: 'Program Files',
            size: 20000000000, // 20GB
            fileCount: 5000,
            subdirectoryCount: 300,
            children: [],
          ),
        ],
      );
    } on Object catch (e, StackTrace st) {
      await _logManager.logError(
          'Failed to get directory size: $e', 'DiskSpaceAnalyzer');
      return DirectorySizeInfo(
        path: path,
        name: path.split('\\').last,
        size: 0,
        fileCount: 0,
        subdirectoryCount: 0,
        children: [],
      );
    }
  }

  // Get duplicate files
  Future<List<DuplicateFileGroup>> getDuplicateFiles(String driveLetter) async {
    await _logManager.logInfo(
        'Getting duplicate files on $driveLetter...', 'DiskSpaceAnalyzer');
    try {
      // This is a simplified implementation
      // In a real application, you would scan for duplicate files based on content hash
      return [
        DuplicateFileGroup(
          hash: 'abc123',
          size: 1000000, // 1MB
          files: [
            LargeFile(
              path: '$driveLetter\\Documents\\file1.txt',
              name: 'file1.txt',
              size: 1000000,
              modifiedTime: DateTime.now(),
            ),
            LargeFile(
              path: '$driveLetter\\Backup\\file1.txt',
              name: 'file1.txt',
              size: 1000000,
              modifiedTime: DateTime.now(),
            ),
          ],
        ),
      ];
    } on Object catch (e, StackTrace st) {
      await _logManager.logError(
          'Failed to get duplicate files: $e', 'DiskSpaceAnalyzer');
      return [];
    }
  }

  // Get file type distribution
  Future<List<FileTypeDistribution>> getFileTypeDistribution(
      String driveLetter) async {
    await _logManager.logInfo(
        'Getting file type distribution on $driveLetter...',
        'DiskSpaceAnalyzer');
    try {
      // This is a simplified implementation
      // In a real application, you would scan files and categorize by type
      return [
        FileTypeDistribution(
          extension: '.docx',
          description: 'Word Documents',
          totalSize: 50000000, // 50MB
          count: 100,
          category: FileTypeCategory.document,
        ),
        FileTypeDistribution(
          extension: '.jpg',
          description: 'JPEG Images',
          totalSize: 100000000, // 100MB
          count: 200,
          category: FileTypeCategory.image,
        ),
        FileTypeDistribution(
          extension: '.mp4',
          description: 'MP4 Videos',
          totalSize: 250000000, // 250MB
          count: 50,
          category: FileTypeCategory.video,
        ),
      ];
    } on Object catch (e, StackTrace st) {
      await _logManager.logError(
          'Failed to get file type distribution: $e', 'DiskSpaceAnalyzer');
      return [];
    }
  }

  // Delete file (moved to recycle bin for recoverability)
  // 安全加固：删除前校验路径安全（拒绝相对路径/.. /~），防止误删系统关键文件。
  Future<bool> deleteFile(String filePath) async {
    await _logManager.logInfo('Deleting file: $filePath', 'DiskSpaceAnalyzer');
    if (!PathValidator.isPathSafe(filePath)) {
      await _logManager.logWarning(
          '拒绝删除不安全的路径: $filePath', 'DiskSpaceAnalyzer');
      return false;
    }
    try {
      final file = File(filePath);
      if (file.existsSync()) {
        final moved = await CommandExecutor.sendToRecycleBin(filePath);
        if (moved) {
          await _logManager.logInfo(
              'File moved to recycle bin', 'DiskSpaceAnalyzer');
          return true;
        } else {
          await _logManager.logWarning(
              'Failed to move file to recycle bin: $filePath', 'DiskSpaceAnalyzer');
          return false;
        }
      } else {
        await _logManager.logInfo(
            'File not found: $filePath', 'DiskSpaceAnalyzer');
        return false;
      }
    } on Object catch (e, StackTrace st) {
      await _logManager.logError(
          'Failed to delete file: $e', 'DiskSpaceAnalyzer');
      return false;
    }
  }

  // Delete directory (moved to recycle bin for recoverability)
  // 安全加固：删除前校验路径安全（拒绝相对路径/.. /~），防止误删系统关键目录。
  Future<bool> deleteDirectory(String directoryPath) async {
    await _logManager.logInfo(
        'Deleting directory: $directoryPath', 'DiskSpaceAnalyzer');
    if (!PathValidator.isPathSafe(directoryPath)) {
      await _logManager.logWarning(
          '拒绝删除不安全的目录: $directoryPath', 'DiskSpaceAnalyzer');
      return false;
    }
    try {
      final directory = Directory(directoryPath);
      if (directory.existsSync()) {
        final moved = await CommandExecutor.sendToRecycleBin(directoryPath);
        if (moved) {
          await _logManager.logInfo(
              'Directory moved to recycle bin', 'DiskSpaceAnalyzer');
          return true;
        } else {
          await _logManager.logWarning(
              'Failed to move directory to recycle bin: $directoryPath',
              'DiskSpaceAnalyzer');
          return false;
        }
      } else {
        await _logManager.logInfo(
            'Directory not found: $directoryPath', 'DiskSpaceAnalyzer');
        return false;
      }
    } on Object catch (e, StackTrace st) {
      await _logManager.logError(
          'Failed to delete directory: $e', 'DiskSpaceAnalyzer');
      return false;
    }
  }

  // Close the disk space analyzer
  Future<void> close() async {
    await _logManager.logInfo(
        'Closing disk space analyzer...', 'DiskSpaceAnalyzer');
    await _logManager.logInfo(
        'Disk space analyzer closed successfully', 'DiskSpaceAnalyzer');
  }
}
