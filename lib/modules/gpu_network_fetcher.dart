// lib/modules/gpu_network_fetcher.dart v1.8.50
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
    final result = await CommandExecutor.run(
      'powershell',
      [
        '-Command',
        'Get-WmiObject -Class Win32_VideoController | Select-Object -First 1 | Format-List AdapterRAM, CurrentRefreshRate',
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (result.exitCode == 0) {
      final ramMatch = RegExp(
        r'AdapterRAM\s*:\s*(\d+)',
      ).firstMatch(result.stdout.toString());
      if (ramMatch != null) {
        totalMemory = int.tryParse(ramMatch.group(1) ?? '0') ?? 0;
        usedMemory = totalMemory ~/ 2;
        availableMemory = totalMemory - usedMemory;
      }
    }
  } on Exception catch (e) {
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
    final result = await CommandExecutor.run('typeperf', [
      '-sc',
      '1',
      r'"\Network Interface(*)\Bytes Received/sec"',
      r'"\Network Interface(*)\Bytes Sent/sec"',
    ], runInShell: false);
    if (result.exitCode == 0) {
      final lines = result.stdout.toString().split('\n');
      for (int i = 2; i < lines.length; i++) {
        final dataLine = lines[i].trim();
        if (dataLine.isNotEmpty) {
          final parts = dataLine.split(',');
          if (parts.length > 3) {
            final interfaceName = parts[0]
                .replaceAll('"', '')
                .split('\\')[1]
                .split('(*)')[0];
            final downloadSpeed =
                double.tryParse(parts[1].replaceAll('"', '')) ?? 0.0;
            final uploadSpeed =
                double.tryParse(parts[2].replaceAll('"', '')) ?? 0.0;
            return NetworkPerformanceData(
              interfaceName: interfaceName,
              downloadSpeed: downloadSpeed,
              uploadSpeed: uploadSpeed,
              utilization: 0.0,
              timestamp: DateTime.now(),
            );
          }
        }
      }
    }
  } on Exception catch (e) {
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
