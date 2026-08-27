// lib/modules/cpu_performance_fetcher.dart v1.8.52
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
        '-Command',
        'Get-WmiObject -Class Win32_Processor | Select-Object -ExpandProperty NumberOfLogicalProcessors',
      ],
      runInShell: false,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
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
  } on Exception catch (e) {
    await logError(
      'Failed to get CPU data using PowerShell: $e',
      'PerformanceMonitor',
    );
    try {
      final result = await CommandExecutor.run(
        'wmic',
        ['cpu', 'get', 'LoadPercentage', '/Format:Value'],
        runInShell: false,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode == 0) {
        final match = RegExp(
          r'LoadPercentage=(\d+)',
        ).firstMatch(result.stdout.toString());
        if (match != null) {
          usage = double.tryParse(match.group(1) ?? '0') ?? 0.0;
        }
      }
    } on Exception catch (wmicError) {
      await logError(
        'Failed to get CPU data using WMI: $wmicError',
        'PerformanceMonitor',
      );
    }
  }

  try {
    final freqResult = await CommandExecutor.run(
      'wmic',
      ['cpu', 'get', 'CurrentClockSpeed,MaxClockSpeed', '/format:list'],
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
  } on Exception catch (e) {
    await logError('Failed to get CPU frequency: $e', 'PerformanceMonitor');
  }

  try {
    final tempResult = await CommandExecutor.run(
      'wmic',
      [
        'path',
        'Win32_TemperatureProbe',
        'get',
        'CurrentReading',
        '/format:list',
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
  } on Exception catch (_) {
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
