// 磁盘/主板/GPU/网络适配器查询（从 system_info_queries.dart 抽离）。
import 'dart:async';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/modules/system_info_parts.dart';

part 'system_hardware_io_query_net.dart';

// 获取磁盘信息列表
Future<List<SystemDiskInfo>> fetchDisksInfo(
  LogManagerErrorSink logError,
) async {
  try {
    final disks = <SystemDiskInfo>[];
    final logicalDiskResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_LogicalDisk | ForEach-Object { "DeviceID=$($_.DeviceID)"; "VolumeName=$($_.VolumeName)"; "FileSystem=$($_.FileSystem)"; "Size=$($_.Size)"; "FreeSpace=$($_.FreeSpace)"; "" }',
      ],
      runInShell: false,
    );
    final logicalDiskOutput = logicalDiskResult.stdout.toString();
    final diskLines = logicalDiskOutput.split('\n');
    Map<String, String>? currentDisk;
    for (final line in diskLines) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentDisk != null && currentDisk.containsKey('DeviceID')) {
          final diskDriveResult = await CommandExecutor.run(
            'powershell',
            [
              '-NoProfile',
              '-NonInteractive',
              '-Command',
              r'Get-CimInstance -ClassName Win32_DiskDrive | ForEach-Object { "Model=$($_.Model)"; "Manufacturer=$($_.Manufacturer)"; "InterfaceType=$($_.InterfaceType)"; "" }',
            ],
            runInShell: false,
          );
          final diskDriveOutput = diskDriveResult.stdout.toString();
          final diskDriveInfo = parseWmiList(diskDriveOutput);
          final driveLetter = currentDisk['DeviceID']!;
          final name = currentDisk['VolumeName'] ?? '';
          final fileSystem = currentDisk['FileSystem'] ?? '';
          final totalSize = int.tryParse(currentDisk['Size'] ?? '0') ?? 0;
          final freeSize = int.tryParse(currentDisk['FreeSpace'] ?? '0') ?? 0;
          final usedSize = totalSize - freeSize;
          if (totalSize > 0) {
            disks.add(
              SystemDiskInfo(
                driveLetter: driveLetter,
                name: name,
                fileSystem: fileSystem,
                totalSize: totalSize,
                usedSize: usedSize,
                freeSize: freeSize,
                model: diskDriveInfo['Model'] ?? 'Unknown',
                manufacturer: diskDriveInfo['Manufacturer'] ?? 'Unknown',
                interfaceType: diskDriveInfo['InterfaceType'] ?? 'Unknown',
              ),
            );
          }
        }
        currentDisk = null;
      } else {
        currentDisk = <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentDisk[parts[0]] = parts[1];
      }
    }
    return disks;
  } on Object catch (e) {
    await logError('获取磁盘信息失败: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取主板信息
Future<MotherboardInfo> fetchMotherboardInfo(
  LogManagerErrorSink logError,
) async {
  try {
    final boardResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_BaseBoard | ForEach-Object { "Product=$($_.Product)"; "Manufacturer=$($_.Manufacturer)"; "SerialNumber=$($_.SerialNumber)"; "" }',
      ],
      runInShell: false,
    );
    final boardInfo = parseWmiList(boardResult.stdout.toString());
    final biosResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_BIOS | ForEach-Object { "SMBIOSBIOSVersion=$($_.SMBIOSBIOSVersion)"; "ReleaseDate=$($_.ReleaseDate)"; "" }',
      ],
      runInShell: false,
    );
    final biosInfo = parseWmiList(biosResult.stdout.toString());
    final motherboardTemperature = await getComponentTemperature(
      'motherboard',
      logError,
    );
    return MotherboardInfo(
      model: boardInfo['Product'] ?? 'Unknown',
      manufacturer: boardInfo['Manufacturer'] ?? 'Unknown',
      biosVersion: biosInfo['SMBIOSBIOSVersion'] ?? 'Unknown',
      biosDate: formatWmiDate(biosInfo['ReleaseDate'] ?? ''),
      chipset: 'Unknown',
      temperature: motherboardTemperature,
    );
  } on Object catch (e) {
    await logError('Failed to get motherboard info: $e', 'SystemInfoMonitor');
    return MotherboardInfo(
      model: 'Unknown',
      manufacturer: 'Unknown',
      biosVersion: 'Unknown',
      biosDate: 'Unknown',
      chipset: 'Unknown',
      temperature: 0.0,
    );
  }
}
