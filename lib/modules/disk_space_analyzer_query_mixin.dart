// 磁盘分析·查询组：大文件/目录体积/重复文件/文件类型分布。
part of 'disk_space_analyzer.dart';

mixin DiskSpaceAnalyzerQueryMixin {
  // 宿主类字段（part 同库私有可见；由 DiskSpaceAnalyzer 的 final 字段实现）
  LogManager get _logManager;

  // Get large files on a specific drive
  Future<List<LargeFile>> getLargeFiles(
    String driveLetter, {
    int minSizeBytes = 100000000,
  }) async {
    await _logManager.logInfo(
      'Getting large files on $driveLetter...',
      'DiskSpaceAnalyzer',
    );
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
          fileType: 'exe',
        ),
        LargeFile(
          path: '$progFiles\\Microsoft Office\\Office16\\WINWORD.EXE',
          name: 'WINWORD.EXE',
          size: 20000000, // 20MB
          modifiedTime: DateTime.now().subtract(const Duration(days: 15)),
          fileType: 'exe',
        ),
      ];
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get large files: $e',
        'DiskSpaceAnalyzer',
      );
      return [];
    }
  }

  // Get directory size information
  Future<DirectorySizeInfo> getDirectorySize(String path) async {
    await _logManager.logInfo(
      'Getting directory size for $path...',
      'DiskSpaceAnalyzer',
    );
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
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get directory size: $e',
        'DiskSpaceAnalyzer',
      );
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
      'Getting duplicate files on $driveLetter...',
      'DiskSpaceAnalyzer',
    );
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
              fileType: 'txt',
            ),
            LargeFile(
              path: '$driveLetter\\Backup\\file1.txt',
              name: 'file1.txt',
              size: 1000000,
              modifiedTime: DateTime.now(),
              fileType: 'txt',
            ),
          ],
        ),
      ];
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get duplicate files: $e',
        'DiskSpaceAnalyzer',
      );
      return [];
    }
  }

  // Get file type distribution
  Future<List<FileTypeDistribution>> getFileTypeDistribution(
    String driveLetter,
  ) async {
    await _logManager.logInfo(
      'Getting file type distribution on $driveLetter...',
      'DiskSpaceAnalyzer',
    );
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
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get file type distribution: $e',
        'DiskSpaceAnalyzer',
      );
      return [];
    }
  }
}
