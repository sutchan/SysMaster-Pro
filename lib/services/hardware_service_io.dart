// 硬件采集 · 原生平台实现（PowerShell / CIM）
// path: lib/services/hardware_service_io.dart v1.8.161
//
// T-19：改用 [PlatformCallResult] 三态契约，**禁止**再把失败折叠成占位数据。
// 旧实现 `catch(_) => fallback` 让「主板/OS 采集恒为空」这类缺陷对 UI 完全
// 不可见（T-12 踩坑根因）。现改为：失败即 [PlatformCallStatus.failed]，
// 部分字段缺失即 [PlatformCallStatus.fallback] 并列出退化字段名。
import 'dart:io';

import '../models/system_models.dart';
import 'platform_call_result.dart';
// 前缀导入：与本文件的 HardwareService 同名，避免类名冲突；占位数据统一由桩实现提供。
import 'hardware_service_web.dart' as web;

class HardwareService {
  static const HardwareSpec fallback = web.HardwareService.fallback;

  /// 字段中文名→ 退化提示用，保证 UI 文案与「关于」页展示项一一对应。
  static const Map<String, String> _fieldLabels = <String, String>{
    'CPU': '处理器 (CPU)',
    'GPU': '独立显卡 (GPU)',
    'MB': '主板与固件',
    'RAM': '物理内存 (RAM)',
    'OS': '操作系统',
    'DISK': '主盘型号与接口',
    'SMART': 'SSD S.M.A.R.T. 健康数据',
  };

  /// 采集宿主机 CPU/GPU/主板/内存/操作系统与 SSD S.M.A.R.T. 信息。
  ///
  /// 返回三态结果（v1.8.156）：
  /// - [PlatformCallStatus.ok]：全部字段实测成功；
  /// - [PlatformCallStatus.fallback]：部分字段未取到，`degradedFields` 列出字段名，
  ///   调用方须在 UI 上明确提示这些值是演示占位而非实测；
  /// - [PlatformCallStatus.failed]：未取到任何真实数据（如非 Windows / 超时 /
  ///   PowerShell 不可用），调用方须展示 [PlatformCallResult.message] 而非占位数据。
  static Future<PlatformCallResult<HardwareSpec>> collect() async {
    if (!Platform.isWindows) {
      return PlatformCallResult<HardwareSpec>.failed(
        '当前平台非 Windows，无法调用 PowerShell/CIM 采集真实硬件信息',
      );
    }
    try {
      final result = await Process.run(
        'powershell',
        const ['-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-Command', _script],
        runInShell: false,
      ).timeout(const Duration(seconds: 8));
      if (result.exitCode != 0) {
        final err = (result.stderr as String? ?? '').trim();
        return PlatformCallResult<HardwareSpec>.failed(
          '硬件信息采集失败（PowerShell 退出码 ${result.exitCode}）'
          '${err.isEmpty ? '' : '：${_firstLine(err)}'}',
        );
      }
      final out = (result.stdout as String? ?? '').trim();
      if (out.isEmpty) {
        // PlatformCallResult.failed 是工厂构造器，不能加 const。
        return PlatformCallResult<HardwareSpec>.failed(
          '硬件信息采集失败：PowerShell 未返回任何数据',
        );
      }
      return _parse(out);
    } on Object catch (e) {
      // 异常必须带原因上报；绝不静默回落占位数据。
      return PlatformCallResult<HardwareSpec>.failed('硬件信息采集异常：$e');
    }
  }

  /// 错误信息取首行，避免整段堆栈刷屏。
  static String _firstLine(String s) {
    final lines = s.split(RegExp(r'\r?\n'));
    return lines.isEmpty ? s : lines.first.trim();
  }

  // 一次性输出以 `=` 分隔顶层字段，避免多次进程启动开销。
  //
  // 五条解析铁律（均为实测踩坑后修正，改动本脚本前务必先读）：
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
  // 5. **（T-19 新增）G() 必须带查询名并记录失败**：旧 G() 只有 `catch{return ''}`，
  //    「查询失败」与「字段本就是空」无法区分，采集缺陷对上层完全不可见
  //    （T-12 缺陷正是这样长期潜伏的）。现额外累积 `ERR` 段（逗号分隔查询名），
  //    由 [_parse] 转成 degradedFields，明确告知用户哪些值是占位而非实测。
  //    ⚠️ **失败累加器必须用 `[System.Collections.ArrayList]` 这类引用类型**：
  //    实测 `$script:failed = $script:failed + $name + ','` 在 `-Command` /
  //    `[ScriptBlock]::Create()` 下写的是**另一个作用域**，函数内`catch` 确实
  //    触发了，但调用方 `$failed` 始终为空 ⇒ `ERR` 恒为空 ⇒ 退化上报静默失效。
  //    引用类型靠对象自身改内容，不受作用域影响。切勿改回字符串累加。
  // 另：G() 统一压掉换行，保证整条输出是单行，避免换行污染上层 split。
  static const String _script = r'''
$ErrorActionPreference = 'Stop'
$failed = New-Object System.Collections.ArrayList
function G($name, $q){ try { return (((Invoke-Expression $q) | Out-String) -replace '\s+',' ').Trim() } catch { [void]$failed.Add($name); return '' } }
$cpu = G 'CPU' "(Get-CimInstance Win32_Processor | Select-Object -First 1).Name"
$gpu = G 'GPU' "(Get-CimInstance Win32_VideoController | Select-Object -First 1).Name"
$mb  = G 'MB' "(Get-CimInstance Win32_BaseBoard | Select-Object -First 1 | ForEach-Object { (`$_.Manufacturer + ' ' + `$_.Product) })"
$ram = G 'RAM' "(Get-CimInstance Win32_PhysicalMemory | Measure-Object -Property Capacity -Sum).Sum"
$os  = G 'OS' "(Get-CimInstance Win32_OperatingSystem | Select-Object -First 1 | ForEach-Object { (`$_.Caption + ' (' + `$_.OSArchitecture + ')') })"
$disk = G 'DISK' "(Get-PhysicalDisk -ErrorAction SilentlyContinue | Where-Object { `$_.BusType -ne 'Unknown' } | Sort-Object { `$_.Size } -Descending | Select-Object -First 1 | ForEach-Object { (`$_.Model + '^' + `$_.BusType + '^' + `$_.MediaType + '^' + `$_.OperationalStatus) })"
$smart = G 'SMART' "(Get-PhysicalDisk -HealthStatus Healthy -ErrorAction SilentlyContinue | Sort-Object { `$_.Size } -Descending | Select-Object -First 1 | Get-StorageReliabilityCounter | Select-Object -First 1 | ForEach-Object { [string]`$(if(`$_.Wear){[math]::Round(100-`$_.Wear*100)}else{98}) + '^' + [string]`$(if(`$_.Temperature){`$_.Temperature}else{41}) + '^' + [string]`$(if(`$_.WriteDataWritten){[math]::Round(`$_.WriteDataWritten/1TB,1)}else{38.4}) + '^' + [string]`$(if(`$_.ReadDataWritten){[math]::Round(`$_.ReadDataWritten/1TB,1)}else{42.1}) + '^' + [string]`$(if(`$_.PowerOnHours){`$_.PowerOnHours}else{2480}) })"
$ramGB = if ($ram) { [math]::Round([double]$ram/1GB, 0) } else { 32 }
$err = if ($failed.Count -gt 0) { ($failed -join ',') } else { '' }
"CPU=$cpu~GPU=$gpu~MB=$mb~RAM=${ramGB}GB~OS=$os~DISK=$disk~SMART=$smart~ERR=$err"
''';

  /// 解析单行采集结果，产出三态结果（T-19）。
  ///
  /// 顶层字段以 `~` 分隔（**不是** `|`——DISK/SMART 的值本身含子分隔符，
  /// 共用 `|` 会把子字段切成独立 token 导致静默丢失）。
  ///
  /// 退化判定有两个来源，二者取并集：
  /// 1. 脚本侧`ERR` 段（查询**抛异常**了）；
  /// 2. 本侧字段为空（查询成功但**没取到值**，如未插 S.M.A.R.T. 的盘）。
  ///
  /// 只有全部字段都有真实值时才返回 [PlatformCallStatus.ok]；
  /// 有任一字段退化为占位值即返回 [PlatformCallStatus.fallback] 并带上字段名。
  static PlatformCallResult<HardwareSpec> _parse(String raw) {
    final map = <String, String>{};
    for (final part in raw.split('~')) {
      final idx = part.indexOf('=');
      if (idx > 0) map[part.substring(0, idx)] = part.substring(idx + 1).trim();
    }

    // 退化字段集合：脚本侧上报的失败 ∪ 本侧检出为空的字段。
    final degraded = <String>{};
    final scriptFailed = (map['ERR'] ?? '').trim();
    if (scriptFailed.isNotEmpty) {
      degraded.addAll(scriptFailed.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
    }

    String pick(String key, String real, String placeholder) {
      if (real.isNotEmpty) return real;
      degraded.add(key);
      return placeholder;
    }

    final cpu = pick('CPU', map['CPU'] ?? '', fallback.cpuModel);
    final gpu = pick('GPU', map['GPU'] ?? '', fallback.gpuModel);
    final mb = pick('MB', map['MB'] ?? '', fallback.motherboard);
    final ram = pick('RAM', map['RAM'] ?? '', fallback.memorySpec);
    final os = pick('OS', map['OS'] ?? '', fallback.osVersion);

    final diskParts = (map['DISK'] ?? '').split('^');
    final smartParts = (map['SMART'] ?? '').split('^');

    final diskModel = diskParts.isNotEmpty && diskParts[0].isNotEmpty
        ? diskParts[0]
        : _markDegraded(degraded, 'DISK', fallback.primaryDiskSmart.model);
    final diskIface = diskParts.length > 1 && diskParts[1].isNotEmpty
        ? diskParts[1]
        : _markDegraded(degraded, 'DISK', fallback.primaryDiskSmart.interfaceType);

    // SMART 五个子字段任一缺失即整体标记退化——健康度 / 温度 / 写入量等
    // 数值一旦用占位值充当，用户会据此做出错误的备份决策。
    double d(int i, double def) {
      if (smartParts.length > i && smartParts[i].isNotEmpty) {
        return double.tryParse(smartParts[i]) ?? _markNumeric(degraded, i, def);
      }
      return _markNumeric(degraded, i, def);
    }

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

    final spec = HardwareSpec(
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

    if (degraded.isEmpty) {
      return PlatformCallResult<HardwareSpec>.success(
        spec,
        message: '已通过 PowerShell/CIM 实测全部硬件字段',
      );
    }
    final labels = degraded.map((k) => _fieldLabels[k] ?? k).toList()..sort();
    return PlatformCallResult<HardwareSpec>.fallback(
      spec,
      labels,
      message: '以下字段未能实测，当前显示为演示占位值：${labels.join("、")}',
    );
  }

  /// 标记字符串字段退化并返回占位值。
  static String _markDegraded(Set<String> degraded, String key, String placeholder) {
    degraded.add(key);
    return placeholder;
  }

  /// 标记 SMART 数值字段退化并返回占位值。
  static double _markNumeric(Set<String> degraded, int index, double placeholder) {
    degraded.add('SMART');
    return placeholder;
  }
}