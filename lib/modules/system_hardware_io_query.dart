// lib/modules/system_hardware_io_query.dart v1.8.50
// 磁盘/主板/GPU/网络适配器查询（从 system_info_queries.dart 抽离）。
import 'dart:async';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/modules/system_info_parts.dart';

// 获取磁盘信息列表
Future<List<SystemDiskInfo>> fetchDisksInfo(
  LogManagerErrorSink logError,
) async {
  try {
    final disks = <SystemDiskInfo>[];
    final logicalDiskResult = await CommandExecutor.run('wmic', [
      'logicaldisk',
      'get',
      'DeviceID,VolumeName,FileSystem,Size,FreeSpace',
      '/format:list',
    ], runInShell: false);
    final logicalDiskOutput = logicalDiskResult.stdout.toString();
    final diskLines = logicalDiskOutput.split('\n');
    Map<String, String>? currentDisk;
    for (final line in diskLines) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentDisk != null && currentDisk.containsKey('DeviceID')) {
          final diskDriveResult = await CommandExecutor.run('wmic', [
            'diskdrive',
            'get',
            'Model,Manufacturer,InterfaceType',
            '/format:list',
          ], runInShell: false);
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
  } on Exception catch (e) {
    await logError('获取磁盘信息失败: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取主板信息
Future<MotherboardInfo> fetchMotherboardInfo(
  LogManagerErrorSink logError,
) async {
  try {
    final boardResult = await CommandExecutor.run('wmic', [
      'baseboard',
      'get',
      'Product,Manufacturer,SerialNumber',
      '/format:list',
    ], runInShell: false);
    final boardInfo = parseWmiList(boardResult.stdout.toString());
    final biosResult = await CommandExecutor.run('wmic', [
      'bios',
      'get',
      'SMBIOSBIOSVersion,ReleaseDate',
      '/format:list',
    ], runInShell: false);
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
  } on Exception catch (e) {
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

// 获取显卡信息列表
Future<List<GpuInfo>> fetchGpusInfo(LogManagerErrorSink logError) async {
  try {
    final gpus = <GpuInfo>[];
    final gpuResult = await CommandExecutor.run('wmic', [
      'path',
      'Win32_VideoController',
      'get',
      'Name,AdapterRAM,DriverVersion',
      '/format:list',
    ], runInShell: false);
    final gpuOutput = gpuResult.stdout.toString();
    Map<String, String>? currentGpu;
    for (final line in gpuOutput.split('\n')) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentGpu != null && currentGpu.containsKey('Name')) {
          final model = currentGpu['Name']!;
          final memorySize = int.tryParse(currentGpu['AdapterRAM'] ?? '0') ?? 0;
          final driverVersion = currentGpu['DriverVersion'] ?? 'Unknown';
          final manufacturer = inferGpuManufacturer(model);
          final temperature = await getComponentTemperature('gpu', logError);
          gpus.add(
            GpuInfo(
              model: model,
              manufacturer: manufacturer,
              memorySize: memorySize,
              driverVersion: driverVersion,
              temperature: temperature,
              usage: 0.0,
            ),
          );
        }
        currentGpu = null;
      } else {
        currentGpu ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentGpu[parts[0]] = parts[1];
      }
    }
    return gpus;
  } on Exception catch (e) {
    await logError('Failed to get GPUs info: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取网络适配器信息列表
Future<List<NetworkAdapter>> fetchNetworkAdapters(
  LogManagerErrorSink logError,
) async {
  try {
    final adapters = <NetworkAdapter>[];
    final adapterResult = await CommandExecutor.run('wmic', [
      'nic',
      'get',
      'Name,Manufacturer,NetConnectionID,MACAddress,Speed',
      '/format:list',
    ], runInShell: false);
    final adapterOutput = adapterResult.stdout.toString();
    Map<String, String>? currentAdapter;
    for (final line in adapterOutput.split('\n')) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        if (currentAdapter != null && currentAdapter.containsKey('Name')) {
          if (currentAdapter['Name']!.toLowerCase().contains('virtual') ||
              currentAdapter['Name']!.toLowerCase().contains('microsoft')) {
            continue;
          }
          final ipResult = await CommandExecutor.run('ipconfig', [
            '/all',
          ], runInShell: false);
          final ipOutput = ipResult.stdout.toString();
          final ipAddress = getIpAddressForAdapter(
            ipOutput,
            currentAdapter['NetConnectionID'] ?? '',
          );
          adapters.add(
            NetworkAdapter(
              name: currentAdapter['Name'] ?? 'Unknown',
              manufacturer: currentAdapter['Manufacturer'] ?? 'Unknown',
              interfaceType: 'Ethernet',
              ipAddress: ipAddress,
              macAddress: currentAdapter['MACAddress'] ?? 'Unknown',
              status: currentAdapter['NetConnectionStatus'] ?? 'Unknown',
              speed: int.tryParse(currentAdapter['Speed'] ?? '0') ?? 0,
              driverVersion: 'Unknown',
            ),
          );
        }
        currentAdapter = null;
      } else {
        currentAdapter ??= <String, String>{};
        final parts = trimmedLine.split('=');
        if (parts.length == 2) currentAdapter[parts[0]] = parts[1];
      }
    }
    return adapters;
  } on Exception catch (e) {
    await logError('Failed to get network adapters: $e', 'SystemInfoMonitor');
    return [];
  }
}
