// 硬件查询·GPU 与网络适配器信息获取。
part of 'system_hardware_io_query.dart';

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
  } on Object catch (e) {
    await logError('Failed to get GPUs info: $e', 'SystemInfoMonitor');
    return [];
  }
}

// 获取网络适配器信息列表
Future<List<SystemNetworkAdapter>> fetchNetworkAdapters(
  LogManagerErrorSink logError,
) async {
  try {
    final adapters = <SystemNetworkAdapter>[];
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
            SystemNetworkAdapter(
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
  } on Object catch (e) {
    await logError('Failed to get network adapters: $e', 'SystemInfoMonitor');
    return [];
  }
}
