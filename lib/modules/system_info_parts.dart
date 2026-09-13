// 系统信息监控的纯函数与解析/评估逻辑抽离模块。
// 仅被 system_info_monitor.dart 内部使用，无对外公开 API 变更。
import 'package:sysmaster_pro/utils/command_executor.dart';

part 'system_info_parts_health.dart';

// 解析 wmic /format:list 风格输出（现由 PowerShell Get-CimInstance 生成同格式）为键值对 map（忽略空行）。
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

// 从多组 wmic /format:list 风格输出（现由 PowerShell Get-CimInstance 生成）中按空行分块解析对象列表。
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
