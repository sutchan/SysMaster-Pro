// lib/modules/system_info_parts.dart v1.8.50
// 系统信息监控的纯函数与解析/评估逻辑抽离模块。
// 仅被 system_info_monitor.dart 内部使用，无对外公开 API 变更。
import 'package:sysmaster_pro/utils/command_executor.dart';

// 解析 wmic /format:list 输出为键值对 map（忽略空行）。
Map<String, String> parseWmiList(String output) {
  final result = <String, String>{};
  for (final line in output.split('\n')) {
    final parts = line.split('=');
    if (parts.length == 2) {
      result[parts[0].trim()] = parts[1].trim();
    }
  }
  return result;
}

// 从多组 wmic /format:list 输出中按空行分块解析对象列表。
// 每个块以空行分隔，块内以 key=value 形式存在；通过 hasKey 判断是否为有效块。
List<Map<String, String>> parseWmiBlocks(String output, String hasKey) {
  final blocks = <Map<String, String>>[];
  Map<String, String>? current;
  for (final line in output.split('\n')) {
    final trimmedLine = line.trim();
    if (trimmedLine.isEmpty) {
      if (current != null && current.containsKey(hasKey)) {
        blocks.add(current);
      }
      current = null;
    } else {
      current ??= <String, String>{};
      final parts = trimmedLine.split('=');
      if (parts.length == 2) {
        current[parts[0]] = parts[1];
      }
    }
  }
  return blocks;
}

// 根据内存类型代码获取内存类型字符串。
String getMemoryTypeString(int memoryType) {
  const memoryTypeMap = {
    0: 'Unknown',
    1: 'Other',
    2: 'DRAM',
    3: 'Synchronous DRAM',
    4: 'Cache DRAM',
    5: 'EDO',
    6: 'EDRAM',
    7: 'VRAM',
    8: 'SRAM',
    9: 'RAM',
    10: 'ROM',
    11: 'Flash',
    12: 'EEPROM',
    13: 'FEPROM',
    14: 'EPROM',
    15: 'CDRAM',
    16: '3DRAM',
    17: 'SDRAM',
    18: 'SGRAM',
    19: 'RDRAM',
    20: 'DDR',
    21: 'DDR2',
    22: 'DDR2 FB-DIMM',
    24: 'DDR3',
    26: 'DDR4',
    27: 'LPDDR',
    28: 'LPDDR2',
    29: 'LPDDR3',
    30: 'LPDDR4',
  };
  return memoryTypeMap[memoryType] ?? 'Unknown';
}

// 从 ipconfig 输出中获取指定适配器的 IPv4 地址。
String getIpAddressForAdapter(String ipOutput, String adapterName) {
  if (adapterName.isEmpty) return 'Unknown';
  final lines = ipOutput.split('\n');
  var foundAdapter = false;
  for (final line in lines) {
    if (line.contains(adapterName)) {
      foundAdapter = true;
    } else if (foundAdapter && line.trim().startsWith('IPv4 Address')) {
      final parts = line.split(':');
      if (parts.length > 1) {
        return parts[1].trim().split('(')[0].trim();
      }
    } else if (foundAdapter &&
        (line.trim().startsWith('Ethernet adapter') ||
            line.trim().startsWith('Wireless LAN adapter'))) {
      break;
    }
  }
  return 'Unknown';
}

// 格式化 WMI 日期（yyyyMMdd...）为 yyyy-MM-dd。
String formatWmiDate(String wmiDate) {
  if (wmiDate.isEmpty || wmiDate.length < 8) return 'Unknown';
  final year = wmiDate.substring(0, 4);
  final month = wmiDate.substring(4, 6);
  final day = wmiDate.substring(6, 8);
  return '$year-$month-$day';
}

// 评估 CPU 状态（使用率 / 温度）。
String evaluateCpuStatus(double usage, double temperature) {
  if (usage > 90 || temperature > 80) {
    return 'high';
  } else if (usage > 70 || temperature > 65) {
    return 'warning';
  } else {
    return 'normal';
  }
}

// 评估内存状态（使用率）。
String evaluateMemoryStatus(double usage) {
  if (usage > 90) {
    return 'high';
  } else if (usage > 70) {
    return 'warning';
  } else {
    return 'normal';
  }
}

// 评估磁盘状态（各盘使用率）。
String evaluateDiskStatus(Map<String, double> diskUsage) {
  for (final usage in diskUsage.values) {
    if (usage > 90) {
      return 'high';
    } else if (usage > 70) {
      return 'warning';
    }
  }
  return 'normal';
}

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
        } on Exception catch (_) {
          // 忽略 nvidia-smi 命令错误
        }
        return 0.0;
      case 'motherboard':
        try {
          final moboResult = await CommandExecutor.run('wmic', [
            'path',
            'Win32_TemperatureProbe',
            'where',
            'DeviceID like "%MB%" or DeviceID like "%Motherboard%"',
            'get',
            'CurrentReading',
            '/format:list',
          ], runInShell: false);
          final moboOutput = moboResult.stdout.toString();
          for (final line in moboOutput.split('\n')) {
            if (line.startsWith('CurrentReading')) {
              final temp = int.tryParse(line.split('=')[1].trim()) ?? 0;
              return temp / 10.0;
            }
          }
        } on Exception catch (_) {
          // 忽略错误
        }
        return 0.0;
      case 'hdd':
        // 硬盘温度简化实现，当前返回 0。
        return 0.0;
      default:
        return 0.0;
    }
  } on Exception catch (e) {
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
