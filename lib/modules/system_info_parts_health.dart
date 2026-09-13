// 系统信息·健康评估组：性能评分/健康建议/总体状态/GPU厂商推断。
part of 'system_info_parts.dart';

// 计算综合性能评分（0-100）。
int calculatePerformanceScore(
  double cpuUsage,
  double memoryUsage,
  Map<String, double> diskUsage,
  double cpuTemperature,
) {
  final cpuScore = 100 - cpuUsage;
  final memoryScore = 100 - memoryUsage;
  double diskScore = 100.0;
  for (final usage in diskUsage.values) {
    final driveScore = 100 - usage;
    if (driveScore < diskScore) {
      diskScore = driveScore;
    }
  }
  double temperatureScore = 100.0;
  if (cpuTemperature > 80) {
    temperatureScore = 0.0;
  } else if (cpuTemperature > 65) {
    temperatureScore = 100 - ((cpuTemperature - 65) / 15) * 100;
  }
  final totalScore =
      (cpuScore + memoryScore + diskScore + temperatureScore) / 4;
  return totalScore.round();
}

// 根据各项状态生成健康建议。
List<String> generateHealthSuggestions(
  String cpuStatus,
  String memoryStatus,
  String diskStatus,
) {
  final suggestions = <String>[];
  if (cpuStatus == 'high') {
    suggestions.add('CPU使用率过高，建议关闭不需要的程序或考虑升级CPU');
  } else if (cpuStatus == 'warning') {
    suggestions.add('CPU使用率较高，建议关闭不需要的程序');
  }
  if (memoryStatus == 'high') {
    suggestions.add('内存使用率过高，建议关闭不需要的程序或考虑增加内存');
  } else if (memoryStatus == 'warning') {
    suggestions.add('内存使用率较高，建议关闭不需要的程序');
  }
  if (diskStatus == 'high') {
    suggestions.add('磁盘空间不足，建议清理垃圾或考虑更换更大的硬盘');
  } else if (diskStatus == 'warning') {
    suggestions.add('磁盘空间不足，建议清理垃圾');
  }
  return suggestions;
}

// 根据各状态确定总体状态（取最严重）。
String determineOverallStatus(List<String> statuses) {
  if (statuses.contains('high')) {
    return 'high';
  } else if (statuses.contains('warning')) {
    return 'warning';
  } else {
    return 'normal';
  }
}

// 根据显卡型号推断厂商。
String inferGpuManufacturer(String model) {
  final lower = model.toLowerCase();
  if (lower.contains('nvidia')) {
    return 'NVIDIA';
  } else if (lower.contains('amd')) {
    return 'AMD';
  } else if (lower.contains('intel')) {
    return 'Intel';
  }
  return 'Unknown';
}

// 获取组件温度（cpu/gpu/motherboard/hdd）。
Future<double> getComponentTemperature(
  String component,
  LogManagerErrorSink logError,
) async {
  try {
    switch (component.toLowerCase()) {
      case 'cpu':
        // CPU 温度暂不支持（Windows 无统一 WMI 温度源），返回 0 由调用方标注"不支持"。
        return 0.0;
      case 'gpu':
        try {
          final gpuResult = await CommandExecutor.run('nvidia-smi', [
            '--query-gpu=temperature.gpu',
            '--format=csv,noheader,nounits',
          ], runInShell: false);
          if (gpuResult.exitCode == 0) {
            final tempStr = gpuResult.stdout.toString().trim();
            return double.tryParse(tempStr) ?? 0.0;
          }
        } on Object catch (_) {
          // 忽略 nvidia-smi 命令错误
        }
        return 0.0;
      case 'motherboard':
        try {
          final moboResult = await CommandExecutor.run(
            'powershell',
            [
              '-NoProfile',
              '-NonInteractive',
              '-Command',
              'Get-CimInstance -ClassName Win32_TemperatureProbe '
                  '-Filter "DeviceID LIKE \'%MB%\' OR DeviceID LIKE \'%Motherboard%\'" '
                  '| ForEach-Object { "CurrentReading=\$(\$_.CurrentReading)"; "" }',
            ],
            runInShell: false,
          );
          final moboOutput = moboResult.stdout.toString();
          for (final line in moboOutput.split('\n')) {
            if (line.startsWith('CurrentReading')) {
              final temp = int.tryParse(line.split('=')[1].trim()) ?? 0;
              return temp / 10.0;
            }
          }
        } on Object catch (_) {
          // 忽略错误
        }
        return 0.0;
      case 'hdd':
        // 硬盘温度简化实现，当前返回 0。
        return 0.0;
      default:
        return 0.0;
    }
  } on Object catch (e) {
    await logError(
      'Failed to get $component temperature: $e',
      'SystemInfoMonitor',
    );
    return 0.0;
  }
}

// 错误日志回调签名（message, location），避免 parts 模块直接依赖 LogManager。
typedef LogManagerErrorSink =
    Future<void> Function(String message, String location);
