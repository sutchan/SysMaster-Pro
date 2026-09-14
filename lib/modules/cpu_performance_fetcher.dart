// CPU 性能数据采集（从 performance_data_fetchers.dart 抽离）。
import 'dart:convert';
import 'package:sysmaster_pro/models/performance_data.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

// 错误日志回调类型，避免本模块直接依赖 LogManager
typedef PerfLogError = Future<void> Function(String message, String location);

// 获取 CPU 性能数据
Future<CpuPerformanceData> fetchCpuPerformanceData(
  PerfLogError logError,
) async {
  double usage = 0.0;
  List<double> coreUsages = [];
  double frequency = 0.0;
  double temperature = 0.0;
  int coreCount = 0;

  try {
    final coreResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        'Get-CimInstance -ClassName Win32_Processor | '
            'Measure-Object -Property NumberOfLogicalProcessors -Sum | '
            'Select-Object -ExpandProperty Sum',
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
      timeout: const Duration(seconds: 15),
    );
    if (coreResult.exitCode == 0) {
      coreCount = int.tryParse(coreResult.stdout.toString().trim()) ?? 0;
    }

    final result = await CommandExecutor.run(
      'powershell',
      [
        '-Command',
        '\$samples = Get-Counter -Counter "Processor(_Total)% Processor Time" -SampleInterval 0.5 -MaxSamples 2; \$samples.CounterSamples | Select-Object -ExpandProperty CookedValue | Measure-Object -Average | Select-Object -ExpandProperty Average',
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (result.exitCode == 0) {
      usage = double.tryParse(result.stdout.toString().trim()) ?? 0.0;
    }

    if (coreCount > 0) {
      final coresResult = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          'Get-Counter -Counter "Processor(*)% Processor Time" -SampleInterval 0.5 -MaxSamples 2 | Where-Object { \$_.CounterSamples.Path -notlike "*_Total*" } | ForEach-Object { \$_.CounterSamples | Select-Object -ExpandProperty CookedValue } | Measure-Object -Average | Select-Object -ExpandProperty Average',
        ],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (coresResult.exitCode == 0) {
        for (final line in coresResult.stdout.toString().trim().split('\n')) {
          final coreUsage = double.tryParse(line.trim());
          if (coreUsage != null) coreUsages.add(coreUsage);
        }
      }
    }
  } on Object catch (e) {
    await logError(
      'Failed to get CPU data using PowerShell: $e',
      'PerformanceMonitor',
    );
    try {
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          // Get-WmiObject 在 PowerShell 7+ 已移除，改用 Get-CimInstance（Win10/11 均可用）
          'Get-CimInstance -ClassName Win32_Processor | '
              'Measure-Object -Property LoadPercentage -Average | '
              'Select-Object -ExpandProperty Average',
        ],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
        timeout: const Duration(seconds: 10),
      );
      if (result.exitCode == 0) {
        final match = RegExp(r'(\d+(?:\.\d+)?)')
            .firstMatch(result.stdout.toString());
        if (match != null) {
          usage = double.tryParse(match.group(1) ?? '0') ?? 0.0;
        }
      }
    } on Object catch (wmiError) {
      await logError(
        'Failed to get CPU data using WMI: $wmiError',
        'PerformanceMonitor',
      );
    }
  }

  try {
    final freqResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_Processor | ForEach-Object { "CurrentClockSpeed=$($_.CurrentClockSpeed)"; "MaxClockSpeed=$($_.MaxClockSpeed)"; "" }',
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (freqResult.exitCode == 0) {
      final currentFreqMatch = RegExp(
        r'CurrentClockSpeed=(\d+)',
      ).firstMatch(freqResult.stdout.toString());
      if (currentFreqMatch != null) {
        frequency = double.tryParse(currentFreqMatch.group(1) ?? '0') ?? 0.0;
      }
    }
  } on Object catch (e) {
    await logError('Failed to get CPU frequency: $e', 'PerformanceMonitor');
  }

  try {
    final tempResult = await CommandExecutor.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Get-CimInstance -ClassName Win32_TemperatureProbe | ForEach-Object { "CurrentReading=$($_.CurrentReading)"; "" }',
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (tempResult.exitCode == 0) {
      final tempMatch = RegExp(
        r'CurrentReading=(\d+)',
      ).firstMatch(tempResult.stdout.toString());
      if (tempMatch != null) {
        temperature =
            (double.tryParse(tempMatch.group(1) ?? '0') ?? 0.0) / 10.0;
      }
    }
  } on Object catch (_) {
    // 忽略温度获取错误
  }

  usage = usage.clamp(0.0, 100.0);
  return CpuPerformanceData(
    usage: usage,
    coreUsages: coreUsages,
    frequency: frequency.toInt(),
    temperature: temperature,
    startTime: DateTime.now(),
    timestamp: DateTime.now(),
  );
}
