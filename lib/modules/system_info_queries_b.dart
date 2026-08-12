// lib/modules/system_info_queries_b.dart v1.6.3
// 系统信息查询（磁盘/主板/显卡）。从 system_info_queries.dart 拆分。
import '../models/system_info.dart';
import '../utils/command_executor.dart';
import 'system_info_parts.dart';

// 获取磁盘信息列表
Future<List<SystemDiskInfo>> fetchDisksInfo(LogManagerErrorSink logError) async {
  try {
    final disks = <SystemDiskInfo>[];
    final logicalDiskResult = await CommandExecutor.run('wmic',
        ['logicaldisk', 'get', 'DeviceID,VolumeName,FileSystem,Size,FreeSpace', '/format:list'],
        runInShell: false);
    final diskLines = logicalDiskResult.stdout.toString().split('\n');
    Map<String, String>? currentDisk;
    for (final line in diskLines) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentDisk != null && currentDisk.containsKey('DeviceID')) {
          final diskDriveResult = await CommandExecutor.run(
              'wmic', ['diskdrive', 'get', 'Model,Manufacturer,InterfaceType', '/format:list'],
              runInShell: false);
          final diskDriveInfo = parseWmiList(diskDriveResult.stdout.toString());
          final totalSize = int.tryParse(currentDisk['Size'] ?? '0') ?? 0;
          final freeSize = int.tryParse(currentDisk['FreeSpace'] ?? '0') ?? 0;
          if (totalSize > 0) {
            disks.add(SystemDiskInfo(
              driveLetter: currentDisk['DeviceID']!,
              name: currentDisk['VolumeName'] ?? '',
              fileSystem: currentDisk['FileSystem'] ?? '',
              totalSize: totalSize, usedSize: totalSize - freeSize, freeSize: freeSize,
              model: diskDriveInfo['Model'] ?? 'Unknown',
              manufacturer: diskDriveInfo['Manufacturer'] ?? 'Unknown',
              interfaceType: diskDriveInfo['InterfaceType'] ?? 'Unknown',
            ));
          }
        }
        currentDisk = null;
      } else {
        currentDisk ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentDisk[parts[0]] = parts[1];
      }
    }
    return disks;
  } catch (e, stackTrace) {
    await logError('获取磁盘信息失败: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取主板信息
Future<MotherboardInfo> fetchMotherboardInfo(LogManagerErrorSink logError) async {
  try {
    final boardResult = await CommandExecutor.run(
        'wmic', ['baseboard', 'get', 'Product,Manufacturer,SerialNumber', '/format:list'], runInShell: false);
    final boardInfo = parseWmiList(boardResult.stdout.toString());
    final biosResult = await CommandExecutor.run(
        'wmic', ['bios', 'get', 'SMBIOSBIOSVersion,ReleaseDate', '/format:list'], runInShell: false);
    final biosInfo = parseWmiList(biosResult.stdout.toString());
    final motherboardTemperature = await getComponentTemperature('motherboard', logError);
    return MotherboardInfo(
      model: boardInfo['Product'] ?? 'Unknown', manufacturer: boardInfo['Manufacturer'] ?? 'Unknown',
      biosVersion: biosInfo['SMBIOSBIOSVersion'] ?? 'Unknown', biosDate: formatWmiDate(biosInfo['ReleaseDate'] ?? ''),
      chipset: 'Unknown', temperature: motherboardTemperature,
    );
  } catch (e, stackTrace) {
    await logError('Failed to get motherboard info: $e', 'SystemInfoMonitor');
    return MotherboardInfo(model: 'Unknown', manufacturer: 'Unknown', biosVersion: 'Unknown',
        biosDate: 'Unknown', chipset: 'Unknown', temperature: 0.0);
  }
}

// 获取显卡信息列表
Future<List<GpuInfo>> fetchGpusInfo(LogManagerErrorSink logError) async {
  try {
    final gpus = <GpuInfo>[];
    final gpuResult = await CommandExecutor.run(
        'wmic', ['path', 'Win32_VideoController', 'get', 'Name,AdapterRAM,DriverVersion', '/format:list'],
        runInShell: false);
    Map<String, String>? currentGpu;
    for (final line in gpuResult.stdout.toString().split('\n')) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentGpu != null && currentGpu.containsKey('Name')) {
          final model = currentGpu['Name']!;
          final temperature = await getComponentTemperature('gpu', logError);
          gpus.add(GpuInfo(
            model: model, manufacturer: inferGpuManufacturer(model),
            memorySize: int.tryParse(currentGpu['AdapterRAM'] ?? '0') ?? 0,
            driverVersion: currentGpu['DriverVersion'] ?? 'Unknown',
            temperature: temperature, usage: 0.0,
          ));
        }
        currentGpu = null;
      } else {
        currentGpu ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentGpu[parts[0]] = parts[1];
      }
    }
    return gpus;
  } catch (e, stackTrace) {
    await logError('Failed to get GPUs info: $e', 'SystemInfoMonitor');
    return [];
  }
}
