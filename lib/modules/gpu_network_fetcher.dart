// GPU 与网络性能数据采集（从 performance_data_fetchers.dart 抽离）。
import 'dart:convert';
import 'package:sysmaster_pro/models/performance_data.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/modules/cpu_performance_fetcher.dart'
    show PerfLogError;

// 获取 GPU 性能数据
Future<GpuPerformanceData> fetchGpuPerformanceData(
  PerfLogError logError,
) async {
  double usage = 0.0;
  double temperature = 0.0;
  int frequency = 0;
  int totalMemory = 0;
  int usedMemory = 0;
  int availableMemory = 0;
  try {
    // Get-WmiObject 在 PowerShell 7+ 已移除，改用 Get-CimInstance（Win10/11 均可用）
    final result = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        'Get-CimInstance -ClassName Win32_VideoController | '
            'Select-Object -First 1 AdapterRAM,CurrentRefreshRate | ConvertTo-Json',
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
      timeout: const Duration(seconds: 15),
    );
    if (result.exitCode == 0) {
      final text = result.stdout.toString().trim();
      if (text.isNotEmpty) {
        final json = jsonDecode(text) as Map<String, dynamic>;
        final ram = (json['AdapterRAM'] as num?)?.toInt() ?? 0;
        if (ram > 0) {
          totalMemory = ram;
          usedMemory = totalMemory ~/ 2;
          availableMemory = totalMemory - usedMemory;
        }
      }
    }
  } on Object catch (e) {
    await logError(
      'Failed to get GPU data using PowerShell: $e',
      'PerformanceMonitor',
    );
  }
  return GpuPerformanceData(
    usage: usage,
    temperature: temperature,
    frequency: frequency,
    totalMemory: totalMemory,
    usedMemory: usedMemory,
    availableMemory: availableMemory,
    timestamp: DateTime.now(),
  );
}

// 获取网络性能数据
Future<NetworkPerformanceData> fetchNetworkPerformanceData(
  PerfLogError logError,
) async {
  try {
    // typeperf 计数器路径不要带外层引号（runInShell:false 时引号会作为路径一部分）
    final result = await CommandExecutor.run('typeperf', [
      '-sc',
      '1',
      r'\Network Interface(*)\Bytes Received/sec',
      r'\Network Interface(*)\Bytes Sent/sec',
    ], runInShell: false);
    if (result.exitCode == 0) {
      String interfaceName = 'Ethernet';
      double download = 0.0;
      double upload = 0.0;
      for (final line in result.stdout.toString().split('\n')) {
        final dataLine = line.trim();
        if (dataLine.isEmpty) continue;
        final parts = dataLine.split(',');
        // header 行：含反斜杠的计数器路径（接口名在 Network Interface(...) 中，
        // 不要用 split('\\') 取段——计数器路径通常以 \\MACHINE\... 开头，
        // 按段取会得到空字符串。统一用正则提取括号内的实例名更稳健。
        if (parts.length >= 2 &&
            parts.any((p) => p.contains('Network Interface'))) {
          final rawName = parts[1].replaceAll('"', '');
          final instance = RegExp(r'Network Interface\(([^)]*)\)')
              .firstMatch(rawName)
              ?.group(1);
          if (instance != null && instance.isNotEmpty) {
            interfaceName = instance;
          }
          continue;
        }
        // 数据行：第一字段为时间戳，其余为数值（Bytes/sec）
        if (parts.length >= 3) {
          download = double.tryParse(parts[1].replaceAll('"', '')) ?? 0.0;
          upload = double.tryParse(parts[2].replaceAll('"', '')) ?? 0.0;
        }
      }
      return NetworkPerformanceData(
        interfaceName: interfaceName,
        downloadSpeed: download,
        uploadSpeed: upload,
        utilization: 0.0,
        timestamp: DateTime.now(),
      );
    }
  } on Object catch (e) {
    await logError('Failed to get network data: $e', 'PerformanceMonitor');
  }
  return NetworkPerformanceData(
    interfaceName: 'Ethernet',
    downloadSpeed: 0,
    uploadSpeed: 0,
    utilization: 0,
    timestamp: DateTime.now(),
  );
}
