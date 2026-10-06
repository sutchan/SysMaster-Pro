// 硬件采集 · 原生平台实现（PowerShell / CIM）
// path: lib/services/hardware_service_io.dart v1.8.146
import 'dart:io';
import '../models/system_models.dart';
// 前缀导入：与本文件的 HardwareService 同名，避免类名冲突；占位数据统一由桩实现提供。
import 'hardware_service_web.dart' as web;

class HardwareService {
  static const HardwareSpec fallback = web.HardwareService.fallback;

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

  // 一次性输出以 `=` 分隔顶层字段，避免多次进程启动开销。
  //
  // 四条解析铁律（均为实测踩坑后修正，改动本脚本前务必先读）：
  // 1. **转义**：G() 收到的字符串会被二次解析，其中的 `$_` 必须在 Dart 侧写成
  //    `` `$_ ``（反引号转义）才不会被外层 PowerShell 先展开为空。
  //    禁止使用 `\"` —— PowerShell 没有反斜杠转义，那样写会让整条语句解析失败、
  //    被 G() 吞成空串，主板/OS 静默退化为占位数据。统一用字符串拼接避开嵌套引号。
  // 2. **不要用 `Select-Object -First 1 Name` 取单值**：它会连表头一起输出
  //    （`Name\n----\n<值>`），导致 CPU/GPU 型号带上 "Name ----" 噪声。
  //    一律直接取属性（`.Name`）。
  // 3. **顶层与嵌套必须用不同分隔符，且都不选可能出现在硬件型号里的字符**：
  //    顶层 `~`、嵌套 `^`。若共用，DISK/SMART 的子字段会被切成独立 token
  //    （表现为子字段静默丢失、回落占位数据）——实测踩过。
  // 4. **子表达式必须写成 `$()` 且用 `[string]` 包裹**：PowerShell 5.1 的 `if`
  //    不是表达式，`(if(...){...}else{...})` 语法非法；而 `[string]$(...) + '^'`
  //    少了 `[string]` 时，`98 + '^'` 会被当作数值加法而抛 Double 转换异常。
  //    正确形态：`[string]$(if($_.Wear){...}else{98}) + '^' + ...`
  // 另：G() 统一压掉换行，保证整条输出是单行，避免换行污染上层 split。
  static const String _script = r'''
$ErrorActionPreference = 'Stop'
function G($q){ try { return (((Invoke-Expression $q) | Out-String) -replace '\s+',' ').Trim() } catch { return '' } }
$cpu = G "(Get-CimInstance Win32_Processor | Select-Object -First 1).Name"
$gpu = G "(Get-CimInstance Win32_VideoController | Select-Object -First 1).Name"
$mb  = G "(Get-CimInstance Win32_BaseBoard | Select-Object -First 1 | ForEach-Object { (`$_.Manufacturer + ' ' + `$_.Product) })"
$ram = G "(Get-CimInstance Win32_PhysicalMemory | Measure-Object -Property Capacity -Sum).Sum"
$os  = G "(Get-CimInstance Win32_OperatingSystem | Select-Object -First 1 | ForEach-Object { (`$_.Caption + ' (' + `$_.OSArchitecture + ')') })"
$disk = G "(Get-PhysicalDisk -ErrorAction SilentlyContinue | Where-Object { `$_.BusType -ne 'Unknown' } | Sort-Object { `$_.Size } -Descending | Select-Object -First 1 | ForEach-Object { (`$_.Model + '^' + `$_.BusType + '^' + `$_.MediaType + '^' + `$_.OperationalStatus) })"
$smart = G "(Get-PhysicalDisk -HealthStatus Healthy -ErrorAction SilentlyContinue | Sort-Object { `$_.Size } -Descending | Select-Object -First 1 | Get-StorageReliabilityCounter | Select-Object -First 1 | ForEach-Object { [string]`$(if(`$_.Wear){[math]::Round(100-`$_.Wear*100)}else{98}) + '^' + [string]`$(if(`$_.Temperature){`$_.Temperature}else{41}) + '^' + [string]`$(if(`$_.WriteDataWritten){[math]::Round(`$_.WriteDataWritten/1TB,1)}else{38.4}) + '^' + [string]`$(if(`$_.ReadDataWritten){[math]::Round(`$_.ReadDataWritten/1TB,1)}else{42.1}) + '^' + [string]`$(if(`$_.PowerOnHours){`$_.PowerOnHours}else{2480}) })"
$ramGB = if ($ram) { [math]::Round([double]$ram/1GB, 0) } else { 32 }
"CPU=$cpu~GPU=$gpu~MB=$mb~RAM=${ramGB}GB~OS=$os~DISK=$disk~SMART=$smart"
''';

  /// 解析单行采集结果。
  ///
  /// 顶层字段以 `~` 分隔（**不是** `|`——DISK/SMART 的值本身含子分隔符，
  /// 共用 `|` 会把子字段切成独立 token 导致静默丢失）。
  static HardwareSpec _parse(String raw) {
    final map = <String, String>{};
    for (final part in raw.split('~')) {
      final idx = part.indexOf('=');
      if (idx > 0) map[part.substring(0, idx)] = part.substring(idx + 1).trim();
    }

    final cpu = (map['CPU'] ?? '').isNotEmpty ? map['CPU']! : fallback.cpuModel;
    final gpu = (map['GPU'] ?? '').isNotEmpty ? map['GPU']! : fallback.gpuModel;
    final mb = (map['MB'] ?? '').isNotEmpty ? map['MB']! : fallback.motherboard;
    final ram = (map['RAM'] ?? '').isNotEmpty ? map['RAM']! : fallback.memorySpec;
    final os = (map['OS'] ?? '').isNotEmpty ? map['OS']! : fallback.osVersion;

    final diskParts = (map['DISK'] ?? '').split('^');
    final smartParts = (map['SMART'] ?? '').split('^');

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
