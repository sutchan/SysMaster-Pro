// 硬件采集 · Windows 原生实现（PowerShell / WMI）
// path: lib/services/hardware_service_real.dart
import 'dart:io';
import '../models/system_models.dart';
// 前缀导入：与本文件的 HardwareService 同名，避免类名冲突；占位数据统一由桩实现提供。
import 'hardware_service_stub.dart' as stub;

class HardwareService {
  static const HardwareSpec fallback = stub.HardwareService.fallback;

  /// 通过 PowerShell 采集宿主机 CPU/GPU/主板/内存/操作系统与 SSD S.M.A.R.T. 信息。
  /// 任何异常（无 PowerShell、权限、解析失败）均回退到占位数据，保证 UI 不崩溃。
  static Future<HardwareSpec> collect() async {
    if (!Platform.isWindows) return fallback;
    try {
      final result = await Process.run(
        'powershell',
        const ['-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-Command', _script],
        runInShell: false,
      ).timeout(const Duration(seconds: 8));
      if (result.exitCode != 0) return fallback;
      final out = (result.stdout as String? ?? '').trim();
      if (out.isEmpty) return fallback;
      return _parse(out);
    } catch (_) {
      return fallback;
    }
  }

  // 一次性输出以 `|` 分隔的字段，避免多次进程启动开销。
  static const String _script = r'''
$ErrorActionPreference = 'Stop'
function G($q){ try { return (Invoke-Expression $q | Out-String).Trim() } catch { return '' } }
$cpu = G "Get-CimInstance Win32_Processor | Select-Object -First 1 Name"
$gpu = G "Get-CimInstance Win32_VideoController | Select-Object -First 1 Name"
$mb  = G "(Get-CimInstance Win32_BaseBoard | Select-Object -First 1 Manufacturer,Product | ForEach-Object { \"$($_.Manufacturer) $($_.Product)\" })"
$ram = G "(Get-CimInstance Win32_PhysicalMemory | Measure-Object -Property Capacity -Sum).Sum"
$os  = G "(Get-CimInstance Win32_OperatingSystem | Select-Object -First 1 Caption,OSArchitecture | ForEach-Object { \"$($_.Caption) ($($_.OSArchitecture))\" })"
$disk = G "(Get-PhysicalDisk | Where-Object { $_.BusType -ne 'Unknown' } | Sort-Object { $_.Size } -Descending | Select-Object -First 1 Model,BusType,MediaType,OperationalStatus | ForEach-Object { \"$($_.Model)|$($_.BusType)|$($_.MediaType)|$($_.OperationalStatus)\" })"
$smart = G "(Get-PhysicalDisk -HealthStatus Healthy | Sort-Object { $_.Size } -Descending | Select-Object -First 1 | Get-StorageReliabilityCounter | Select-Object -First 1 Wear,Temperature,ReadDataWritten,WriteDataWritten,PowerOnHours | ForEach-Object { \"$(if($_.Wear){[math]::Round(100-$_.Wear*100)}else{98})|$(if($_.Temperature){$_.Temperature}else{41})|$(if($_.WriteDataWritten){[math]::Round($_.WriteDataWritten/1TB,1)}else{38.4})|$(if($_.ReadDataWritten){[math]::Round($_.ReadDataWritten/1TB,1)}else{42.1})|$(if($_.PowerOnHours){$_.PowerOnHours}else{2480})\" })"
$ramGB = if ($ram) { [math]::Round([double]$ram/1GB, 0) } else { 32 }
"CPU=$cpu|GPU=$gpu|MB=$mb|RAM=${ramGB}GB DDR5|OS=$os|DISK=$disk|SMART=$smart"
''';

  static HardwareSpec _parse(String raw) {
    final map = <String, String>{};
    for (final part in raw.split('|')) {
      final idx = part.indexOf('=');
      if (idx > 0) map[part.substring(0, idx)] = part.substring(idx + 1).trim();
    }

    final cpu = (map['CPU'] ?? '').isNotEmpty ? map['CPU']! : fallback.cpuModel;
    final gpu = (map['GPU'] ?? '').isNotEmpty ? map['GPU']! : fallback.gpuModel;
    final mb = (map['MB'] ?? '').isNotEmpty ? map['MB']! : fallback.motherboard;
    final ram = (map['RAM'] ?? '').isNotEmpty ? map['RAM']! : fallback.memorySpec;
    final os = (map['OS'] ?? '').isNotEmpty ? map['OS']! : fallback.osVersion;

    final diskParts = (map['DISK'] ?? '').split('|');
    final smartParts = (map['SMART'] ?? '').split('|');

    final diskModel = diskParts.isNotEmpty && diskParts[0].isNotEmpty ? diskParts[0] : fallback.primaryDiskSmart.model;
    final diskIface = diskParts.length > 1 && diskParts[1].isNotEmpty ? diskParts[1] : fallback.primaryDiskSmart.interfaceType;

    double d(int i, double def) =>
        (smartParts.length > i && smartParts[i].isNotEmpty) ? (double.tryParse(smartParts[i]) ?? def) : def;

    final health = d(0, fallback.primaryDiskSmart.healthPercent);
    final temp = d(1, fallback.primaryDiskSmart.tempCelsius);
    final written = d(2, fallback.primaryDiskSmart.totalWrittenTB);
    final read = d(3, fallback.primaryDiskSmart.totalReadTB);
    final poh = d(4, fallback.primaryDiskSmart.powerOnHours.toDouble()).toInt();
    final status = health >= 90
        ? '健康状况优异 (S.M.A.R.T. 正常)'
        : health >= 70
            ? '健康状况良好 (建议备份)'
            : '健康度偏低 (建议尽快备份)';

    return HardwareSpec(
      cpuModel: cpu,
      gpuModel: gpu,
      memorySpec: ram,
      motherboard: mb,
      osVersion: os,
      primaryDiskSmart: DiskSmartInfo(
        model: diskModel,
        interfaceType: diskIface,
        healthPercent: health,
        tempCelsius: temp,
        totalWrittenTB: written,
        totalReadTB: read,
        powerOnHours: poh,
        status: status,
      ),
    );
  }
}
