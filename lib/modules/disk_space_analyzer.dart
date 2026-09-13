import 'dart:async';
import 'dart:io';
import 'package:sysmaster_pro/models/disk_info.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

part 'disk_space_analyzer_query_mixin.dart';
part 'disk_space_analyzer_file_ops_mixin.dart';
// Disk space analyzer service class
class DiskSpaceAnalyzer with DiskSpaceAnalyzerQueryMixin, DiskSpaceAnalyzerDeleteMixin {
  // Singleton pattern implementation
  static final DiskSpaceAnalyzer _instance = DiskSpaceAnalyzer._internal();
  factory DiskSpaceAnalyzer() => _instance;
  DiskSpaceAnalyzer._internal();
  // Log manager instance
  @override
  final LogManager _logManager = LogManager();
  // Initialize the disk space analyzer
  Future<void> initialize() async {
    await _logManager.logInfo(
      'Initializing disk space analyzer...',
      'DiskSpaceAnalyzer',
    );
    await _logManager.logInfo(
      'Disk space analyzer initialized successfully',
      'DiskSpaceAnalyzer',
    );
  }

  // Get disk information for all drives
  Future<List<DiskInfo>> getDiskInfo({bool simulate = false}) async {
    await _logManager.logInfo(
      'Getting disk information...',
      'DiskSpaceAnalyzer',
    );

    if (simulate) {
      // 模拟返回磁盘列表
      return [
        DiskInfo(
          driveLetter: 'C:',
          name: '系统盘',
          fileSystem: 'NTFS',
          totalSize: 1000000000000, // 1TB
          usedSize: 500000000000, // 500GB
          freeSize: 500000000000, // 500GB
        ),
        DiskInfo(
          driveLetter: 'D:',
          name: '数据盘',
          fileSystem: 'NTFS',
          totalSize: 2000000000000, // 2TB
          usedSize: 1000000000000, // 1TB
          freeSize: 1000000000000, // 1TB
        ),
      ];
    }

    final List<DiskInfo> disks = [];
    try {
      // Get all logical drives
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Get-CimInstance -ClassName Win32_LogicalDisk | ForEach-Object { "DeviceID=$($_.DeviceID)"; "Size=$($_.Size)"; "FreeSpace=$($_.FreeSpace)"; "FileSystem=$($_.FileSystem)"; "VolumeName=$($_.VolumeName)"; "" }',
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
          disks.add(
            DiskInfo(
              driveLetter: deviceId,
              name: driveData['VolumeName'] ?? '',
              fileSystem: driveData['FileSystem'] ?? '',
              totalSize: size,
              usedSize: usedSpace,
              freeSize: freeSpace,
            ),
          );
        }
      }
      await _logManager.logInfo(
        'Found ${disks.length} disks',
        'DiskSpaceAnalyzer',
      );
      return disks;
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to get disk information: $e',
        'DiskSpaceAnalyzer',
        st,
      );
      return [];
    }
  }
}
